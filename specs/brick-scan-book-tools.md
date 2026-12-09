# Brick Scan spec book, area T: the tools hub — behavioural specification

Status: draft for owner review, 2026-12-09. Written with the `brick-clean-room-spec` skill by an observer session that read no Brick source code. The hub's shape comes from a screenshot the owner took of a commercial scanner's tools tab, and from using that app as a user on the owner's iPhone 15 on 2026-12-09 (taps and screenshots through a test helper the owner approved; no view hierarchy or accessibility data was read). That app is named only on the owner's audit page. Tool names, icons, artwork, grouping wording and order are not copied: every name below is our own, and each tool leads to a Brick screen that the other chapters already define, or to a new one defined here. Commit messages were read only to mark what is already built; no code was read.

MUST, SHOULD and MAY are used as in RFC 2119. Behaviour ids are TBB1 to TBB8. Screens are T1 to T4.

## 1. Scope

In scope: a "Tools" destination in the app's main navigation that lists every tool Brick Scan offers, grouped by what the user wants to do. It covers each tool's entry, what the user is asked first (a document, a page, the camera or a file) and where the tool leads, plus the search over tools. It also covers four new small tools that no chapter has yet: long picture from a PDF (T2), pictures from a PDF (T3), counting objects in a photo (T4), and the date and place stamp on capture (C3.45).

Out of scope, product-wide (MVP scope line and text spec): anything that needs the network or an account, including AI chat, AI solving of homework, cloud translation, links, fax and sending to a computer. Also out of scope: conversion to spreadsheet or presentation files, maths-formula recognition, handwriting recognition, restoring or colourising old photos with a model, and the hub's promotional banner and "what's new" feed. These are listed in section 9 so the owner can revisit them.

## 2. Principles

1. Tools where the user is: the hub is one more way in. It never becomes the only way to reach a tool (book section 6). Each tool here is also reachable from the document or page where it applies.
2. Offline and free: every tool in the hub works with the network off. None is locked, counted or watermarked (MVP B11).
3. Honest list: a tool that is planned but not built is not shown. A tool shown but unavailable for the current choice says why (book section 6.5).
4. Accessible: every tile has a label, the grid reflows at text scale 2.0, and the order follows reading order in both directions.

## 3. Jobs

- TJ1. When I know what I want to do but not where it lives, I want one place listing every tool, so that I can find it without opening a document first.
- TJ2. When I pick a tool, I want it to ask me only for what it needs (which document, which pages, or the camera), so that I reach the result in as few steps as possible.
- TJ3. When the list is long, I want to type a word and see the matching tools.

## 4. Screens and controls

### T1. Tools hub

Purpose: list every tool, grouped. Reached from the main navigation (a "Tools" item beside Home), and from the home quick tools' "all tools" tile (L2). Left by another navigation item or by opening a tool.

Layout: a title, a search button, then groups, each with a heading and a grid of round tiles (icon above a one- or two-line label). Four tiles per row on a phone in portrait, more on wider screens. Groups and tiles, in our words:

| Group | Tile (our words) | Asks first | Leads to | State in Brick |
|---|---|---|---|---|
| Scan | Scan pages | nothing | C3 viewfinder, document mode | built |
| Scan | ID card copy | nothing | C3 in ID card mode, C5, C13 | built (one sheet or one side per page, 043f56e) |
| Scan | Book pages | nothing | C3 in book mode, C6 | specced (C6); build state not confirmed |
| Scan | Business card | nothing | C3 business card guide C12, then D8 | specced, 1.0 M5 |
| Scan | Read text from paper | nothing | C3, then after save D5 recognised text opens at once | built (text recognition on device) |
| Scan | Whiteboard or slide | nothing | C3 with the whiteboard look chosen for new pages (TBB4) | new, look only |
| Scan | Read a QR code | nothing | C3 with a code-only hint; a found code opens C7 without taking a page (TBB5) | partly built (codes found after capture, d6d7b10) |
| Scan | Count things | nothing | T4 | new, 1.1 |
| Scan | Photo with date stamp | nothing | C3 with the stamp switched on (C3.45) | new |
| Import | Pictures from Photos | nothing | C8.1 | built |
| Import | Files (pictures and PDFs) | nothing | C8.2 | built |
| Convert | Text or Word file | a document | X1 with the text or Word format chosen | built (2c2adea) |
| Convert | Pictures from a PDF | a document | T3 | new; X1 picture format covers most of it |
| Convert | One long picture | a document | T2 | new |
| Edit | Sign | a document, then a page | X6 then X7 | built |
| Edit | Watermark | a document | X9 | specced (X9) |
| Edit | Erase marks or fingers | a document, then a page | E5 eraser | built (c349570) |
| Edit | Black out | a document | X8 redaction | built (28b73af) |
| Edit | Text and date stamps | a document | X10 | built (stamps placed and turned) |
| Edit | Merge | two or more documents | X4 | built (3069d16) |
| Edit | Take out pages | a document | X5 split, with "pick pages" selected | built (44b516a) |
| Edit | Reorder pages | a document | E4 page grid in reorder state | built |
| Edit | Password for a PDF | a document | X1 with the password step X3 | specced (X3) |
| Edit | Make the file smaller | a document | X1 with the file size target row open | specced (pdf-tools size target) |
| Utilities | Print | a document | X11 | built (8cfe36d) |
| Utilities | Lock the app | nothing | L11 app lock settings | built (9bf2077) |

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| T1.1 | Tool tile | grid | tap | none | a tool that asks nothing opens its screen. A tool that needs a document opens T1.6 first, and one that needs pages opens T1.6 then a page picker (TBB2) | a tile whose tool cannot run now (camera missing, storage full) stays visible and says why on tap | button, label is the tile name; hint says what it asks for |
| T1.2 | Tool tile | grid | long press | none | a short description of the tool in a small sheet, with "open" | — | the description is the accessibility hint, so no gesture is needed |
| T1.3 | Search | top bar | tap | none | a field opens over the title; before typing it lists the tools the user opened most recently (never a promoted list); typing filters tiles across groups by name and by a few words we give each tool (for example "compress" finds "make the file smaller"); empty groups hide; no match shows the empty state with "scan pages" as its action | — | search field "Find a tool"; results count announced |
| T1.4 | Group heading | above each grid | none | none | static | — | heading |
| T1.5 | Grid | screen | swipe up or down | more than fits | scrolls; the title collapses into the top bar | — | list of groups |
| T1.11 | Tool start page | full screen | none | tool needs a document or file | before the picker, a short page with the tool's name, one line on what it does and a small drawing of the result, then source tiles: my documents (T1.6), photos, files. Only the sources the tool can use are shown. One touch less is allowed: when the user opened the tool from a document, this page is skipped | — | heading, then buttons "From my documents", "From photos", "From files" |
| T1.6 | Document picker | full-screen sheet | tap a document | tool needs a document | the library list with thumbnails, search and folder pills, one choice (or several for merge). Each row can be opened in a full-size preview before choosing (book section 6.4). Choosing continues into the tool | documents that the tool cannot use (an imported PDF it cannot change, a busy document) are shown with the reason and cannot be chosen | list, each row "Choose <title>" |
| T1.7 | Empty library | T1.6 | none | no documents | the shared empty state: no documents yet, with "scan pages" and "import" | — | — |
| T1.8 | Back | system | back | T1.6 open | closes the picker, back to T1 | — | — |
| T1.9 | Rotation, text size | device | rotate, text 2.0 | none | the grid reflows to fewer, wider tiles at large text; labels wrap to two lines and are never cut | — | — |
| T1.10 | Right to left | layout | none | RTL language | groups and tiles run from the trailing edge; icons are not mirrored except arrows | — | — |

States: loading shows the grid at once (tiles are static); errors appear only inside tools; offline identical.

### T2. One long picture (new)

Purpose: turn a document's pages into one tall picture, for messaging apps that show pictures better than PDFs. Reached from T1 after choosing a document, and from X1 as a picture-format option.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| T2.1 | Preview | middle | swipe up or down | none | the pages one under another as they will appear, scaled to one width, with a thin gap between them | — | image "Long picture of N pages" |
| T2.2 | Pages | top | tap | two or more pages | page picker with checks; unticked pages are left out | — | button "Choose pages, k of N" |
| T2.3 | Gap | options | tap | none | none or a small gap between pages | small gap by default | segmented control |
| T2.4 | Share | bottom, primary | tap | at least one page | builds the picture (progress if long), then the system share sheet | disabled with zero pages; refused with a reason above the picture height limit (TBB6) | button "Share long picture" |
| T2.5 | Save to Photos | bottom | tap | photo permission | as share, written to the phone's photos after a plain explanation (suite rule 55) | — | button |
| T2.6 | Back | top / system | tap / back | none | closes, nothing stored | — | — |
| T2.7 | From photos instead | start page T1.11 | tap | none | picks pictures (for example screenshots) instead of a document; where neighbouring pictures repeat the same strip at their joining edges, the repeat is removed so the long picture reads continuously; the user can turn that off (TBB6.3) | on by default | switch "Remove repeated overlap" |

