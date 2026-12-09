# Brick Scan spec book, area D: document, viewer and text — behavioural specification

Status: draft for owner review. Chapter D of the BrickScan spec book. Written with the `brick-clean-room-spec` skill. Behaviour only: no code, no algorithm taken from another implementation, and no wording, labels, artwork, icons, colours or names from another product. No other app was operated, unpacked or inspected; the only outside sources are public help pages, store listings and platform guidance (see Sources).

MUST, SHOULD and MAY are used as in RFC 2119.

This chapter builds on `brick-scan-mvp.md` (W3, W4, B5, B12, B14, B15) and `brick-scan-text.md` (RW1 to RW4, RB1 to RB9). Where they decide something, this chapter refers to them by id and does not restate it. Where this chapter proposes something they do not cover, it is marked "new in book". Where it thinks a decision should change, it says so in Open questions and does not change it.

Screen ids follow the book's screen map: L (library), C (capture), E (editing), D (this chapter), X (export). Behaviour ids in this chapter are DBB1 to DBB12; inventory rows are numbered per screen (D1.1, D1.2, ...).

## 1. Scope

In scope:

- D1 Document view: the document's pages, title, recognition state and actions.
- D2 Page viewer: one page full screen, zoom by pinch and double tap, pan, swipe between pages, selecting a recognised line on the image (new in book).
- D3 Rename sheet with title suggestions (MVP B14, text RB7).
- D4 Document info (new in book).
- D5 Recognised text view: read, select, copy and share text; low-confidence lines marked (text RB4).
- D6 Find in document with highlights and stepping between matches (text RB5, RB6).
- D7 Recognition progress, stop, resume, retry and language (text RB1, RB3, RW3).
- D8 Business card to contact file (text RB9).
- D9 Document more menu: the entry point for every document action, including actions owned by other chapters.

Out of scope here, owned by other chapters: capture and import (C), page editing, looks, reorder and retouch (E, page-editing spec, retouch spec), export, share, PDF tools and printing (X, pdf-tools spec, text RB8), the document list, folders, search across documents, Recently deleted, settings and app lock (L, MVP B13, B15, text RW4).

Out of scope for the product, unchanged: editing recognised text by hand, handwriting, scripts other than Latin, translation, reading aloud by the app's own voice, recognition in the background, any network use, accounts and cloud (MVP section 1, text section 1).

## 2. Principles

1. Offline-first. Every screen in this chapter behaves identically with the network off and never shows a network message (MVP principle 1).
2. Privacy. Titles, page images and recognised text are personal data: shown only inside the app, stored encrypted, never logged, never written to a readable cache (MVP B9.2). Text leaves the app only when the user copies, shares or exports it.
3. Using a document never waits for recognition (text principle 3). Every screen here opens and works while recognition is queued, running, stopped or failed; only text features say what is not ready.
4. Everything here is free (MVP B11). No screen shows an offer, a locked state or a page count limit on recognition.
5. Accessibility. Every gesture has a button or screen-reader action that does the same thing. Nothing is told by colour alone. Every screen works at text scale 2.0, in light and dark themes and in right-to-left layouts (MVP principle 6, WCAG 2.2).
6. Clean room. Behaviour comes from public help pages, store listings and platform guidance, paraphrased. No rival numbers are used.

## 3. Jobs

- DJ1. When I open a scan, I want to see all its pages at a glance and act on the document from one place, so that I do not hunt for features.
- DJ2. When I need to read a detail, I want to zoom into a page and move through pages quickly, so that the scan replaces the paper.
- DJ3. When the default title says nothing, I want a better title offered from the page, so that I can find the document later without typing.
- DJ4. When I wonder how big a document is or when I made it, I want its facts in one place.
- DJ5. When I need words from a scan, I want to read, select, copy and share them, and to know which words the app is unsure about.
- DJ6. When a document is long, I want to find a word inside it and jump between the places it appears.
- DJ7. When recognition is slow or wrong, I want to see progress, stop it, resume it, and try again in another language.
- DJ8. When I scan a business card, I want a contact file without typing.

## 4. Screens and controls

Conventions for every table: "Touch" uses the skill's list. "Back" means the hardware or gesture back on Android and the back control or edge swipe from the leading edge on iOS. Accessibility gives the role and our label in plain words; label strings are written in the app's translations, never copied. All touch targets are at least 48 logical pixels (PB1.7).

### D1. Document view

Purpose: show one document's pages in order with its title and state, and reach every action on it.

Reached from: a document row in L2, L3 or L4; the end of a capture session (C4 done) or of the review studio (E2 done), which opens the new document; a search result (L3) opens D2 at the first match instead (text RW4.4), and back from there lands here. Left by: back to where it was reached from; opening D2, D3, D4, D5, D6, D7, D8, D9, E2, E4, X1, C3 or C8.

Layout, top to bottom: a top bar with back, the title (one line, tappable) and three actions (find, share, more); a status strip under the bar for recognition state and, when present, title suggestions; the page area, a grid of page thumbnails each with its position number (a single column of large pages when the document has one page); an action bar at the bottom holding every document tool in one row that scrolls sideways: share, sign, add pages, text, edit pages, merge, split, redact, stamps, watermark, print (book index section 6, owner feedback 2026-12-09). The first five are always in view on a phone in portrait.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| D1.1 | Back | top bar, leading | tap | none | Returns to the previous screen with the document row focused | enabled | button, "back to" plus the previous screen's name |
| D1.2 | Back | system | hardware back or edge swipe | no sheet open | As D1.1. With a sheet open, closes the sheet first | enabled | system |
| D1.3 | Title | top bar, centre | tap | none | Opens D3 with the current title selected | enabled | button, "document title, rename" plus the title |
| D1.4 | Title | top bar, centre | long press | none | Shows the full title in a tooltip-like popup when it is cut short | enabled | the full title is always in the button label |
| D1.5 | Find | top bar | tap | none | Opens D6 over D2 at page 1 with the keyboard up | enabled; works on titles-only documents with the note of D6 | button, "find in document" |
| D1.6 | Share | top bar | tap | none | Opens X1 for this document | enabled; disabled with reason while the document is busy with an operation that changes pages (MVP B12.4) | button, "share or export" |
| D1.7 | More | top bar, trailing | tap | none | Opens D9 | enabled | button, "more actions" |
| D1.8 | Recognition state chip | status strip | tap | recognition queued, running, stopped or with failed pages | Opens D7 | shows one of: waiting, recognising n of m pages, stopped, some pages failed, done (done hides after first view, see DBB2.3) | button, state in words with counts; changes are announced politely, at most once per page finished |
| D1.9 | Title suggestion banner | status strip | tap a suggestion | text RB7.1 conditions hold | Opens D3 with that suggestion filled in, not yet saved | up to three suggestions as chips | each chip a button, "use title" plus the suggestion |
| D1.10 | Dismiss suggestions | banner, trailing | tap | banner shown | Banner closes; suggestions do not return for this document (text RB7.3) | enabled | button, "hide title suggestions" |
| D1.11 | Page thumbnail | page area | tap | none | Opens D2 at that page; the thumbnail grows into the full page | enabled; a thumbnail still rendering shows a neutral placeholder with a progress mark | image button, "page n of m", plus "text ready", "text waiting" or "no text found" |
| D1.12 | Page thumbnail | page area | long press | scanned or imported pages | A page menu opens over a larger preview of the page, with a haptic tick: rotate left, rotate right, change look and brightness (E3 for this page), adjust corners (E1), trim (E11), erase (E5, 1.1), mark up (E6, 1.1), share page (X1 with this page), copy page image, select pages (E4 with this page selected, page-editing EW3.3), delete page (with undo, PB4). Each tool returns to D1 (DBB13) | items not possible for the page (for example corners on an imported PDF page) are shown disabled with the reason | the same items are the thumbnail's screen-reader actions |
| D1.13 | Page area | page area | swipe up or down | more pages than fit | Scrolls the grid | none | scroll container, "pages" |
| D1.14 | Page area | page area | pinch | none | Pinch out makes thumbnails larger (fewer per row), pinch in smaller, in steps; the choice is kept for the app (new in book) | at least one and at most a few columns, relative to screen width | also offered as "larger pages" and "smaller pages" in D9 |
| D1.15 | Add pages | bottom bar | tap | under the page limit (MVP B10.2) | Opens C3 in "add to this document" mode; after done, new pages are appended and D1 returns scrolled to them | disabled with the limit named at 200 pages; disabled with reason for imported PDF documents if the owner decides so (Open question 9) | button, "add pages" |
| D1.16 | Add pages | bottom bar | long press | as D1.15 | Offers camera or import (C8) | as D1.15 | the same two choices are reachable by tapping and choosing in C3 |
| D1.17 | Edit pages | bottom bar | tap | none | Opens E2 at page 1 (or at the last page viewed in D2) | enabled; disabled with reason while busy (MVP B12.4) | button, "edit pages" |
| D1.18 | Text | bottom bar | tap | none | Opens D5 at page 1 | enabled; shows "waiting" mark until any page has text | button, "recognised text" plus state |
| D1.25 | Sign | action bar | tap | none | X6 then X7; finishing returns to D1 | disabled with reason while busy | button, "sign" |
| D1.26 | Merge | action bar | tap | none | X4 with this document first | enabled | button, "merge with other documents" |
| D1.27 | Split | action bar | tap | more than one page | X5 | disabled with reason on one page | button, "split" |
| D1.28 | Redact, stamps, watermark, print | action bar | tap | none | X8, X10, X9 (inside X1) and X11 respectively; each returns to D1 | disabled with reason while busy | one button each |
| D1.29 | Action bar | bottom | swipe left or right | more tools than fit | The row scrolls; the first tool stays reachable by scrolling back | none | each tool is its own focus stop in reading order |
| D1.19 | Keyboard | anywhere | keyboard enter on a focused thumbnail | hardware keyboard | Same as D1.11 | enabled | focus order: back, title, find, share, more, status strip, pages in order, bottom bar |
| D1.20 | Keyboard | anywhere | Ctrl or Cmd plus F | hardware keyboard | Same as D1.5 | enabled | none |
| D1.21 | Rotation | screen | none | none | Grid reflows to more columns; scroll position keeps the same first visible page; open sheets stay open | none | none |
| D1.22 | Backgrounding | app | none | none | On return the same scroll position; with app lock on and the delay passed, the lock covers the screen first (MVP B15.2, B15.3) | none | none |
| D1.23 | Low storage | screen | none | rendering a thumbnail fails with storage full | The thumbnail keeps its placeholder; a single bar says storage is full and links to device storage settings; nothing is lost | error | the bar is announced once |
| D1.24 | Interrupted operation | screen | none | the document was busy when the app closed | On reopen the document is as before or after the operation (MVP B12.5); the state chip shows any recognition left to do as waiting | none | none |

