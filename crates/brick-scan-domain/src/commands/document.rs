use std::collections::HashSet;

use brick_engine::sql::{Connection, OptionalExtension, Row, params};
use brick_engine::{Command, CommandError, StorageError};
use brick_scan_imaging::{Finish, Look, PageSize, Quad, Retouch};
use uuid::Uuid;

use super::capture::{claim_pending, pending_size};
use super::card::{Card, insert_card, with_cards};
use super::context::ScanContext;
use super::finish::store_finish;
use super::now;
use super::refusal::{Outcome, Refusal};
use super::retouch::store_retouch;
use super::rows::{corner_values, corners_at, finish_at, look_from_name, look_name, size_from_name, size_name};

pub const MAX_TITLE_CHARS: usize = 80;
pub const MAX_PAGES: usize = 200;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum DocumentKind {
    Scanned,
    ImportedPdf,
}

#[derive(Debug, Clone, PartialEq)]
pub struct Document {
    pub id: String,
    pub folder_id: Option<String>,
    pub title: String,
    pub kind: DocumentKind,
    pub page_count: u32,
    pub created_at: i64,
    pub changed_at: i64,
    pub pinned_at: Option<i64>,
    pub title_is_default: bool,
}

#[derive(Debug, Clone, PartialEq)]
pub struct Page {
    pub id: String,
    pub position: u32,
    pub width: u32,
    pub height: u32,
    pub corners: Option<Quad>,
    pub look: Look,
    pub quarter_turns: u8,
    pub source_page: Option<u32>,
    pub page_size: Option<PageSize>,
    pub card: Option<Card>,
    pub erased: bool,
    pub flattened: bool,
    pub finish: Finish,
}

#[derive(Debug, Clone, PartialEq)]
pub struct DocumentDetail {
    pub document: Document,
    pub pages: Vec<Page>,
}

#[derive(Debug, Clone, PartialEq)]
pub struct NewPage {
    pub file_id: String,
    pub corners: Option<Quad>,
    pub look: Look,
    pub quarter_turns: u8,
    pub page_size: Option<PageSize>,
    pub card: Option<Card>,
    pub retouch: Retouch,
    pub finish: Finish,
}

pub struct CreateDocument {
    pub folder_id: Option<String>,
    pub title: String,
    pub title_is_default: bool,
    pub pages: Vec<NewPage>,
}

impl Command for CreateDocument {
    const NAME: &'static str = "scan.document.create";
    type Output = Outcome<Document>;
}

pub struct ListDocuments {
    pub folder_id: Option<String>,
}

impl Command for ListDocuments {
    const NAME: &'static str = "scan.document.list";
    type Output = Outcome<Vec<Document>>;
}

pub struct GetDocument {
    pub id: String,
}

impl Command for GetDocument {
    const NAME: &'static str = "scan.document.get";
    type Output = Outcome<DocumentDetail>;
}

pub struct RenameDocument {
    pub id: String,
    pub title: String,
}

impl Command for RenameDocument {
    const NAME: &'static str = "scan.document.rename";
    type Output = Outcome<Document>;
}

pub struct MoveDocument {
    pub id: String,
    pub folder_id: Option<String>,
}

impl Command for MoveDocument {
    const NAME: &'static str = "scan.document.move";
    type Output = Outcome<Document>;
}

pub struct DeleteDocument {
    pub id: String,
}

impl Command for DeleteDocument {
    const NAME: &'static str = "scan.document.delete";
    type Output = Outcome<()>;
}

pub(super) const DOCUMENT_COLUMNS: &str =
    "id, folder_id, title, kind, page_count, created_at, changed_at, pinned_at, title_is_default";

pub(super) fn document_from(row: &Row<'_>) -> Result<Document, brick_engine::sql::Error> {
    let kind: String = row.get(3)?;
    Ok(Document {
        id: row.get(0)?,
        folder_id: row.get(1)?,
        title: row.get(2)?,
        kind: if kind == "imported_pdf" {
            DocumentKind::ImportedPdf
        } else {
            DocumentKind::Scanned
        },
        page_count: row.get(4)?,
        created_at: row.get(5)?,
        changed_at: row.get(6)?,
        pinned_at: row.get(7)?,
        title_is_default: row.get(8)?,
    })
}

pub(super) fn read_document(connection: &Connection, id: &str) -> Result<Option<Document>, StorageError> {
    Ok(connection
        .query_row(
            &format!("SELECT {DOCUMENT_COLUMNS} FROM scan_documents WHERE id = ?1 AND deleted_at IS NULL;"),
            params![id],
            document_from,
        )
        .optional()?)
}

pub(super) fn folder_exists(connection: &Connection, id: &str) -> Result<bool, StorageError> {
    Ok(connection
        .query_row("SELECT 1 FROM scan_folders WHERE id = ?1;", params![id], |_| Ok(()))
        .optional()?
        .is_some())
}

