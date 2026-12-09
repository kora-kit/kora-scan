# Brick Scan PDF tools — behavioural specification

Status: draft for owner review. Companion to `brick-scan-mvp.md` (W2, W5, W6, B6 to B8). Written with the `brick-clean-room-spec` skill. Behaviour only: no code, no algorithm taken from another implementation, no wording, artwork or names from another product. No competitor app was operated, unpacked or inspected to write it.

MUST, SHOULD and MAY are used as in RFC 2119.

## 1. Scope

In scope: importing images and PDFs with per-file refusal reasons, PDF and image export with page size, merge, split, and drawn signatures; and, added on 2026-12-09 for M4, compression to a target size, password-protected export, watermark, redaction, text and date stamps, and printing.

Out of scope: editing text or objects inside a PDF, form filling, highlighting and drawing (version 1.1), annotations other than signatures and stamps, certificate-based signatures, password-protected or encrypted input (refused), PDF/A conformance (not in the MVP, owner decision 2026-12-09).

## 2. Principles

1. Files from outside the app are hostile. They are checked for type and size before parsing, parsed with bounds on everything, and a bad file affects only itself.
2. Inputs are never modified. Merge, split and signing produce new documents.
3. An imported PDF is stored as received. What the user sees and edits is applied at export.
4. A tool either produces a complete result or none (MVP B12.3).
5. Every tool in this spec is free (MVP B11, revised by owner decision 2026-12-09). Merge, split and signatures no longer need the lifetime unlock. Only the text layer, which comes from recognition, depends on the unlock.
6. The app never adds a watermark, a footer or any mark of its own to a page. A watermark appears only when the user writes one (TB8).

## 3. Jobs

- T1. When I get files from elsewhere, I want them in my folders, and to know exactly which ones failed and why.
- T2. When I have several documents that belong together, I want one PDF.
- T3. When I need only some pages, I want them as their own PDF.
- T4. When someone sends me a PDF to sign, I want to put my signature on it and send it back.
- T5. When I send a scan, I want a PDF that looks like the paper size the receiver expects.
- T6. When a form or mailbox has a size limit, I want my PDF under that size.
- T7. When I send something sensitive, I want only the receiver to open it, and parts of it blacked out for good.
- T8. When I need to print, date or initial a page, I want to do it from the app.

## 4. Workflows

### TW1. Import

1. The user chooses import from files (images and PDFs) or from photos (images).
2. The user picks one or more items. Import starts at once with progress per file.
3. Each image becomes a page that goes through corner detection; the user can review all imported images together in the page editor or accept them as detected. Images picked together become one document, in the order picked.
4. Each PDF becomes its own document.
5. At the end, a summary lists what was imported and each refused file by its name, with one reason each. Imported items are already saved; the summary does not need confirmation.
6. Cancelling stops after the current file. Files already imported stay; the summary lists the rest as not imported.

### TW2. Export and share

