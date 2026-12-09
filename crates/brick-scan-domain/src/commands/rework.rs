use brick_engine::{Command, CommandError, JobContext};
use brick_scan_imaging::{Finish, Look, Retouch, RgbImage, encode_jpeg};
use brick_scan_pdf::{PickedPage, assemble};
use uuid::Uuid;

use super::card::render_whole;
use super::carry::carry_to_documents;
use super::combine::{Built, copy_page, store_all};
use super::context::ScanContext;
use super::document::{Document, DocumentKind, NewPage, Page};
use super::export::{PRODUCER, pdf_bytes};
use super::files::{ORIGINAL_IMAGE, insert_unclaimed, remove_files};
use super::markup::Marking;
use super::now;
use super::page::load_original;
use super::pdf_import::{refusal_for, store_pdfs};
use super::refusal::{Outcome, Refusal};
use crate::pdf::{Paper, PdfBuilder};

const REWORKED_QUALITY: u8 = 92;

type SizedPage = (NewPage, (u32, u32));

pub(super) struct Rework<'a, T, D, K> {
    pub(super) context: &'a ScanContext,
    pub(super) job: &'a JobContext,
    pub(super) touched: T,
    pub(super) draw: D,
    pub(super) keeps: K,
}

impl<T, D, K> Rework<'_, T, D, K>
where
    K: Fn(&Page, &Marking) -> bool,
    T: Fn(&Page) -> bool,
    D: Fn(&Page, &mut RgbImage) -> Outcome<()>,
{
    pub(super) fn document<C: Command>(
        &self,
        document: &Document,
        pages: &[Page],
        title: String,
    ) -> Result<Outcome<Document>, CommandError> {
        if pages.iter().any(|page| page.source_page.is_some()) {
            return self.pdf::<C>(document, pages, title);
        }
        let mut copied = Vec::new();
        let result = self.pages::<C>(pages, &mut copied);
        let time = now();
        let stored = match result {
            Ok(Ok(new_pages)) => {
                let built = Built {
                    document: Document {
                        id: Uuid::now_v7().to_string(),
                        folder_id: document.folder_id.clone(),
                        title,
                        kind: DocumentKind::Scanned,
                        page_count: u32::try_from(new_pages.len()).unwrap_or(u32::MAX),
                        created_at: time,
                        changed_at: time,
                        pinned_at: None,
                        title_is_default: false,
                    },
                    pages: new_pages,
                    from: pages.to_vec(),
                };
                store_all::<C>(self.context, std::slice::from_ref(&built), &self.keeps)
                    .map(|outcome| outcome.map(|()| built.document))
            }
            Ok(Err(refusal)) => Ok(Err(refusal)),
            Err(error) => Err(error),
        };
        if !matches!(stored, Ok(Ok(_))) {
            remove_files(self.context, &copied)?;
        }
        stored
    }

    fn pages<C: Command>(
        &self,
        pages: &[Page],
        copied: &mut Vec<String>,
    ) -> Result<Outcome<Vec<SizedPage>>, CommandError> {
        let total = u64::try_from(pages.len()).unwrap_or(u64::MAX);
        let mut made = Vec::with_capacity(pages.len());
        for (done, page) in (0_u64..).zip(pages) {
            self.job.advance::<C>(done, Some(total))?;
            let next = if (self.touched)(page) {
                self.redrawn::<C>(page, copied)?
            } else {
                match copy_page::<C>(self.context, page, copied)? {
                    Some(new) => Ok((new, (page.width, page.height))),
                    None => Err(Refusal::ImageNotFound),
                }
            };
            match next {
                Ok(next) => made.push(next),
                Err(refusal) => return Ok(Err(refusal)),
            }
        }
        self.job.advance::<C>(total, Some(total))?;
        Ok(Ok(made))
    }

    fn redrawn<C: Command>(&self, page: &Page, copied: &mut Vec<String>) -> Result<Outcome<SizedPage>, CommandError> {
        let sheet = match self.sheet::<C>(page)? {
            Ok(sheet) => sheet,
            Err(refusal) => return Ok(Err(refusal)),
        };
        let bytes = encode_jpeg(&sheet, REWORKED_QUALITY).map_err(|e| CommandError::failed::<C>(e.to_string()))?;
        let file_id = Uuid::now_v7().to_string();
        let seal = self
            .context
            .files
            .write_bytes(&file_id, &bytes)
            .map_err(|e| CommandError::failed::<C>(e.to_string()))?;
        copied.push(file_id.clone());
        self.context
            .store
            .command::<C, _>(|store| insert_unclaimed(store.connection(), &file_id, ORIGINAL_IMAGE, &seal, now()))?;
        Ok(Ok((
            NewPage {
                file_id,
                corners: None,
                look: Look::Original,
                quarter_turns: 0,
                page_size: page.card.as_ref().map(|card| card.paper),
                card: None,
                retouch: Retouch::default(),
                finish: Finish::default(),
            },
            (sheet.width(), sheet.height()),
        )))
    }

    fn sheet<C: Command>(&self, page: &Page) -> Result<Outcome<RgbImage>, CommandError> {
        let original = match load_original::<C>(self.context, &page.id)? {
            Ok((_, original)) => original,
            Err(refusal) => return Ok(Err(refusal)),
        };
        let mut sheet = match render_whole::<C>(
            self.context,
            page,
            &original,
            page.look,
            page.quarter_turns,
            page.finish,
        )? {
            Ok(sheet) => sheet,
            Err(refusal) => return Ok(Err(refusal)),
        };
        Ok((self.draw)(page, &mut sheet).map(|()| sheet))
    }

    fn pdf<C: Command>(
        &self,
        document: &Document,
        pages: &[Page],
        title: String,
    ) -> Result<Outcome<Document>, CommandError> {
        let whole = match pdf_bytes::<C>(self.context, document, pages, Paper::FitImage, |_| Ok(()))? {
            Ok(whole) => whole,
            Err(refusal) => return Ok(Err(refusal)),
        };
        let total = u64::try_from(pages.len()).unwrap_or(u64::MAX);
        let mut builder = PdfBuilder::new(Paper::FitImage);
        let mut picks = Vec::with_capacity(pages.len());
        let mut redrawn = 0;
        for (done, (index, page)) in (0_u64..).zip(pages.iter().enumerate()) {
            self.job.advance::<C>(done, Some(total))?;
            if !(self.touched)(page) {
                picks.push(PickedPage {
                    source: 0,
                    index,
                    quarter_turns: 0,
                });
                continue;
            }
            let sheet = match self.sheet::<C>(page)? {
                Ok(sheet) => sheet,
                Err(refusal) => return Ok(Err(refusal)),
            };
            let jpeg = encode_jpeg(&sheet, REWORKED_QUALITY).map_err(|e| CommandError::failed::<C>(e.to_string()))?;
            builder.add_jpeg_page(&jpeg, sheet.width(), sheet.height(), None);
            picks.push(PickedPage {
                source: 1,
                index: redrawn,
                quarter_turns: 0,
            });
            redrawn += 1;
        }
        let sheets = builder.finish(&title, PRODUCER);
        let bytes = match assemble(&[&whole, &sheets], &picks) {
            Ok(bytes) => bytes,
            Err(error) => return Ok(Err(refusal_for(error))),
        };
        self.job.advance::<C>(total, Some(total))?;
        let stored = match store_pdfs::<C>(self.context, vec![(document.folder_id.clone(), title, bytes)])? {
            Ok(mut stored) => stored.remove(0),
            Err(refusal) => return Ok(Err(refusal)),
        };
        carry_to_documents::<C>(self.context, &[(&stored, pages.iter().collect())], &self.keeps)?;
        Ok(Ok(stored))
    }
}