States:

- First use or empty: a document always has at least one page (MVP PB4, EW3.4), so there is no empty document. The first time any document is opened, the status strip MAY show a one-time hint that text recognition runs on the device and needs no connection; it is dismissed by a tap and never returns.
- One page: the page area shows the single page large, fitted to width; D1.14 is not offered.
- Many pages: the grid scrolls; a fast-scroll handle with the page number appears while scrolling when there are more than three screens of pages (new in book).
- Loading: the top bar and title show at once; thumbnails fill in as rendered (MVP `scan.page.list`, `scan.page.render`) in order from the visible ones.
- Failed: "not found" (the document was deleted from another screen or by expiry): D1 closes and the previous screen says the document is no longer there. "Damaged" page: its thumbnail shows a broken-page mark and its label says the page cannot be shown; other pages work. Storage locked (MVP B9.3): the app-wide locked screen replaces D1.
- Offline: identical; no network message.
- Permission denied: no permission is needed on D1. D1.15 into C3 follows the capture permission flow (capture CB1).
- Largest text: the title in the top bar shrinks to one line with the full title in its label and in D1.4; the bottom bar labels wrap under their icons onto two lines; the status strip wraps and pushes the grid down; position numbers on thumbnails stay readable and the grid drops to fewer columns rather than shrink them.
- Dark theme: page images are never inverted or tinted; only the chrome changes.
- Right-to-left: the grid fills from the right; back points to the right; page images are never mirrored.
- Rotation, backgrounding, low storage, interruption: rows D1.21 to D1.24.

### D2. Page viewer

Purpose: one page at a time, full screen, with zoom and paging, so the scan can be read like paper.

Reached from: D1.11; a search result (L3); D6; a page reference in D5 (D5.9). Left by: back or swipe down to D1; edit (E2 at this page); share this page (X1 with this page chosen).

Layout: the page fills the screen on a neutral background. A light overlay of chrome, shown on open and toggled by a single tap, holds a top bar (back, page n of m, find, more for this page) and a bottom bar (previous page, edit, share page, text of this page, next page). When find is active, D6 adds its bar.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| D2.1 | Page | surface | tap | none | Shows or hides the chrome; the page does not move | none | chrome stays visible while a screen reader is on, so D2.1 is not needed |
| D2.2 | Page | surface | double tap | at fit | Zooms in, centred on the tapped point, to a closer reading step (DBB3.3) | none | screen-reader action "zoom in" |
| D2.3 | Page | surface | double tap | zoomed | Returns to fit, keeping the tapped point in view during the motion | none | screen-reader action "fit page" |
| D2.4 | Page | surface | pinch | none | Zooms continuously about the pinch centre between fit and the maximum (DBB3.2); releasing below fit springs back to fit | none | screen-reader actions zoom in and zoom out; keyboard plus and minus |
| D2.5 | Page | surface | drag | zoomed | Pans the page; the page stops at its edges | none | screen-reader actions move left, right, up, down when zoomed |
| D2.6 | Page | surface | swipe left or right | at fit, or zoomed with the page already at that edge | The next or previous page slides in; the counter updates; zoom of the new page is fit. In right-to-left layouts the directions swap (DBB3.6) | at the first or last page, the page moves a little and springs back | buttons D2.12 and D2.13 do the same |
| D2.7 | Page | surface | swipe down | at fit | The page shrinks back into its thumbnail in D1 | none | back does the same |
| D2.8 | Page | surface | long press on a recognised line | page text done, line not low confidence | Selects that line, shows selection handles and a small menu with copy, select all on page and share (new in book, DBB5.6) | on a low-confidence line: a short note that the app is unsure of this line and offers D5 instead; on a page without text: a note that text is not ready, with a link to D7 | screen-reader users reach the same through D2.15 |
| D2.9 | Back | top bar | tap | none | Returns to D1 with this page's thumbnail focused and scrolled into view | enabled | button, "back to pages" |
| D2.10 | Back | system | hardware back or edge swipe | none | With a selection: clears it. With find open: closes find. Otherwise as D2.9 | enabled | system |
| D2.11 | Page counter | top bar | tap | more than one page | Opens a small "go to page" field with a number keyboard; enter jumps there | an out-of-range number is refused with the range named | button, "page n of m, go to page" |
| D2.12 | Previous page | bottom bar | tap | not the first page | As D2.6 backwards | disabled on page 1 | button, "previous page" |
| D2.13 | Next page | bottom bar | tap | not the last page | As D2.6 forwards | disabled on the last page | button, "next page" |
| D2.14 | Edit | bottom bar | tap | none | Opens E2 at this page | disabled with reason while busy | button, "edit this page" |
| D2.15 | Text of this page | bottom bar | tap | none | Opens D5 scrolled to this page | waiting mark until text ready | button, "text of this page" plus state |
| D2.16 | Share page | bottom bar | tap | none | Opens X1 with only this page chosen | as D1.6 | button, "share this page" |
| D2.17 | Find | top bar | tap | none | Opens D6 on this page | enabled | button, "find in document" |
| D2.18 | Page more | top bar | tap | none | Small menu: rotate left, rotate right (page-editing PB3, undoable while D1 is open), copy page image (DBB3.8), show codes found (capture CB9.1, only when codes were found), page info (position, size in pixels, look, text state) | enabled; rotate disabled while busy | menu |
| D2.27 | Look | bottom bar | tap | scanned page | E3 opens as a sheet over this page; the choice applies at once and the sheet closes back to D2 | disabled with reason on imported PDF pages | button, "change look" |
| D2.28 | Corners | bottom bar | tap | scanned page | E1 for this page; confirm returns to D2 with the page straightened again | as D2.27 | button, "adjust corners" |
| D2.29 | Sign this page | page more menu | tap | none | X7 opens on this page | disabled with reason while busy | menu item |
| D2.19 | Codes found mark | top bar | tap | the page contains decodable codes (capture CB9.1) | Opens C7 for this page | hidden when none | button, "codes found on this page" |
| D2.20 | Keyboard | anywhere | arrow left or right, page up or down | hardware keyboard | Previous or next page (swapped in right-to-left) | none | none |
| D2.21 | Keyboard | anywhere | plus, minus, zero | hardware keyboard | Zoom in, zoom out, fit | none | none |
| D2.22 | Volume keys | device | volume key | none | No effect on paging; volume keys keep their system meaning | none | none |
| D2.23 | Rotation | screen | none | none | The page refits to the new screen; a zoomed page keeps the same centre point and zoom relative to fit | none | none |
| D2.24 | Backgrounding | app | none | none | On return, same page and zoom; app lock as D1.22 | none | none |
| D2.25 | Low storage | screen | none | rendering a sharper tile fails with storage full | The page stays at the sharpness already shown; the storage bar of D1.23 appears | error | announced once |
| D2.26 | Interrupted operation | screen | none | the page was edited or deleted elsewhere (for example undo in E2) | The viewer shows the page's new state; a deleted page is replaced by its neighbour with a short note | none | the note is announced |