1. From a document, the user chooses export as PDF or as images, and then save to a chosen place or share.
2. For PDF: the user chooses page size (fit to image, A4, US Letter; the default is A4 or US Letter by the device's region, as the owner decided on 2026-12-09) and, when recognition has finished and the unlock is granted, whether to include the invisible text layer (on by default).
3. For images: the user chooses all pages or selected pages, and JPEG or PNG.
4. The export runs with progress, then hands the file to the system save or share sheet.
5. The exported file name is the document title with unsafe characters replaced; the user can change it in the system sheet.
6. For PDF, the user MAY also set, in the same step: a target size (TB6), a password (TB7) and a watermark text (TB8). All three are off by default and are not remembered between exports.

### TW6. Redact (M4)

1. From a document, the user chooses redact and a page.
2. The user draws boxes over the areas to hide. Boxes can be moved, resized and removed, by drag and by screen reader and keyboard nudges like signature boxes. With recognised text, the user MAY also tap a line or word to box it.
3. The user can redact several pages before confirming.
4. Confirming creates a new document in which every boxed area is solid black and its content is gone (TB9). The source document is unchanged, and the app reminds the user that the unredacted source is still there and offers to delete it (to Recently deleted).

### TW7. Stamps (M4)

1. From a document, the user chooses add text and a page.
2. The user types a short text, or picks the date (today by default, formatted in the user's locale, or another date) or their initials.
3. The stamp appears in a box the user moves and resizes as a signature (TW5.3); text size follows the box.
4. The user can add several stamps and signatures before confirming. Confirming creates one new document with them drawn on the pages; the source is unchanged.

### TW8. Print (M4)

1. From a document, the user chooses print.
2. The app prepares the document as for PDF export with the region's default paper size, then hands it to the system print dialog, where the user chooses the printer, copies and pages.

### TW3. Merge

1. The user selects two or more documents, from one or several folders.
2. An order screen lists them; the user reorders them.
3. The user confirms and chooses the destination folder and title. The new document appears; the inputs are unchanged.

### TW4. Split

1. From a document, the user chooses split.
2. The user either types ranges (for example "1-2, 3-6") or picks pages in the page grid to form groups.
3. The screen shows how many documents will be made and how many pages each has, before anything is written.
4. The user confirms. Each range becomes a new document in the same folder, titled from the source title and its range.

### TW5. Sign

1. From a document, the user chooses sign, then a page.
2. The user picks a saved signature or draws a new one on a drawing pad. A new drawing can be saved for reuse or used once.
3. The signature appears on the page in a box the user can move and resize, keeping its proportions. The box can be moved by drag, and by screen reader and keyboard nudges like page corners.
4. The user confirms. A new document is created with the signature drawn on that page. The source document is unchanged.
5. The user can sign more than one place before confirming; all placements go into one new document.

## 5. Behaviours

### TB1. Import checks

1. The type is decided from the file's content, not its name: JPEG, PNG and PDF are accepted. HEIC and anything else is refused as unsupported, unless the platform picker can deliver it already converted to JPEG.
2. Size limits of MVP B10 are checked from the file size and the image header or PDF page count before full parsing.
3. Refusal reasons, one per file: unsupported type, damaged, password-protected or encrypted, too large, too many pages, storage full. Each is a typed failure.
4. A refused file leaves storage unchanged; other files in the batch are imported (MVP acceptance 18).
5. Imported files are copied into encrypted storage. The app never keeps a reference to the outside path, and never follows a path outside its own storage.
6. A PDF with text already in it is searchable by that text at once (MVP section 9).

### TB2. Export

1. A PDF export of a scanned document contains one page per document page, in order, each showing the page's current look and rotation.
2. "Fit to image" makes each PDF page the size of its image at a resolution that keeps its proportions; A4 and Letter place the image centred and scaled to fit inside the margins without distortion.
3. With the text layer on, each page carries the recognised text as invisible text positioned over the matching lines, so text selection and search in other readers find words where they appear. Low-confidence lines are included for search.
4. An imported PDF exports with its own pages, applying any reorder, delete and rotation; its page content is copied, not rasterised.
5. Exported PDFs open without error in at least two independent readers, checked in tests by separate processes.
6. Image export writes one file per page; the file count equals the page count chosen.
7. Exported files carry no document metadata beyond the title and the producing app's name and version; no device identifiers.

### TB3. Merge

1. The result has the sum of the inputs' page counts, in the chosen order (MVP B6.1).
2. Merging scanned and imported documents is allowed; each page keeps its appearance.
3. A merge needs at least two documents.
4. If any input is protected or damaged, nothing is produced and the failure names that input.
5. The result's page count MUST be within the document limit (MVP B10.2); otherwise the merge is refused before writing.

### TB4. Split

1. Ranges are parsed from forms such as "3", "1-4" and comma-separated lists of those, with spaces ignored.
2. Every range must be non-empty and within 1 to the page count; overlaps are allowed (MVP B7.2). An invalid entry is reported with its position in the text before anything is written.
3. Each result contains exactly its pages in source order.

### TB5. Signatures

1. A drawing is captured as strokes with pressure where available, and stored as an image with a transparent background, cropped to the strokes.
2. An empty drawing cannot be saved.
3. Saved signatures are listed newest first; any can be deleted with confirmation. Deleting a saved signature does not change documents it was already placed on.
4. The placement box stays inside the page. Its size has a minimum so the signature stays legible, and a maximum of the page size.
5. On the signed page, the signature is drawn over the existing content. On other pages, content is equal to the source (MVP B8.2).
6. The app calls this a drawn signature and never a certified or digital signature (MVP B8.3).
7. The user can use a newly drawn signature once without saving it; it is then placed and not kept as a saved signature.

### TB6. Compression to a target size (M4)

1. The user sets a target size in megabytes for a PDF export.
2. The export reduces image resolution and quality in steps until the file is at or under the target, keeping every page, its proportions, rotation and the text layer.
3. Resolution is never lowered so far that the page would be unreadable: there is a floor, and if the target cannot be reached above it, the app says so and offers the smallest file it could make, which the user can accept or cancel.
4. Compression applies to the exported file only. Stored originals are never changed.
5. Imported PDFs are compressed by re-encoding their images; their text and vector content is copied as it is.
6. Progress is reported per page and the export can be cancelled (MVP B12).

### TB7. Password-protected export (M4)

1. The user types a password twice. Export is not allowed until both match and the password is not empty.
2. The PDF is encrypted with the standard security handler and AES-256 as ISO 32000-2 describes, so ordinary readers open it after asking for the password.
3. The password is never stored, logged, remembered between exports or placed in the file name or metadata.
4. The app states that a forgotten password cannot be recovered, before export.
5. If the M0 check (MVP section 12) shows the engine cannot write such files, the option is not shown and this section moves to version 1.1. The app MUST NOT produce an unencrypted file when the user asked for a password.
6. Importing a password-protected PDF is still refused (TB1.3); the app does not open its own protected exports.

### TB8. Watermark (M4)

1. The user types a short watermark text, for example who the copy is for. It is drawn on every exported page, across the page, partly transparent, so the content stays readable.
2. The watermark is applied to the exported file only; the stored document is unchanged.
3. A watermark is never added unless the user typed one (principle 6).

### TB9. Redaction (M4)

1. Each redacted area in the new document is solid black, and nothing that was under it can be recovered from the new document by any reader or extractor.
2. On a scanned page, the boxes are burned into a new original image for the redacted page; the source page's original is not referenced by the new document, so no later edit can bring the hidden content back.
3. On an imported PDF page, the redacted page is rendered to an image and burned in the same way, so no text, image or vector content under a box survives. Pages without boxes are copied as for merge.
4. Recognised text on redacted pages is copied only for lines wholly outside every box; lines that touch a box are dropped.
5. The new document's exported files carry no metadata beyond TB2.7, and its title does not contain text from inside the boxes.
6. A box must lie within the page and have a minimum size; empty redaction (no boxes) cannot be confirmed.

### TB10. Printing (M4)

1. Printing uses the system print service and works with printers reachable without the internet; the app itself makes no network request.
2. The file handed to the print service is prepared in encrypted storage and the app's own copy is removed after hand-off. What the system print service keeps is outside the app's control, and the app does not claim otherwise.
3. A print cancelled in the system dialog is not an error.

### TB11. Stamps (M4)

1. A stamp is short text (at most 100 characters), drawn in a font bundled with the app under a licence allowed by suite rule 13.
2. Placement follows TB5.4 and TB5.5: the box stays inside the page, and other pages are equal in content to the source.
3. A date stamp is formatted in the user's locale at the time of placing; it does not change later.

## 6. Commands

From `brick-scan-mvp.md` section 6: `scan.page.import`, `scan.pdf.import`, `scan.pdf.export`, `scan.page.export_images`, `scan.pdf.merge`, `scan.pdf.split`, `scan.signature.save`, `scan.signature.list`, `scan.signature.delete`, `scan.signature.place`. Added by this spec:

| Command | Input | Output | Failures |
| --- | --- | --- | --- |
| `scan.import.batch` | list of files with their source | progress stream, then per-file report | cancelled |
| `scan.pdf.parse_ranges` | text, page count | list of ranges | invalid range at a position |

`scan.signature.place` takes a list of placements (page, position, size) so several signatures go into one new document.

Added on 2026-12-09:

| Command | Input | Output | Failures |
| --- | --- | --- | --- |
| `scan.pdf.export` (extended) | document, page size, text layer, target size or none, password or none, watermark text or none | file at a user-chosen place, progress stream | storage full, target not reachable (with smallest size), encryption unavailable, cancelled |
| `scan.document.redact` | document, boxes per page | new document | not found, empty redaction, box out of page |
| `scan.document.stamp` | document, list of placements of signatures and text stamps | new document | not found, out of page bounds, text too long |
| `scan.pdf.prepare_print` | document, paper size | encrypted print file reference for the platform | not found, storage full |

`scan.signature.place` MAY be folded into `scan.document.stamp`; the implementer decides, as long as one confirm gives one new document. None of these commands fails with "needs unlock".

## 7. Data (proposal, human-locked)

Uses Document (0003), Page (0004), Signature (0006) and Stored file (0002). An imported PDF keeps its source file on the Document, and its pages are Page rows with a page number in the source and no original image. Nothing else is needed. The 2026-12-09 additions store nothing new: redaction and stamps make ordinary new documents, and passwords, targets and watermark texts are never stored.

## 8. Acceptance checks

1. MVP acceptance 6 to 8 and 18.
2. An image renamed with a `.pdf` name is treated as an image; a text file renamed `.jpg` is refused as unsupported.
3. A PDF that claims more pages than the limit is refused without being fully parsed, and storage is unchanged.
4. A "fit to image" export has pages whose aspect ratios match the pages' images within rounding.
5. An A4 export has every page the size of A4, and no image is stretched: its aspect ratio is kept.
6. An exported PDF with a text layer, opened by an independent text extractor, yields the recognised words of each page on that page.
7. Exporting an imported PDF with no edits gives pages whose content streams render the same as the source pages.
8. Split ranges "1-2, 2-3" on a 3-page document give a 2-page and a 2-page document, both containing page 2.
9. A signature placed near a page edge is kept wholly inside the page.
10. Merge, split and signature placement succeed without the unlock.
11. An export with a target size gives a file at or under the target, or the "not reachable" failure with a smallest size that is above the target; in both cases the page count equals the document's.
12. A password-protected export cannot be opened by an independent reader without the password, opens with it, and has the document's page count. The password appears nowhere in storage or logs (checked with a marker password).
13. After redacting a box over a marker word, an independent text extractor and an image comparison find no trace of the word in the new document, on scanned and on imported pages; the source document is unchanged.
14. A watermark export has the watermark text extractable on every page, and the stored document's pages are unchanged.
15. A stamped page differs from the source only inside the stamp's box; other pages are equal.
16. An export with no watermark set has no extractable text on its pages beyond the text layer and the user's own stamps.

## 9. Open questions for the owner

1. Should imported HEIC photos be refused, or converted on the device by the platform picker when it can? Proposed: convert when the picker can, otherwise refuse with a reason.
2. Should redaction offer to delete the unredacted source automatically? Proposed: no; the app offers it after redaction and the user chooses (TW6.4).

## 10. Sources

| Source | Used for | Date |
| --- | --- | --- |
| Owner-approved plan "Brick apps plan", section A | Scope and limits | 2026-12-08 |
| ISO 32000-2 (PDF 2.0), public summary of document structure, encryption and text rendering modes | What pages, encryption and invisible text mean | 2026-12-08 |
| ISO 216 and ANSI/ASME Y14.1 paper sizes, public summaries | A4 and Letter sizes | 2026-12-08 |
| Public vendor and library documentation on invisible text over scanned images (rendering mode 3) | That an invisible text layer is a general PDF feature read by ordinary extractors | 2026-12-08 |
| Owner-approved feature review of public store listings, help pages and published reviews | Compression, password export, watermark, redaction, stamps, printing; merge, split and signatures made free | 2026-12-09 |
| ISO 32000-2, section on the standard security handler (public summary) | Password-protected export with AES-256 | 2026-12-09 |

No competitor application, binary, bundle, source code or screenshot was used.
