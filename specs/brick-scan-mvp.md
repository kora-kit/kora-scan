# Brick Scan MVP — behavioural specification

Status: draft for owner review. Written with the `brick-clean-room-spec` skill. This document describes behaviour only. It contains no code, no algorithm taken from another implementation, and no wording, artwork or names from another product. No competitor app was operated, unpacked or inspected to write it; see Sources.

MUST, SHOULD and MAY are used as in RFC 2119.

## 1. Scope

In scope: capturing paper documents with the device camera or from existing images, finding the page edges, straightening the page, cleaning shadows, recognising text on the device, merging, splitting and signing PDFs, and keeping everything in encrypted local folders.

Out of scope for the MVP: accounts, cloud sync or backup, sharing links, fax, form filling, certificate-based digital signatures, translation, handwriting recognition, ID-card and book modes, and any feature that needs the network.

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

Implemented so far: `scan.folder.create`, `scan.folder.list`.

## 7. Data (proposal, human-locked)

Only the owner writes schema. This is a proposal at the level of entities.

- Folder: id, name, created time. Exists as migration 1.
- Document: id, folder or none, title, created and changed times, page count, kind (scanned or imported PDF).
- Page: id, document, position, original image reference, corners, look, rotation, rendered image reference.
- Page text: page, language, lines with box, text and confidence, recognition state.
- Signature: id, drawing, created time.
- Stored files (images, PDFs) are encrypted files referenced by id, never by a user-visible path.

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

## 9. Open questions for the owner

1. Text recognition engine: an ONNX model run in Rust (one behaviour on both platforms, adds model size, model licence must allow commercial use) or the operating system's own recogniser behind an interface (smaller, quality differs per platform, the Android option is not open source). Which is acceptable?
2. Which features are free and which need the lifetime unlock?
3. Page-count and file-size limits in B1.3: are 200 pages and 50 MB right?
4. Is an optional app lock (device authentication on open) wanted in the MVP?
5. Should imported PDFs be searchable through recognition of their rendered pages, or only through text they already contain?
6. Languages after English and French.

## 10. Sources

| Source | Used for | Date |
| --- | --- | --- |
| Owner request in the project thread | Scope, feature list, principles | 2026-12-08 |
| ISO 32000-2 (PDF 2.0), public summary of document structure | What merge, split and page content mean | 2026-12-08 |
| WCAG 2.2 | Accessibility principles | 2026-12-08 |
| General knowledge of geometry and image processing from textbooks | Wording of tolerances and relations in B2 to B4 | 2026-12-08 |

No competitor application, binary, bundle, source code or screenshot was used.