States:

- First use: the chrome is shown on open; no gesture tutorial. The first time D2 opens, a one-line hint MAY say that a double tap zooms and that the chrome hides with a tap; it hides after one use of either.
- One page: paging controls are hidden; swipe left or right does the small spring of the first and last page.
- Many pages: paging and the go-to-page field (D2.11) cover long documents; the counter is always "n of m".
- Loading: the page shows its thumbnail scaled up at once, replaced by the screen-sized rendering when ready, and sharper tiles when zoomed (DBB3.4). No spinner covers the page; a small progress mark sits in the corner while sharper detail loads.
- Failed: "damaged" page: a broken-page mark with words in place of the image, paging still works. "Not found" (document deleted elsewhere): D2 closes to the previous screen with a note.
- Offline: identical.
- Permission denied: none needed.
- Largest text: the counter, the go-to-page field and the bottom bar labels wrap; the bottom bar becomes two rows rather than drop a control; the page image is not affected by text size.
- Dark theme: neutral dark background; the page image is never inverted. Highlights from D6 and the selection of D2.8 use colours that meet contrast on both light and dark pages and add an outline, so they are told by more than colour.
- Right-to-left: paging directions swap as DBB3.6; the page image itself is never mirrored.
- Rotation, backgrounding, low storage, interruption: rows D2.23 to D2.26.

### D3. Rename sheet with title suggestions

Purpose: change a document's title, helped by suggestions taken from its recognised text.

Reached from: D1.3, D1.9, D9 rename, L5 rename. Left by: save, cancel, back, or tapping outside the sheet.

Layout: a sheet rising from the bottom with a heading, one text field holding the current title (selected so typing replaces it), a clear button inside the field, a row of up to three suggestion chips under the field when available, a note line for errors, and save and cancel.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| D3.1 | Title field | sheet | tap | none | Places the cursor; the keyboard is up from opening | enabled | text field, "document title", hint names the length limit |
| D3.2 | Title field | sheet | keyboard enter | title valid | Same as D3.6 | disabled when the title is invalid | none |
| D3.3 | Clear | inside field | tap | field not empty | Empties the field; focus stays in it | hidden when empty | button, "clear title" |
| D3.4 | Suggestion chip | under field | tap | suggestions exist (text RB7.2) | Puts the suggestion in the field, replacing its text, not yet saved; the chip shows as chosen by a mark, not only colour | up to three; hidden when none | button, "use suggestion" plus the text |
| D3.5 | Suggestion chip | under field | long press | as D3.4 | Shows the full suggestion and where it came from on page 1 ("first large line" or "date found") | none | the source is in the chip's hint |
| D3.6 | Save | sheet | tap | title valid and changed | Renames as `scan.document.rename`; the sheet closes; D1's title updates; a brief note offers undo while D1 is open (DBB4.4) | disabled when unchanged, empty after trimming, or over the limit (MVP B10.4), with the reason under the field in words | button, "save title" |
| D3.7 | Cancel | sheet | tap | none | Closes; nothing changes | enabled | button, "cancel" |
| D3.8 | Back or tap outside | system | hardware back, edge swipe, tap on the dimmed area | none | As cancel. When the field was changed, the change is dropped without asking: one field is cheap to retype | enabled | system |
| D3.9 | Sheet | sheet | swipe down | none | As cancel | none | none |
| D3.10 | Rotation | screen | none | none | The sheet stays open with its text and cursor | none | none |
| D3.11 | Backgrounding | app | none | none | Text kept on return; with app lock, the lock covers the sheet | none | none |
| D3.12 | Low storage | sheet | none | save fails with storage full | The sheet stays open with the text; the note says storage is full | error | announced |
| D3.13 | Interrupted operation | sheet | none | the document was deleted elsewhere while the sheet was open | Save fails with "not found"; the sheet says the document is gone and closes on dismiss | error | announced |

States:

- First use or empty: no suggestions until recognition has finished and the title is still the default (text RB7.1); the chip row is absent, not empty.
- One suggestion or many: one to three chips, in the order of DBB4.2.
- Loading: suggestions are computed when the sheet opens; the field is usable at once and chips appear when ready.
- Failed: invalid title (empty, too long) shown under the field; "not found" as D3.13; suggestion failure ("not recognised") hides the chip row silently.
- Offline: identical.
- Largest text: the field grows to several lines and scrolls; chips wrap to more rows; the sheet becomes scrollable full height.
- Dark theme, right-to-left: the field follows the text's own direction for mixed titles; chips flow from the leading edge.

### D4. Document info (new in book)

Purpose: the facts of one document in one place, read-only.

Reached from: D9 info; L5 info. Left by: back or close.

Layout: a sheet or page with a list of labelled facts: title, folder, kind (scanned or imported PDF), pages, created, last changed, stored size, page sizes (when all pages share a preset, its name; otherwise "mixed"), looks in use, recognition state with pages done out of total, recognition languages, recogniser version (text RB2.4), markings count (retouch, 1.1), and for imported PDFs the original file name and whether it carried its own text.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| D4.1 | Close | top | tap | none | Returns to the screen it came from | enabled | button, "close info" |
| D4.2 | Back | system | hardware back or edge swipe | none | As D4.1 | enabled | system |
| D4.3 | Title row | list | tap | none | Opens D3 | enabled | button, "title" plus value, "rename" |
| D4.4 | Folder row | list | tap | none | Opens L9 to move the document | enabled | button, "folder" plus name, "move" |
| D4.5 | Recognition row | list | tap | none | Opens D7 | enabled | button, state in words |
| D4.6 | Any value | list | long press | none | Copies the value as plain text with a short confirmation (DBB5.5 applies to the title) | enabled | screen-reader action "copy value" |
| D4.7 | List | list | swipe up or down | longer than the screen | Scrolls | none | list |
| D4.8 | Rotation, backgrounding | screen | none | none | Same rows on return; values refresh if the document changed | none | none |
| D4.9 | Low storage, interruption | screen | none | none | Read-only; nothing to fail. If the document is deleted while open, D4 closes with a note | none | announced |

