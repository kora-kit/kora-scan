# Brick Scan MVP — behavioural specification

Status: draft for owner review. Written with the `brick-clean-room-spec` skill. This document describes behaviour only. It contains no code, no algorithm taken from another implementation, and no wording, artwork or names from another product. No competitor app was operated, unpacked or inspected to write it; see Sources.

MUST, SHOULD and MAY are used as in RFC 2119.

This is the umbrella spec. Detailed behaviour lives in companion specs, which win where they are more specific:

| Spec | Covers |
| --- | --- |
| `brick-scan-capture.md` | Camera states, permission denial, outline steadiness, retake, multi-page session, interruption |
| `brick-scan-page-editing.md` | Corner adjustment with touch, screen reader and keyboard, looks, rotation, reorder, undo |
| `brick-scan-pdf-tools.md` | Import refusals, merge and split selection, signature placement, export page size |
| `brick-scan-text.md` | Recognition queue, resume, cancel, search matching, highlight, low confidence |
| `brick-scan-data-export.md` | The open versioned archive and its import |

## 1. Scope

In scope: capturing paper documents with the device camera or from existing images, finding the page edges, straightening the page, cleaning shadows, recognising text on the device, merging, splitting and signing PDFs, and keeping everything in encrypted local folders.

Out of scope for the MVP: accounts, cloud sync or backup, sharing links, fax, form filling, certificate-based digital signatures, translation, handwriting recognition, ID-card and book modes, and any feature that needs the network.

Also out of the MVP, by owner decision on 2026-12-08: the app lock (B9.5), automatic capture (deferred to version 1.1; W1 step 4 and B1.4 describe its future behaviour), scripts other than Latin, and password-protected or encrypted PDF input, which is refused with a reason.

## 2. Principles

1. Everything works with the network off. The app MUST NOT make a network request in the MVP.
2. Documents never leave the device unless the user exports or shares one.
3. All stored documents, pages, recognised text and signatures are encrypted at rest.
4. Every operation is a command on the Command Bus, so each can be automated and tested without the UI.
5. The original capture is kept. Every enhancement is reversible until the user deletes the page.
6. Every screen is usable with a screen reader, at double text size, and in light and dark themes.
7. One-time lifetime unlock. Viewing, exporting and deleting the user's own documents are never locked.

## 3. Jobs

- J1. When I have a paper document, I want a clean, straight, readable page in seconds, so that I can throw the paper away.
- J2. When I have several pages, I want them in one PDF in the right order, so that I can send one file.
- J3. When I look for a document later, I want to find it by a word that appears in it.
- J4. When I receive a PDF, I want to add my signature and send it back.
- J5. When I store sensitive papers, I want them unreadable to anyone who gets my phone's files.

## 4. Workflows

### W1. Scan a document

1. The user starts a scan from a folder or from the home screen.
2. The first time, the app explains why it needs the camera, then asks for permission. If denied, the app offers import from files and photos instead and stays usable.
3. The live preview outlines the detected page. With no confident detection, no outline is shown and the user can still capture.
4. The user captures. The app MAY capture automatically when the outline has been steady, if the user has turned automatic capture on.
5. The captured page appears with its corners marked. The user MAY drag any corner, then confirm.
6. The page is straightened and cleaned. The user MAY switch between the look options (original, cleaned colour, greyscale, black and white), rotate in quarter turns, or retake.
7. The user adds more pages or finishes. Finishing saves one document with all pages into the chosen folder.
8. Text recognition runs afterwards in the background. The document is usable before it finishes.

Failures: camera unavailable, storage full, or an image that cannot be decoded each produce a plain message, and no partial document is saved unless the user chooses to keep the pages captured so far.

### W2. Import

1. The user picks one or more images or PDFs from files or the photo library.
2. Images go through steps 5 to 7 of W1. PDFs are stored as documents as they are.
3. Unsupported, damaged, password-protected or oversized files are refused one by one with a reason; the rest are imported.

### W3. Organise

