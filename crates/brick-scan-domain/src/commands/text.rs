use brick_engine::sql::{Connection, params};
use brick_engine::{Command, CommandError, JobContext, StorageError};
use brick_scan_imaging::{Finish, Look};
use brick_scan_ocr::TextLine;

use super::card::render_whole;
use super::context::ScanContext;
use super::document::read_document;
use super::now;
use super::page::load_original;
use super::refusal::{Outcome, Refusal};
use crate::words::searchable;

pub const LOW_CONFIDENCE: f64 = 0.6;
const RECOGNISED: &str = "ocr";

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum TextState {
    None,
    Queued,
    Running,
    Done,
    Stopped,
    Failed,
}

impl TextState {
    fn from_name(name: &str) -> Self {
        match name {
            "queued" => Self::Queued,
            "running" => Self::Running,
            "done" => Self::Done,
            "cancelled" => Self::Stopped,
            "failed" => Self::Failed,
            _ => Self::None,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct PageTextState {
    pub page_id: String,
    pub state: TextState,
}

#[derive(Debug, Clone, PartialEq)]
pub struct RecognisedLine {
    pub text: String,
    pub confidence: f64,
    pub low_confidence: bool,
    pub x: f64,
    pub y: f64,
    pub width: f64,
    pub height: f64,
}

pub struct RecogniseText {
    pub document_id: String,
    pub languages: Vec<String>,
    pub job: JobContext,
}

impl Command for RecogniseText {
    const NAME: &'static str = "scan.text.recognise";
    type Output = Outcome<Vec<PageTextState>>;
}

pub struct ResumeText {
    pub document_id: String,
    pub languages: Vec<String>,
    pub job: JobContext,
}

impl Command for ResumeText {
    const NAME: &'static str = "scan.text.resume";
    type Output = Outcome<Vec<PageTextState>>;
}

pub struct CancelText {
    pub document_id: Option<String>,
}

impl Command for CancelText {
    const NAME: &'static str = "scan.text.cancel";
    type Output = Outcome<u32>;
}

pub struct RetryPageText {
    pub page_id: String,
}

impl Command for RetryPageText {
    const NAME: &'static str = "scan.text.retry";
    type Output = Outcome<()>;
}

pub struct TextStatus {
    pub document_id: String,
}

impl Command for TextStatus {
    const NAME: &'static str = "scan.text.status";
    type Output = Outcome<Vec<PageTextState>>;
}

pub struct PageText {
    pub page_id: String,
}

impl Command for PageText {
    const NAME: &'static str = "scan.text.page";
    type Output = Outcome<Vec<RecognisedLine>>;
}

pub struct PendingText;

impl Command for PendingText {
    const NAME: &'static str = "scan.text.pending";
    type Output = Vec<String>;
}

pub(super) fn recognise_text(
    context: &ScanContext,
    command: RecogniseText,
) -> Result<Outcome<Vec<PageTextState>>, CommandError> {
    run::<RecogniseText>(context, &command.document_id, &command.languages, &command.job, false)
}

pub(super) fn resume_text(
    context: &ScanContext,
    command: ResumeText,
) -> Result<Outcome<Vec<PageTextState>>, CommandError> {
    run::<ResumeText>(context, &command.document_id, &command.languages, &command.job, true)
}

pub(super) fn run<C: Command>(
    context: &ScanContext,
    document_id: &str,
    languages: &[String],
    job: &JobContext,
    stopped_too: bool,
) -> Result<Outcome<Vec<PageTextState>>, CommandError> {
    let recogniser = context.recogniser::<C>()?;
    let supported = recogniser.languages();
    if languages.iter().any(|language| !supported.contains(&language.as_str())) {
        return Ok(Err(Refusal::UnsupportedLanguage));
    }
    let language = if languages.is_empty() {
        supported.join(",")
    } else {
        languages.join(",")
    };
    let Some(_work) = context.begin_work::<RecogniseText>(document_id)? else {
        return Ok(Err(Refusal::Busy));
    };
    let queued = context.store.command::<C, _>(|store| {
        store.transaction(|tx| {
            if read_document(tx, document_id)?.is_none() {
                return Ok(None);
            }
            queue(tx, document_id, &language, stopped_too)?;
            Ok(Some(states(tx, document_id)?))
        })
    })?;
    let Some(queued) = queued else {
        return Ok(Err(Refusal::DocumentNotFound));
    };
    let total = u64::try_from(queued.len()).unwrap_or(u64::MAX);
    let waiting = |all: &[PageTextState]| all.iter().filter(|page| page.state == TextState::Queued).count();
    let mut done = total.saturating_sub(u64::try_from(waiting(&queued)).unwrap_or(u64::MAX));
    job.step(done, Some(total));
    for page in queued.iter().filter(|page| page.state == TextState::Queued) {
        if job.is_cancelled() {
            context
                .store
                .command::<C, _>(|store| stop(store.connection(), Some(document_id)))?;
            break;
        }
        if !claim::<C>(context, &page.page_id)? {
            continue;
        }
        let read = read_page_lines::<C>(context, &page.page_id)?;
        context.store.command::<C, _>(|store| {
            store.transaction(|tx| settle(tx, document_id, &page.page_id, read.as_deref(), recogniser.version()))
        })?;
        done += 1;
        job.step(done, Some(total));
    }
    Ok(Ok(context
        .store
        .command::<C, _>(|store| states(store.connection(), document_id))?))
}

fn queue(tx: &Connection, document_id: &str, language: &str, stopped_too: bool) -> Result<(), StorageError> {
    tx.execute(
        "INSERT INTO scan_page_text (page_id, language, state, changed_at) \
         SELECT p.id, ?2, 'queued', ?3 FROM scan_pages p WHERE p.document_id = ?1 \
         AND NOT EXISTS (SELECT 1 FROM scan_page_text t WHERE t.page_id = p.id);",
        params![document_id, language, now()],
    )?;
    let again = if stopped_too {
        "('running', 'cancelled')"
    } else {
        "('running')"
    };
    tx.execute(
        &format!(
            "UPDATE scan_page_text SET state = 'queued', language = ?2, changed_at = ?3 WHERE state IN {again} \
             AND page_id IN (SELECT id FROM scan_pages WHERE document_id = ?1);"
        ),
        params![document_id, language, now()],
    )?;
    Ok(())
}

fn claim<C: Command>(context: &ScanContext, page_id: &str) -> Result<bool, CommandError> {
    context.store.command::<C, _>(|store| {
        Ok(store.connection().execute(
            "UPDATE scan_page_text SET state = 'running', changed_at = ?2 WHERE page_id = ?1 AND state = 'queued';",
            params![page_id, now()],
        )? == 1)
    })
}

fn read_page_lines<C: Command>(context: &ScanContext, page_id: &str) -> Result<Option<Vec<TextLine>>, CommandError> {
    let Ok((page, original)) = load_original::<C>(context, page_id)? else {
        return Ok(None);
    };
    let kept = Finish {
        trim: page.finish.trim,
        ..Finish::default()
    };
    let Ok(shown) = render_whole::<C>(context, &page, &original, Look::Original, page.quarter_turns, kept)? else {
        return Ok(None);
    };
    let Ok(lines) = context.recogniser::<C>()?.recognise(&shown) else {
        return Ok(None);
    };
    Ok(Some(
        lines
            .into_iter()
            .map(|line| turned_back(line, page.quarter_turns))
            .collect(),
    ))
}

fn turned_back(mut line: TextLine, quarter_turns: u8) -> TextLine {
    for _ in 0..quarter_turns % 4 {
        (line.x, line.y, line.width, line.height) = (line.y, 1.0 - line.x - line.width, line.height, line.width);
    }
    line
}

fn turned(mut line: RecognisedLine, quarter_turns: u8) -> RecognisedLine {
    for _ in 0..quarter_turns % 4 {
        (line.x, line.y, line.width, line.height) = (1.0 - line.y - line.height, line.x, line.height, line.width);
    }
    line
}

fn settle(
    tx: &Connection,
    document_id: &str,
    page_id: &str,
    read: Option<&[TextLine]>,
    version: &str,
) -> Result<(), StorageError> {
    let state = if read.is_some() { "done" } else { "failed" };
    let settled = tx.execute(
        "UPDATE scan_page_text SET state = ?2, recogniser_version = ?3, changed_at = ?4 \
         WHERE page_id = ?1 AND state = 'running';",
        params![page_id, state, version, now()],
    )?;
    let Some(lines) = read.filter(|_| settled == 1) else {
        return Ok(());
    };
    forget_lines(tx, page_id)?;
    for (index, line) in lines.iter().enumerate() {
        tx.execute(
            "INSERT INTO scan_text_lines (page_id, line_index, text, confidence, box_x, box_y, box_width, box_height) \
             VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8);",
            params![
                page_id,
                i64::try_from(index).unwrap_or(i64::MAX),
                line.text,
                f64::from(line.confidence.clamp(0.0, 1.0)),
                f64::from(line.x),
                f64::from(line.y),
                f64::from(line.width.max(0.0)),
                f64::from(line.height.max(0.0)),
            ],
        )?;
    }
    let texts: Vec<&str> = lines.iter().map(|line| line.text.as_str()).collect();
    let index = searchable(&texts);
    if !index.is_empty() {
        tx.execute(
            "INSERT INTO scan_search (document_id, page_id, source, normalised_text) VALUES (?1, ?2, ?3, ?4);",
            params![document_id, page_id, RECOGNISED, index],
        )?;
    }
    Ok(())
}

fn forget_lines(tx: &Connection, page_id: &str) -> Result<(), StorageError> {
    tx.execute("DELETE FROM scan_text_lines WHERE page_id = ?1;", params![page_id])?;
    tx.execute(
        "DELETE FROM scan_search WHERE page_id = ?1 AND source = ?2;",
        params![page_id, RECOGNISED],
    )?;
    Ok(())
}

pub(super) fn forget_page_text(tx: &Connection, page_id: &str) -> Result<(), StorageError> {
    forget_lines(tx, page_id)?;
    tx.execute("DELETE FROM scan_page_text WHERE page_id = ?1;", params![page_id])?;
    Ok(())
}

pub(super) fn forget_lost_text(tx: &Connection) -> Result<(), StorageError> {
    tx.execute(
        "DELETE FROM scan_search WHERE page_id NOT IN (SELECT id FROM scan_pages);",
        [],
    )?;
    Ok(())
}

fn stop(connection: &Connection, document_id: Option<&str>) -> Result<u32, StorageError> {
    let stopped = connection.execute(
        "UPDATE scan_page_text SET state = 'cancelled', changed_at = ?2 WHERE state IN ('queued', 'running') \
         AND (?1 IS NULL OR page_id IN (SELECT id FROM scan_pages WHERE document_id = ?1));",
        params![document_id, now()],
    )?;
    Ok(u32::try_from(stopped).unwrap_or(u32::MAX))
}

fn states(connection: &Connection, document_id: &str) -> Result<Vec<PageTextState>, StorageError> {
    let mut statement = connection.prepare(
        "SELECT p.id, t.state FROM scan_pages p LEFT JOIN scan_page_text t ON t.page_id = p.id \
         WHERE p.document_id = ?1 ORDER BY p.position;",
    )?;
    let rows = statement.query_map(params![document_id], |row| {
        Ok(PageTextState {
            page_id: row.get(0)?,
            state: TextState::from_name(row.get::<_, Option<String>>(1)?.as_deref().unwrap_or("")),
        })
    })?;
    Ok(rows.collect::<Result<Vec<_>, _>>()?)
}

pub(super) fn cancel_text(context: &ScanContext, command: &CancelText) -> Result<Outcome<u32>, CommandError> {
    context.store.command::<CancelText, _>(|store| {
        let connection = store.connection();
        if let Some(id) = &command.document_id
            && read_document(connection, id)?.is_none()
        {
            return Ok(Err(Refusal::DocumentNotFound));
        }
        Ok(Ok(stop(connection, command.document_id.as_deref())?))
    })
}

pub(super) fn retry_page_text(context: &ScanContext, command: &RetryPageText) -> Result<Outcome<()>, CommandError> {
    context.store.command::<RetryPageText, _>(|store| {
        store.transaction(|tx| {
            let known: i64 = tx.query_row(
                "SELECT count(*) FROM scan_pages WHERE id = ?1;",
                params![command.page_id],
                |row| row.get(0),
            )?;
            if known == 0 {
                return Ok(Err(Refusal::PageNotFound));
            }
            forget_page_text(tx, &command.page_id)?;
            Ok(Ok(()))
        })
    })
}

pub(super) fn text_status(
    context: &ScanContext,
    command: &TextStatus,
) -> Result<Outcome<Vec<PageTextState>>, CommandError> {
    context.store.command::<TextStatus, _>(|store| {
        let connection = store.connection();
        if read_document(connection, &command.document_id)?.is_none() {
            return Ok(Err(Refusal::DocumentNotFound));
        }
        Ok(Ok(states(connection, &command.document_id)?))
    })
}

pub(super) fn page_lines(
    connection: &Connection,
    page_id: &str,
    quarter_turns: u8,
) -> Result<Option<Vec<RecognisedLine>>, StorageError> {
    let done: i64 = connection.query_row(
        "SELECT count(*) FROM scan_page_text WHERE page_id = ?1 AND (state = 'done' \
         OR EXISTS (SELECT 1 FROM scan_text_lines l WHERE l.page_id = ?1));",
        params![page_id],
        |row| row.get(0),
    )?;
    if done == 0 {
        return Ok(None);
    }
    let mut statement = connection.prepare(
        "SELECT text, confidence, box_x, box_y, box_width, box_height FROM scan_text_lines \
         WHERE page_id = ?1 ORDER BY line_index;",
    )?;
    let rows = statement.query_map(params![page_id], |row| {
        let confidence: f64 = row.get(1)?;
        Ok(RecognisedLine {
            text: row.get(0)?,
            confidence,
            low_confidence: confidence < LOW_CONFIDENCE,
            x: row.get(2)?,
            y: row.get(3)?,
            width: row.get(4)?,
            height: row.get(5)?,
        })
    })?;
    let lines = rows.collect::<Result<Vec<_>, _>>()?;
    Ok(Some(
        lines.into_iter().map(|line| turned(line, quarter_turns)).collect(),
    ))
}

pub(super) fn page_text(
    context: &ScanContext,
    command: &PageText,
) -> Result<Outcome<Vec<RecognisedLine>>, CommandError> {
    context.store.command::<PageText, _>(|store| {
        let connection = store.connection();
        let mut statement = connection.prepare("SELECT quarter_turns FROM scan_pages WHERE id = ?1;")?;
        let mut rows = statement.query_map(params![command.page_id], |row| row.get::<_, u8>(0))?;
        let Some(quarter_turns) = rows.next().transpose()? else {
            return Ok(Err(Refusal::PageNotFound));
        };
        Ok(page_lines(connection, &command.page_id, quarter_turns)?.ok_or(Refusal::NotRecognised))
    })
}

pub(super) fn pending_text(context: &ScanContext) -> Result<Vec<String>, CommandError> {
    context.store.command::<PendingText, _>(|store| {
        let mut statement = store.connection().prepare(
            "SELECT d.id FROM scan_documents d WHERE d.deleted_at IS NULL AND EXISTS ( \
             SELECT 1 FROM scan_pages p LEFT JOIN scan_page_text t ON t.page_id = p.id WHERE p.document_id = d.id \
             AND ((t.page_id IS NULL AND d.kind = 'scanned') OR t.state IN ('queued', 'running'))) \
             ORDER BY d.created_at, d.id;",
        )?;
        let ids = statement
            .query_map([], |row| row.get(0))?
            .collect::<Result<Vec<String>, _>>()?;
        Ok(ids)
    })
}
