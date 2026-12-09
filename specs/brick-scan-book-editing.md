# Brick Scan book, area E: page editing and retouch — behavioural specification

Status: draft for owner review. One chapter of the BrickScan spec book (areas L, C, E, D, X). Builds on `brick-scan-page-editing.md` (EW1 to EW4, PB1 to PB7) and `brick-scan-retouch.md` (XW1 to XW3, XB1 to XB5), and agrees with `brick-scan-mvp.md` and `brick-scan-capture.md`. Where this chapter and those specs overlap, they win on decisions, limits, milestones and command names; this chapter adds screens, controls, states and proposals marked "new in book". Written with the `brick-clean-room-spec` skill. Behaviour only: no code, no algorithm taken from another implementation, no wording, artwork, preset names or numbers from another product. No competitor app was operated, unpacked or inspected; public help pages, store listings and reviews were read as a user would read them.

MUST, SHOULD and MAY are used as in RFC 2119. Behaviour ids in this chapter are EBB1 and onward. Screen ids are E1 to E11 from the book's screen map; references to other areas use their ids (C4 capture tray, D1 document view, X1 export sheet and so on).

## 1. Scope

In scope:

- E1 Corner editor: drag handles, edge midpoints, the magnifier, reset to detected, full page, screen reader and keyboard nudges (PB1).
- E2 Review studio: the page carousel shown after capture and when editing a document's pages: looks, rotate, crop, retake, delete with undo, add page, done.
- E3 Looks picker (B4, PB2), including apply to all pages.
- E4 Page grid and reorder (EW3, PB4), multi-select, move, delete.
- E5 Eraser (XW1, XB1), version 1.1.
- E6 Pen, highlighter and notes (XW3, XB3), version 1.1.
- E7 Curved page flattening (XW2, XB2), version 1.1.
- E8 Facing-pages split (PB6), M2.
- E9 Page size preset (PB7), M2.
- E10 Discard changes confirmation.
- Undo and redo across these screens (EW4, PB5).

Out of scope: the camera, capture tray and book capture guide (area C: C3, C4, C6), the document view and page viewer (area D: D1, D2), export, signatures, redaction and stamps (area X), recognition (text spec). Also out, by existing decisions: editing the text of a page, shapes and arrows, handwriting recognition, any trained model for the eraser or flattening (retouch principle 6), any network use, any purchase or locked state (MVP B11).

## 2. Principles

1. Non-destructive. Every edit is stored as a change on the page and computed from the original capture (MVP principle 5, retouch principle 1). Nothing here re-encodes an original.
2. Order of application on a scanned page is fixed by retouch principle 2: corners, flattening, eraser, look, rotation, then markings on top. Page-size preset (PB7) acts at the straightening step.
3. Every edit is a command on the Command Bus and is undoable while the document or capture session is open (PB5).
4. Every edit is reachable without fine touch: screen reader actions, keyboard, and on-screen buttons that replace each drag (WCAG 2.5.7).
5. Offline always. No screen in this area reads the network, and none shows a network error.
6. Imported PDF pages accept rotate, reorder, delete and markings only. Corners, looks, eraser, flattening, split and size preset are not offered on them; the control is absent, not disabled, and the page shows in words why fewer tools are listed.
7. Clean room: behaviours here come from public user-facing descriptions, platform guidance and our own judgement, described in our own words.

## 3. Jobs

- EJ1. When a page's edges were found wrong, I want to put the corners exactly where the paper is, so that the page comes out straight (EW1).
- EJ2. When I have just taken several pages, I want to check each one, fix it, and save the lot in one go, so that I do not have to open each page later.
- EJ3. When a page has shadows or grey paper, I want to pick how it should look, for this page or for all of them (EW2).
- EJ4. When pages are in the wrong order, sideways, blurred or unwanted, I want to move, rotate, retake or remove them without starting over (EW3).
- EJ5. When I make a mistake, I want to undo it, and when I leave by accident, I want to be asked before work is lost (EW4).
- EJ6. When fingers, stains or clips show on a page, I want them gone (XW1).
- EJ7. When I scan a book, I want curved lines straight and the two facing pages as separate pages (XW2, PB6).
- EJ8. When I study a page, I want to highlight, draw and leave notes on it (XW3).
- EJ9. When I scan a card, passport or standard sheet, I want the page to have that real size (PB7).

## 4. Screens and controls

Conventions for every table: "Start edge" and "end edge" follow reading direction, so they swap in right-to-left layouts. Every control has a touch target of at least 48 logical pixels (PB1.7). Haptic feedback is given only when the user's system settings allow it. "Back" means the hardware or system back action on Android and the system back gesture or navigation-bar back button on iOS; both behave the same.

### E1. Corner editor

Purpose: place a scanned page's four corners on the paper's real corners (EW1, PB1).

Reached from: E2 crop control; E2 badge "edges not found"; D2 corners button and the D1 page menu (area D) on a scanned page. Left by: confirm (returns to where it came from, page straightened again), cancel or back (E10 if anything changed).

Layout: a top bar with cancel at the start edge, a title naming the page position ("page 3 of 7" in our wording), and confirm at the end edge. The main surface shows the whole original capture, fitted, with a translucent shade outside the four corners, the quadrilateral outline, four corner handles and four edge-midpoint handles. A bottom bar holds reset to detected, full page, rotate left and rotate right. While a handle is dragged, a round magnifier shows the area under the finger at higher zoom with a crosshair on the exact corner point, placed on the far side of the finger (EBB1.3). When corners are invalid, a line of text above the bottom bar says why.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| E1.1 | Corner handle (each of four) | Main surface, at each corner | drag | — | Corner follows the finger; outline and shade follow; magnifier appears; corner stops at the image edge (PB1.1). Nothing saved until confirm. Undoable inside the editor | enabled; active while dragged; invalid outline styled with a pattern as well as colour | Adjustable element "top left corner" etc. in clockwise order (PB1.3); non-gesture alternative E1.3 and E1.4 |
| E1.2 | Corner handle | Main surface | tap | — | Selects that corner for nudging with E1.15 (new in book); a ring marks it | selected / not | Same element; selection announced |
| E1.3 | Corner handle | Main surface | screen reader adjust (swipe up or down, or increment/decrement actions) | Screen reader on | Corner moves one small step; custom actions offer up, down, left, right, small and large steps; new position announced as percentages (PB1.4) | — | Adjustable role |
| E1.4 | Corner handle | Main surface | keyboard Tab and arrow keys, modifier plus arrow | Hardware keyboard | Tab moves focus clockwise between corners then to bar controls; arrows nudge small step, with modifier large step (PB1.5) | focus ring | Focus order top left, top right, bottom right, bottom left |
| E1.5 | Edge-midpoint handle (each of four) | Main surface, middle of each edge | drag | — | Drags the edge: its two corners move together along the drag direction, each stopping at the image edge (EW1.3); magnifier shows the midpoint | enabled | Adjustable element "top edge" etc.; nudges move both corners; non-gesture alternative via corner nudges |
| E1.6 | Magnifier | Floats beside the finger | none | Only during a drag | Enlarged view of the area under the finger with a crosshair; moves to the opposite side when the finger nears a screen edge | visible while dragging | Hidden from screen reader; position announced instead |
| E1.7 | Main surface (outside handles) | Main surface | pinch | — | Zooms the image around the pinch, up to a limit that still shows whole pixels; handles keep their touch size | — | Alternative: E1.3 and E1.4 need no zoom |
| E1.8 | Main surface | Main surface | two-finger drag | Zoomed in | Pans the image | — | — |
| E1.9 | Main surface | Main surface | double tap | — | Toggles between fitted and zoomed in at the tapped point | — | Screen reader: no-op; zoom not needed |
| E1.10 | Reset to detected | Bottom bar | tap | Detection found corners for this capture | Corners jump back to the detected ones; undoable inside the editor (PB1.8) | disabled with reason "no edges were found" when detection returned none; disabled when corners already equal detected | Button "reset to found edges" |
| E1.11 | Full page | Bottom bar | tap | — | Corners move to the four image corners (PB1.8) | disabled when already full | Button "use whole picture" |
| E1.12 | Rotate left / rotate right | Bottom bar | tap | — | Page preview turns a quarter turn; stored on confirm as a rotation (PB3), corners keep their meaning on the original | enabled | Buttons "turn left", "turn right" |
| E1.13 | Confirm | Top bar end | tap | Corners valid (PB1.2) | Editor closes; page is straightened again from the original with the new corners and its look re-rendered (EW1.5); a progress mark shows on the page until ready. One undoable edit is added to the session or document history | disabled while invalid, with reason text E1.16 | Button "done"; disabled state announced with reason |
| E1.14 | Cancel | Top bar start | tap | — | If nothing changed, closes. Otherwise E10 | enabled | Button "cancel" |
| E1.15 | Nudge pad | Appears under the image when a corner is selected (E1.2) | tap (up, down, left, right), long press repeats | A corner selected | Moves the selected corner one small step per tap, repeating while held (new in book: a non-gesture alternative for touch users) | hidden until selection | Four buttons "move up" etc. |
| E1.16 | Invalid reason line | Above bottom bar | none | Corners not convex or too small (B3.4) | Plain text says what is wrong: "corners cross" or "area too small" in our wording | shown / hidden | Live region, announced once on change |
| E1.17 | Undo / redo inside editor | Top bar, beside the title | tap | A corner change exists | Steps back or forward through corner moves made since the editor opened | disabled when nothing to undo or redo | Buttons "undo", "redo" |
| E1.18 | Back | System | hardware back or back gesture | — | As E1.14 | — | — |
| E1.19 | Edge swipe from start edge | System (iOS) | edge swipe | — | Disabled while a handle is under the finger near the edge; otherwise as E1.14 | — | — |
| E1.20 | Keyboard enter | Hardware keyboard | keyboard enter | Focus on confirm or a corner | Same as E1.13 | — | — |
| E1.21 | Device rotation | — | rotate device | — | Image refits; corners keep their positions on the image; any drag in progress ends where the finger lifted | — | Focus stays on the same element |
| E1.22 | Backgrounding | — | app leaves foreground | — | Unconfirmed corners are kept in memory for the run; on return the editor shows them. If the system ends the app, the editor's unconfirmed changes are lost and the page keeps its last confirmed corners | — | — |
| E1.23 | Low storage | — | confirm with storage full | — | The new rendering cannot be written: a message says storage is full; stored corners stay as before; the editor stays open with the user's corners | error | Message announced |