1. Folders have a name unique among folders, ignoring case. A document is in exactly one folder or in none.
2. The user can rename, move, reorder pages, delete pages, and delete documents and folders.
3. Deleting asks for confirmation and states what will be removed. Deleting a folder that holds documents asks whether to delete them or move them out.

### W4. Find

1. The user types words. Results list documents whose title or recognised text contains all the words, ignoring case and accents.
2. Opening a result shows the page with the match highlighted when positions are known.

### W5. PDF tools

1. Merge: the user selects two or more documents and an order; the result is a new document. The inputs are unchanged.
2. Split: the user selects page ranges or picks pages; each range becomes a new document. The input is unchanged.
3. Sign: the user draws a signature once or chooses a saved one, places and resizes it on a page, and saves. The result is a new document with the signature drawn on the page. The input is unchanged.

### W6. Export and share

1. The user exports a document as PDF, or its pages as images, to a location they choose or to the system share sheet.
2. An exported PDF of a scanned document contains the page images and, when recognition has finished, an invisible text layer so the text can be selected and searched in other apps.

## 5. Behaviours

### B1. Capture

1. The app MUST accept input from the camera, the photo library and the file system.
2. A capture MUST keep the full-resolution original until the page is deleted.
3. A single image above 100 megapixels or 50 MB MUST be refused with a reason. A document MUST accept at least 200 pages.
4. Automatic capture MUST be off by default and MUST never fire while the outline is absent.

### B2. Edge detection

1. Given an image, detection returns either four corner points of one page-like quadrilateral or "none found".
2. Corners MUST lie inside the image, form a convex quadrilateral, and be returned in a fixed order starting top-left, clockwise.
3. On a plain sheet fully visible against a contrasting background, the detected corners SHOULD be within 2% of the image diagonal from the true corners.
4. "None found" is a normal result, not an error. The default corners offered to the user are then the image corners inset slightly.
5. Detection on a 12-megapixel image SHOULD finish within 300 ms on a mid-range phone; live preview detection MAY run on a reduced image.

### B3. Perspective correction

1. Given an image and four corners, the result is a rectangular image of the page.
2. Straight lines on the page MUST be straight in the result. The result's proportions SHOULD match the physical page within 3% for common paper sizes photographed at up to 45 degrees.
3. The result MUST NOT be larger in pixel count than the source region it came from, apart from rounding.
4. Corners that are not convex, lie outside the image, or enclose less than 1% of the image MUST be rejected as invalid input.

### B4. Shadow and background cleanup

1. Cleaned colour: uneven lighting and shadows are reduced, the paper becomes near white, and ink colours remain recognisably the same colours.
2. Greyscale: as cleaned colour, without colour.
3. Black and white: every pixel is either black or white; thin strokes MUST stay connected and filled areas MUST NOT turn hollow.
4. Each look is computed from the original, never from another look, so switching looks loses nothing.
5. A page that is already clean MUST NOT become visibly worse: its text contrast after cleanup is not lower than before.

### B5. Text recognition

1. Recognition MUST run entirely on the device.
2. Input is a page image; output is the text in reading order with a bounding box per line and a confidence per line.
3. The MVP MUST support Latin-script text in English and French. More languages are added without changing stored data.
4. Recognition runs in the background, reports progress per page, can be cancelled, and resumes for unfinished pages on next launch.
5. A page with no text returns empty text, which is not an error.
6. Low-confidence lines are kept for search but SHOULD NOT be shown as selectable text.

### B6. PDF merge

1. Merging N documents with p1…pN pages produces one readable PDF with p1+…+pN pages, in the chosen order, each page keeping its size, rotation and content.
2. Inputs are never modified. A password-protected or damaged input is refused by name and nothing is produced.

### B7. PDF split

1. Splitting by ranges produces one PDF per range containing exactly those pages in order.
2. Ranges MUST be within 1…page count and non-empty. Overlapping ranges are allowed. Invalid ranges are rejected before any output is written.

### B8. Signing

