use std::collections::{BTreeMap, HashMap, HashSet};

use brick_engine::sql::{Connection, params};
use brick_engine::{Command, CommandError, StorageError};

use super::context::ScanContext;
use super::document::{Document, folder_exists, read_document, read_pages};
use super::folder::Tree;
use super::refusal::{Outcome, Refusal};
use super::text::page_lines;
use crate::words::{normalised, words};

const MAX_SEARCH_WORDS: usize = 12;
const MAX_SEARCH_RESULTS: usize = 200;
const EXCERPT_CHARS: usize = 160;
const MAX_FOUND_LINES: usize = 500;

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct MarkedRange {
    pub start: u32,
    pub length: u32,
}

#[derive(Debug, Clone, PartialEq)]
pub struct SearchHit {
    pub document: Document,
    pub title_marks: Vec<MarkedRange>,
    pub page_ids: Vec<String>,
    pub excerpt: Option<String>,
    pub excerpt_marks: Vec<MarkedRange>,
}

pub struct SearchText {
    pub query: String,
    pub folder_id: Option<String>,
}

impl Command for SearchText {
    const NAME: &'static str = "scan.text.search";
    type Output = Outcome<Vec<SearchHit>>;
}

#[derive(Debug, Clone, PartialEq)]
pub struct FoundLine {
    pub page_id: String,
    pub text: String,
    pub x: f64,
    pub y: f64,
    pub width: f64,
    pub height: f64,
}

pub struct FindText {
    pub document_id: String,
    pub query: String,
}

impl Command for FindText {
    const NAME: &'static str = "scan.text.find";
    type Output = Outcome<Vec<FoundLine>>;
}

pub(super) fn find_text(context: &ScanContext, command: &FindText) -> Result<Outcome<Vec<FoundLine>>, CommandError> {
    let mut wanted = words(&command.query);
    wanted.truncate(MAX_SEARCH_WORDS);
    context.store.command::<FindText, _>(|store| {
        let connection = store.connection();
        if read_document(connection, &command.document_id)?.is_none() {
            return Ok(Err(Refusal::DocumentNotFound));
        }
        let mut found = Vec::new();
        for page in read_pages(connection, &command.document_id)? {
            for line in page_lines(connection, &page.id, page.quarter_turns)?.unwrap_or_default() {
                let has = words(&line.text)
                    .iter()
                    .any(|word| wanted.iter().any(|want| word.starts_with(want.as_str())));
                if has && found.len() < MAX_FOUND_LINES {
                    found.push(FoundLine {
                        page_id: page.id.clone(),
                        text: line.text,
                        x: line.x,
                        y: line.y,
                        width: line.width,
                        height: line.height,
                    });
                }
            }
        }
        Ok(Ok(found))
    })
}

struct Candidate {
    id: String,
    title: String,
    changed_at: i64,
}

pub(super) fn search_text(
    context: &ScanContext,
    command: &SearchText,
) -> Result<Outcome<Vec<SearchHit>>, CommandError> {
    let mut wanted = words(&command.query);
    wanted.dedup();
    wanted.truncate(MAX_SEARCH_WORDS);
    if wanted.is_empty() {
        return Ok(Ok(Vec::new()));
    }
    context.store.command::<SearchText, _>(|store| {
        let connection = store.connection();
        if let Some(folder_id) = &command.folder_id
            && !folder_exists(connection, folder_id)?
        {
            return Ok(Err(Refusal::FolderNotFound));
        }
        Ok(Ok(found(connection, &wanted, command.folder_id.as_deref())?))
    })
}

fn found(connection: &Connection, wanted: &[String], folder_id: Option<&str>) -> Result<Vec<SearchHit>, StorageError> {
    let mut pages_by_word = Vec::with_capacity(wanted.len());
    for word in wanted {
        pages_by_word.push(pages_with(connection, word)?);
    }
    let mut ranked = Vec::new();
    for candidate in candidates(connection, folder_id)? {
        let title_words = words(&candidate.title);
        let in_title = |word: &String| title_words.iter().any(|known| known.starts_with(word.as_str()));
        let everywhere = wanted
            .iter()
            .zip(&pages_by_word)
            .all(|(word, pages)| in_title(word) || pages.contains_key(&candidate.id));
        if !everywhere {
            continue;
        }
        let in_title_count = wanted.iter().filter(|word| in_title(word)).count();
        let pages: HashSet<&String> = pages_by_word
            .iter()
            .filter_map(|pages| pages.get(&candidate.id))
            .flatten()
            .collect();
        ranked.push((in_title_count, candidate, pages));
    }
    ranked.sort_by(|a, b| {
        b.0.cmp(&a.0)
            .then(b.1.changed_at.cmp(&a.1.changed_at))
            .then(a.1.id.cmp(&b.1.id))
    });
    ranked.truncate(MAX_SEARCH_RESULTS);
    let mut hits = Vec::with_capacity(ranked.len());
    for (_, candidate, pages) in ranked {
        let Some(document) = read_document(connection, &candidate.id)? else {
            continue;
        };
        let page_ids = in_page_order(connection, &candidate.id, &pages)?;
        let (excerpt, excerpt_marks) = match page_ids.first() {
            Some(page_id) => excerpt(connection, page_id, wanted)?,
            None => (None, Vec::new()),
        };
        hits.push(SearchHit {
            title_marks: marks(&document.title, wanted),
            document,
            page_ids,
            excerpt,
            excerpt_marks,
        });
    }
    Ok(hits)
}