States:

- First use: a one-line hint above the bottom bar says the handles can be dragged and that a magnifier helps; shown until the user has moved a corner once (UI preference).
- No detection: corners start at the default inset (B2.4); reset to detected is disabled with its reason.
- One page / many pages: the editor always shows one page; with many pages, the title gives its position. Moving to another page is done in E2, not here.
- Loading: while the original decodes, the surface shows a neutral placeholder and handles are absent; confirm is disabled.
- Failed: original cannot be read (damaged) — message says the picture could not be read, offers retake (in a session) or delete; no handles shown.
- Offline: identical; no network message.
- Permission denied: not relevant here.
- Largest text: bar labels wrap to two lines or move into an overflow list; the reason line wraps; handles keep their size; nothing that carries meaning is cut.
- Dark theme: shade outside the page is darker in light and dark themes alike; handles keep a contrasting ring in both.
- Right-to-left: bars mirror; corner labels keep their physical names (top left stays top left of the image); focus order stays clockwise from top left.
- Interrupted: a confirm interrupted by the app ending leaves either the old or the new corners stored, never a mix (B12.5).

### E2. Review studio

Purpose: the place to check and fix pages right after capture (session mode), and to edit the pages of an existing document one by one (document mode). It is a page carousel with a toolbar.

Reached from: C4 capture tray "done" (session mode, opens on the last captured page); C4 tap on a thumbnail (session mode, opens on that page); import of images (W2 step 2, session mode); D1 or D2 edit action (document mode, opens on the current page). Left by: save (session mode: creates the document, CW2.6, then D1; document mode: returns to D1, edits already saved), back or close (session mode: E10 session variant; document mode: returns, nothing to discard because every edit here is already a stored, undoable command), add page (to C3 or C8 and back).

Layout: top bar with close at the start edge, the page position in the middle, undo and redo, and save at the end edge. The main surface shows the current page in its current look and rotation, filling the space, with neighbouring pages peeking at the sides. Below it, a strip of page thumbnails with the current one marked. Below that, a toolbar: crop, looks, rotate, retake (session mode only), delete, more. The more list holds: page grid (E4), size preset (E9), split facing pages (E8), and in version 1.1 erase (E5), mark up (E6), flatten (E7). A floating add-page control sits at the end of the thumbnail strip. Small badges on a page show its state: "edges not found", "rendering", "flattened", "has markings".

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| E2.1 | Page carousel | Main surface | swipe left / right | More than one page | Next or previous page slides in; position title and strip marker update | — | Screen reader: "next page" and "previous page" actions; page announced as "page 3 of 7, cleaned colour" |
| E2.2 | Page carousel | Main surface | pinch, double tap | — | Zooms the page to check sharpness; swipe pans while zoomed; carousel swipe only at the zoomed page's edge | — | Not needed for any edit |
| E2.3 | Page carousel | Main surface | long press | — | Opens E4 page grid with this page selected (new in book) | — | Alternative: more → page grid |
| E2.4 | Edges-not-found badge | On the page | tap | Detection found nothing | Opens E1 for this page | shown only then | Button "edges not found, adjust" |
| E2.5 | Thumbnail strip item | Below the page | tap | — | Jumps to that page | current marked by a frame and a check mark, not only colour | Button "page N"; selected state announced |
| E2.6 | Thumbnail strip item | Below the page | long press then drag | More than one page | Lifts the thumbnail; others make room; dropping moves the page (PB4); light haptic on lift and drop; one undoable edit | — | Alternative: E4 move earlier/later; screen reader custom actions "move earlier", "move later" on each thumbnail |
| E2.7 | Thumbnail strip | Below the page | swipe left / right | Many pages | Scrolls the strip | — | — |
| E2.8 | Add page | End of strip | tap | Below the 200-page limit (B10.2) | Opens a small choice: camera (C3, session continues, new pages appended at the end) or import (C8). On return, E2 opens on the first new page | disabled at the limit with the reason shown | Button "add page" |
| E2.9 | Crop | Toolbar | tap | Scanned page | Opens a choice of two crops: corners (E1, straightens the page) or trim (E11, a free rectangle on the straightened page). The last one used is offered first | absent on imported PDF pages | Button "crop", with the two choices also as screen-reader actions |
| E2.10 | Looks | Toolbar | tap | Scanned page | Opens E3 as a sheet over the lower part, page stays visible | absent on imported PDF pages | Button "look", with the current look's name as its value |
| E2.11 | Rotate | Toolbar | tap | — | Page turns a quarter turn clockwise at once (PB3); one undoable edit | enabled | Button "turn right" |
| E2.12 | Rotate | Toolbar | long press | — | Offers turn left and turn right (new in book) | — | Both offered as screen reader custom actions on E2.11 |
| E2.13 | Retake | Toolbar | tap | Session mode, scanned page | Opens C3 in retake mode for this page; the new capture replaces the page in place (CW2.5), keeping its position, look choice and rotation; corners are detected again on the new capture | absent in document mode (proposal, see open question 4) | Button "retake page" |
| E2.14 | Delete | Toolbar | tap | More than one page | Session mode: page removed at once, carousel moves to the next page, an undo bar appears (EBB4). Document mode: confirmation as EW3.4 for one page, then removed; undo bar appears | One page left: in session mode, shows E10 session variant; in document mode disabled with reason "a document needs at least one page; delete the document instead" | Button "delete page" |
| E2.15 | Undo bar | Bottom, above toolbar | tap undo | After a delete | Page returns at its position with corners, look, rotation and markings (EW4.2); bar disappears after a while or on the next edit, but undo in the top bar still works | — | Live region "page deleted"; undo button reachable by screen reader focus; stays until focus leaves when a screen reader is on |
| E2.16 | Undo | Top bar | tap | History not empty | Reverses the last edit of any kind (EW4.1); the carousel moves to the page affected and a short line says what was undone | disabled when empty | Button "undo"; result announced |
| E2.17 | Redo | Top bar | tap | Something undone, no new edit since | Reapplies it (EW4.4) | disabled otherwise | Button "redo" |
| E2.18 | More | Toolbar | tap | — | Opens a list: page grid, size preset, split facing pages, and in 1.1 erase, mark up, flatten. Items not offered for this page are absent; a line explains when tools are fewer because the page is from a PDF | — | Menu |
| E2.19 | Save | Top bar end | tap | At least one page | Session mode: creates one document from the pages in strip order (CW2.6) with the default title (B14), then opens D1 and starts recognition (W1.8). Document mode: returns to D1 | disabled while any page has no rendering yet only if the platform cannot save without it (proposal: never disabled; renders finish after save) | Button "save" in session mode, "done" in document mode |
| E2.20 | Close | Top bar start | tap | — | Session mode: E10 session variant (discard pages, keep as document, or keep editing, CW2.7). Document mode: returns to D1 | — | Button "close" |
| E2.21 | Back | System | hardware back or back gesture | — | Same as E2.20 | — | — |
| E2.22 | Edge swipe | System (iOS) | edge swipe from start edge | — | Same as E2.20; the carousel never takes this gesture | — | — |
| E2.23 | Keyboard | Hardware keyboard | arrow left/right, enter, delete key, undo and redo shortcuts | — | Arrows change page; enter activates the focused control; delete key acts as E2.14; platform undo and redo shortcuts act as E2.16 and E2.17 | — | All toolbar items reachable by Tab |
| E2.24 | Rendering badge | On the page | none | A look is rendering | Previous rendering stays visible with a progress mark (EW2.2) | — | Announced "rendering" once |
| E2.25 | Device rotation | — | rotate device | — | Layout changes: in landscape the toolbar moves to the end edge and the strip to the bottom; current page, zoom reset to fitted, history kept | — | Focus stays on the same control |
| E2.26 | Backgrounding | — | app leaves foreground | — | Session pages are already stored (CW3.2); on return within the run the studio shows the same page. If the system ended the app, the next launch offers resume, keep or discard (CW3.4); resume opens E2 on the first page | — | — |
| E2.27 | Low storage | — | any edit or save with storage full | — | The edit fails with a plain message; the page and history stay as before the attempt; save in session mode keeps the pages pending | error | Message announced |
| E2.28 | Interrupted render | — | app ends during a look or corner render | — | At next open the page shows its last complete rendering and renders again on demand (B12.5) | — | — |