1. A signature is a drawing made by the user with transparent background, stored encrypted, and reusable. The user can delete it.
2. Placing a signature draws it on the chosen page at the chosen position and size. Other pages are byte-for-byte equivalent in content.
3. The app MUST describe this as a drawn signature and MUST NOT claim it is a certified or cryptographic signature.

### B9. Encrypted local folders

1. All app data is stored in one encrypted database and encrypted files inside the app's private storage. The key is created on the device and held in the platform keystore.
2. Nothing readable (titles, text, thumbnails, images) is written outside encrypted storage, including caches and temporary files, except what the user explicitly exports.
3. If the key is unavailable or wrong, the app explains that the data cannot be unlocked and MUST NOT delete or overwrite it.
4. Data written by a newer app version is refused with a message to update; it is not modified.
5. The app MAY offer a lock that asks for device authentication when it is opened. This is a later setting, not part of the MVP acceptance.

### B10. Limits

1. A single image MUST be refused before it is decoded when its header states more than 100 megapixels, or when the file is larger than 50 MB.
2. A document MUST accept at least 200 pages. Adding a page beyond 200 MUST be refused with a reason; nothing already in the document changes.
3. An imported PDF MUST be refused when it is larger than 200 MB or has more than 500 pages.
4. Folder names and document titles are 1 to 80 characters after surrounding spaces are removed.
5. Each refusal names the limit that was exceeded, in the user's language, and is a typed failure, never a crash.
6. A limit check happens before any bytes are written to storage.

### B11. Free and paid features

1. Free, with no purchase: capture, import, folders and documents, corner adjustment, looks, rotation and reordering, PDF and image export, the data archive (export and import), and search by title.
2. Behind the one-time lifetime unlock: text recognition (and so search by recognised words and the invisible text layer), merge, split, and signatures.
3. A locked feature is visible, says that it needs the unlock, and offers the unlock and "restore purchase". It MUST NOT appear to run and then fail.
4. Locked features fail closed: without a granted unlock, the command is refused with a "needs unlock" failure and changes nothing.
5. The user's own data never fails closed. Text recognised while the unlock was granted stays stored, stays in exported PDFs, and stays in the data archive if the unlock later becomes unavailable, for example after reinstalling without restoring. Signatures already placed on documents stay on them.
6. Once granted, the unlock works offline indefinitely.

### B12. Long operations

1. Import of several files, rendering of looks, PDF export, merge, split, signature placement, recognition and the data archive are long operations.
2. A long operation reports progress as a count of finished units out of a known total (pages or files), and MAY report a fraction within the current unit.
3. A long operation can be cancelled. After cancel, nothing partial is presented as a result: a new document, PDF or archive is either complete or absent. Units already finished in place (recognised pages, imported files) stay finished.
4. Only one operation of each kind runs on a document at a time. Starting a second one on the same document is refused with "busy", naming nothing about the content.
5. If the app is closed during a long operation, no partial result is visible at next launch, and stored data is as it was before the operation or as it is after it.

## 6. Commands

Names follow `scan.<noun>.<verb>`. Inputs and outputs are described, not typed.

