# Brick Scan retouch — behavioural specification

Status: draft for owner review, version 1.1. Companion to `brick-scan-mvp.md` (principle 5, B3, B4, B11, section 12) and `brick-scan-page-editing.md`. Written with the `brick-clean-room-spec` skill. Behaviour only: no code, no algorithm taken from another implementation, no wording, artwork or names from another product. No competitor app was operated, unpacked or inspected to write it.

MUST, SHOULD and MAY are used as in RFC 2119.

## 1. Scope

In scope, all in version 1.1 and all free (MVP B11):

- The eraser: removing fingers, clips, stains and other objects from a scanned page by painting over them.
- Curved page flattening: straightening the curved lines of a book or bent page so text runs level.
- Drawing on pages: highlighting, freehand pen, and notes attached to a spot on a page.

Out of scope: erasing or flattening imported PDF pages (they have no original capture; drawing on them is in scope), editing the text of a page, shapes and arrows, handwriting recognition of drawings, sharing notes with other people, and any machine-learning model (see section 2, principle 6).

## 2. Principles

1. Non-destructive. The original capture is never changed (MVP principle 5). Eraser strokes, flattening and drawings are stored as edits on the page and applied when the page is rendered or exported, so each can be changed or removed later.
2. Order of application on a scanned page: corners and straightening (B3), then flattening, then the eraser, then the look (B4 and page-editing PB2), then rotation, then drawings on top. Drawings never change how a look is computed.
3. Every edit goes through the Command Bus and is undoable within the open document like other page edits (page-editing EW4, PB5).
4. Every tool is usable without fine touch: by screen reader actions and by keyboard, as for corners (page-editing PB1).
5. Work runs in the engine off the user-interface thread; the screen stays responsive and long work reports progress and can be cancelled (MVP B12).
6. Owner-delegated technical call, 2026-12-09: the eraser and flattening use classical image-processing methods described in public papers and textbooks, with no trained model, so no weights licence is needed and results are the same on both platforms.

## 3. Jobs

- X1. When my fingers or a clip show at the edge of a scan, I want them gone, so that the page looks like paper.
- X2. When I scan a thick book, I want the lines straight, so that it reads and recognises like a flat page.
- X3. When I study or review a scan, I want to highlight lines, mark it up and leave myself notes, and keep them when I export.

## 4. Workflows

### XW1. Erase

1. From a scanned page, the user chooses erase.
2. The user paints over what to remove with a brush whose size they can change. The painted area is shown as a translucent mask.
3. The user can switch to unpaint to shrink the mask, and undo strokes one by one.
4. The user chooses apply. The masked area is filled from the surrounding paper and shown. Until confirmed, the user can compare before and after.
5. The user confirms. The page shows the erased result in every look and export.
6. Later, the user can open erase again and see, change or clear the earlier strokes.
7. The app MAY offer find fingers, which proposes a mask over skin-coloured areas touching the page edge. The proposal is shown as a mask the user reviews; it is never applied without the user confirming.

### XW2. Flatten a curved page

1. From a scanned page, the user chooses flatten.
2. The engine analyses the page and shows the flattened result next to the current one, with progress while it works.
3. If the page has too few lines of text or edges to estimate the curve, the app says so and leaves the page unchanged.
4. The user confirms or cancels. Confirming keeps flattening on for the page. The user can turn it off later, which returns the page to its straightened form.
5. In a multi-page document the user can flatten every page in one step, with progress, cancellable; pages that cannot be flattened are listed and left unchanged.

### XW3. Draw on a page

1. From any page, scanned or imported, the user chooses mark up.
2. Tools: highlighter, pen, note, and eraser for markings (which removes whole markings, not page content). Highlighter and pen each offer a small fixed set of colours from the design system and three widths.
3. Highlighter strokes are translucent and drawn under-the-ink in appearance: text under them stays readable. With recognised text, a highlighter tap on a line MAY highlight that line exactly.
4. A note is a pin at a spot on the page with text the user types. Tapping a pin opens its text to read, edit or delete.
5. Each marking can be selected, moved and deleted. The user can hide all markings while viewing, without deleting them.
6. Leaving mark up saves the markings. Markings never create a new document; they belong to the page.