States: one fact list for every document; loading shows the labels at once and fills values as they arrive; "not found" closes with a note; offline identical; largest text puts each label above its value instead of beside it, nothing truncated; dark and right-to-left follow the system; numbers and dates use the user's locale.

### D5. Recognised text view

Purpose: read the recognised text of the document, page by page, and select, copy and share it. Text is never edited here (out of scope).

Reached from: D1.18, D2.15 (scrolled to that page), D9 text. Left by: back to the screen it came from.

Layout: a top bar with back, the document title and actions (copy all, share text, find); a scrolling column of page sections, each with a header "page n" (tappable to open the page in D2) and that page's lines in reading order as selectable text; lines with low confidence are shown in place, marked, and not selectable (DBB5.3); a page with no text says so; a page not yet recognised says so with its state. A small bottom note says the text comes from recognition on this device and may contain mistakes.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| D5.1 | Back | top bar | tap | none | Returns to the previous screen | enabled | button |
| D5.2 | Back | system | hardware back or edge swipe | none | Clears a selection first; otherwise as D5.1 | enabled | system |
| D5.3 | Text | body | long press | on a selectable line | Starts a selection at the word, with handles and a menu: copy, select all, share | none | screen-reader text selection works through the platform's own text actions |
| D5.4 | Selection handles | body | drag | selection active | Extends or shrinks the selection across lines and pages; low-confidence lines inside the range are skipped and the menu says how many were left out (DBB5.3) | none | platform text selection |
| D5.5 | Copy (selection menu) | menu | tap | selection active | Copies the selected text; a short confirmation shows (DBB5.5) | none | menu item, "copy" |
| D5.6 | Share (selection menu) | menu | tap | selection active | Opens the system share sheet with the selected text as plain text | none | menu item, "share text" |
| D5.7 | Copy all | top bar | tap | at least one page has text | Copies the selectable text of every finished page in order, pages separated by a blank line (DBB5.4) | disabled with reason until any text exists | button, "copy all text" |
| D5.8 | Share text | top bar | tap | as D5.7 | Offers two choices: share as text (the same text as D5.7, through the share sheet) or save as a text or Word file (X1 with the plain-text or Word format preselected, text RB8) | as D5.7 | button, "share text" |
| D5.9 | Page header | body | tap | none | Opens D2 at that page | enabled | heading and button, "page n, open page" |
| D5.10 | Low-confidence line | body | tap | none | Shows a short note that the app is unsure of this line, with "open page" to check it against the image in D2 at that line | none | static text whose label begins with "unsure:" so it is not told by style alone |
| D5.11 | Page not recognised | body | tap | page waiting, stopped or failed | Opens D7 | none | button, state in words |
| D5.12 | Find | top bar | tap | none | Opens a find bar on D5 that highlights matches in the text with the same rules as D6 (text RB5); next and previous scroll to them | enabled | button, "find in text" |
| D5.13 | Body | body | swipe up or down | long text | Scrolls | none | scroll container |
| D5.14 | Keyboard | anywhere | Ctrl or Cmd plus C, A, F | hardware keyboard, focus in text | Copy, select all on the page, find | none | none |
| D5.15 | Rotation | screen | none | none | Text reflows; the first visible line stays at the top; the selection is kept | none | none |
| D5.16 | Backgrounding | app | none | none | Same scroll position; app lock covers the text on return if due | none | none |
| D5.17 | Low storage | screen | none | none | Read-only on stored text; copy and share do not write app storage; share-as-file goes through X1 and its storage rules | none | none |
| D5.18 | Interrupted operation | screen | none | recognition finishes a page while D5 is open, or a page is edited and its text discarded (text RW1.4) | The page section updates in place without moving the user's reading position; a discarded page shows "waiting" again | none | changes announced politely |

States:

- First use or empty: no page has text yet: the body says the text is being prepared, shows progress as in D1.8 and links to D7. Copy all and share are disabled with that reason.
- One page: no page headers are needed; the single page's header still shows for the link to D2.
- Many pages: page headers stay pinned at the top while their section scrolls.
- Loading: page sections appear as their text is read (`scan.text.page`), in order.
- Failed: a page that failed recognition shows its typed reason in words (text RB1.4) and a retry link to D7. "Not found" closes with a note.
- Offline: identical.
- Largest text: lines wrap; nothing is cut; page headers wrap; the top bar actions move into a single overflow when they do not fit, keeping their labels.
- Dark theme: text and marks meet contrast in both themes; the low-confidence mark is a dotted underline plus a small leading symbol, not only a colour.
- Right-to-left: the layout mirrors; each line keeps its own text direction (all supported languages are left-to-right Latin, MVP B5.3).
- Rotation, backgrounding, low storage, interruption: rows D5.15 to D5.18.

### D6. Find in document

Purpose: find words inside the open document and step through every place they appear, highlighted on the page.

Reached from: D1.5, D2.17, a search result from L3 (opens D2 with D6 already filled with the search words, text RW4.4). Left by: close, back, or opening D1.

Layout: a find bar over D2's top bar with a text field, a match counter ("match k of n", or "no matches"), previous, next and close. The page under it shows highlights over every match on the page (text RB6). A results list MAY be opened below the bar showing each matching page with a short excerpt (new in book).

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| D6.1 | Find field | find bar | type | none | After a short pause, matches update; the viewer jumps to the first match at or after the current page; every match on that page is highlighted and the current one is marked more strongly with an outline | empty field shows no highlights | text field, "find in document" |
| D6.2 | Find field | find bar | keyboard enter | at least one match | Moves to the next match, as D6.4 | none | none |
| D6.3 | Previous match | find bar | tap | at least one match | Moves to the previous match, across pages, wrapping from the first to the last with a short note that it wrapped | disabled with no matches | button, "previous match" |
| D6.4 | Next match | find bar | tap | at least one match | Moves to the next match, across pages, wrapping with a note; the viewer pans and, when the match is small, zooms so the match is readable (DBB6.4) | disabled with no matches | button, "next match" |
| D6.5 | Match counter | find bar | tap | at least one match | Opens the results list: one row per matching page with page number, number of matches and an excerpt with the matched words marked by more than colour | none | button, "k of n matches, show list" |
| D6.6 | Result row | results list | tap | list open | Closes the list and jumps to the first match on that page | none | button, "page n, m matches" plus excerpt |
| D6.7 | Close | find bar | tap | none | Removes highlights and the bar; the viewer stays on the current page | enabled | button, "close find" |
| D6.8 | Back | system | hardware back or edge swipe | none | With the list open, closes the list; otherwise as D6.7 | enabled | system |
| D6.9 | Highlight | page | tap | on a highlight | Makes that match the current one; the counter updates | none | each highlight is an accessible element "match k of n" in reading order |
| D6.10 | Page | page | pinch, drag, swipe | find open | As in D2; highlights follow the page; paging keeps the find bar | none | as D2 |
| D6.11 | Keyboard | anywhere | Enter and Shift plus Enter; F3 and Shift plus F3 where available; Escape | hardware keyboard | Next, previous, close | none | none |
| D6.12 | Rotation | screen | none | none | Highlights redraw on the refitted page; the current match stays current | none | none |
| D6.13 | Backgrounding | app | none | none | Words and current match kept on return | none | none |
| D6.14 | Interrupted operation | screen | none | a page is edited while find is open and its text discarded | Matches on that page disappear; the counter updates; a note says that page is waiting for recognition | none | announced |

States:

- First use or empty field: no highlights, counter hidden.
- One match, many matches: counter shows k of n; wrapping note at the ends.
- No match: the counter says no matches. If some pages are not yet recognised, the bar adds that those pages are not searched yet, with a link to D7 (text RW4.5 applies here per page).
- Loading: matching runs on the stored index; on long documents the counter shows "searching" until complete; the first match is shown as soon as found.
- Failed: none typed for the user beyond "not found" of the document, which closes D2 with a note.
- Offline: identical.
- Largest text: the find bar grows to two rows (field above, counter and buttons below); nothing is dropped.
- Dark theme: highlights meet contrast on page images in both themes and carry an outline.
- Right-to-left: the bar mirrors; "next" follows the document order, which matches the paging direction of DBB3.6.
- Low storage: find does not write storage.

