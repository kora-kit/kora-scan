use brick_engine::sql::{Connection, OptionalExtension, params};
use brick_engine::{Command, CommandError, StorageError};

use super::context::ScanContext;
use super::document::{MAX_PAGES, MAX_TITLE_CHARS};

pub struct SetPageWords {
    pub words: Vec<String>,
}

impl Command for SetPageWords {
    const NAME: &'static str = "scan.title.page_words";
    type Output = ();
}

pub(super) fn set_page_words(context: &ScanContext, command: SetPageWords) -> Result<(), CommandError> {
    let fits = |word: &String| !word.trim().is_empty() && word.chars().count() <= MAX_TITLE_CHARS;
    if command.words.len() > MAX_PAGES || !command.words.iter().all(fits) {
        return Err(CommandError::invalid::<SetPageWords>("page words out of range"));
    }
    context.set_page_words::<SetPageWords>(command.words)
}

pub(super) fn page_count_follower<C: Command>(context: &ScanContext) -> Result<PageCountFollower, CommandError> {
    Ok(PageCountFollower {
        words: context.page_words::<C>()?,
    })
}

pub(super) struct PageCountFollower {
    words: Vec<String>,
}

impl PageCountFollower {
    pub(super) fn follow(
        &self,
        connection: &Connection,
        document_id: &str,
        before: usize,
        after: usize,
    ) -> Result<(), StorageError> {
        if before == after {
            return Ok(());
        }
        let (Some(old), Some(new)) = (
            before.checked_sub(1).and_then(|i| self.words.get(i)),
            after.checked_sub(1).and_then(|i| self.words.get(i)),
        ) else {
            return Ok(());
        };
        let title: Option<String> = connection
            .query_row(
                "SELECT title FROM scan_documents WHERE id = ?1 AND title_is_default = 1;",
                params![document_id],
                |row| row.get(0),
            )
            .optional()?;
        let Some(followed) = title.and_then(|title| swapped_ending(&title, old, new)) else {
            return Ok(());
        };
        connection.execute(
            "UPDATE scan_documents SET title = ?2 WHERE id = ?1;",
            params![document_id, followed],
        )?;
        Ok(())
    }
}

fn swapped_ending(title: &str, old: &str, new: &str) -> Option<String> {
    let start = title.strip_suffix(old)?;
    if start.chars().next_back().is_some_and(char::is_alphanumeric) {
        return None;
    }
    let followed = format!("{start}{new}");
    (followed.chars().count() <= MAX_TITLE_CHARS).then_some(followed)
}