States:

- Empty: cannot occur; with no pages the studio is not shown (session discarded or document opened instead).
- One page: no carousel swipe, strip hidden, delete behaves as in E2.14 last-page row; rotate, looks, crop and save still available.
- Many pages: strip scrolls; position title always visible; at the 200-page limit, add page disabled with reason.
- Loading: thumbnails show placeholders until their renderings exist; a page whose rendering is not ready shows the straightened preview at screen size (PB2.2).
- Failed: a page whose original cannot be read shows a "picture could not be read" panel with retake (session) and delete; render failure shows "could not show this look" with retry; neither blocks other pages.
- Offline: identical; no network message.
- Permission denied: retake and add page from camera, when camera permission is denied, lead to C2 (area C); import remains.
- Largest text: toolbar labels drop below icons and wrap; if they do not fit, the toolbar scrolls sideways with a visible scroll hint; the position title wraps; the undo bar text wraps to two lines; nothing that carries meaning is cut.
- Dark theme: page images are shown as they are (never inverted); chrome follows the theme.
- Right-to-left: the carousel order follows reading direction (the next page comes from the start edge in right-to-left); the strip mirrors; page numbers are unchanged.
- Rotation, backgrounding, low storage, interruption: rows E2.25 to E2.28.

### E3. Looks picker

Purpose: choose how a page looks (EW2, B4, PB2).

Reached from: E2 looks control (sheet over E2); the D1 page menu and D2 look button, as a sheet over that screen (book index section 6). Left by: tapping outside, a close control, back, or swipe down; the choice is already applied.

Layout: a sheet with a row of five previews of the current page, each labelled: original, shadow-free, cleaned colour, greyscale, black and white. The current one has a frame and a check mark. Under the row, two sliders, brightness and contrast, each with a reset (owner decision 2026-12-09, EBB10). Below, a switch "use this look for every page" and, in session mode, a note that new pages in this session will use it too.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| E3.1 | Look preview (each of five) | Sheet row | tap | Scanned page | Look applied to the current page; page above shows it when ready, previous rendering with progress until then (EW2.2); one undoable edit | selected (frame and check mark); rendering (spinner on the preview) | Radio button with the look's name; selected state announced |
| E3.2 | Look row | Sheet | swipe left / right | Narrow screen | Scrolls the row | — | All previews reachable by focus |
| E3.3 | Apply to every page | Sheet, below row | tap | More than one page | Applies the selected look to every page in order with progress and a cancel control (PB2.5); cancelled pages keep their look; one undoable edit for the whole run | disabled with one page; shows progress "4 of 12" while running | Button "use for every page"; progress announced at intervals, not every page |
| E3.4 | Cancel apply-all | Sheet, in place of E3.3 while running | tap | Running | Stops after the current page; finished pages keep the new look (B12.3) | — | Button "stop" |
| E3.10 | Brightness slider | Sheet, under the looks | drag | Scanned page | The page above lightens or darkens as the thumb moves, on top of the chosen look; releasing records one undoable edit (EBB10) | middle position means unchanged; disabled while apply-all runs | Adjustable "brightness", value in words (darker, unchanged, lighter) with steps; increase and decrease actions |
| E3.11 | Contrast slider | Sheet, under brightness | drag | Scanned page | As E3.10 for contrast | as E3.10 | Adjustable "contrast" |
| E3.12 | Slider | Sheet | double tap | — | Returns that slider to unchanged; one undoable edit | — | Button "reset brightness" / "reset contrast" beside each slider |
| E3.13 | Apply to every page | Sheet | tap | More than one page | With the switch on, the look and both adjustments apply to every page as E3.3 | — | — |
| E3.5 | Close | Sheet top | tap, swipe down, back | — | Sheet closes | — | Button "close" |
| E3.6 | Previews | Sheet row | none | — | Previews are small renderings of the current page, made at screen size; they appear one by one | loading placeholder | Hidden images; the radio label carries meaning |
| E3.7 | Keyboard | — | arrow keys, enter | — | Arrows move between looks; enter selects | — | — |
| E3.8 | Rotation and backgrounding | — | — | — | Sheet stays open on rotation. Apply-all keeps running in the background while the app is in the foreground of another screen; if the app is ended it stops and finished pages keep the new look | — | — |
| E3.9 | Low storage | — | select with storage full | — | Message says storage is full; the page keeps its previous look | error | Announced |

States: first use as normal; one page hides E3.3; loading previews show placeholders; failed rendering of one look shows "could not make this look" on that preview with retry; offline identical; largest text wraps look names under previews to two lines and the row scrolls; dark theme shows previews unchanged; right-to-left reverses the row order; imported PDF page never reaches E3.

### E4. Page grid and reorder

Purpose: see every page of a session or document at once, put them in order, and remove or move several (EW3, PB4).

Reached from: E2 more → page grid; E2 long press on a page; D1 "arrange pages" (area D). Left by: done or back (changes are already applied as undoable edits).