| Command | Input | Output | Failures |
| --- | --- | --- | --- |
| `scan.folder.create` | name | folder | invalid name, name taken |
| `scan.folder.list` | — | folders by name | — |
| `scan.folder.rename` | folder, name | folder | not found, invalid name, name taken |
| `scan.folder.delete` | folder, what to do with its documents | — | not found |
| `scan.document.create` | folder or none, title, pages in order | document | invalid input, storage full |
| `scan.document.list` | folder or none | document summaries | not found |
| `scan.document.move` | document, folder or none | document | not found |
| `scan.document.delete` | document | — | not found |
| `scan.page.import` | image file | page with original stored | unsupported, damaged, too large |
| `scan.page.detect_edges` | page or image | four corners or none | damaged |
| `scan.page.rectify` | page, four corners | page with straightened image | invalid corners |
| `scan.page.set_look` | page, look | page | not found |
| `scan.page.rotate` | page, quarter turns | page | not found |
| `scan.page.reorder` | document, page order | document | order is not a permutation |
| `scan.text.recognise` | document | progress stream, then text per page | cancelled, unsupported language |
| `scan.text.search` | words | matching documents and pages | — |
| `scan.pdf.merge` | documents in order | new document | protected, damaged |
| `scan.pdf.split` | document, ranges | new documents | invalid range |
| `scan.pdf.export` | document, with or without text layer | file at a user-chosen place | storage full |
| `scan.signature.save` | drawing | signature | empty drawing |
| `scan.signature.place` | document, page, signature, position, size | new document | out of page bounds |
| `scan.document.get` | document | document with its pages in order | not found |
| `scan.document.rename` | document, title | document | not found, invalid title |
| `scan.page.list` | document | page summaries in order, with thumbnail reference | not found |
| `scan.page.delete` | document, page | document | not found, last page (delete the document instead) |
| `scan.page.render` | page, look, size | encrypted image reference for display | not found, damaged |
| `scan.pdf.import` | PDF file | new document | unsupported, damaged, protected, too large, too many pages |
| `scan.page.export_images` | document, pages, image format | files at a user-chosen place | storage full |
| `scan.signature.list` | — | saved signatures, newest first | — |
| `scan.signature.delete` | signature | — | not found |
| `scan.text.cancel` | document | recognition state per page | not found |
| `scan.text.resume` | — | documents with unfinished pages, now queued | — |
| `scan.data.export` | everything or chosen folders | archive at a user-chosen place, progress stream | storage full, cancelled |
| `scan.data.import` | archive file | report of imported and refused items | newer version, damaged, too large |
| `scan.job.cancel` | job | job state | not found, already finished |

Commands marked as unlock features in B11 also fail with "needs unlock".

Implemented so far: `scan.folder.create`, `scan.folder.list`.

Build order, matching the milestones: vault (`scan.folder.rename`, `scan.folder.delete`), documents, pages, PDF, signature, text, data.

## 7. Data (proposal, human-locked)

Only the owner writes schema. This is a proposal at the level of entities.

- Folder: id, name, created time. Exists as migration 1.
- Document: id, folder or none, title, created and changed times, page count, kind (scanned or imported PDF).
- Page: id, document, position, original image reference, corners, look, rotation, rendered image reference.
- Page text: page, language, lines with box, text and confidence, recognition state.
- Signature: id, drawing, created time.
- Stored files (images, PDFs) are encrypted files referenced by id, never by a user-visible path.

Proposed migrations, for the owner to write and lock together so slices are not held up one at a time. Each lists entities and fields only; the owner chooses tables, types and indexes.

| Migration | Entity | Fields |
| --- | --- | --- |
| 0002 | Stored file | id, kind (original image, rendered image, thumbnail, PDF, signature drawing), byte size, per-file key and nonce base (kept only in the encrypted database), hash of the ciphertext, state (writing, complete, orphaned), created time |
| 0003 | Document | id, folder or none, title, kind (scanned or imported PDF), source PDF file for imported PDFs, page count, created and changed times |
| 0004 | Page | id, document, position, original file, corners or none, look, quarter turns, rendered file or none, thumbnail file or none, width and height of the original |
| 0005 | Page text | page, language, state (queued, running, done, cancelled, failed), lines with box, text and confidence, recognised-by version; and a search index over normalised title and line text |
| 0006 | Signature | id, drawing file, width and height, created time |
| 0007 | Job | id, kind, target, state, finished units, total units, created and changed times |

Retention: a stored file lives as long as the row that references it. A file left in the "writing" or "orphaned" state after a crash is removed at next launch; this never removes a file a complete row references.

## 8. Acceptance checks

Each is a relation, not a chosen constant.