### D7. Recognition progress, stop, language

Purpose: see where recognition of this document stands, stop or resume it, retry failed pages, and recognise again in other languages.

Reached from: D1.8, D4.5, D5.11, D6 no-match link, D9 recognition. Left by: back or close.

Layout: a sheet with a heading stating the state in words; a progress bar with "pages done out of total" (text RB1.3); the languages used, with a change button; a list of pages with each page's state (waiting, recognising, done, no text found, stopped, failed with reason); actions at the bottom: stop or resume, retry failed pages, recognise again.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| D7.1 | Close | sheet | tap | none | Returns; recognition continues as it was | enabled | button |
| D7.2 | Back or swipe down | system | hardware back, edge swipe, swipe down | none | As D7.1 | enabled | system |
| D7.3 | Progress bar | sheet | none | none | Moves as pages finish; never moves backwards except when a page is queued again after an edit | none | progress indicator, "n of m pages recognised"; announced politely at most every few pages |
| D7.4 | Stop | bottom | tap | queued or running | Stops recognition of this document (text RW3.1, `scan.text.cancel`); finished pages keep their text; the heading says stopped | hidden when not running | button, "stop recognising this document" |
| D7.5 | Resume | bottom | tap | stopped | Queues unfinished pages only (text RW3.3, `scan.text.resume`) | hidden unless stopped | button, "resume recognising" |
| D7.6 | Retry failed pages | bottom | tap | at least one failed page | Queues the failed pages (`scan.text.retry` per page) | hidden when none failed | button, "try failed pages again" |
| D7.7 | Page row | list | tap | none | Opens D2 at that page | none | button, "page n" plus state |
| D7.8 | Page row | list | long press | page failed or done | Offers retry for that page alone | none | screen-reader action "retry this page" |
| D7.9 | Languages | sheet | tap change | none | Opens a list of supported languages (text RB3.1) with checkboxes; the device languages are preselected as in RB3.2 | at least one must stay checked; save disabled with reason otherwise | checkboxes, language names in their own language and in the app language |
| D7.10 | Recognise again | bottom | tap | not running; languages chosen | Confirms that the current text of every page will be replaced when the new text is ready (DBB7.4), then queues all pages (`scan.text.rerecognise`, new) | disabled while running; disabled with reason when the languages and recogniser version are unchanged and every page is done | button, "recognise again" |
| D7.11 | Stop all documents | sheet footer | tap | other documents are queued | Stops the whole queue (text RW3.1) after confirmation stating how many documents are affected | hidden when only this document is queued | button, "stop recognising all documents" |
| D7.12 | List | sheet | swipe up or down | many pages | Scrolls | none | list |
| D7.13 | Rotation | screen | none | none | Sheet stays; list position kept | none | none |
| D7.14 | Backgrounding | app | none | running | Recognition pauses while the app is not open (text RB1.2); the sheet shows "paused while the app is in the background" on return until work restarts | none | announced on return |
| D7.15 | Low storage | sheet | none | storing a page's text fails with storage full | That page is marked failed with "storage full"; the queue stops for this document and the heading says why | error | announced |
| D7.16 | Interrupted operation | sheet | none | the app was closed during recognition | On next launch unfinished pages are queued again automatically unless the user had stopped them (text RW3.4); the sheet shows them as waiting | none | none |

States:

- First use: the first time any recognition runs, the heading MAY add one line that recognition happens on this device and no text leaves it.
- One page: the page list is replaced by a single state line.
- Many pages: the list scrolls; failed pages are listed first.
- Loading: states come from `scan.text.status` and update live.
- Failed: per page typed reasons in words: damaged image, storage full, unsupported language (before start, text RB3.3), recogniser unavailable (the engine could not start; DBB7.6). Never a crash.
- Offline: identical; no network wording at all.
- Largest text: progress text wraps above the bar; page rows wrap; bottom actions stack vertically.
- Dark theme, right-to-left: the progress bar fills from the leading edge.
- Rotation, backgrounding, low storage, interruption: rows D7.13 to D7.16.

### D8. Business card to contact file

Purpose: turn a one-page scan of a business card into a contact file the user saves or shares, without the app touching the device's contacts (text RB9).

Reached from: D9 make contact, on a one-page document. Left by: save or share (system sheet, then back to D1), cancel, back.

Layout: a page with the card image at the top (tap to open D2), then a form of proposed fields: name (given and family), organisation, job title, phone numbers (each with a kind: mobile, work, other), email addresses, web address, postal address, and a note field. Each field shows the proposed value, a clear button, and a "move to" action. Below the form, a "text not used" area lists recognised lines that went into no field, each of which can be added to a field. At the bottom: save or share contact file, and cancel.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| D8.1 | Card image | top | tap | none | Opens D2 on the card to check details | enabled | image button, "card image, open" |
| D8.2 | Any field | form | tap | none | Edits the value with the right keyboard (phone, email, web) | enabled | text field labelled by field name |
| D8.3 | Any field | form | keyboard enter | none | Moves to the next field | none | none |
| D8.4 | Clear field | in field | tap | field not empty | Empties the field | hidden when empty | button, "clear" plus field name |
| D8.5 | Move to | beside field | tap | field not empty | Offers the other fields; the value moves there (added to a list field, or replacing an empty single field; asks before replacing a filled one) | none | button, "move" plus field name |
| D8.6 | Phone kind | beside phone | tap | phone present | Cycles or offers mobile, work, other | none | button, "phone type" plus current |
| D8.7 | Add another | under list fields | tap | none | Adds an empty phone, email or address | none | button, "add phone" and so on |
| D8.8 | Unused line | text not used | tap | none | Offers the fields to add this line to | none | button, the line text, "add to field" |
| D8.9 | Unused line | text not used | long press | none | Copies the line | none | screen-reader action "copy" |
| D8.10 | Save or share | bottom | tap | at least one field has a value | Writes the contact file (`scan.text.write_contact`) and opens the system save or share sheet; on return D8 closes to D1 with a short confirmation | disabled with reason "add at least one detail" when all fields are empty (text failure "empty contact") | button, "save or share contact file" |
| D8.11 | Cancel | bottom or top | tap | none | Asks to discard edits if any were made; then closes. Nothing is stored (text RB9.5) | enabled | button, "cancel" |
| D8.12 | Back | system | hardware back or edge swipe | none | As D8.11 | enabled | system |
| D8.13 | Form | page | swipe up or down | none | Scrolls | none | scroll container |
| D8.14 | Rotation | screen | none | none | Form keeps values and focus | none | none |
| D8.15 | Backgrounding | app | none | none | Edits kept while the app is alive; if the system ends the app, edits are lost and the next open proposes again (nothing stored, RB9.5) | none | none |
| D8.16 | Low storage | screen | none | writing the file fails with storage full | The form stays with its values; a note says storage is full | error | announced |
| D8.17 | Interrupted operation | screen | none | the system share sheet is dismissed without saving | D8 stays open with the values so the user can try again | none | none |

States:

- First use: a one-line note under the heading says the app does not read or change the phone's contacts; the file goes wherever the user sends it (text RB9.3, RB9.4).
- Empty proposal: if nothing could be placed, every recognised line is in "text not used" and the form is empty.
- Loading: "Reading the card" while `scan.text.propose_contact` runs; if recognition has not finished, the screen offers to finish it first and shows D7's progress inline.
- Failed: "more than one page": the menu entry is disabled with that reason (D9), so the screen is not reached. "Not recognised": as loading. "Empty contact": D8.10 disabled with reason.
- Permission denied: no permission is asked; contacts permission is never requested (text RB9.4).
- Offline: identical.
- Largest text: each field label sits above its value; the form scrolls; buttons stack.
- Dark theme, right-to-left: mirrored layout; phone numbers, emails and web addresses keep left-to-right order inside the field.

