# Brick Scan text recognition and search — behavioural specification

Status: draft for owner review. Companion to `brick-scan-mvp.md` (W4, B5, J3). Written with the `brick-clean-room-spec` skill. Behaviour only: no code, no algorithm taken from another implementation, no wording, artwork or names from another product. No competitor app was operated, unpacked or inspected to write it.

MUST, SHOULD and MAY are used as in RFC 2119.

## 1. Scope

In scope: the recognition queue, progress, cancel and resume, language choice, how search matches words, highlighting matches, and how low-confidence text is treated.

Out of scope: handwriting, scripts other than Latin, translation, editing recognised text (see open questions), the choice of model and runtime (an engine decision made by a spike in M0).

## 2. Principles

1. Recognition runs only on the device, with no network request (MVP B5.1).
2. Recognised text is personal data: it is stored encrypted, never logged, never written to a readable cache (MVP B9.2, suite rule 59).
3. Recognition never blocks using a document.
4. Recognition needs the lifetime unlock (MVP B11). Search by title does not.
5. Recognition is resumable: work done is never redone unless the page changes.

## 3. Jobs

- R1. When I scan a document, I want its words found without waiting, so that I can search for it later.
- R2. When I search, I want documents that contain all my words, even if I type them without accents or in another case.
- R3. When I open a result, I want to see where the word is on the page.
- R4. When recognition takes a long time, I want to stop it and come back to it.

## 4. Workflows

### RW1. Automatic recognition

1. With the unlock granted, a document is queued for recognition when it is saved after capture, and when a page's corners or original change.
2. The document list shows a small, labelled state for documents being recognised: queued, in progress with pages done out of total, done, or stopped.
3. The user can open, edit and export a document while it is queued or in progress.
4. When a page is edited while it is being recognised, its result is discarded and the page is queued again.

### RW2. Imported PDFs

1. Text already in an imported PDF is indexed at import, without the unlock.
2. The user can ask for recognition of an imported PDF's rendered pages (unlock needed). The result is stored alongside, and search uses both.

### RW3. Cancel and resume

1. The user can stop recognition of one document, or of all documents, from the document or from settings.
2. Stopping keeps every finished page's text; the stopped pages are marked stopped.
3. The user can resume a stopped document. Only unfinished pages are recognised (MVP acceptance 16).
4. At launch, documents left queued or in progress when the app was closed resume automatically. Documents the user stopped stay stopped.

### RW4. Search

1. The search field is on the home screen and inside folders. Inside a folder, search covers that folder; the user can widen it to everything.
2. Results update as the user types, after a short pause.
3. Each result shows the document title, its folder, and a short excerpt around the first match with the matched words marked by more than colour.
4. Opening a result opens the first matching page with every match on it highlighted. The user can step to the next and previous match across pages.
5. With no results, the screen says nothing was found and, when the unlock is not granted, that only titles are searched.

## 5. Behaviours

### RB1. Queue

1. Pages are recognised one at a time, oldest queued document first, pages in order within a document.
2. Recognition runs only while the app is open; it does not keep the device awake or run as a background service in the MVP.
3. Progress is reported per page as pages done out of total (MVP B12.2).
4. A page that fails recognition is marked failed with a typed reason and the queue moves on; a failed page can be retried.
5. Recognition of a page uses its straightened original with its rotation, not a look, so results do not depend on the look chosen.

### RB2. Output

1. Per page: lines in reading order, each with its text, its box in page coordinates, and a confidence between 0 and 1 (MVP B5.2).
2. Boxes refer to the page as displayed with its rotation; rotating a page later maps boxes, it does not require recognition again.
3. A page with no text is done with empty text (MVP B5.5).
4. Each stored result records which recogniser version produced it, so a later version can offer re-recognition without guessing.

### RB3. Language

1. English and French are recognised in the MVP. Other Latin-script languages that the chosen model covers are offered later without a data change (MVP section 9).
2. The default language set follows the device languages that are supported; the user can change it in settings.
3. Asking for an unsupported language fails with "unsupported language" before work starts.

