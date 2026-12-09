use std::collections::HashSet;

use brick_engine::files::FileKey;
use brick_engine::sql::{Connection, OptionalExtension, params};
use brick_engine::{Command, CommandError, StorageError};
use brick_scan_imaging::{
    Finish, Look, PageSize, Quad, Retouch, RgbImage, compose_card_sheet, decode, detect_page, render_finished,
    rotate_quarter_turns,
};
use uuid::Uuid;

use super::capture::{claim_pending, pending_size};
use super::context::ScanContext;
use super::document::{
    Document, DocumentKind, NewPage, Page, document_title, folder_exists, insert_document, insert_page,
};
use super::now;
use super::page::{change_page, preview};
use super::refusal::{Outcome, Refusal};
use super::retouch::stored_retouch;
use super::rows::{corner_values, corners_at, size_from_name, size_name};
use super::text::forget_page_text;

#[derive(Debug, Clone, PartialEq)]
pub struct Card {
    pub paper: PageSize,
    pub back: Option<CardBack>,
}

#[derive(Debug, Clone, PartialEq)]
pub struct CardBack {
    pub file_id: String,
    pub width: u32,
    pub height: u32,
    pub corners: Option<Quad>,
}

pub struct CardSide {
    pub file_id: String,
    pub corners: Option<Quad>,
}

pub struct CreateCardDocument {
    pub folder_id: Option<String>,
    pub title: String,
    pub title_is_default: bool,
    pub paper: PageSize,
    pub front: CardSide,
    pub back: Option<CardSide>,
}

impl Command for CreateCardDocument {
    const NAME: &'static str = "scan.document.create_card";
    type Output = Outcome<Document>;
}

pub struct SetBackCorners {
    pub page_id: String,
    pub corners: Option<Quad>,
}

impl Command for SetBackCorners {
    const NAME: &'static str = "scan.page.rectify_back";
    type Output = Outcome<Page>;
}

pub struct RenderBackOriginal {
    pub page_id: String,
    pub max_side: u32,
}

impl Command for RenderBackOriginal {
    const NAME: &'static str = "scan.page.render_back_original";
    type Output = Outcome<Vec<u8>>;
}

pub struct DetectBackEdges {
    pub page_id: String,
}

impl Command for DetectBackEdges {
    const NAME: &'static str = "scan.page.detect_back_edges";
    type Output = Outcome<Option<Quad>>;
}

pub(super) fn read_card(connection: &Connection, page_id: &str) -> Result<Option<Card>, StorageError> {
    Ok(connection
        .query_row(
            "SELECT paper, back_file_id, back_width, back_height, \
             back_top_left_x, back_top_left_y, back_top_right_x, back_top_right_y, \
             back_bottom_right_x, back_bottom_right_y, back_bottom_left_x, back_bottom_left_y \
             FROM scan_card_sheets WHERE page_id = ?1;",
            params![page_id],
            |row| {
                let paper: String = row.get(0)?;
                let file_id: Option<String> = row.get(1)?;
                let back = match file_id {
                    Some(file_id) => Some(CardBack {
                        file_id,
                        width: row.get(2)?,
                        height: row.get(3)?,
                        corners: corners_at(row, 4)?,
                    }),
                    None => None,
                };
                Ok(Card {
                    paper: size_from_name(&paper).unwrap_or(PageSize::A4),
                    back,
                })
            },
        )
        .optional()?)
}

pub(super) fn with_cards(connection: &Connection, pages: &mut [Page]) -> Result<(), StorageError> {
    for page in pages {
        page.card = read_card(connection, &page.id)?;
    }
    Ok(())
}

pub(super) fn insert_card(connection: &Connection, page_id: &str, card: &Card) -> Result<(), StorageError> {
    let back = card.back.as_ref();
    let [a, b, c, d, e, f, g, h] = corner_values(back.and_then(|back| back.corners));
    connection.execute(
        "INSERT INTO scan_card_sheets (page_id, paper, back_file_id, back_width, back_height, \
         back_top_left_x, back_top_left_y, back_top_right_x, back_top_right_y, \
         back_bottom_right_x, back_bottom_right_y, back_bottom_left_x, back_bottom_left_y) \
         VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11, ?12, ?13);",
        params![
            page_id,
            size_name(card.paper),
            back.map(|back| back.file_id.as_str()),
            back.map(|back| back.width),
            back.map(|back| back.height),
            a,
            b,
            c,
            d,
            e,
            f,
            g,
            h
        ],
    )?;
    if let Some(back) = back {
        connection.execute(
            "UPDATE scan_files SET state = 'complete' WHERE id = ?1;",
            params![back.file_id],
        )?;
    }
    Ok(())
}

