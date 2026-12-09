use brick_engine::{Command, CommandError};

use super::context::ScanContext;
use super::document::{read_document, read_pages};
use super::export::{writable_destination, write_whole};
use super::refusal::{Outcome, Refusal};
use super::text::{RecognisedLine, page_lines};
use crate::contact::{CardLine, Contact, proposed, vcard};
use crate::titles::{FoundDate, TitleLine, first_date, headings};

pub struct ProposeContact {
    pub document_id: String,
}

impl Command for ProposeContact {
    const NAME: &'static str = "scan.text.propose_contact";
    type Output = Outcome<Contact>;
}

pub struct WriteContact {
    pub contact: Contact,
    pub destination: String,
}

impl Command for WriteContact {
    const NAME: &'static str = "scan.text.write_contact";
    type Output = Outcome<u64>;
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct TitleSuggestions {
    pub headings: Vec<String>,
    pub date: Option<FoundDate>,
}

pub struct SuggestTitles {
    pub document_id: String,
}

impl Command for SuggestTitles {
    const NAME: &'static str = "scan.text.suggest_titles";
    type Output = Outcome<TitleSuggestions>;
}

fn first_page_lines<C: Command>(
    context: &ScanContext,
    document_id: &str,
    only_page: bool,
) -> Result<Outcome<Vec<RecognisedLine>>, CommandError> {
    context.store.command::<C, _>(|store| {
        let connection = store.connection();
        if read_document(connection, document_id)?.is_none() {
            return Ok(Err(Refusal::DocumentNotFound));
        }
        let pages = read_pages(connection, document_id)?;
        if only_page && pages.len() != 1 {
            return Ok(Err(Refusal::MoreThanOnePage));
        }
        let Some(page) = pages.first() else {
            return Ok(Err(Refusal::NotRecognised));
        };
        Ok(page_lines(connection, &page.id, page.quarter_turns)?.ok_or(Refusal::NotRecognised))
    })
}

pub(super) fn propose_contact(
    context: &ScanContext,
    command: &ProposeContact,
) -> Result<Outcome<Contact>, CommandError> {
    Ok(
        first_page_lines::<ProposeContact>(context, &command.document_id, true)?.map(|lines| {
            let card: Vec<CardLine<'_>> = lines
                .iter()
                .map(|line| CardLine {
                    text: &line.text,
                    height: line.height,
                })
                .collect();
            proposed(&card)
        }),
    )
}

pub(super) fn write_contact(command: &WriteContact) -> Outcome<u64> {
    let destination = writable_destination(&command.destination).ok_or(Refusal::ExportFailed)?;
    let card = vcard(&command.contact).ok_or(Refusal::EmptyContact)?;
    write_whole(&destination, card.as_bytes()).map_err(|_| Refusal::ExportFailed)?;
    Ok(u64::try_from(card.len()).unwrap_or(u64::MAX))
}

pub(super) fn suggest_titles(
    context: &ScanContext,
    command: &SuggestTitles,
) -> Result<Outcome<TitleSuggestions>, CommandError> {
    let still_default = context.store.command::<SuggestTitles, _>(|store| {
        Ok(read_document(store.connection(), &command.document_id)?.map(|document| document.title_is_default))
    })?;
    match still_default {
        None => return Ok(Err(Refusal::DocumentNotFound)),
        Some(false) => {
            return Ok(Ok(TitleSuggestions {
                headings: Vec::new(),
                date: None,
            }));
        }
        Some(true) => {}
    }
    Ok(
        first_page_lines::<SuggestTitles>(context, &command.document_id, false)?.map(|lines| {
            let titled: Vec<TitleLine<'_>> = lines
                .iter()
                .map(|line| TitleLine {
                    text: &line.text,
                    y: line.y,
                    height: line.height,
                })
                .collect();
            let texts: Vec<&str> = lines.iter().map(|line| line.text.as_str()).collect();
            TitleSuggestions {
                headings: headings(&titled),
                date: first_date(&texts),
            }
        }),
    )
}
