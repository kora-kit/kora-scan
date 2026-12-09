# Brick Scan text recognition and search — behavioural specification

Status: draft for owner review. Companion to `brick-scan-mvp.md` (W4, B5, J3). Written with the `brick-clean-room-spec` skill. Behaviour only: no code, no algorithm taken from another implementation, no wording, artwork or names from another product. No competitor app was operated, unpacked or inspected to write it.

MUST, SHOULD and MAY are used as in RFC 2119.

## 1. Scope

In scope: the recognition queue, progress, cancel and resume, language choice, how search matches words, highlighting matches, and how low-confidence text is treated; and, added on 2026-12-09 for M5, title suggestions, plain-text and Word export, and business card to contact file.

Out of scope: handwriting, scripts other than Latin, translation, editing recognised text by hand and recognition while the app is in the background (both not in the MVP, owner decision 2026-12-09), the choice of model and runtime (an engine decision made by a spike in M0).

## 2. Principles

1. Recognition runs only on the device, with no network request (MVP B5.1).
2. Recognised text is personal data: it is stored encrypted, never logged, never written to a readable cache (MVP B9.2, suite rule 59).
3. Recognition never blocks using a document.
4. Recognition needs the lifetime unlock (MVP B11), and so do the features built on it: title suggestions, plain-text and Word export, and business card to contact file. Search by title does not.
5. Recognition is resumable: work done is never redone unless the page changes.

## 3. Jobs

- R1. When I scan a document, I want its words found without waiting, so that I can search for it later.
- R2. When I search, I want documents that contain all my words, even if I type them without accents or in another case.
- R3. When I open a result, I want to see where the word is on the page.
- R4. When recognition takes a long time, I want to stop it and come back to it.
- R5. When I need to edit or reuse the words of a scan, I want them in a text or Word file.
- R6. When I get a business card, I want it as a contact without typing.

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
2. Low-confidence lines are not offered as selectable text in the app, and are excluded from the exported text layer only if the owner decides so (open question 1).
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

### RB7. Title suggestions (M5)

1. When recognition of a document finishes and its title is still the default (MVP B14), the document offers title suggestions; it never renames itself.
2. Suggestions are built from the recognised text: the most prominent line on the first page (largest text, near the top) and a date found in the text, in the user's locale.
3. At most three suggestions are offered. Accepting one renames the document as `scan.document.rename` does; dismissing them hides them for that document.

### RB8. Plain-text and Word export (M5)

1. Plain-text export writes one UTF-8 text file with each page's recognised lines in reading order, pages separated by a blank line and a page marker worded through the app's translations.
2. Word export writes one Office Open XML word-processing file (ISO/IEC 29500): each page's lines as paragraphs in reading order, with a page break between pages. The page image MAY be included above its text as an option, off by default.
3. Neither export claims to reproduce the page layout; the app says the result is the text, not a copy of the page.
4. Low-confidence lines are included and are not marked; the exported text is what search uses.
5. A document whose recognition has not finished offers to finish it first. Pages with no text give empty sections, not errors.
6. Both exports go through the system save or share sheet like PDF export, report progress and can be cancelled (MVP B12).
7. The Word file opens without error in at least two independent readers, checked in tests by separate processes.

### RB9. Business card to contact file (M5)

1. From a one-page scanned document, the user chooses make contact.
2. From the recognised text, the app proposes fields: name, organisation, job title, phone numbers, email addresses, web address and postal address. Each proposal can be edited, cleared or moved to another field before saving.
3. The result is a vCard 4.0 file (RFC 6350) handed to the system save or share sheet; the system or another app adds it to contacts.
4. The app never asks for the contacts permission and never reads or writes the device's contacts.
5. Nothing is stored apart from the document itself; proposals are recomputed each time.

## 6. Commands

From `brick-scan-mvp.md` section 6: `scan.text.recognise`, `scan.text.search`, `scan.text.cancel`, `scan.text.resume`. Added by this spec:

| Command | Input | Output | Failures |
| --- | --- | --- | --- |
| `scan.text.status` | document | state per page | not found |
| `scan.text.page` | page | lines with boxes and confidence | not found, not recognised |
| `scan.text.retry` | page | page queued | not found, needs unlock |
| `scan.text.set_languages` | languages | languages | unsupported language |

`scan.text.search` takes words and an optional folder scope, and returns documents with the matching pages and an excerpt.

Added on 2026-12-09, all failing with "needs unlock" without the unlock:

| Command | Input | Output | Failures |
| --- | --- | --- | --- |
| `scan.text.suggest_titles` | document | up to three title suggestions | not found, not recognised |
| `scan.text.export_plain` | document | text file at a user-chosen place | not found, storage full, cancelled |
| `scan.text.export_word` | document, with or without page images | Word file at a user-chosen place, progress stream | not found, storage full, cancelled |
| `scan.text.propose_contact` | document | proposed contact fields | not found, not recognised, more than one page |
| `scan.text.write_contact` | contact fields | vCard file at a user-chosen place | empty contact |

## 7. Data (proposal, human-locked)

Page text (migration 0005) holds per page: language, state, recogniser version, lines with box, text and confidence. The search index holds normalised title and line text, and for imported PDFs their own text with positions. Job (0007) holds the queue across launches. Chosen languages are a UI preference. Dismissed title suggestions need a flag per document, or can be kept as a UI preference; the owner decides. Exports and contact proposals store nothing.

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
10. The plain-text export of a generated document contains its known words in page order.
11. The Word export of the same document opens in an independent reader, and its extracted text contains the same words in the same order.
12. A generated card with a known name, phone number and email address gives a vCard file that an independent parser reads with those values.
13. Without the unlock, title suggestions, plain-text and Word export and make contact all fail with "needs unlock" and write nothing.
14. A document whose title the user changed is never renamed by a suggestion.

## 9. Open questions for the owner

1. Should low-confidence lines go into the exported text layer? Proposed: yes, because hidden text that helps search in other apps does no harm.

## 10. Sources

| Source | Used for | Date |
| --- | --- | --- |
| Owner-approved plan "Brick apps plan", section A | Scope, cancel and resume relations | 2026-12-08 |
| Unicode Standard Annex 15 (normalisation forms) and the Unicode case folding data | Accent and case insensitive matching | 2026-12-08 |
| PaddleOCR documentation, PP-OCRv5 multilingual page (paddleocr.ai) | That a permissively licensed Latin-script model exists; its language list is not yet verified | 2026-12-08 |
| WCAG 2.2 | Announcing match counts, not relying on colour | 2026-12-08 |
| Owner-approved feature review of public store listings, help pages and published reviews | Title suggestions, plain-text and Word export, business card to contact file | 2026-12-09 |
| ISO/IEC 29500 (Office Open XML), public specification | Word export | 2026-12-09 |
| RFC 6350 (vCard 4.0) | Contact file | 2026-12-09 |

No competitor application, binary, bundle, source code or screenshot was used.