### T3. Pictures from a PDF (new, thin)

Purpose: get each page as its own picture. This is X1 with the picture format, page choice and "save to Photos" together; T3 is the same sheet opened with those preset, not a separate screen. Rows as X1, plus:

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| T3.1 | Save all to Photos | X1 bottom bar | tap | picture format | one picture per chosen page written to the phone's photos in page order, with a result note "k pictures saved" | — | button |

### T4. Count things (new, 1.1)

Purpose: count repeated objects in a photo (boxes, pipes, coins) on the device. Reached from T1.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| T4.1 | Viewfinder | screen | tap shutter | camera | takes one photo; each object found gets a numbered dot and the total shows at the top | — | announcement "N found" |
| T4.2 | Dot | photo | tap | result shown | removes a wrong dot; total updates | — | each dot is a button "Item k, remove" |
| T4.3 | Photo | photo | tap empty area | result shown | adds a dot there; total updates | — | button "Add item" |
| T4.4 | Save | bottom | tap | result shown | saves the photo with its dots and total as a one-page document titled with the total and date | — | button |
| T4.5 | Retake | bottom | tap | result shown | back to T4.1 | — | button |

### C3. Viewfinder: date stamp row (new)

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| C3.45 | Date stamp switch | settings card C3.34 | tap | none | when on, each new page gets a stamp with the date and time of capture (and, only if the user turns on a second switch and grants location, the place) in a corner, as a page marking that can be moved or removed later (X10 stamps) | off by default | switch "Stamp date on new pages" |

### E2 and C3. Preview after each picture (owner request, 2026-12-09)

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| C3.46 | Page stack | viewfinder | tap | one or more pages | opens the same review screen used before saving (E2 with E2.31 to E2.39), at the newest page, with every page tool: look, corners, turn, trim, erase, sign, mark up, delete, retake. Its "add" goes back to the camera with the session kept, so the user can fix page 1 before taking page 2 (TBB7) | — | button "Review and edit pages, N" |

## 5. Workflows

### TW1. Sign a document from the hub

1. Tools tab, tap "Sign" (T1.1). The document picker opens (T1.6).
2. Choose a document; for a multi-page one, a page picker follows.
3. X6 opens (pad or saved signature), then X7 to place it. Done saves and returns to T1 with a short note and "open document".

### TW2. Share a document as one long picture

1. Tools tab, "One long picture". Choose a document (T1.6).
2. T2 shows the preview; untick pages if needed (T2.2).
3. Share (T2.4); the system share sheet opens.

### TW3. Fix a page before taking the next

1. In C3, take page 1. Tap the page stack (C3.46). E2 opens at page 1.
2. Adjust corners, change the look, erase a finger; each edit is saved on the session page.
3. Tap add. C3 opens again with the same session; take page 2.

## 6. Behaviours

### TBB1. Hub contents

1. The hub MUST list only tools that are built and work offline. A tool's tile appears in the same release as the tool.
2. Groups are: scan, import, convert, edit, tools for later (print, lock). Group and tile names are ours and translated.

### TBB2. What a tool asks first

1. A tool asks only for what it needs: nothing (camera or import), one document, several documents, or pages of one document.
2. After the tool finishes, the user returns to T1 with a note that names the result and offers to open it.

### TBB3. Tool search

1. Search matches tile names and our own keywords per tool, ignoring case and accents, in the app language. differs: the observed app matched names only, so a word like "smaller" found nothing.

### TBB4. Whiteboard and slide look

1. A whiteboard or slide capture uses a look that whitens the board, removes glare and boosts coloured marker strokes; it is one more look in E3 and is chosen automatically for captures started from this tile.

### TBB5. Code-only scan

1. From the QR tile, C3 shows a square frame with corner marks and a moving line inside it, no shutter, and a "turn on the light" button that appears when the scene is dark. It looks for codes only: a code found shows C7 at once, no page is taken, and nothing is stored unless the user asks to keep a page.