### RB4. Low confidence

1. A line below the low-confidence threshold is stored and searchable (MVP B5.6).
2. Low-confidence lines are not offered as selectable text in the app, and are excluded from the exported text layer only if the owner decides so (open question 2).
3. The threshold is one setting in the engine, not a user setting.

### RB5. Matching

1. Matching is on whole words or word prefixes: typing "inv" matches "invoice"; matching inside a word ("voice" in "invoice") is not required.
2. A document matches when every typed word matches somewhere in its title or text (MVP W4.1), in any order and on any pages.
3. Matching ignores case and accents in both directions: "eleve" matches "Élève" and "ÉLÈVE", and "élève" matches "eleve".
4. Normalisation follows Unicode: text is decomposed, combining marks are removed, and case is folded. Ligatures such as "ﬁ" match "fi".
5. A word broken by a hyphen at a line end matches the joined word.
6. Results are ordered by number of matched words in the title first, then by how recently the document changed.
7. Search on 1,000 documents of 10 pages each SHOULD return within 200 ms on a mid-range phone.
8. The search index is inside the encrypted database; nothing about it is written outside it.

### RB6. Highlight

1. Highlights are drawn over the matched words' boxes when word positions are known, otherwise over the whole line.
2. For imported PDFs with their own text, highlights use the positions from the PDF.
3. The highlighted page announces to the screen reader how many matches it has and which one is focused.

## 6. Commands

From `brick-scan-mvp.md` section 6: `scan.text.recognise`, `scan.text.search`, `scan.text.cancel`, `scan.text.resume`. Added by this spec:

| Command | Input | Output | Failures |
| --- | --- | --- | --- |
| `scan.text.status` | document | state per page | not found |
| `scan.text.page` | page | lines with boxes and confidence | not found, not recognised |
| `scan.text.retry` | page | page queued | not found, needs unlock |
| `scan.text.set_languages` | languages | languages | unsupported language |

`scan.text.search` takes words and an optional folder scope, and returns documents with the matching pages and an excerpt.

## 7. Data (proposal, human-locked)

Page text (migration 0005) holds per page: language, state, recogniser version, lines with box, text and confidence. The search index holds normalised title and line text, and for imported PDFs their own text with positions. Job (0007) holds the queue across launches. Chosen languages are a UI preference.

## 8. Acceptance checks

1. MVP acceptance 5 and 16.
2. A generated page with known words is recognised with all those words present, with the network disabled.
3. A query of two words returns documents containing both and no document containing only one.
4. A query typed without accents finds a document whose text has them, and the reverse.
5. A word hyphenated across two lines is found by the joined word.
6. A rotated page's highlight boxes cover the same words as before rotation.
7. Ending the app during recognition and relaunching completes only the pages left, and finished pages keep their stored text unchanged.
8. Without the unlock, search finds by title and not by recognised text, and no recognition runs.
9. No file outside the encrypted database contains a marker word that was recognised (MVP acceptance 9).

## 9. Open questions for the owner

1. Should the user be able to correct recognised text by hand? Proposed: not in the MVP.
2. Should low-confidence lines go into the exported text layer? Proposed: yes, because hidden text that helps search in other apps does no harm.
3. Should recognition also run while the app is in the background, within platform limits? Proposed: not in the MVP.

## 10. Sources

| Source | Used for | Date |
| --- | --- | --- |
| Owner-approved plan "Brick apps plan", section A | Scope, cancel and resume relations | 2026-12-08 |
| Unicode Standard Annex 15 (normalisation forms) and the Unicode case folding data | Accent and case insensitive matching | 2026-12-08 |
| PaddleOCR documentation, PP-OCRv5 multilingual page (paddleocr.ai) | That a permissively licensed Latin-script model exists; its language list is not yet verified | 2026-12-08 |
| WCAG 2.2 | Announcing match counts, not relying on colour | 2026-12-08 |

No competitor application, binary, bundle, source code or screenshot was used.