fn candidates(connection: &Connection, folder_id: Option<&str>) -> Result<Vec<Candidate>, StorageError> {
    let within: Option<HashSet<String>> = match folder_id {
        Some(folder) => Some(Tree::load(connection)?.subtree(folder).into_iter().collect()),
        None => None,
    };
    let mut statement =
        connection.prepare("SELECT id, title, changed_at, folder_id FROM scan_documents WHERE deleted_at IS NULL;")?;
    let rows = statement.query_map([], |row| {
        Ok((
            Candidate {
                id: row.get(0)?,
                title: row.get(1)?,
                changed_at: row.get(2)?,
            },
            row.get::<_, Option<String>>(3)?,
        ))
    })?;
    let mut chosen = Vec::new();
    for row in rows {
        let (candidate, folder) = row?;
        let wanted = match (&within, folder) {
            (None, _) => true,
            (Some(set), Some(folder)) => set.contains(&folder),
            (Some(_), None) => false,
        };
        if wanted {
            chosen.push(candidate);
        }
    }
    Ok(chosen)
}

fn pages_with(connection: &Connection, word: &str) -> Result<HashMap<String, Vec<String>>, StorageError> {
    let mut statement = connection.prepare(
        "SELECT s.document_id, s.page_id FROM scan_search s JOIN scan_pages p ON p.id = s.page_id \
         WHERE s.normalised_text MATCH ?1;",
    )?;
    let rows = statement.query_map(params![format!("\"{word}\"*")], |row| {
        Ok((row.get::<_, String>(0)?, row.get::<_, String>(1)?))
    })?;
    let mut pages: HashMap<String, Vec<String>> = HashMap::new();
    for row in rows {
        let (document_id, page_id) = row?;
        pages.entry(document_id).or_default().push(page_id);
    }
    Ok(pages)
}

fn in_page_order(
    connection: &Connection,
    document_id: &str,
    pages: &HashSet<&String>,
) -> Result<Vec<String>, StorageError> {
    let mut statement = connection.prepare("SELECT id FROM scan_pages WHERE document_id = ?1 ORDER BY position;")?;
    let ids = statement
        .query_map(params![document_id], |row| row.get::<_, String>(0))?
        .collect::<Result<Vec<_>, _>>()?;
    Ok(ids.into_iter().filter(|id| pages.contains(id)).collect())
}

fn excerpt(
    connection: &Connection,
    page_id: &str,
    wanted: &[String],
) -> Result<(Option<String>, Vec<MarkedRange>), StorageError> {
    let mut statement =
        connection.prepare("SELECT text FROM scan_text_lines WHERE page_id = ?1 ORDER BY line_index;")?;
    let lines = statement
        .query_map(params![page_id], |row| row.get::<_, String>(0))?
        .collect::<Result<Vec<_>, _>>()?;
    let mut source = lines.into_iter().find(|line| !marks(line, wanted).is_empty());
    if source.is_none() {
        let mut statement = connection.prepare("SELECT normalised_text FROM scan_search WHERE page_id = ?1;")?;
        let texts = statement
            .query_map(params![page_id], |row| row.get::<_, String>(0))?
            .collect::<Result<Vec<_>, _>>()?;
        source = texts.into_iter().find_map(|text| around_first_match(&text, wanted));
    }
    Ok(match source {
        Some(text) => {
            let shown: String = text.chars().take(EXCERPT_CHARS).collect();
            let found = marks(&shown, wanted);
            (Some(shown), found)
        }
        None => (None, Vec::new()),
    })
}

fn around_first_match(text: &str, wanted: &[String]) -> Option<String> {
    let all: Vec<&str> = text.split(' ').collect();
    let at = all
        .iter()
        .position(|word| wanted.iter().any(|want| word.starts_with(want.as_str())))?;
    let from = at.saturating_sub(4);
    Some(all[from..].iter().take(24).copied().collect::<Vec<_>>().join(" "))
}

fn marks(text: &str, wanted: &[String]) -> Vec<MarkedRange> {
    let mut found = BTreeMap::new();
    let mut start = 0_u32;
    let mut length = 0_u32;
    let mut word = String::new();
    let mut close = |start: u32, length: u32, word: &mut String| {
        if !word.is_empty() {
            let plain = normalised(word);
            if wanted.iter().any(|want| plain.starts_with(want.as_str())) {
                found.insert(start, length);
            }
            word.clear();
        }
    };
    let mut at = 0_u32;
    for character in text.chars() {
        let units = u32::try_from(character.len_utf16()).unwrap_or(1);
        if character.is_alphanumeric() || unicode_normalization::char::is_combining_mark(character) {
            if word.is_empty() {
                (start, length) = (at, 0);
            }
            word.push(character);
            length += units;
        } else {
            close(start, length, &mut word);
        }
        at += units;
    }
    close(start, length, &mut word);
    found
        .into_iter()
        .map(|(start, length)| MarkedRange { start, length })
        .collect()
}
