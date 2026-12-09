# Brick Scan page editing — behavioural specification

Status: draft for owner review. Companion to `brick-scan-mvp.md` (W1 steps 5 and 6, W3, B2 to B4). Written with the `brick-clean-room-spec` skill. Behaviour only: no code, no algorithm taken from another implementation, no wording, artwork or names from another product. No competitor app was operated, unpacked or inspected to write it.

MUST, SHOULD and MAY are used as in RFC 2119.

## 1. Scope

In scope: adjusting a page's corners by touch, screen reader and keyboard; choosing a look; rotating; reordering and deleting pages in a document; undoing these edits; and, added on 2026-12-09 for M2, the shadow-free look, splitting a page that shows two facing pages, and page-size presets.

Out of scope: capture (`brick-scan-capture.md`), signatures, stamps and redaction (`brick-scan-pdf-tools.md`), the finger and object eraser, curved page flattening and highlighting or drawing on pages (version 1.1, free, `brick-scan-retouch.md`), editing imported PDF pages (an imported PDF's pages can be reordered, rotated and deleted only as whole pages; corners and looks apply to scanned pages).

## 2. Principles

1. Every edit is computed from the original capture, so no edit loses quality and every edit can be changed again (MVP principle 5).
2. Every edit is reachable without fine touch: by screen reader actions and by keyboard.
3. An edit is saved when the user confirms it; leaving without confirming asks whether to keep or discard changes.
4. Rendering happens in the engine off the user-interface thread. The screen stays responsive while a look is rendered.

## 3. Jobs

- E1. When the found edges are wrong, I want to move them exactly, so that the page comes out straight.
- E2. When the page has shadows or grey paper, I want a cleaner look, so that it is readable.
- E3. When I took pages in the wrong order or sideways, I want to fix them without retaking.
- E4. When I make a mistake, I want to undo it.

## 4. Workflows

### EW1. Adjust corners

1. The corner editor shows the whole original image with the four corners and the edges between them.
2. The user drags a corner. While dragging, a magnified view of the area under the finger is shown, offset so the finger does not hide it.
3. The user can drag an edge to move its two corners together.
4. The user can reset to the detected corners, or to the full image when nothing was detected.
5. The user confirms. The page is straightened from the original with the new corners (B3), and its current look is rendered again.

### EW2. Choose a look and rotate

1. The page view offers the looks of B4 and PB2.6 as a single choice: original, shadow-free, cleaned colour, greyscale, black and white. The current look is marked by more than colour alone.
2. Choosing a look renders it and shows it when ready; until then the previous rendering stays visible with a progress indication.
3. The user rotates by quarter turns left or right. Rotation is shown at once and applies to every look.
4. The user can apply the chosen look to every page of the document in one step. Rotation applies to one page, or in the page grid to several selected pages in one undoable step. Changed 2026-12-09 by owner decision (editing book EBB12).

### EW3. Organise pages in a document

1. The page grid shows every page in order with its position number.
2. The user moves a page by dragging it, or by "move earlier" and "move later" actions, or by choosing a new position number.
3. The user can select several pages and move them together, keeping their relative order, or delete them.
4. Deleting pages asks for confirmation and says how many pages will be removed. Deleting every page of a document is not offered; the user deletes the document instead (W3.3).

### EW4. Undo

1. Within an open document, the user can undo the last edits in order: corner change, look change, rotation, move, delete.
2. Undo of a delete brings the page back at its position with its corners, look and rotation.
3. The undo history covers at least the last 20 edits and lasts until the document is closed. After closing, edits are final, but corners, look and rotation can still be changed again because the original is kept.
4. Redo is offered after undo until a new edit is made.

## 5. Behaviours

### PB1. Corner adjustment

1. Corners can only be placed inside the image. A drag past the edge stops at the edge.
2. While corners are invalid by B3.4 (not convex, or enclosing less than 1% of the image), the confirm action is disabled and the reason is shown in words, not only by colour.
3. Each corner is a separate accessible element labelled by its position (top left, top right, bottom right, bottom left), in clockwise order from top left, which is also the focus order.
4. A screen reader user can nudge the focused corner up, down, left and right by small and large steps with adjustable actions. Each nudge announces the corner's new position as a percentage of the image width and height.
5. A keyboard user can move focus between corners with Tab and nudge with arrow keys; arrow keys with a modifier take larger steps.
6. Small step and large step are fixed fractions of the image's shorter side, so a step is the same physical size at any zoom. The small step SHOULD be at most 0.5% of the shorter side.
7. Touch targets for corners are at least 48 logical pixels even when the drawn handle is smaller.
8. Reset to detected corners and reset to full image are separate labelled actions.

### PB2. Looks

1. A look is always computed from the straightened original, never from another look (B4.4).
2. Rendering a look on a 12-megapixel page SHOULD finish within one second on a mid-range phone. A preview MAY be shown first at screen resolution and replaced when the full rendering is ready.
3. Switching back to a look that was already rendered and is still valid shows it at once.
4. A rendered look becomes invalid when corners or the original change; rotation does not invalidate it.
5. Applying a look to every page renders pages in order with progress (B12), and can be cancelled; cancelled pages keep their previous look.
6. Shadow-free (M2): shadows and uneven lighting are removed while the paper and ink keep their natural colours; unlike cleaned colour, the paper is not pushed to white. It follows B4.4 and B4.5 like every look, and is free.

### PB3. Rotation

1. Rotation is stored as a number of quarter turns from 0 to 3. Rotating four times returns to 0.
2. Rotation applies at display and export time; it never re-encodes the original.
3. The page's thumbnail and its exported page reflect the rotation.

### PB4. Reorder and delete

1. A reorder is accepted only when the new order is a permutation of the document's current pages; otherwise nothing changes and a failure is returned.
2. After reorder, every page keeps its corners, look, rotation, text and signature.
3. Deleting a page removes its original, renderings, thumbnail and text from storage once the delete can no longer be undone.
4. Reorder and delete of imported PDF pages produce the same results as for scanned pages; the stored source PDF is never modified, and the change applies at export.

### PB5. Undo

1. Every undoable edit is itself a command, and undo issues the inverse command. Undo therefore goes through the Command Bus like any other change.
2. Undo never needs a stored copy of a rendered image, because looks are recomputed from the original.
3. Pages deleted but still undoable are hidden from search, export and page counts.

### PB6. Facing pages (M2)

1. On a scanned page that shows two facing pages of a book or booklet, the user can choose split facing pages.
2. A split line is shown at the middle of the straightened page; the user can move it by drag and by screen reader and keyboard nudges, as for corners (PB1.4, PB1.5).
3. Confirming replaces the page with two pages at its position, left half first. The user can choose right half first for right-to-left books.
4. Each new page refers to the same original capture with its own corners covering its half, so no quality is lost and each half's corners can be adjusted again.
5. The split can be undone like any edit (EW4). It applies to scanned pages only; on an imported PDF page it is not offered.

### PB7. Page-size presets (M2)

1. A scanned page can take a page-size preset: automatic (the default), A4, US Letter, ID card (ID-1) or passport page (ID-3).
2. With a preset, the straightened page takes the preset's proportions, and a "fit to image" PDF export gives that page the preset's physical size.
3. Without a preset, the page keeps the proportions computed from its corners (B3.2).
4. A preset can be applied to every page of the document in one step, like a look (EW2.4).
5. Changing the preset recomputes the page from its original and can be undone.

## 6. Commands

From `brick-scan-mvp.md` section 6: `scan.page.rectify`, `scan.page.set_look`, `scan.page.rotate`, `scan.page.reorder`, `scan.page.delete`, `scan.page.render`. Added by this spec:

| Command | Input | Output | Failures |
| --- | --- | --- | --- |
| `scan.page.set_look_all` | document, look | progress stream, then document | not found, cancelled |
| `scan.page.restore` | document, page deleted in this session, position | document | not found, position out of range |
| `scan.page.split_facing` | page, split position, order | document with two pages in place of one | not found, imported PDF page, invalid split position |
| `scan.page.set_size_preset` | page or whole document, preset or automatic | page or document | not found, imported PDF page |

`scan.page.set_look` and `scan.page.set_look_all` accept the shadow-free look.

## 7. Data (proposal, human-locked)

Page (migration 0004) already holds corners, look and rotation. Undo of a delete needs a page to exist in a "deleted, undoable" state until the document is closed or the app ends; the owner decides between a state field on Page and removal with a pending-delete entity. Undo history itself is not stored.

For M2, Page needs a page-size preset or none, and two pages made by splitting facing pages refer to the same original file with their own corners; the stored original lives while either page references it (MVP section 7).

## 8. Acceptance checks

1. Nudging a corner by N small steps in one direction and N in the opposite returns it to the start.
2. A corner dragged beyond the image edge ends on the edge.
3. With invalid corners the page cannot be confirmed, and the stored corners are unchanged.
4. Rendering look A, then B, then A gives an image equal to rendering A directly (MVP acceptance 14).
5. Four quarter turns equal no turn (MVP acceptance 13).
6. After any reorder by a permutation, each page has the same corners, look, rotation and text as before.
7. Delete then undo gives a document equal to the one before the delete.
8. Applying a look to all pages and cancelling halfway leaves the rest with their previous look.
9. Each corner is reachable by keyboard focus in the order top left, top right, bottom right, bottom left.
10. On a synthetic page with a strong shadow gradient, the shadow-free look reduces the variation of background brightness, and the background's hue stays within a small distance of the unshadowed paper's hue.
11. Splitting a synthetic two-page spread at the middle gives two pages whose content matches the left and right halves, and undoing the split gives the original page back.
12. A page with the A4 preset has the A4 aspect ratio within rounding, and an ID-1 page has the ID-1 aspect ratio.

## 9. Open questions for the owner

1. Should "apply look to all pages" also be offered at capture time, as a default look for new pages? Proposed: yes, as a capture setting remembered between sessions.

## 10. Sources

| Source | Used for | Date |
| --- | --- | --- |
| Owner-approved plan "Brick apps plan", section A | Scope: corner nudges, looks, rotate, reorder, undo | 2026-12-08 |
| WCAG 2.2, success criteria 2.1.1 (keyboard), 2.5.7 (dragging movements), 2.5.8 (target size) | Alternatives to dragging, focus order, target size | 2026-12-08 |
| Apple and Android accessibility documentation on adjustable controls | Nudging by screen reader actions | 2026-12-08 |
| General knowledge of projective geometry from textbooks | Convexity and area conditions | 2026-12-08 |
| Owner-approved feature review of public store listings, help pages and published reviews | Shadow-free look, facing pages, page-size presets, the 1.1 list | 2026-12-09 |
| ISO 216, ANSI/ASME Y14.1 and ISO/IEC 7810, public summaries | Page-size presets | 2026-12-09 |

No competitor application, binary, bundle, source code or screenshot was used.