pub(super) fn read_pages(connection: &Connection, document_id: &str) -> Result<Vec<Page>, StorageError> {
    let mut statement = connection.prepare(
        "SELECT p.id, p.position, p.width, p.height, p.look, p.quarter_turns, \
         p.top_left_x, p.top_left_y, p.top_right_x, p.top_right_y, p.bottom_right_x, p.bottom_right_y, \
         p.bottom_left_x, p.bottom_left_y, p.source_page_index, p.page_size, \
         EXISTS (SELECT 1 FROM scan_page_retouch r WHERE r.page_id = p.id AND r.erase_strokes IS NOT NULL) \
         , EXISTS (SELECT 1 FROM scan_page_retouch r WHERE r.page_id = p.id AND r.flatten = 1), \
         p.brightness, p.contrast, t.x, t.y, t.width, t.height \
         FROM scan_pages p LEFT JOIN scan_page_trims t ON t.page_id = p.id \
         WHERE p.document_id = ?1 AND p.state = 'live' ORDER BY p.position;",
    )?;
    let pages = statement
        .query_map(params![document_id], |row| {
            let look: String = row.get(4)?;
            Ok(Page {
                id: row.get(0)?,
                position: row.get(1)?,
                width: row.get(2)?,
                height: row.get(3)?,
                look: look_from_name(&look).unwrap_or(Look::Original),
                quarter_turns: row.get(5)?,
                corners: corners_at(row, 6)?,
                source_page: row.get(14)?,
                page_size: row.get::<_, Option<String>>(15)?.as_deref().and_then(size_from_name),
                card: None,
                erased: row.get(16)?,
                flattened: row.get(17)?,
                finish: finish_at(row, 18)?,
            })
        })?
        .collect::<Result<Vec<_>, _>>()?;
    let mut pages = pages;
    with_cards(connection, &mut pages)?;
    Ok(pages)
}

pub(super) fn document_title(raw: &str) -> Option<String> {
    let title = raw.trim();
    (!title.is_empty() && title.chars().count() <= MAX_TITLE_CHARS).then(|| title.to_owned())
}

pub(super) fn create_document(
    context: &ScanContext,
    command: CreateDocument,
) -> Result<Outcome<Document>, CommandError> {
    let Some(title) = document_title(&command.title) else {
        return Ok(Err(Refusal::InvalidTitle));
    };
    if command.pages.is_empty() {
        return Ok(Err(Refusal::NoPages));
    }
    if command.pages.len() > MAX_PAGES {
        return Ok(Err(Refusal::TooManyPages));
    }
    let mut seen = HashSet::new();
    let mut sizes = Vec::with_capacity(command.pages.len());
    for page in &command.pages {
        let size = match context.unclaimed_size::<CreateDocument>(&page.file_id)? {
            Some(size) => Some(size),
            None => context
                .store
                .command::<CreateDocument, _>(|store| pending_size(store.connection(), &page.file_id))?,
        };
        let Some((width, height)) = size.filter(|_| seen.insert(page.file_id.clone())) else {
            return Ok(Err(Refusal::ImageNotFound));
        };
        if page
            .corners
            .is_some_and(|corners| corners.validate(width, height).is_err())
        {
            return Ok(Err(Refusal::InvalidCorners));
        }
        sizes.push((width, height));
    }
    let time = now();
    let document = Document {
        id: Uuid::now_v7().to_string(),
        folder_id: command.folder_id,
        title,
        kind: DocumentKind::Scanned,
        page_count: u32::try_from(command.pages.len()).unwrap_or(u32::MAX),
        created_at: time,
        changed_at: time,
        pinned_at: None,
        title_is_default: command.title_is_default,
    };
    let created = context.store.command::<CreateDocument, _>(|store| {
        store.transaction(|tx| {
            if let Some(folder_id) = &document.folder_id
                && !folder_exists(tx, folder_id)?
            {
                return Ok(Err(Refusal::FolderNotFound));
            }
            insert_document(tx, &document)?;
            for (position, (page, (width, height))) in command.pages.iter().zip(&sizes).enumerate() {
                insert_page(tx, &document.id, position, page, (*width, *height))?;
                claim_pending(tx, &page.file_id)?;
            }
            Ok(Ok(()))
        })
    })?;
    if let Err(refusal) = created {
        return Ok(Err(refusal));
    }
    let claimed: Vec<String> = command.pages.into_iter().map(|p| p.file_id).collect();
    context.release_claimed::<CreateDocument>(&claimed)?;
    Ok(Ok(document))
}

pub(super) fn insert_document(connection: &Connection, document: &Document) -> Result<(), StorageError> {
    connection.execute(
        "INSERT INTO scan_documents (id, folder_id, title, kind, page_count, created_at, changed_at, pinned_at, \
         title_is_default) VALUES (?1, ?2, ?3, 'scanned', ?4, ?5, ?6, ?7, ?8);",
        params![
            document.id,
            document.folder_id,
            document.title,
            document.page_count,
            document.created_at,
            document.changed_at,
            document.pinned_at,
            document.title_is_default
        ],
    )?;
    Ok(())
}