fn side_size(context: &ScanContext, side: &CardSide) -> Result<Outcome<(u32, u32)>, CommandError> {
    let size = match context.unclaimed_size::<CreateCardDocument>(&side.file_id)? {
        Some(size) => Some(size),
        None => context
            .store
            .command::<CreateCardDocument, _>(|store| pending_size(store.connection(), &side.file_id))?,
    };
    let Some((width, height)) = size else {
        return Ok(Err(Refusal::ImageNotFound));
    };
    if side
        .corners
        .is_some_and(|corners| corners.validate(width, height).is_err())
    {
        return Ok(Err(Refusal::InvalidCorners));
    }
    Ok(Ok((width, height)))
}

pub(super) fn create_card_document(
    context: &ScanContext,
    command: CreateCardDocument,
) -> Result<Outcome<Document>, CommandError> {
    let Some(title) = document_title(&command.title) else {
        return Ok(Err(Refusal::InvalidTitle));
    };
    if !matches!(command.paper, PageSize::A4 | PageSize::Letter) {
        return Ok(Err(Refusal::UnknownPaper));
    }
    let mut files = HashSet::new();
    let mut sizes = Vec::with_capacity(2);
    for side in std::iter::once(&command.front).chain(&command.back) {
        if !files.insert(side.file_id.as_str()) {
            return Ok(Err(Refusal::ImageNotFound));
        }
        match side_size(context, side)? {
            Ok(size) => sizes.push(size),
            Err(refusal) => return Ok(Err(refusal)),
        }
    }
    let Some(&front_size) = sizes.first() else {
        return Ok(Err(Refusal::NoPages));
    };
    let card = Card {
        paper: command.paper,
        back: command
            .back
            .as_ref()
            .zip(sizes.get(1))
            .map(|(side, (width, height))| CardBack {
                file_id: side.file_id.clone(),
                width: *width,
                height: *height,
                corners: side.corners,
            }),
    };
    let time = now();
    let document = Document {
        id: Uuid::now_v7().to_string(),
        folder_id: command.folder_id,
        title,
        kind: DocumentKind::Scanned,
        page_count: 1,
        created_at: time,
        changed_at: time,
        pinned_at: None,
        title_is_default: command.title_is_default,
    };
    let page = NewPage {
        file_id: command.front.file_id.clone(),
        corners: command.front.corners,
        look: Look::CleanColour,
        quarter_turns: 0,
        page_size: None,
        card: Some(card),
        retouch: Retouch::default(),
        finish: Finish::default(),
    };
    let claimed: Vec<String> = files.into_iter().map(str::to_owned).collect();
    let created = context.store.command::<CreateCardDocument, _>(|store| {
        store.transaction(|tx| {
            if let Some(folder_id) = &document.folder_id
                && !folder_exists(tx, folder_id)?
            {
                return Ok(Err(Refusal::FolderNotFound));
            }
            insert_document(tx, &document)?;
            insert_page(tx, &document.id, 0, &page, front_size)?;
            for file_id in &claimed {
                claim_pending(tx, file_id)?;
            }
            Ok(Ok(()))
        })
    })?;
    if let Err(refusal) = created {
        return Ok(Err(refusal));
    }
    context.release_claimed::<CreateCardDocument>(&claimed)?;
    Ok(Ok(document))
}

pub(super) fn set_back_corners(context: &ScanContext, command: SetBackCorners) -> Result<Outcome<Page>, CommandError> {
    change_page::<SetBackCorners>(context, &command.page_id, |tx, page| {
        let Some(back) = page.card.as_ref().and_then(|card| card.back.as_ref()) else {
            return Ok(Err(Refusal::NoCardBack));
        };
        if command
            .corners
            .is_some_and(|corners| corners.validate(back.width, back.height).is_err())
        {
            return Ok(Err(Refusal::InvalidCorners));
        }
        let [a, b, c, d, e, f, g, h] = corner_values(command.corners);
        tx.execute(
            "UPDATE scan_card_sheets SET back_top_left_x = ?2, back_top_left_y = ?3, back_top_right_x = ?4, \
             back_top_right_y = ?5, back_bottom_right_x = ?6, back_bottom_right_y = ?7, back_bottom_left_x = ?8, \
             back_bottom_left_y = ?9 WHERE page_id = ?1;",
            params![page.id, a, b, c, d, e, f, g, h],
        )?;
        forget_page_text(tx, &page.id)?;
        Ok(Ok(()))
    })
}