Layout: top bar with back, the page count, undo, redo and select. A grid of thumbnails, each with its position number below. In selection mode a bottom bar offers move earlier, move later, move to position, rotate, delete; the top bar shows the number selected and select all.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| E4.1 | Thumbnail | Grid | tap | Not in selection mode | Opens E2 on that page | — | Button "page N" with look name |
| E4.2 | Thumbnail | Grid | long press then drag | More than one page | Lifts the page; others shift to show the drop place; the grid scrolls when dragged near its top or bottom; drop applies the move (PB4.1); light haptic on lift and drop; one undoable edit | lifted | Alternative E4.8 to E4.10 and custom actions "move earlier", "move later", "move to position" |
| E4.3 | Thumbnail | Grid | long press then release without moving | — | Enters selection mode with this page selected | — | Same as select button |
| E4.4 | Thumbnail | Grid | tap | Selection mode | Toggles its selection; a check mark shows | selected / not | Checkbox role |
| E4.5 | Thumbnail, selected group | Grid | long press then drag | Several selected | Lifts all selected pages as a stack; drop inserts them together in their relative order (EW3.3) | — | Alternative: move to position |
| E4.6 | Select | Top bar | tap | — | Enters or leaves selection mode | — | Button "select pages" |
| E4.7 | Select all | Top bar | tap | Selection mode | Selects every page, or clears when all selected | — | Button "select all" / "clear selection" |
| E4.8 | Move earlier | Bottom bar | tap | Selection does not start at position 1 | Selected pages move one place towards the start | disabled at the start | Button |
| E4.9 | Move later | Bottom bar | tap | Selection does not end at the last position | Selected pages move one place towards the end | disabled at the end | Button |
| E4.10 | Move to position | Bottom bar | tap | — | A number field opens; the user types a position; enter or confirm moves the selection there | field rejects numbers outside 1 to page count with a reason | Text field "new position, 1 to N"; keyboard enter confirms |
| E4.11 | Rotate selected | Bottom bar | tap | — | Every selected page turns a quarter turn clockwise; one edit that undo reverses in one step (owner decision 2026-12-09) | — | Button |
| E4.15 | Rotate selected | Bottom bar | long press | — | Offers turn left, turn right and half turn for every selected page | — | the same three as screen-reader actions |
| E4.12 | Delete selected | Bottom bar | tap | At least one selected and not all pages | Confirmation saying how many pages will be removed (EW3.4); then removed and an undo bar appears | disabled with reason when every page is selected: "delete the document instead" in document mode; in session mode it opens E10 session variant | Button "delete N pages" |
| E4.13 | Undo / redo | Top bar | tap | — | As E2.16 and E2.17 | — | — |
| E4.14 | Back | Top bar and system | tap, hardware back, edge swipe | — | Leaves selection mode first if in it; otherwise returns to where it came from | — | — |
| E4.15 | Grid | Main surface | swipe up / down | Many pages | Scrolls | — | — |
| E4.16 | Grid | Main surface | pinch | — | Changes thumbnail size between a few column counts (new in book) | — | Alternative: none needed; size is cosmetic |
| E4.17 | Keyboard | — | arrows, space, enter, modifier plus arrows | — | Arrows move focus; space toggles selection; enter opens; modifier plus arrow moves the focused or selected pages | — | — |
| E4.18 | Rotation | — | rotate device | — | Column count changes; selection and scroll position kept | — | — |
| E4.19 | Backgrounding and interruption | — | — | — | Each move or delete is stored when dropped, so nothing is lost; a drag in progress is cancelled | — | — |
| E4.20 | Low storage | — | — | — | Moves and deletes need no new image; they still work when storage is full; a failure to write the order shows a message and the grid snaps back | error | Announced |

States: one page shows a single thumbnail with move and delete disabled; many pages scroll with virtualised loading; loading thumbnails show the page number on a placeholder; failed thumbnail shows a broken-picture mark with the page number and still moves; offline identical; largest text wraps position numbers and bottom bar labels, bottom bar scrolls if needed; dark theme normal; right-to-left fills the grid from the start edge on the right, and "earlier" means towards position 1 in both directions; imported PDF pages behave the same (PB4.4).

### E5. Eraser (version 1.1)

Purpose: remove fingers, clips, stains and marks from a scanned page (XW1, XB1).

Reached from: E2 more → erase; the D1 page menu and D2 (area D). Left by: confirm, cancel or back (E10 if changed).

Layout: top bar with cancel, title, undo, redo, confirm. Main surface shows the page in its current look with the mask in a translucent tint. A bottom bar has: paint, unpaint, brush size slider, find fingers, rectangle, before and after. A line of small text says that erased content stays in the original capture and points to redaction for permanent hiding (XB1.6).

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| E5.1 | Page surface | Main surface | drag (one finger) | Paint selected | Paints mask along the finger at the brush size; a ring shows the brush under the finger and a magnifier as in E1.6 when the brush is smaller than the finger | — | Alternative E5.9 |
| E5.2 | Page surface | Main surface | drag | Unpaint selected | Removes mask along the finger | — | — |
| E5.3 | Page surface | Main surface | pinch, two-finger drag | — | Zooms and pans; never paints | — | — |
| E5.4 | Paint / unpaint | Bottom bar | tap | — | Switches mode; current mode framed and checked | selected | Radio buttons |
| E5.5 | Brush size | Bottom bar | drag slider | — | Changes brush size; a sample circle shows the size over the page centre while dragging | — | Slider with value in words "small", "medium", "large" plus position; screen reader adjust steps |
| E5.6 | Apply preview | Bottom bar | tap | Mask not empty | Fills the masked area from surrounding paper (XB1.3) and shows the result; mask hidden | disabled with empty mask; refused with reason when mask covers more than half the page (XB1.4) | Button "preview erase" |
| E5.7 | Before and after | Bottom bar | press and hold | Preview shown | Shows the page without the erase while held | — | Toggle button for screen reader and keyboard users |
| E5.8 | Find fingers | Bottom bar | tap | Scanned page | Proposes a mask over skin-coloured areas touching the page edge (XW1.7), shown for review; never applied alone. If nothing found, a line says so | running spinner; disabled while running | Button "find fingers"; result announced |
| E5.9 | Rectangle | Bottom bar | tap | — | Places a rectangle mask in the page centre that can be moved and resized by drag, and by screen reader and keyboard nudges (XB5.3) | — | Adjustable elements "rectangle position", "rectangle width", "rectangle height" |
| E5.10 | Undo / redo | Top bar | tap | Strokes exist | Removes or restores the last stroke | disabled when empty | Buttons |
| E5.11 | Clear all | Bottom bar overflow | tap | Earlier strokes exist | Removes all strokes, showing the page without erase; undoable inside the tool | — | Button "clear erasing" |
| E5.12 | Confirm | Top bar | tap | Mask valid | Stores strokes (`scan.retouch.set_erase`); the page shows the erased result in every look; recognition queued again (XB1.7); one undoable edit | disabled while mask too large, with reason | Button "done" |
| E5.13 | Cancel / back / edge swipe | Top bar, system | tap, hardware back, edge swipe | — | If unchanged, closes; otherwise E10 | — | — |
| E5.14 | Keyboard | — | enter, undo shortcut | — | Enter confirms; shortcut undoes a stroke | — | — |
| E5.15 | Rotation | — | rotate device | — | Page refits; strokes keep their page positions | — | — |
| E5.16 | Backgrounding | — | — | — | Unconfirmed strokes kept for the run; lost if the system ends the app; confirmed strokes are stored | — | — |
| E5.17 | Low storage | — | confirm with storage full | — | Message; strokes not stored; the tool stays open | error | — |
| E5.18 | Corners changed later | — | reopen after E1 change | Strokes exist | A line says earlier strokes may need adjusting (XB1.5) | — | Announced |

States: first use shows a hint to paint over what to remove; empty mask disables preview and confirm; reopening shows earlier strokes (XW1.6); loading shows the page placeholder; failed fill shows "could not erase here" and keeps the mask; offline identical; largest text wraps bar labels and the note, bar scrolls; dark theme keeps the mask tint visible with a pattern edge; right-to-left mirrors bars only; imported PDF page never reaches E5.

### E6. Pen, highlighter and notes (version 1.1)

Purpose: mark up any page, scanned or imported (XW3, XB3).

Reached from: E2 more → mark up; the D1 page menu and D2 mark up (area D). Left by: done (markings saved, XW3.6), back (same: markings are saved per stroke, so there is nothing to discard and E10 is not shown).