### D9. Document more menu

Purpose: one list of every action on the document, grouped, so that features owned by other chapters are found from the document.

Reached from: D1.7. Left by: choosing an item, back, or tapping outside.

Layout: a sheet with groups: document (rename, info, move to folder, larger or smaller pages), text (recognised text, find, recognition, make contact), pages (edit pages, page grid and reorder, add pages), PDF tools (merge with others, split, sign, redact, stamps, print), and at the end delete. Each item has an icon and a text label; disabled items stay visible with the reason.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| D9.1 | Rename | document | tap | none | Opens D3 | enabled | menu item |
| D9.2 | Info | document | tap | none | Opens D4 | enabled | menu item |
| D9.3 | Move to folder | document | tap | none | Opens L9 | enabled | menu item |
| D9.4 | Larger or smaller pages | document | tap | more than one page | As D1.14 | none | two menu items |
| D9.5 | Recognised text | text | tap | none | Opens D5 | enabled | menu item |
| D9.6 | Find | text | tap | none | As D1.5 | enabled | menu item |
| D9.7 | Recognition | text | tap | none | Opens D7 | enabled; label shows state | menu item |
| D9.8 | Make contact | text | tap | one-page document | Opens D8 | disabled with reason "only for one-page documents" otherwise | menu item |
| D9.9 | Edit pages | pages | tap | none | Opens E2 | disabled with reason while busy | menu item |
| D9.10 | Page grid and reorder | pages | tap | more than one page | Opens E4 | disabled with reason on one page | menu item |
| D9.11 | Add pages | pages | tap | under page limit | As D1.15 | as D1.15 | menu item |
| D9.12 | Merge with other documents | PDF tools | tap | none | Opens X4 with this document first | enabled | menu item |
| D9.13 | Split | PDF tools | tap | more than one page | Opens X5 | disabled with reason on one page | menu item |
| D9.14 | Sign | PDF tools | tap | none | Opens X6 then X7 | enabled | menu item |
| D9.15 | Redact | PDF tools | tap | none | Opens X8 | enabled | menu item |
| D9.16 | Stamps | PDF tools | tap | none | Opens X10 | enabled | menu item |
| D9.17 | Print | PDF tools | tap | none | Opens X11 | enabled | menu item |
| D9.18 | Delete | end | tap | none | Opens L15; on confirm the document goes to Recently deleted (MVP B13) and D1 closes with a note offering to undo | enabled | menu item, marked as destructive by words and position, not only colour |
| D9.19 | Back or tap outside | system | hardware back, edge swipe, tap on dimmed area, swipe down | none | Closes the menu | enabled | system |
| D9.20 | Rotation, backgrounding | screen | none | none | Menu stays open; item states refresh | none | none |

States: the same list for every document; items unavailable for the document's kind or size are disabled with the reason, never hidden (so the user learns they exist); largest text makes the sheet full height and scrollable, labels wrap; dark and right-to-left follow the system; offline identical; low storage and interruption do not apply to the menu itself.

## 5. Workflows

### DW1. Open and read a document

1. The user opens a document from the library (L2, L3, L4). D1 shows title, state chip and thumbnails (D1.11).
2. The user taps a page. D2 opens at that page (D2.1 to D2.7).
3. The user double taps to read a detail (D2.2), pans (D2.5), double taps back to fit (D2.3), and swipes to the next page (D2.6) or uses the buttons (D2.12, D2.13).
4. Back (D2.9) returns to D1 with that page focused.
Branches: damaged page (D2 failed state); document deleted elsewhere (D2.26, D1 failed state); app lock due on return (D1.22).

### DW2. Rename with a suggestion

1. Recognition finishes on a document whose title is still the default. D1 shows up to three suggestions (D1.9).
2. The user taps one; D3 opens with it filled in (D3.4). The user edits or saves (D3.6).
3. Or the user dismisses the banner (D1.10); suggestions stay hidden for that document, but D3 still shows them as chips when opened by D1.3, until the title changes (DBB4.3).
Branches: invalid title (D3.6 disabled with reason); storage full (D3.12); document deleted (D3.13).

### DW3. Copy or share text

1. The user opens D5 (D1.18, D2.15, D9.5).
2. Long press selects (D5.3); handles extend (D5.4); copy (D5.5) or share (D5.6).
3. Or copy all (D5.7), or share text (D5.8), which either shares text or goes to X1 for a text or Word file (text RB8).
4. From D2, the user can long press a line on the image (D2.8) to copy it without leaving the page.
Branches: no text yet (D5 empty state, link to D7); unsure lines (D5.10) are not selectable and are left out of copies with a count (DBB5.3).

### DW4. Find in a document

1. The user taps find (D1.5 or D2.17) and types (D6.1).
2. The viewer jumps to the first match and highlights all matches on the page.
3. Next and previous (D6.3, D6.4) move across pages; the counter shows k of n; the list (D6.5) shows matching pages.
4. Close (D6.7) removes highlights.
Branches: no match (D6 no-match state with unrecognised pages noted); search result from L3 opens with words prefilled.

### DW5. Manage recognition

1. The user taps the state chip (D1.8). D7 shows progress.
2. The user stops (D7.4) and later resumes (D7.5); finished pages keep their text.
3. Failed pages are retried (D7.6, D7.8).
4. The user changes languages (D7.9) and recognises again (D7.10); old text stays in use until each page's new text is ready.
Branches: app backgrounded (D7.14); storage full (D7.15); app closed (D7.16).

### DW6. Business card to contact file

1. The user scans a card as a one-page document and opens D9, make contact (D9.8).
2. D8 proposes fields (text RB9.2). The user checks against the image (D8.1), edits (D8.2), moves (D8.5) or adds unused lines (D8.8).
3. Save or share (D8.10) writes a vCard file and opens the system sheet. The system or another app adds it to contacts.
Branches: more than one page (D9.8 disabled); recognition not finished (D8 loading); empty (D8.10 disabled); share dismissed (D8.17).

## 6. Behaviours

### DBB1. Document view

1. D1 MUST open and show the title and page placeholders without waiting for any rendering or recognition.
2. Thumbnails MUST show each page's current look and rotation (page-editing PB3.3) and MUST be read from encrypted storage only (MVP B9.2).
3. The page order shown MUST equal the document's stored order; position numbers start at 1.
4. Every document tool MUST be reachable from D1 in one touch on the action bar, and every page tool in one long press on the page (book index section 6). D9 lists them all again, grouped.
5. An action not available for this document (size, kind, busy) MUST stay visible, disabled, with the reason in words.
6. The thumbnail size choice of D1.14 is a UI preference for the whole app (new in book).

### DBB2. Recognition state on the document

1. D1 MUST show recognition state as one of: waiting, recognising with pages done out of total, stopped, some pages failed, done.
2. The state is derived from `scan.text.status` and MUST update live while D1 is open.
3. "Done" SHOULD be shown once after completion and then hidden, so a finished document has a quiet status strip.
4. State changes MUST be announced to screen readers politely and not more than once per finished page.

### DBB3. Page viewer

1. D2 MUST open at the chosen page at fit, which shows the whole page inside the screen with no cropping.
2. Zoom ranges from fit to a maximum at which one image pixel is shown larger than one screen pixel by a fixed factor; the factor is an owner decision (Open question 2). Zoom never goes below fit after release.
3. Double tap at fit MUST zoom to a step between fit and maximum centred on the tapped point; double tap when zoomed MUST return to fit.
4. The viewer MUST show the screen-size rendering first and SHOULD add sharper detail for the visible area when zoomed, from `scan.page.render` at a larger size; sharper detail is kept only in memory or encrypted storage.
5. Swipe between pages MUST happen only at fit, or when zoomed and the page is already at the edge in the swipe direction; otherwise a drag pans.
6. In right-to-left layouts, the next page MUST come from the left side and previous from the right, matching the reading direction of the interface; page images are never mirrored. Buttons and keyboard follow the same order.
7. Every gesture in D2 MUST have a button or screen-reader action alternative (D2.11 to D2.13, zoom actions in D2.2 to D2.5).
8. Copy page image (D2.18) copies the page as currently shown (look and rotation, without markings unless the owner decides otherwise) to the clipboard, marked sensitive where the platform allows (DBB5.5).
9. Markings (retouch XB3, from 1.1) and redaction previews are shown on the page in D2 when present; highlights from D6 are drawn above them.