## 5. Behaviours

### XB1. Eraser

1. Eraser strokes are stored as vector strokes with a width, in page coordinates of the straightened page, not as an image.
2. The filled area is computed from the straightened (and flattened, when on) page each time the page is rendered, so it follows later changes of corners, flattening and look.
3. Filling uses the colours and texture of the paper bordering the masked area. Content wholly inside the mask, including text, is removed. Content outside the mask is not changed.
4. A mask covering more than half of the page is refused with a reason, because the fill would have nothing to sample.
5. When the corners of the page change, strokes are kept in straightened-page coordinates; the user is told the strokes may need adjusting.
6. Erased content is still in the original capture. The app says so where the eraser is offered, and points to redaction (pdf-tools TB9) for hiding content for good. Exports include only the erased result.
7. Recognition (text spec RB1.5) runs on the erased page, so erased text is not searchable after re-recognition. Erasing queues the page for recognition again.
8. Find fingers (XW1.7) only proposes; it runs on the device and stores nothing beyond the strokes the user confirms.

### XB2. Flattening

1. Flattening estimates the page's surface from the curvature of text lines and of the page edges, then maps the page onto a flat rectangle.
2. After flattening, text lines that were curved MUST be straight and level within a small tolerance, and their spacing SHOULD be even.
3. Flattening MUST NOT add or remove content: every part of the straightened page appears in the flattened page, and nothing appears that was not there.
4. When the estimate is not confident, the app refuses with "cannot flatten this page" rather than producing a distorted page (suite rule 23: no placeholder success).
5. Flattening a page that is already flat leaves it visually unchanged: lines stay straight and the page keeps its proportions within tolerance.
6. Flattening is stored as a flag plus the estimated surface parameters, so it is not recomputed on every render. Changing the corners clears the stored parameters and computes them again.
7. Flattening a 12-megapixel page SHOULD finish within three seconds on a mid-range phone.
8. A page split from facing pages (page-editing PB6) is flattened per half.
9. Flattening queues the page for recognition again.

### XB3. Markings

1. Pen and highlighter strokes are stored as vector strokes with colour token, width and opacity class (ink or highlight), in page coordinates, so they stay sharp at any zoom and follow rotation.
2. Notes are stored with their position and text, at most 2,000 characters each.
3. Markings on an imported PDF page are stored in the app; the stored source PDF is never modified (pdf-tools principle 3).
4. Markings are personal data: stored encrypted, never logged (MVP B9.2).
5. Colours are design-system tokens, not stored colour values, and every colour is distinguishable by more than hue in the markings list (each has a name).
6. A page holds at most 500 markings; adding more is refused with a reason.
7. Markings survive reorder, rotation, look changes and moving the document. They are removed with the page.

### XB4. Export of markings

1. PDF export includes markings by default; the user can turn them off in the export step (pdf-tools TW2).
2. Pen and highlighter strokes are drawn into the page content of the exported PDF.
3. Notes are exported as PDF text annotations (ISO 32000-2, Text annotations) at their position, so other readers show them as notes. Their text is not added to the page's visible content.
4. Image export draws pen and highlighter strokes on the images and leaves notes out; the export step says so.
5. Merge, split, signing, stamps and redaction carry markings to the new document for the pages they copy. Redaction drops any marking that touches a redaction box.
6. The data archive (data-export spec) carries markings, eraser strokes and the flatten state per page.

### XB5. Accessibility

1. Every marking and note pin is an accessible element labelled by kind, colour name and, for notes, the first words of its text.
2. A screen reader or keyboard user can add a highlight to a recognised line, add a note at a chosen line or at the page centre, then nudge its position; and can delete or edit any marking from a list of markings on the page.
3. Erasing by brush needs touch or a pointer. For other users, the eraser offers rectangle selection that can be placed and resized by nudges, like a signature box (pdf-tools TW5.3).

## 6. Commands