pub(super) fn insert_page(
    connection: &Connection,
    document_id: &str,
    position: usize,
    page: &NewPage,
    (width, height): (u32, u32),
) -> Result<String, StorageError> {
    let id = Uuid::now_v7().to_string();
    let [a, b, c, d, e, f, g, h] = corner_values(page.corners);
    connection.execute(
        "INSERT INTO scan_pages (id, document_id, position, original_file_id, width, height, \
         top_left_x, top_left_y, top_right_x, top_right_y, bottom_right_x, bottom_right_y, bottom_left_x, bottom_left_y, \
         look, quarter_turns, page_size) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11, ?12, ?13, ?14, ?15, ?16, ?17);",
        params![
            id,
            document_id,
            i64::try_from(position).unwrap_or(i64::MAX),
            page.file_id,
            width,
            height,
            a,
            b,
            c,
            d,
            e,
            f,
            g,
            h,
            look_name(page.look),
            page.quarter_turns % 4,
            page.page_size.map(size_name)
        ],
    )?;
    connection.execute(
        "UPDATE scan_files SET state = 'complete' WHERE id = ?1;",
        params![page.file_id],
    )?;
    if let Some(card) = &page.card {
        insert_card(connection, &id, card)?;
    }
    store_retouch(connection, &id, &page.retouch)?;
    store_finish(connection, &id, &page.finish)?;
    Ok(id)
}

pub(super) fn list_documents(
    context: &ScanContext,
    command: ListDocuments,
) -> Result<Outcome<Vec<Document>>, CommandError> {
    context.store.command::<ListDocuments, _>(|store| {
        let connection = store.connection();
        if let Some(folder_id) = &command.folder_id
            && !folder_exists(connection, folder_id)?
        {
            return Ok(Err(Refusal::FolderNotFound));
        }
        let mut statement = connection.prepare(&format!(
            "SELECT {DOCUMENT_COLUMNS} FROM scan_documents WHERE folder_id IS ?1 AND deleted_at IS NULL \
             ORDER BY changed_at DESC, id DESC;"
        ))?;
        let documents = statement
            .query_map(params![command.folder_id], document_from)?
            .collect::<Result<Vec<_>, _>>()?;
        Ok(Ok(documents))
    })
}

pub(super) fn get_document(
    context: &ScanContext,
    command: GetDocument,
) -> Result<Outcome<DocumentDetail>, CommandError> {
    context.store.command::<GetDocument, _>(|store| {
        let connection = store.connection();
        let Some(document) = read_document(connection, &command.id)? else {
            return Ok(Err(Refusal::DocumentNotFound));
        };
        let pages = read_pages(connection, &command.id)?;
        Ok(Ok(DocumentDetail { document, pages }))
    })
}

pub(super) fn rename_document(
    context: &ScanContext,
    command: RenameDocument,
) -> Result<Outcome<Document>, CommandError> {
    let Some(title) = document_title(&command.title) else {
        return Ok(Err(Refusal::InvalidTitle));
    };
    context.store.command::<RenameDocument, _>(|store| {
        let connection = store.connection();
        let changed = connection.execute(
            "UPDATE scan_documents SET title = ?2, title_is_default = 0, changed_at = ?3 WHERE id = ?1;",
            params![command.id, title, now()],
        )?;
        if changed == 0 {
            return Ok(Err(Refusal::DocumentNotFound));
        }
        Ok(read_document(connection, &command.id)?.ok_or(Refusal::DocumentNotFound))
    })
}

pub(super) fn move_document(context: &ScanContext, command: MoveDocument) -> Result<Outcome<Document>, CommandError> {
    context.store.command::<MoveDocument, _>(|store| {
        let connection = store.connection();
        if let Some(folder_id) = &command.folder_id
            && !folder_exists(connection, folder_id)?
        {
            return Ok(Err(Refusal::FolderNotFound));
        }
        let changed = connection.execute(
            "UPDATE scan_documents SET folder_id = ?2, changed_at = ?3 WHERE id = ?1;",
            params![command.id, command.folder_id, now()],
        )?;
        if changed == 0 {
            return Ok(Err(Refusal::DocumentNotFound));
        }
        Ok(read_document(connection, &command.id)?.ok_or(Refusal::DocumentNotFound))
    })
}

pub(super) fn delete_document(context: &ScanContext, command: DeleteDocument) -> Result<Outcome<()>, CommandError> {
    context.store.command::<DeleteDocument, _>(|store| {
        let moved = store.connection().execute(
            "UPDATE scan_documents SET deleted_at = ?2, deleted_from_folder_id = folder_id, folder_id = NULL \
             WHERE id = ?1 AND deleted_at IS NULL;",
            params![command.id, now()],
        )?;
        Ok(if moved == 1 {
            Ok(())
        } else {
            Err(Refusal::DocumentNotFound)
        })
    })
}