### DBB4. Rename and suggestions

1. Renaming follows `scan.document.rename` and MVP B10.4 (1 to 80 characters after trimming). The sheet MUST show the reason for any refusal in words before save is tried.
2. Suggestions follow text RB7: at most three, in this order: the most prominent line on page 1, that line with a date found in the text, the date alone; duplicates are removed.
3. Suggestions are offered only while the title is the default title of MVP B14. Once the user changes the title, no suggestion is offered for that document again, even if the title is changed back.
4. A rename can be undone while D1 stays open, through a short undo note after save (new in book); after D1 closes the user renames again.
5. A suggestion MUST never be applied without the user's save (text RB7.1, MVP B14.4).

### DBB5. Recognised text

1. D5 MUST show each finished page's lines in reading order (text RB2.1), separated by page headers.
2. Text is read-only. There is no edit mode (text section 1).
3. Low-confidence lines MUST be shown in place and marked by a symbol and a label word, not only by colour or style, and MUST NOT be selectable or copied (MVP B5.6, text RB4.2). When a selection or copy all skips such lines, the confirmation says how many lines were left out.
4. Copy all MUST copy the selectable text of finished pages in page order, pages separated by a blank line, and MUST say when some pages are not finished.
5. Copied text is placed on the system clipboard marked as sensitive where the platform offers it (Android clipboard sensitive flag; iOS local-only clipboard with expiry where available), so it is not shown in clipboard previews or synced by the system (new in book).
6. In D2, a long press on the page selects a whole recognised line when its box is under the finger (text RB2.1 boxes); handles extend the selection to neighbouring lines in reading order (new in book). The same low-confidence rule applies.
7. Share text sends plain text through the system share sheet; it never writes a file in app storage outside encryption. Sharing as a file goes through X1 (text RB8).
8. Lines MUST be laid out as text, so the platform screen reader can read them, and the user's text size MUST apply.

### DBB6. Find in document

1. Matching MUST follow text RB5.1 to RB5.5 (whole words or prefixes, all words, case and accent insensitive, Unicode normalisation, hyphenated line ends).
2. Find in document searches only this document's recognised text and, for imported PDFs, their own text (text RW2); the title is not searched.
3. A match is a place where one of the typed words matches; the counter counts places, in document order: page order, then reading order within a page. A page matches only when all typed words occur in the document (text RB5.2); this keeps find consistent with library search.
4. Moving to a match MUST bring it fully into view; when the match would be smaller than a readable size at fit, the viewer zooms to make it readable.
5. Highlights follow text RB6: word boxes when known, otherwise the line box; the current match is marked differently from the others by outline, not only colour.
6. The screen reader announces "match k of n, page p" on each move (text RB6.3).
7. Pages not yet recognised MUST NOT be reported as having no match; the bar says they are not searched yet.

### DBB7. Recognition progress, stop and language

1. D7 shows progress as pages done out of total (MVP B12.2, text RB1.3).
2. Stop, resume and retry follow text RW3 and RB1.4.
3. Language choice for a document defaults to the app's language set (text RB3.2). Choosing other languages in D7 applies to recognise again for this document only, and is remembered on its page text (MVP section 7 already stores language per page), so later retries use the same languages (new in book; Open question 3).
4. Recognise again keeps the existing text of each page in use for search, D5 and export until that page's new text is stored; then it replaces it. Stopping recognise again keeps the old text for unfinished pages.
5. Recognise again MUST be refused with "busy" while recognition of the document is running (MVP B12.4).
6. When the recogniser cannot start (model missing or damaged), every page waits with the typed reason "recogniser unavailable"; the app keeps working without text features and does not delete any stored text.

### DBB8. Business card to contact file

1. Follows text RB9 in full: one-page documents only, editable proposals, vCard 4.0 file, no contacts permission, nothing stored.
2. Every recognised line that is not placed in a field MUST be listed as unused so nothing recognised is silently dropped.
3. A value moved between fields keeps its text exactly.
4. The file name is the contact's name when present, otherwise the document title, with unsafe characters replaced (as pdf-tools TW2.5).
5. Low-confidence lines MAY be proposed; a field filled from one shows the unsure mark of DBB5.3 until the user edits or confirms it.
6. Including the card image in the contact file is off by default (Open question 5).

### DBB9. Document info

1. D4 is read-only except for the shortcuts to rename, move and recognition.
2. Stored size is the space the document's encrypted data takes in app storage, shown rounded in the user's locale; the label says it is the size on this device, not an export size.
3. Dates and numbers follow the user's locale; times show in the device time zone.

### DBB10. Menu

1. D9 lists every document action of every chapter, grouped as in the D9 layout.
2. An item never leads to an offer, purchase or locked state (MVP B11).

### DBB13. Tools in place (owner feedback 2026-12-09)

1. A page tool opened from D1 or D2 MUST open its focused screen or sheet directly (E1, E3, E5, E6, X1, X7) and MUST return to the screen it was opened from, with the change applied and undoable. It MUST NOT pass through E2.
2. The D1 action bar MUST keep the same order on every document; tools that do not apply are disabled with the reason, never removed.
3. At text scale 2.0 the action bar keeps every tool reachable by scrolling; labels wrap under icons and no tool moves into a menu only.

### DBB11. Undo and safety

1. Rotation from D2.18 is undoable while D1 is open (page-editing EW4).
2. Rename is undoable while D1 is open (DBB4.4).
3. Delete from D9 moves the document to Recently deleted (MVP B13) and offers undo for a short time on the previous screen.
4. No screen in this chapter writes text, images or titles to a readable cache or log (MVP B9.2).

### DBB12. Accessibility

1. Each screen's focus order follows its visual reading order; in right-to-left layouts it mirrors.
2. Every gesture has a non-gesture alternative (DBB3.7, D9 for D1.14, menu actions for long presses).
3. At text scale 2.0 no control carrying meaning is cut off; labels wrap and bars grow.
4. Highlights, selection, unsure marks, the current match and the chosen suggestion each carry a non-colour mark.
5. With a screen reader on, D2's chrome stays visible and page content exposes recognised lines as a list the reader can step through (new in book), with unsure lines labelled.

## 7. Commands

Existing commands used, unchanged: `scan.document.get`, `scan.document.rename`, `scan.document.move`, `scan.document.delete`, `scan.page.list`, `scan.page.render`, `scan.page.rotate`, `scan.page.read_codes`, `scan.text.status`, `scan.text.page`, `scan.text.cancel`, `scan.text.resume`, `scan.text.retry`, `scan.text.set_languages`, `scan.text.search`, `scan.text.suggest_titles`, `scan.text.export_plain`, `scan.text.export_word`, `scan.text.propose_contact`, `scan.text.write_contact`, `scan.job.cancel`.

Proposed by this chapter:

| Command | Status | Input | Output | Failures |
| --- | --- | --- | --- | --- |
| `scan.document.info` | new | document | title, folder, kind, page count, created and changed times, stored size, page size summary, looks in use, recognition summary (done out of total, languages, recogniser version), markings count, for imported PDFs source file name and own-text flag | not found |
| `scan.text.find` | new | document, words | matches in document order: page, line, word boxes or line box; and pages not yet searched | not found |
| `scan.text.rerecognise` | new | document or page, languages | pages queued; progress through `scan.text.status` | not found, unsupported language, busy |
| `scan.text.dismiss_suggestions` | new, only if the owner chooses database storage for the dismissed flag (text section 7) | document | — | not found |