| Command | Input | Output | Failures |
| --- | --- | --- | --- |
| `scan.retouch.set_erase` | page, strokes (possibly empty to clear) | page | not found, imported PDF page, mask too large |
| `scan.retouch.propose_fingers` | page | proposed strokes, possibly empty | not found, imported PDF page |
| `scan.retouch.flatten` | page or document, on or off | progress stream, then pages flattened and pages refused | not found, imported PDF page, cannot flatten, cancelled |
| `scan.markup.add` | page, marking (stroke or note) | marking | not found, too many markings, note too long |
| `scan.markup.update` | marking, new position, text, colour or width | marking | not found, note too long |
| `scan.markup.delete` | marking | — | not found |
| `scan.markup.list` | page | markings in drawing order | not found |

`scan.page.render`, `scan.pdf.export` and `scan.page.export_images` apply these edits in the order of principle 2; `scan.pdf.export` takes an option to leave markings out. Undo issues the inverse command (page-editing PB5.1).

## 7. Data (proposal, human-locked)

Only the owner writes schema. Proposed for one migration after the M-series ones:

| Entity | Fields |
| --- | --- |
| Page (added fields) | eraser strokes or none; flatten on or off; flatten parameters or none, with the engine version that computed them |
| Marking | id, page, kind (pen, highlight, note), colour token, width, strokes or position, note text or none, order, created and changed times |

Eraser strokes MAY instead be a separate entity like Marking; the owner decides. The data archive version rises to carry these fields (data-export spec DB3.5).

## 8. Acceptance checks

1. A synthetic page with a dark blob on plain paper, erased with a mask covering the blob, has background brightness inside the mask within a small distance of the paper around it, and pixels outside the mask are unchanged.
2. Clearing the eraser strokes gives a page equal to the page before erasing.
3. A generated page with straight text lines, bent synthetically onto a cylinder, has lines that are straight within tolerance after flattening, and recognition finds the known words.
4. Flattening a flat synthetic page changes its proportions by no more than the tolerance.
5. A page with no text and no visible edges is refused with "cannot flatten" and stays unchanged.
6. Turning flattening off gives a page equal to the straightened page.
7. An exported PDF of a page with a note has a text annotation with the note's text at its position, read by an independent PDF reader.
8. An exported PDF with markings turned off is equal in page content to an export of the page with no markings.
9. Markings on an imported PDF page appear in its export, and the stored source PDF's bytes are unchanged.
10. Rotating a page four times leaves every marking where it started.
11. Exporting and importing the data archive keeps markings, eraser strokes and flatten state per page.
12. Erasing a marker word and running recognition again gives text without that word; the original capture still contains it.

## 9. Open questions for the owner

None blocking. Calls made under the owner's delegation on 2026-12-09, with the recommended option:

1. No trained model for eraser or flattening (principle 6). A model MAY be considered later if results on real books fall short; it would need its own licence check.
2. Notes export as standard PDF text annotations rather than being drawn on the page, so other readers can show and hide them.
3. Markings are exported by default, with an off switch, because users mark up pages to share them.

## 10. Sources

| Source | Used for | Date |
| --- | --- | --- |
| Owner-approved feature review of public store listings, help pages and published reviews | The three features and their place in 1.1 | 2026-12-09 |
| A. Telea, "An image inpainting technique based on the fast marching method", Journal of Graphics Tools, 2004 | That filling a masked area from its border is a published classical method | 2026-12-09 |
| J. Liang, D. DeMenthon, D. Doermann, "Geometric rectification of camera-captured document images", IEEE TPAMI, 2008 | That a curved page surface can be estimated from text lines and edges | 2026-12-09 |
| B. S. Kim, H. I. Koo, N. I. Cho, "Document dewarping via text-line based optimization", Pattern Recognition, 2015 | Same | 2026-12-09 |
| ISO 32000-2 (PDF 2.0), public summary of annotations | Notes as text annotations | 2026-12-09 |
| WCAG 2.2, success criteria 2.5.7 (dragging movements) and 1.4.1 (use of colour) | Alternatives to drawing, colour names | 2026-12-09 |

No competitor application, binary, bundle, source code or screenshot was used.