1. A generated page image with known corners, photographed synthetically at several angles, yields corners within the B2.3 tolerance.
2. Rectifying a synthetic tilted grid yields grid lines that are straight and evenly spaced within tolerance.
3. After cleanup of a synthetic page with a strong shadow gradient, background brightness varies less across the page than before, and text contrast is not lower.
4. Black-and-white output contains only two pixel values.
5. A generated page with known words yields recognised text containing those words, with the network disabled.
6. Merging a 3-page and a 3-page PDF gives a readable 6-page PDF; the inputs' bytes are unchanged.
7. Splitting a 6-page PDF into 1–2 and 3–6 gives a 2-page and a 4-page PDF whose pages match the source pages.
8. Signing page 2 changes page 2 and leaves the content of other pages equal.
9. No file in the app's storage contains a known marker string taken from a stored title, text or image.
10. Opening storage with a different key fails with the locked failure and changes no bytes on disk.
11. Every workflow completes with the network disabled.
12. Reordering a document's pages by any permutation keeps the same set of pages; reordering by a list that is not a permutation changes nothing.
13. Four quarter turns of a page give an image equal to the starting image.
14. A look rendered after any sequence of other looks equals the same look rendered straight from the original.
15. An exported PDF has as many pages as the document, and when recognition has finished its extractable text contains the recognised words.
16. Cancelling recognition leaves finished pages' text intact; resuming recognises only the unfinished pages.
17. Exporting the data archive and importing it into an empty app gives the same folders, documents, page order, looks and text.
18. In a batch import with one refused file, every other file is imported.
19. A locked feature run without the unlock fails with "needs unlock" and changes no stored data.
20. A file over a B10 limit is refused, and storage holds the same bytes before and after.
21. A cancelled long operation leaves no new document, PDF or archive behind.

## 9. Answers from the owner

Recorded 2026-12-08, from the approved plan.

| Question | Answer |
| --- | --- |
| Text recognition engine | An on-device model run by the Rust engine behind a recogniser interface, the same on both platforms. Model weights must allow commercial redistribution. The runtime is chosen by a spike in M0. Operating-system recognisers are not used: they are not open, and one sends usage data off the device, which conflicts with principle 1 |
| Free and paid | As in B11 |
| Limits | As in B10: 200 pages per document, 50 MB or 100 megapixels per image, 200 MB or 500 pages per imported PDF |
| App lock | Not in the MVP |
| Imported PDFs and search | Text already in an imported PDF is searchable at once. The user can also ask for recognition of its rendered pages, through the same pipeline as scans |
| Deleting documents | Removed at once after confirmation (W3.3). There is no recently-deleted area. Recorded 2026-12-09 |
| Migrations 0002 to 0007 | The entity list in section 7 is approved. The exact SQL is drafted from it and reviewed by the owner, who adds each migration file and its `schema.lock` line. Recorded 2026-12-09 |
| Data archive encryption | Plain, not encrypted, with a clear warning before export (`brick-scan-data-export.md`). Recorded 2026-12-09 |
| Languages | English and French first. Other Latin-script languages that the chosen model covers follow without a data change; Cyrillic comes later as a second model. The model's exact language list is still to be verified |

## 10. Open questions for the owner

None in this spec. The companion specs keep their own.

## 11. Sources

| Source | Used for | Date |
| --- | --- | --- |
| Owner request in the project thread | Scope, feature list, principles | 2026-12-08 |
| Owner-approved plan "Brick apps plan", section A | Answers in section 9, limits, free and paid split, new commands, proposed migrations, added acceptance relations | 2026-12-08 |
| PaddleOCR documentation, PP-OCRv5 multilingual page (paddleocr.ai) | That a Latin-script recognition model covering English and French exists under a permissive licence; language list not yet verified | 2026-12-08 |
| ISO 32000-2 (PDF 2.0), public summary of document structure | What merge, split and page content mean | 2026-12-08 |
| WCAG 2.2 | Accessibility principles | 2026-12-08 |
| General knowledge of geometry and image processing from textbooks | Wording of tolerances and relations in B2 to B4 | 2026-12-08 |

No competitor application, binary, bundle, source code or screenshot was used.