fn back_of<C: Command>(context: &ScanContext, page_id: &str) -> Result<Outcome<(CardBack, RgbImage)>, CommandError> {
    let found = context.store.command::<C, _>(|store| {
        let connection = store.connection();
        let live = connection
            .query_row(
                "SELECT 1 FROM scan_pages WHERE id = ?1 AND state = 'live';",
                params![page_id],
                |_| Ok(()),
            )
            .optional()?;
        if live.is_none() {
            return Ok(Err(Refusal::PageNotFound));
        }
        let Some(back) = read_card(connection, page_id)?.and_then(|card| card.back) else {
            return Ok(Err(Refusal::NoCardBack));
        };
        let key: Option<Vec<u8>> = connection
            .query_row(
                "SELECT file_key FROM scan_files WHERE id = ?1;",
                params![back.file_id],
                |row| row.get(0),
            )
            .optional()?;
        Ok(Ok((back, key)))
    })?;
    let (back, key) = match found {
        Ok(found) => found,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let Some(key) = key else {
        return Ok(Err(Refusal::ImageNotFound));
    };
    let key = FileKey::from_bytes(&key).map_err(|error| CommandError::failed::<C>(error.to_string()))?;
    let Ok(bytes) = context.files.read_to_vec(&back.file_id, &key) else {
        return Ok(Err(Refusal::DamagedImage));
    };
    let Ok(image) = decode(&bytes) else {
        return Ok(Err(Refusal::DamagedImage));
    };
    Ok(Ok((back, image)))
}

pub(super) fn render_back_original(
    context: &ScanContext,
    command: RenderBackOriginal,
) -> Result<Outcome<Vec<u8>>, CommandError> {
    match back_of::<RenderBackOriginal>(context, &command.page_id)? {
        Ok((_, image)) => Ok(Ok(preview::<RenderBackOriginal>(&image, command.max_side)?)),
        Err(refusal) => Ok(Err(refusal)),
    }
}

pub(super) fn detect_back_edges(
    context: &ScanContext,
    command: DetectBackEdges,
) -> Result<Outcome<Option<Quad>>, CommandError> {
    Ok(back_of::<DetectBackEdges>(context, &command.page_id)?.map(|(_, image)| detect_page(&image)))
}

pub(super) fn render_with(
    page: &Page,
    original: &RgbImage,
    look: Look,
    quarter_turns: u8,
    retouch: &Retouch,
    finish: &Finish,
) -> Outcome<RgbImage> {
    render_finished(
        original,
        page.corners.as_ref(),
        look,
        quarter_turns,
        page.page_size,
        retouch,
        finish,
    )
    .map_err(|_| Refusal::InvalidCorners)
}

pub(super) fn render_whole<C: Command>(
    context: &ScanContext,
    page: &Page,
    original: &RgbImage,
    look: Look,
    quarter_turns: u8,
    finish: Finish,
) -> Result<Outcome<RgbImage>, CommandError> {
    let Some(card) = &page.card else {
        let retouch = context
            .store
            .command::<C, _>(|store| stored_retouch(store.connection(), &page.id))?;
        return Ok(render_with(page, original, look, quarter_turns, &retouch, &finish));
    };
    let sides = Finish {
        adjustments: finish.adjustments,
        trim: None,
    };
    let Ok(front) = render_finished(
        original,
        page.corners.as_ref(),
        look,
        0,
        Some(PageSize::IdCard),
        &Retouch::default(),
        &sides,
    ) else {
        return Ok(Err(Refusal::InvalidCorners));
    };
    let back = match &card.back {
        None => None,
        Some(_) => match back_of::<C>(context, &page.id)? {
            Ok((back, image)) => match render_finished(
                &image,
                back.corners.as_ref(),
                look,
                0,
                Some(PageSize::IdCard),
                &Retouch::default(),
                &sides,
            ) {
                Ok(side) => Some(side),
                Err(_) => return Ok(Err(Refusal::InvalidCorners)),
            },
            Err(refusal) => return Ok(Err(refusal)),
        },
    };
    let sheet = compose_card_sheet(&front, back.as_ref(), card.paper);
    Ok(Ok(rotate_quarter_turns(&sheet, quarter_turns)))
}