`scan.text.find` could instead be `scan.text.search` with a document scope; the owner decides (Open question 7). Copy and share of selected text need no command: the UI reads `scan.text.page` and hands text to the platform.

## 8. Data (proposal, human-locked)

No new entities. Uses Document, Page, Page text (0005) and Job (0007) as approved.

- Per-document language choice (DBB7.3): stored as the language already recorded on each page's text; no new field if the owner agrees.
- Dismissed title suggestions: as text section 7, a flag per document or a UI preference; owner decides.
- Thumbnail size (D1.14), first-use hints seen: UI preferences, not database data.
- Viewer page and zoom, find words, D8 form values: kept in memory only, never stored.
- Stored size for D4: computed from stored file sizes (0002), not stored.

## 9. Defaults

| Setting | Default | Where the user changes it | Why |
| --- | --- | --- | --- |
| Automatic recognition after saving a document | On; every saved or edited page is queued (text RW1.1) | Stopped per document in D7, or for all documents in D7.11 and settings L11 | Search by words (MVP J3) needs text without the user asking; recognition is free and on-device |
| Recognition languages | Supported device languages (text RB3.2) | Settings L11 for all; D7.9 per document | Most users scan in the language their phone is set to |
| Viewer zoom on open | Fit whole page | Pinch or double tap in D2 | The user first sees the whole page, as on paper |
| Thumbnail size in D1 | Medium, set by screen width | Pinch in D1 or D9.4 | Readable page numbers on phones; more columns on tablets |
| Low-confidence lines in D5 | Shown, marked, not selectable | Not a setting (text RB4.3) | The user sees everything the app found and knows what to check |
| Title suggestions | Shown when the title is the default | Dismiss per document (D1.10) | Suggestions help without renaming by themselves |
| Card image in contact file | Off | D8 option if the owner adds one (Open question 5) | Smaller file, nothing beyond what the user typed or checked |
| Copied text clipboard marking | Marked sensitive where the platform allows | Not a setting | Scanned text is personal data |

## 10. Acceptance checks

1. D1 shows the title and as many page placeholders as the document has pages before any thumbnail rendering completes.
2. The order of thumbnails in D1 equals `scan.page.list` order for any permutation applied by `scan.page.reorder`.
3. In D2, swiping forward from page k shows page k+1, and in right-to-left layouts the same swipe direction shows page k-1; page images are equal in both layouts.
4. After double tap at fit and double tap again, the visible area equals the fit area.
5. Zoom after release is never below fit and never above the maximum.
6. Every D2 gesture has an equivalent action reachable by a screen reader, checked by a test that drives D2 only through accessibility actions.
7. A suggestion is never applied without save: after showing and dismissing suggestions, the title equals the default title.
8. A document whose title was changed by the user never shows suggestions again.
9. Copy all from D5 on a generated document with known words returns those words in page order and excludes lines below the low-confidence threshold; the confirmation's left-out count equals the number of such lines.
10. Find in document with a word that appears r times in finished pages reports r matches, in page order then reading order.
11. Find on a document with unfinished pages never reports those pages as having no match.
12. Find typed without accents matches the accented word, and the reverse (text RB5.3).
13. Stopping recognition in D7 leaves finished pages' text unchanged; resuming recognises only unfinished pages (MVP acceptance 16).
14. Recognise again with a different language keeps the old text searchable until each page's new text is stored.
15. D8 on a generated card with known name, phone and email produces a vCard that an independent parser reads with those values (text acceptance 12), with no contacts permission requested at any point.
16. Every recognised line of a card appears either in a D8 field or in the unused list.
17. Every screen in this chapter works with the network disabled and no network request is made.
18. At text scale 2.0, no D-screen control label is cut short (golden tests per screen in both themes and both directions).
19. No file outside encrypted storage contains a marker word from a document after opening D1, D2, D5, D6 and D8 on it (MVP acceptance 9).
20. No D-screen offers a purchase or shows a locked state (MVP acceptance 19).

## 11. Where Brick differs

- Recognition is automatic, on the device, free and unlimited; there is no page allowance, no server step and no subscription for text, find, suggestions or contacts.
- Text never leaves the device by itself; copies are marked sensitive on the clipboard where the platform allows.
- No account, no cloud, no ads, no watermark, no upsell anywhere in the document screens.
- The app never asks for the contacts permission; a business card becomes a standard contact file the user sends where they like.
- Low-confidence text is shown honestly and marked rather than hidden or silently mixed in.
- Recognised text is read-only in 1.0; the user checks it against the page image instead of editing.
- Suggestions never rename a document by themselves.
- Every gesture has a button or screen-reader alternative, and paging follows right-to-left layouts.

## 12. Open questions for the owner

1. Low confidence in copies versus exports: D5 copy leaves unsure lines out (MVP B5.6, text RB4.2), but plain-text and Word export include them unmarked (text RB8.4), and D5.8 "share as text" sits between the two. Proposed: share as text behaves like copy (unsure lines left out, with a count), and only file export includes them. Alternative: add an "include unsure lines" switch to D5.
2. Maximum zoom in D2: what multiple of the image's own pixel size is the limit? Proposed: a relation the owner fixes, the same on every device.
3. Per-document languages: should recognise again in D7 remember its languages for that document (DBB7.3), or always use the app-wide setting?
4. Automatic recognition switch: rival apps often keep recognition opt-in. Should settings L11 offer an off switch for automatic recognition (for battery), with documents then recognised only when opened in D7? Proposed: yes, default on.
5. Card image in the contact file: offer an option to include the card image (RFC 6350 allows a photo)? Proposed: off by default, offered as a switch in D8.
6. Business card detection: should the app notice that a one-page scan looks like a card and show a hint on D1? Proposed: no in 1.0; make contact is always in D9 for one-page documents.
7. `scan.text.find` as a new command, or `scan.text.search` extended with a document scope?
8. Should copy page image (D2.18) include markings (1.1) and redaction previews? Proposed: include markings, as the user sees them.
9. Adding captured pages to an imported PDF document (D1.15): allowed (pages appended as scanned pages at export) or refused with a reason? Not decided in the pdf-tools spec.
10. Several cards in one scan: refused (one card per document) as RB9.1 implies, or split into several contacts later?
11. A text-only reading mode in D2 (recognised lines reflowed over the page at large text) for low-vision users: in 1.0 or later? Proposed: later; D5 covers the need.

## 13. Sources

| Source | Used for | Date |
| --- | --- | --- |
| `brick-scan-mvp.md`, `brick-scan-text.md`, `brick-scan-page-editing.md`, `brick-scan-pdf-tools.md`, `brick-scan-retouch.md`, `brick-scan-capture.md` | Decisions, limits, commands and behaviour ids this chapter builds on | 2026-12-09 |
| Owner brief for the BrickScan spec book (screen map, rules) | Screen ids, sections, defaults table | 2026-12-09 |
| Public help centre pages, store listings, release notes and user guides of four mobile document scanner apps and two built-in phone scanners (listed on the owner's audit page) | Which document, viewer, rename, text, find, recognition and business card behaviours users expect | 2026-12-09 |
| Apple Human Interface Guidelines (gestures, sheets, text selection) and Material Design guidance (bottom sheets, menus) | Gesture alternatives, sheet dismissal, menu grouping | 2026-12-09 |
| Android developer documentation on the clipboard (marking sensitive content) and iOS pasteboard options (local only, expiry) | DBB5.5 | 2026-12-09 |
| WCAG 2.2 (1.4.1 use of colour, 1.4.4 resize text, 2.5.1 pointer gestures, 4.1.3 status messages) | Accessibility rules in every screen | 2026-12-09 |
| RFC 6350 (vCard 4.0) | Contact file fields and optional photo | 2026-12-09 |
| Unicode Standard Annex 15 and case folding data | Find matching, by reference to text RB5 | 2026-12-09 |

No competitor application, binary, bundle, source code or screenshot was used.