Layout: top bar with done, undo, redo, show or hide markings, and list of markings. Main surface shows the page. A tool bar has highlighter, pen, note, marking eraser and select; when pen or highlighter is chosen, a second row shows colour swatches (each with a name) and three widths.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| E6.1 | Page surface | Main surface | drag | Pen | Draws an ink stroke; stored on lift (`scan.markup.add`) | — | Alternative: none for freehand drawing; screen reader users use E6.12 |
| E6.2 | Page surface | Main surface | drag | Highlighter | Draws a translucent stroke under-the-ink in appearance (XW3.3) | — | Alternative E6.3 |
| E6.3 | Page surface | Main surface | tap on a recognised line | Highlighter, text recognised | Highlights that line exactly (XW3.3) | — | Screen reader custom action on each line "highlight line" |
| E6.4 | Page surface | Main surface | tap | Note tool | Drops a note pin and opens its text field with the keyboard | — | Alternative E6.12 |
| E6.5 | Note pin | Main surface | tap | — | Opens the note to read, edit or delete | — | Button "note: first words" (XB5.1) |
| E6.6 | Note text field | Note card | type, keyboard enter | — | Text saved as typed, up to 2,000 characters (XB3.2); a counter appears near the limit; enter adds a new line, done closes | error at the limit, text beyond refused with a reason | Text field "note text" |
| E6.7 | Page surface | Main surface | tap on a marking | Marking eraser | Removes that whole marking; undoable | — | Delete is also in E6.12 |
| E6.8 | Marking | Main surface | tap, then drag | Select tool | Selects a marking with handles; drag moves it; a delete control appears | selected | Adjustable element; nudge with arrows |
| E6.9 | Page surface | Main surface | pinch, two-finger drag | — | Zoom and pan; never draws | — | — |
| E6.10 | Colour swatch | Second row | tap | Pen or highlighter | Selects colour; framed and checked | selected | Radio button with colour name (XB3.5) |
| E6.11 | Width | Second row | tap | Pen or highlighter | Selects thin, medium or thick | selected | Radio buttons |
| E6.12 | Markings list | Top bar | tap | — | A sheet lists markings in drawing order by kind, colour name and note words; each can be edited, nudged or deleted; "add note at page centre" and "add note at line" actions (XB5.2) | empty state "no markings yet" | List |
| E6.13 | Show or hide markings | Top bar | tap | Markings exist | Hides all markings without deleting them (XW3.5) | on / off | Toggle |
| E6.14 | Undo / redo | Top bar | tap | — | Per marking change | — | Buttons |
| E6.15 | Done, back, edge swipe | Top bar, system | tap, hardware back, edge swipe | — | Closes; markings already stored | — | — |
| E6.16 | Marking limit | — | add beyond 500 | — | Refused with reason (XB3.6) | error | Announced |
| E6.17 | Rotation | — | rotate device | — | Page refits; markings follow the page | — | — |
| E6.18 | Backgrounding | — | — | — | Each finished stroke is stored, so only a stroke in progress is lost | — | — |
| E6.19 | Low storage | — | — | — | Stroke not stored; message; the stroke disappears | error | Announced |

States: first use hint; empty page shows nothing extra; many markings remain responsive up to the limit; loading placeholder; failed store shown per stroke; offline identical; largest text: tool labels wrap and the bar scrolls, note card text scrolls inside the card; dark theme shows colours as stored tokens with a contrasting outline on pins; right-to-left mirrors bars and the note card text direction follows the text typed; imported PDF pages allowed.

### E7. Curved page flattening (version 1.1)

Purpose: make bent book lines straight (XW2, XB2).

Reached from: E2 more → flatten; the C6 book guide may set it on for its captures (area C). Left by: confirm, cancel, back (E10 when a result was computed and not confirmed).

Layout: top bar with cancel and confirm; main surface with the page; a toggle between current and flattened; a progress area; when a document has several pages, a "flatten every page" action.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| E7.1 | Flattened preview | Main surface | none | Computing done | Shows the flattened page | progress while computing, cancellable | Image described as "flattened preview" |
| E7.2 | Compare toggle | Below surface | tap | Preview ready | Switches between current and flattened | selected side marked | Toggle "show flattened" |
| E7.3 | Cancel computing | Progress area | tap | Computing | Stops; page unchanged | — | Button "stop" |
| E7.4 | Confirm | Top bar | tap | Preview ready | Turns flattening on for the page; recognition queued again (XB2.9); one undoable edit | disabled while computing or refused | Button "done" |
| E7.5 | Refusal message | Progress area | none | Not confident (XB2.4) | Says this page cannot be flattened and why in plain words; confirm disabled | error | Live region |
| E7.6 | Turn off flattening | Bottom | tap | Page already flattened | Returns the page to its straightened form; undoable (XW2.4) | — | Button "turn flattening off" |
| E7.7 | Flatten every page | Bottom | tap | More than one scanned page | Runs on every page with progress and cancel; at the end lists pages that could not be flattened (XW2.5) | progress "3 of 9" | Button; progress announced at intervals |
| E7.8 | Cancel, back, edge swipe | — | tap, hardware back, edge swipe | — | Closes; E10 if a preview was computed | — | — |
| E7.9 | Page surface | Main surface | pinch, double tap | — | Zoom to inspect lines | — | — |
| E7.10 | Rotation, backgrounding, interruption | — | — | — | Rotation refits. Computing continues while the app stays alive; if ended, nothing changes and the page is as before (B12.5) | — | — |
| E7.11 | Low storage | — | confirm | — | Message; flattening not stored | error | — |

States: first use explains that flattening works best on pages with lines of text; loading shows progress; failed is E7.5; offline identical; largest text wraps the message and labels; dark theme normal; right-to-left mirrors bars; imported PDF pages never reach E7; a split half (PB6) is flattened per half (XB2.8).

### E8. Facing-pages split (M2)

Purpose: turn one capture of two facing pages into two pages (PB6).

Reached from: E2 more → split facing pages. The C6 book guide (area C) may produce already split pages; this screen is then used to adjust them. Left by: confirm, cancel, back (E10 if moved).

Layout: top bar with cancel and confirm; main surface with the straightened page and a vertical split line with a grip in its middle, labelled halves "first" and "second"; bottom bar with order choice (left first, right first) and reset to middle.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| E8.1 | Split line grip | Main surface | drag left / right | — | Moves the line; it stays inside the page; magnifier as E1.6 | — | Adjustable element "split line, 50 percent"; nudges as PB1.4 and PB1.5 |
| E8.2 | Split line | Main surface | tap | — | Selects the line for the nudge pad (as E1.15) | — | — |
| E8.3 | Order choice | Bottom bar | tap | — | Left half first (default) or right half first (PB6.3); halves relabel | selected | Radio buttons |
| E8.4 | Reset to middle | Bottom bar | tap | Line moved | Line returns to the middle | disabled at middle | Button |
| E8.5 | Confirm | Top bar | tap | — | Replaces the page with two pages at its position (PB6.3); E2 opens on the first; one undoable edit | — | Button "split" |
| E8.6 | Cancel, back, edge swipe | — | tap, hardware back, edge swipe | — | Closes; E10 if the line moved | — | — |
| E8.7 | Limit | — | confirm | Document at 200 pages | Refused with reason (B10.2); page unchanged | disabled with reason | Announced |
| E8.8 | Page surface | Main surface | pinch | — | Zooms to place the line on the gutter | — | — |
| E8.9 | Rotation, backgrounding | — | — | — | Line position kept as a fraction of the page | — | — |
| E8.10 | Low storage | — | confirm | — | Message; no split | error | — |

States: first use hint to place the line on the book's gutter; loading placeholder; failed split shows a message and keeps the page; offline identical; largest text wraps labels; dark theme keeps the line visible on dark pages with a two-tone line; right-to-left: default order becomes right half first when the app language is right-to-left (new in book, open question 6), the user can still change it; imported PDF pages never reach E8.

### E9. Page size preset (M2)

Purpose: give a page a standard size and proportions (PB7).

Reached from: E2 more → size preset. Left by: choosing (applies at once) or close.