### TBB6. Long picture limits

1. The long picture MUST stay within a height limit that the platform's photo apps can open, chosen by the owner. Over it, the tool says so and offers fewer pages or a smaller width.
2. Pages are scaled to the narrowest common width that keeps text readable; pages are never cropped.
3. Pictures joined from photos MAY have a repeated overlap removed when the bottom of one matches the top of the next; the join is shown in the preview and can be undone.

### TBB7. One review screen for the session and for saving

1. The page stack in the viewfinder and done open the same review screen. Edits made there before the next capture are kept on the session pages and appear when saving.
2. Every page tool on that screen works on session pages exactly as on saved pages, undoable.

### TBB8. Counting is approximate

1. T4 MUST say the count is an estimate to check, never present it as exact, and let every dot be corrected before saving.

## 7. Commands

| Command | Input | Output | Errors |
|---|---|---|---|
| `scan.export.long_image` | document id, page ids, gap, width | file path in app storage, height | `document.not_found`, `export.too_tall`, `storage.full` |
| `scan.export.pages_to_photos` | document id, page ids, format | count written | `export.permission_denied`, `storage.full` |
| `scan.count.detect` | capture id | list of points | `capture.not_found`, `count.none_found` |
| `scan.count.save` | capture id, points | document id | `storage.full` |
| `scan.marking.add_capture_stamp` | page id, time, optional place | marking id | `page.not_found` |

The other tools use the commands of their chapters.

## 8. Data

Proposal, human-locked. Counting result: points stored as a page marking of kind "count" with the total. Date stamp: a page marking of kind "stamp", as in X10. Long pictures and photo exports are files, not database rows. Tools search keywords live in the translation files.

## 9. Not in Brick, and why

| Tool in the observed app (our words) | Why not, or when |
|---|---|
| AI chat about a document, homework solver | needs a remote model and the network; out of scope (MVP) |
| Translate a photo | translation out of scope (text spec); offline translation could come later with bundled models, owner decision |
| Maths formula recognition | needs a formula model; out of scope for 1.0 |
| Passport and ID photo maker | a different job (portrait cropping to official sizes); could be its own small tool later; owner decision |
| Restore old photos | needs a restoration model; not a document job |
| Remove handwriting from forms | needs a model to tell handwriting from print; eraser E5 covers manual removal |
| To spreadsheet, to presentation | out of scope (MVP, export chapter) |
| Stitch a very large sheet from several photos | out of scope for 1.0 (MVP) |
| Measure lengths and areas with the camera (AR ruler) | not a document job; platform AR; owner decision for later |
| 3D object scanning | not a document job |
| Scrolling screenshot of another app or a web page | needs screen recording or the network |
| Lock one document with its own password | the app lock and PDF password cover it; per-document lock is an owner decision |
| Promotional banner, what's new feed | not part of a quiet, free app |
| Use counters ("N free uses left") and tools that open a subscription screen (observed on counting and lock) | Brick never meters or locks a tool (MVP B11) |

## 10. Acceptance checks

1. Every tile on T1 opens a screen that works with the network off.
2. A tool that needs a document, opened with an empty library, shows the empty state with scan and import, never an error.
3. Searching for a keyword of a tool shows that tool and hides groups with no match.
4. A long picture of N pages has the pages in order, all the same width, and is no taller than the limit.
5. Editing page 1 from the page stack and then taking page 2 gives a document whose page 1 has the edit.
6. Removing a dot in T4 lowers the total by one.

## 11. Open questions for the owner

1. Is "Tools" a new main navigation item beside Home, or only a full list behind the home quick tools? Recommendation: a navigation item, as in the reference.
2. Which of the new small tools go into 1.0? Recommendation: long picture, pictures to Photos, whiteboard look, date stamp and code-only scan in 1.0; counting in 1.1.
3. The long picture height limit (TBB6).
4. ID photo maker and offline translation: worth a later spec?

## 12. Sources

| Source | Used for | Date |
|---|---|---|
| Owner's screenshot of a commercial scanner's tools tab, and that app used as a user on the owner's phone; named on the owner's audit page | Which tools a user expects in one place and how they are grouped | 2026-12-09 |
| Brick Scan spec book chapters and feature specs | Where each tool leads | 2026-12-09 |
| Brick Scan commit messages (not code) | Which tools are built | 2026-12-09 |
