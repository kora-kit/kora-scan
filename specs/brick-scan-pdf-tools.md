# Brick Scan PDF tools — behavioural specification

Status: draft for owner review. Companion to `brick-scan-mvp.md` (W2, W5, W6, B6 to B8). Written with the `brick-clean-room-spec` skill. Behaviour only: no code, no algorithm taken from another implementation, no wording, artwork or names from another product. No competitor app was operated, unpacked or inspected to write it.

MUST, SHOULD and MAY are used as in RFC 2119.

## 1. Scope

In scope: importing images and PDFs with per-file refusal reasons, PDF and image export with page size, merge, split, and drawn signatures.

Out of scope: editing text or objects inside a PDF, form filling, annotations other than signatures, certificate-based signatures, password-protected or encrypted input (refused), PDF/A conformance claims (see open questions).

## 2. Principles

1. Files from outside the app are hostile. They are checked for type and size before parsing, parsed with bounds on everything, and a bad file affects only itself.
2. Inputs are never modified. Merge, split and signing produce new documents.
3. An imported PDF is stored as received. What the user sees and edits is applied at export.
4. A tool either produces a complete result or none (MVP B12.3).
5. Merge, split and signatures need the lifetime unlock (MVP B11); import and export never do.

## 3. Jobs

- T1. When I get files from elsewhere, I want them in my folders, and to know exactly which ones failed and why.
- T2. When I have several documents that belong together, I want one PDF.
- T3. When I need only some pages, I want them as their own PDF.
- T4. When someone sends me a PDF to sign, I want to put my signature on it and send it back.
- T5. When I send a scan, I want a PDF that looks like the paper size the receiver expects.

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
2. For PDF: the user chooses page size (fit to image, A4, US Letter) and, when recognition has finished and the unlock is granted, whether to include the invisible text layer (on by default).
3. For images: the user chooses all pages or selected pages, and JPEG or PNG.
4. The export runs with progress, then hands the file to the system save or share sheet.
5. The exported file name is the document title with unsafe characters replaced; the user can change it in the system sheet.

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

## 6. Commands

From `brick-scan-mvp.md` section 6: `scan.page.import`, `scan.pdf.import`, `scan.pdf.export`, `scan.page.export_images`, `scan.pdf.merge`, `scan.pdf.split`, `scan.signature.save`, `scan.signature.list`, `scan.signature.delete`, `scan.signature.place`. Added by this spec:

| Command | Input | Output | Failures |
| --- | --- | --- | --- |
| `scan.import.batch` | list of files with their source | progress stream, then per-file report | cancelled |
| `scan.pdf.parse_ranges` | text, page count | list of ranges | invalid range at a position |

`scan.signature.place` takes a list of placements (page, position, size) so several signatures go into one new document.

## 7. Data (proposal, human-locked)

Uses Document (0003), Page (0004), Signature (0006) and Stored file (0002). An imported PDF keeps its source file on the Document, and its pages are Page rows with a page number in the source and no original image. Nothing else is needed.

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

## 9. Open questions for the owner

1. Should exported PDFs aim for PDF/A-2 conformance for archiving? It adds an embedded colour profile and font constraints. Proposed: not in the MVP.
2. Should imported HEIC photos be refused, or converted on the device by the platform picker when it can? Proposed: convert when the picker can, otherwise refuse with a reason.
3. Should the default PDF page size follow the user's region (A4 or Letter) instead of "fit to image"? Proposed: follow the region.

## 10. Sources

| Source | Used for | Date |
| --- | --- | --- |
| Owner-approved plan "Brick apps plan", section A | Scope and limits | 2026-12-08 |
| ISO 32000-2 (PDF 2.0), public summary of document structure, encryption and text rendering modes | What pages, encryption and invisible text mean | 2026-12-08 |
| ISO 216 and ANSI/ASME Y14.1 paper sizes, public summaries | A4 and Letter sizes | 2026-12-08 |
| Public vendor and library documentation on invisible text over scanned images (rendering mode 3) | That an invisible text layer is a general PDF feature read by ordinary extractors | 2026-12-08 |

No competitor application, binary, bundle, source code or screenshot was used.