Layout: a sheet listing automatic (from corners), A4, US Letter, ID card, passport page, each with a small proportion sketch and real dimensions in the user's units; a switch "use for every page".

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| E9.1 | Preset row (each of five) | Sheet | tap | Scanned page | Page recomputed from its original with that shape (PB7.2, PB7.5); progress mark until ready; one undoable edit | selected (check mark) | Radio button with name and size in words |
| E9.2 | Use for every page | Sheet | tap | More than one scanned page | Applies the preset to every scanned page with progress and cancel (PB7.4) | disabled with one page | Button |
| E9.3 | Close, back, swipe down | — | tap, hardware back, swipe | — | Closes | — | — |
| E9.4 | Keyboard | — | arrows, enter | — | Move and choose | — | — |
| E9.5 | Rotation, backgrounding | — | — | — | Sheet stays; apply-all continues while the app lives, stops if ended, finished pages keep the preset | — | — |
| E9.6 | Low storage | — | choose | — | Message; previous preset kept | error | — |

States: first use none; loading per row not needed; failed rendering shows a retry on the page; offline identical; largest text wraps names and sizes to two lines; dark theme sketches keep contrast; right-to-left mirrors; imported PDF pages never reach E9; units follow the region (millimetres or inches).

### E11. Trim (free rectangle crop)

Purpose: cut away edges of a page after it has been straightened, as a plain rectangle (owner decision 2026-12-09, EBB11). Corners (E1) decide the page's shape; trim decides how much of it is kept.

Reached from: E2 crop choice; the D1 page menu and D2 corners button offer "trim" beside "adjust corners". Left by: confirm, cancel or back (E10 if changed).

