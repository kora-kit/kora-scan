use brick_engine::sql::params;
use brick_engine::{Command, CommandError, JobContext};

use super::context::ScanContext;
use super::document::read_document;
use super::now;
use super::refusal::{Outcome, Refusal};
use super::text::{PageTextState, run};

pub struct RerecogniseText {
    pub document_id: String,
    pub languages: Vec<String>,
    pub job: JobContext,
}

impl Command for RerecogniseText {
    const NAME: &'static str = "scan.text.rerecognise";
    type Output = Outcome<Vec<PageTextState>>;
}

pub(super) fn rerecognise_text(
    context: &ScanContext,
    command: RerecogniseText,
) -> Result<Outcome<Vec<PageTextState>>, CommandError> {
    let recogniser = context.recogniser::<RerecogniseText>()?;
    let supported = recogniser.languages();
    if command
        .languages
        .iter()
        .any(|language| !supported.contains(&language.as_str()))
    {
        return Ok(Err(Refusal::UnsupportedLanguage));
    }
    let language = if command.languages.is_empty() {
        supported.join(",")
    } else {
        command.languages.join(",")
    };
    let requeued = context.store.command::<RerecogniseText, _>(|store| {
        store.transaction(|tx| {
            if read_document(tx, &command.document_id)?.is_none() {
                return Ok(Err(Refusal::DocumentNotFound));
            }
            let running: i64 = tx.query_row(
                "SELECT count(*) FROM scan_page_text t JOIN scan_pages p ON p.id = t.page_id \
                 WHERE p.document_id = ?1 AND t.state = 'running';",
                params![command.document_id],
                |row| row.get(0),
            )?;
            if running > 0 {
                return Ok(Err(Refusal::Busy));
            }
            tx.execute(
                "UPDATE scan_page_text SET state = 'queued', language = ?2, changed_at = ?3 \
                 WHERE page_id IN (SELECT id FROM scan_pages WHERE document_id = ?1);",
                params![command.document_id, language, now()],
            )?;
            Ok(Ok(()))
        })
    })?;
    if let Err(refusal) = requeued {
        return Ok(Err(refusal));
    }
    run::<RerecogniseText>(context, &command.document_id, &command.languages, &command.job, true)
}