Layout: top bar with cancel, page position and confirm. The straightened page in its current look fills the main surface, with a rectangle frame that has four corner handles and four edge handles; outside the frame the page is shaded. A bottom bar holds reset (whole page), a choice of shapes (free, the page's size preset, square) and rotate left and right.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| E11.1 | Corner handle | Frame corners | drag | — | The frame resizes from that corner; with a fixed shape the other side follows to keep it; a magnifier shows the area under the finger as in E1 | — | Adjustable element per corner, with nudge actions |
| E11.2 | Edge handle | Frame edges | drag | — | Moves that edge only; disabled with a fixed shape | — | Adjustable element per edge |
| E11.3 | Frame | Inside the frame | drag | — | Moves the whole frame within the page | — | Actions move up, down, left, right |
| E11.4 | Page | Surface | pinch | — | Zooms the page for precision; the frame stays attached to the page | — | zoom in and out actions |
| E11.5 | Page | Surface | double tap | — | Fits the page again | — | — |
| E11.6 | Reset | Bottom bar | tap | Frame changed | The frame covers the whole page again | disabled when already whole | Button "keep whole page" |
| E11.7 | Shape choice | Bottom bar | tap | — | Free, the page's size preset proportion (E9), or square; the frame adjusts to the nearest fit inside the page | free by default | Radio group "trim shape" |
| E11.8 | Rotate left, right | Bottom bar | tap | — | Turns the page a quarter turn; the frame turns with it | — | Buttons |
| E11.9 | Confirm | Top bar | tap | Frame at least a minimum readable size | The page is trimmed; the trim is stored with the page and can be changed or removed later; one undoable edit; returns to where it was opened | disabled with the reason when too small | Button "apply trim" |
| E11.10 | Cancel | Top bar | tap | — | Returns without change, through E10 if the frame moved | — | Button |
| E11.11 | Back | System | hardware back, edge swipe | — | As cancel | — | — |
| E11.12 | Keyboard | — | arrow keys, shift with arrows | — | Move the frame; with shift, resize from the focused handle | — | — |
| E11.13 | Rotation, backgrounding | Device | — | — | Frame position kept relative to the page | — | — |
| E11.14 | Low storage | — | confirm with storage full | — | Nothing changes; message says storage is full | error | announced |

States: first use shows a one-line hint that trim keeps the straightened page and cuts its edges; one page and many pages behave the same; loading shows the page placeholder; failed render keeps the frame and shows retry; offline identical; largest text wraps the bottom bar into two rows; dark theme keeps the page's real colours and draws the frame in two tones; right-to-left mirrors the bar, never the page; imported PDF pages do not offer trim.

### E10. Discard changes confirmation

Purpose: stop work being lost by accident (page-editing principle 3, capture CW2.7).

Variants:

- Tool variant: leaving E1, E5, E7 or E8 with unconfirmed changes. Choices: keep editing (default focus), discard changes, save changes (only when the changes are valid).
- Session variant: leaving E2 in session mode, or deleting the last page of a session. Choices: keep editing (default focus), save as document, discard all pages. Discard says how many pages will be removed and that this cannot be undone (CW2.7).

Reached from: the rows above. Left by: one of the choices, back, or tapping outside (both mean keep editing).

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| E10.1 | Keep editing | Dialog | tap | — | Dialog closes; nothing changes | default focus | Button |
| E10.2 | Discard changes | Dialog (tool variant) | tap | — | Tool closes; page keeps its last confirmed state | destructive style plus the word "discard" | Button |
| E10.3 | Save changes | Dialog (tool variant) | tap | Changes valid | Same as the tool's confirm | absent when changes are invalid | Button |
| E10.4 | Save as document | Dialog (session variant) | tap | — | Same as E2.19 save | — | Button |
| E10.5 | Discard all pages | Dialog (session variant) | tap | — | All session captures removed from storage (`scan.capture.discard`); returns to where the scan started; no undo | destructive style plus the word | Button "discard N pages" |
| E10.6 | Back, tap outside | — | hardware back, tap | — | Same as keep editing | — | — |
| E10.7 | Keyboard | — | enter, escape | — | Enter activates focused (keep editing by default); escape keeps editing | — | — |
| E10.8 | Rotation and backgrounding | — | — | — | Dialog stays; on return it is still shown | — | — |

States: largest text wraps the message and stacks buttons vertically; dark theme normal; right-to-left mirrors button order; offline identical.

## 5. Workflows

### EBW1. Review after capture (session mode)

1. The user finishes capture with C4 done. E2 opens on the last page (E2 reached-from row).
2. The user swipes through pages (E2.1) or taps thumbnails (E2.5).
3. On a page with "edges not found" (E2.4), or a page that looks skewed, the user taps crop (E2.9). E1 opens; the user drags corners (E1.1) or edges (E1.5), watching the magnifier (E1.6), or uses reset to detected (E1.10) or full page (E1.11), then confirms (E1.13). Invalid corners keep confirm disabled with a reason (E1.16).
4. The user opens looks (E2.10), picks one (E3.1) and may apply it to every page (E3.3).
5. The user rotates a sideways page (E2.11).
6. A blurred page is retaken (E2.13): C3 opens in retake mode, the new capture replaces the page in place, E2 returns on that page.
7. An unwanted page is deleted (E2.14); the undo bar (E2.15) can bring it back.
8. The user drags a thumbnail to reorder (E2.6), or opens the page grid (E4).
9. The user adds pages (E2.8) from the camera or import; E2 returns on the first new page.
10. The user saves (E2.19): one document is created with the pages in strip order (CW2.6) and D1 opens; recognition starts in the background.

Branches: closing at any point (E2.20) shows E10 session variant. Storage full on save keeps the pages pending and shows the message (E2.27). App ended by the system: next launch offers resume, keep, discard (CW3.4); resume returns here.

### EBW2. Edit an existing document's pages (document mode)

1. From D1 or D2 the user chooses edit. E2 opens on the current page in document mode: no retake; save reads "done".
2. Every edit is stored as it is made and is undoable until the document is closed (EW4.3).
3. Done returns to D1; nothing is asked because nothing is pending.
4. Deleting the only page is refused with its reason; the user deletes the document from D1 or L5 (W3.3).

### EBW3. Arrange pages

1. The user opens E4 and long-presses and drags a page (E4.2), or selects several (E4.4) and uses move earlier, later or to position (E4.8 to E4.10).
2. The user deletes selected pages (E4.12) after a confirmation that states the count, and may undo.

### EBW4. Retouch (version 1.1)

1. Erase: E5 paint, preview, compare, confirm (XW1). Find fingers proposes, the user reviews (E5.8).
2. Mark up: E6 choose a tool, draw or add notes; done (XW3).
3. Flatten: E7 compute, compare, confirm or flatten every page (XW2).

### EBW5. Book pages

1. A two-page spread is split in E8: place the line, choose order, confirm. Two pages replace one (PB6).
2. Each half can then be flattened (E7) and its corners adjusted (E1).

### EBW6. Standard sizes

1. In E9 the user chooses a preset for the page or for every page (PB7). Export with "fit to image" gives the page that physical size (X1, pdf-tools TB2.2).

## 6. Behaviours

### EBB1. Corner editor (adds to PB1)

1. The editor MUST show the whole original capture, not the straightened page, so corners can be moved outward.
2. Each edge MUST have a midpoint handle. Dragging it moves the edge's two corners by the same displacement, each clamped to the image (EW1.3). If one corner reaches the image edge, the other keeps following the finger.
3. While any handle or the split line is dragged, a magnifier MUST show the area under the contact point at higher zoom with a crosshair on the exact point, placed so the finger does not hide it, and moved to the opposite side near a screen edge. It disappears when the finger lifts.
4. Reset to detected and full page are separate actions (PB1.8). Reset to detected is disabled with a reason when detection returned none.
5. Rotation offered in the editor is stored as page rotation (PB3) and does not change corners.
6. Corner changes inside the editor have their own undo and redo that end when the editor closes; confirm adds one edit to the session or document history.
7. A tap on a handle selects it for a visible nudge pad, so touch users without fine motor control can place corners by buttons (new in book).
8. A light haptic SHOULD mark lifting and dropping a handle; no haptic plays on every move.
9. The editor MUST NOT open by itself after each capture; it opens when the user asks or taps the "edges not found" badge. (Proposal; see open question 1.)

### EBB2. Review studio

1. In session mode, every page shown is a stored pending capture (capture spec section 7); edits made here apply to the pending pages and carry into the document on save.
2. Save creates exactly one document with the pages in strip order (CW2.6) and MUST NOT wait for renderings to finish; unfinished renderings finish after save.
3. Retake replaces the page's original and runs detection on the new capture; the page keeps its position, its chosen look, its rotation and its size preset; its corners, eraser strokes, flattening state and markings are cleared, because they refer to the old capture, and the studio says so when any were present.
4. Add page appends new pages at the end of the session (CW2.3). (Insert after the current page is open question 3.)
5. In document mode, retake is not offered (open question 4).
6. Badges on a page MUST be conveyed in words to a screen reader, not only by icon.
7. Each page carries its look and rotation into the thumbnail strip as soon as rendered.
8. A page whose rendering failed MUST still be saveable; it exports from its straightened original in the original look until a rendering succeeds (proposal).

### EBB3. Looks (adds to PB2)

1. The looks picker shows exactly the five looks of B4 and PB2.6, each as a preview of the current page.
2. The selected look is marked by a frame and a check mark, and announced as selected (EW2.1).
3. Apply to every page renders with progress and cancel (PB2.5) and is one undoable edit; undo restores each page's previous look.
4. In session mode, a look chosen with "use for every page" also applies to pages added later in the same session (new in book).
5. The default look for new pages is a capture setting (C10, area C); this area only reads it. (Default value: open question 2.)

### EBB4. Delete and undo

1. Deleting pages in document mode asks for confirmation that states the number of pages (EW3.4). Deleting in session mode does not ask, because the session itself is not yet saved and undo is offered at once (new in book; open question 7).
2. After every delete an undo bar appears; undo restores the pages at their positions with all their edits (EW4.2). With a screen reader on, the bar stays until focus leaves it.
3. Deleting the last page of a document is refused (`scan.page.delete` "last page"); deleting the last page of a session opens E10 session variant.
4. The history holds at least the last 20 edits (EW4.3) across corners, looks, rotation, moves, deletes, splits, size presets, erase, flatten and markings, and is shared by E1 to E9 for one document or session.
5. Undo brings the affected page into view and says in words what was undone.
6. Pages deleted but still undoable are hidden from search, export and counts (PB5.3) and are removed from storage when the history ends (PB4.3).

### EBB5. Reorder (adds to PB4)

1. Drag to reorder works in the E2 strip and the E4 grid; every drag has a button alternative (move earlier, move later, move to position) and screen reader custom actions.
2. Moving several selected pages keeps their relative order (EW3.3).
3. A drag near the top or bottom of the grid scrolls it.
4. A dropped move is stored at once and is one undoable edit.

### EBB6. Retouch screens (adds to XB1 to XB5)

1. E5 MUST show the note that erased content remains in the original capture, with a way to reach redaction (X8).
2. The eraser preview is computed off the interface thread; painting stays responsive while a preview runs.
3. Mark up stores each finished stroke at once; leaving mark up never asks to discard.
4. A marking colour is chosen from named swatches; the name is shown on long press and announced.
5. Flattening every page reports pages that could not be flattened by position.

### EBB7. Facing pages and size presets (adds to PB6 and PB7)

1. The split line starts at the middle and can be moved by drag, nudges, and a nudge pad.
2. A split that would exceed the 200-page limit is refused before anything changes.
3. Presets are shown with real dimensions in the region's units.
4. Choosing a preset applies at once and is undoable; there is no separate confirm.

### EBB8. Discard confirmation

1. E10 appears only when something would be lost. It never appears when leaving E2 in document mode, E3, E4, E6 or E9.
2. Keep editing has default focus, and back or tapping outside means keep editing.
3. The session variant always offers save as document, so pages are never lost by a mistaken tap (capture principle 3).
4. Discard all pages states the count and that it cannot be undone.

### EBB10. Brightness and contrast (owner decision 2026-12-09)

1. Each scanned page MAY carry a brightness and a contrast adjustment, applied on top of its look. Unchanged is the default.
2. Adjustments never change the original capture; they are re-rendered from it and can be reset at any time.
3. Dragging shows the result live on a screen-size rendering; the full rendering is made when the finger lifts. Each release is one undoable edit.
4. With "use for every page" on, the look and both adjustments apply to every page (as PB2.5).
5. Black and white keeps its two-tone result: the adjustments move the threshold, never add greys.
6. Exports and thumbnails use the adjusted rendering.

### EBB11. Trim (owner decision 2026-12-09)

1. A page MAY carry one trim rectangle, measured on the straightened page, so it survives looks, adjustments and re-rendering.
2. Changing the corners (E1) keeps the trim in the same place on the page when it still fits and removes it with a notice when it no longer does.
3. Rotation turns the trim with the page.
4. A trim is never smaller than a readable minimum relative to the page; confirm says why when it is.
5. Removing a trim (keep whole page) restores the full straightened page.

### EBB12. Rotating several pages (owner decision 2026-12-09)

1. In the page grid, rotating selected pages turns each one by the same quarter turns in one step, and one undo turns them all back. Page-editing EW2.4 changed to match.

### EBB9. Common to all E screens

1. Every screen works the same with the network off and never shows a network message.
2. At text scale 2.0 no label that carries meaning is cut: labels wrap, bars scroll with a visible hint, dialogs stack buttons.
3. Page images are never inverted or tinted in dark theme.
4. Right-to-left mirrors bars and carousel direction; corner names stay physical.
5. Rotation of the device keeps the current page, selection and unconfirmed changes.
6. Backgrounding keeps unconfirmed tool changes for the run; confirmed edits are stored as commands; the next launch never shows a half-applied edit (B12.5).
7. A storage-full failure leaves the page as it was and says so in plain words.
8. No E screen shows a purchase, lock, watermark or account prompt (B11).

## 7. Defaults

| Setting | Default | Where the user changes it | Why |
| --- | --- | --- | --- |
| Look for new pages | Proposal: cleaned colour (open question 2) | C10 capture settings (area C); E3 for each page | Most scans are text on paper; the original look is one tap away |
| Use look for every page | Off | E3 switch | A per-page choice is less surprising |
| Corner editor after each capture | Off: opens on request or from the "edges not found" badge | Proposal: a C10 switch (open question 1) | Keeps capture fast; detection is usually right |
| Magnifier while dragging | Always on | Not changeable | Precise placement under the finger |
| Size preset | Automatic | E9 | PB7.1 |
| Split order | Left half first; right half first when the app language is right-to-left (open question 6) | E8 | PB6.3 |
| Rotation step | Quarter turn clockwise on tap | E2 long press for left | PB3 |
| Pen colour and width | First swatch, medium | E6 | Retouch XW3.2 |
| Highlighter colour | First highlight swatch, medium | E6 | Same |
| Brush size for eraser | Medium | E5 | Same |
| Markings in export | Included | X1 switch (area X) | Retouch XB4.1 |
| Undo depth | At least 20 edits | Not changeable | EW4.3 |
| First-use hints | Shown once per tool | Reset with other hints in L11 (area L) | Teaches gestures without a tour |

## 8. Commands

Existing, reused: `scan.page.rectify`, `scan.page.set_look`, `scan.page.set_look_all`, `scan.page.rotate`, `scan.page.reorder`, `scan.page.delete`, `scan.page.restore`, `scan.page.render`, `scan.page.detect_edges`, `scan.page.split_facing`, `scan.page.set_size_preset`, `scan.retouch.set_erase`, `scan.retouch.propose_fingers`, `scan.retouch.flatten`, `scan.markup.add`, `scan.markup.update`, `scan.markup.delete`, `scan.markup.list`, `scan.capture.pending`, `scan.capture.discard`, `scan.document.create`, `scan.job.cancel`.

Proposed, marked new:

| Command | Input | Output | Failures | Status |
| --- | --- | --- | --- | --- |
| `scan.page.retake` | pending page, new captured image | page with the new original, corners detected again, look, rotation and preset kept, retouch edits cleared | not found, unsupported, damaged, too large, storage full, page belongs to a saved document | new |
| `scan.capture.reorder` | pending pages in the new session order | pending pages in order | order is not a permutation | new |
| `scan.page.rotate_many` | document or session, pages, quarter turns | pages | not found | new |
| `scan.page.set_adjustments` | page or all pages of a document or session, brightness, contrast | pages | not found, unsupported (imported PDF page), storage full | new |
| `scan.page.set_trim` | page, rectangle on the straightened page, or none | page | not found, unsupported, too small, storage full | new |

Extensions, marked new: `scan.page.restore` also accepts a pending session page deleted in this session; `scan.page.set_look_all` also accepts a capture session; `scan.page.delete` on a pending page holds it as deleted-undoable until the session ends.

Undo issues the inverse command (PB5.1); no undo command is added.

## 9. Data (proposal, human-locked)

Nothing new beyond the page-editing and retouch proposals, except:

- Page: brightness and contrast adjustments, unchanged by default (EBB10). Owner decision 2026-12-09.
- Page: trim rectangle on the straightened page, or none (EBB11). Owner decision 2026-12-09.
- A pending page needs a "deleted, undoable" state like a document page (page-editing section 7), cleared when the session is saved or discarded.
- First-use hint flags and the corner-editor-after-capture switch are UI preferences, not database data.
- The undo history is held in memory only and is never stored (page-editing section 7).

## 10. Acceptance checks

1. Dragging an edge midpoint moves exactly the two corners of that edge by the same displacement while neither touches the image edge.
2. A corner dragged past the image edge ends on it (PB acceptance 2); an edge drag with one corner at the edge moves only the other corner further.
3. Reset to detected returns the corners equal to the detected corners; full page gives the image corners.
4. With invalid corners, confirm is disabled and the reason text is present and announced.
5. Saving a session of N pages after reordering by a permutation gives a document whose page order equals the strip order.
6. Retaking page k keeps N pages, keeps page k's position, look and rotation, and changes its original.
7. Delete then undo in session mode gives a session equal to the one before; delete then save gives N minus 1 pages and storage holds no file of the deleted page after the session ends.
8. Deleting the only page of a document is refused and the document is unchanged.
9. Applying a look to every page then undoing once restores every page's previous look.
10. Leaving E2 in session mode always presents save as document; choosing discard leaves storage with the same set of files as before the session (capture acceptance 4).
11. Leaving E1, E5, E7 or E8 with changes shows E10; leaving without changes does not.
12. Every drag in E1, E2, E4, E5 (rectangle), E6 (select) and E8 has a non-drag alternative that reaches the same result.
13. At text scale 2.0, every control label on every E screen is fully readable without truncation.
14. With the network disabled, every workflow EBW1 to EBW6 completes.
15. Splitting at a document's page limit is refused and the document is unchanged.
16. Imported PDF pages offer rotate, reorder, delete and mark up, and no other tool.

## 11. Where Brick differs

- No account, no cloud and no upload: save writes to encrypted local storage only; there is no sync step after save.
- Everything here is free: eraser, flattening, split, presets, markings, unlimited looks and pages up to the 200-page limit. No counter of free uses, no locked tool, no upsell on any E screen.
- No watermark is ever added to a page.
- Every edit is non-destructive and can be changed again later, because the original capture is kept; other scanners often bake edits into the image.
- Every drag has a button, screen reader and keyboard alternative, including corners, split line and reorder.
- Undo covers deletes, moves and splits, not only drawing.
- The eraser says plainly that erased content remains in the original and points to redaction for real removal.
- No filter variety beyond the five looks, plus brightness and contrast on any of them.
- No automatic upload or file naming prompt on save; the title is the default (B14) and can be changed later in D3.

## 12. Open questions for the owner

1. Should a capture setting open the corner editor after each capture (some scanners offer this)? Proposed: a C10 switch, off by default.
2. Which look is the default for new pages? Proposed: cleaned colour. Also listed in page-editing open question 1.
3. Should add page insert after the current page instead of at the end? Proposed: end, with move available at once.
4. Should retake be offered in document mode for scanned pages? Proposed: not in 1.0, since document pages may carry text, signatures and markings tied to the capture.
5. Decided 2026-12-09: the page grid rotates several selected pages in one step, which one undo reverses (EBB12).
6. Should split order default to right half first when the app language is right-to-left? BrickScan supports Latin scripts only, so this matters only for the interface language. Proposed: yes.
7. Session-mode delete without confirmation but with undo, while document-mode delete confirms (EW3.4). Proposed: keep this split; or use undo without confirmation everywhere.
8. Decided 2026-12-09: brightness and contrast sliders in 1.0 (EBB10).
9. Decided 2026-12-09: a free rectangle trim beside the corners (E11, EBB11).
10. Note pins and the 2,000-character limit come from the retouch spec; should a note's text be searchable with the page's recognised text? Proposed: yes, in a later version.

## 13. Sources

| Source | Used for | Date |
| --- | --- | --- |
| `brick-scan-mvp.md`, `brick-scan-capture.md`, `brick-scan-page-editing.md`, `brick-scan-retouch.md`, `brick-scan-pdf-tools.md`, `brick-scan-text.md` | Decisions, limits, milestones and command names this chapter builds on | 2026-12-09 |
| Public help centre pages, store listings, user guides and published reviews of eight mobile document scanner apps (listed on the owner's audit page) | What users expect after capture: corner handles with magnifier, auto-detect and whole-picture resets, filter choice with apply to all, rotate, retake, delete, add page, drag to reorder, cleanup by painting, markup, two-page split, paper size, discard prompt | 2026-12-09 |
| WCAG 2.2, success criteria 2.1.1, 2.5.7, 2.5.8, 1.4.1, 1.4.4 and 4.1.3 | Non-drag alternatives, target size, colour not alone, text scale, status messages | 2026-12-09 |
| Apple Human Interface Guidelines (undo, alerts, drag and drop) and Material Design guidance (snackbars, dialogs, bottom sheets) | Undo bar, discard dialog default focus, sheets | 2026-12-09 |
| Apple and Android accessibility documentation on adjustable elements and custom actions | Nudging corners, moving pages by screen reader | 2026-12-09 |
| ISO 216, ANSI/ASME Y14.1, ISO/IEC 7810, public summaries | Size presets (as PB7) | 2026-12-09 |

No competitor application, binary, bundle, source code or screenshot was used.
