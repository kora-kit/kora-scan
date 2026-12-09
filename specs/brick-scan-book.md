# Brick Scan spec book — index and shared rules

Status: draft for owner review, 2026-12-09. Written with the `brick-clean-room-spec` skill by an observer session that read no Brick source code. It describes behaviour only: no code, no algorithm from another implementation, and no wording, artwork, preset or name from another product. Rival apps were studied only through what any user can read or watch in public: help centres, user guides, store listings, product pages, release notes and tutorial videos. No app was installed, operated, unpacked or inspected for this book. The list of sources, with product names, is kept on the owner's audit page and never in this repository.

MUST, SHOULD and MAY are used as in RFC 2119.

## 1. How the book is organised

The book describes every screen of Brick Scan, every control and touch on it, its states and its defaults. It sits above the earlier feature specs, which keep their behaviour ids, commands and data proposals. Where a book chapter and a feature spec disagree, the feature spec wins until the owner decides, and the disagreement is listed in the chapter's open questions.

| Chapter | Screens | Feature specs it builds on |
| --- | --- | --- |
| `brick-scan-book-library.md` | L1 to L16: first launch, home, search, folders, selection, sort, recently deleted, settings, app lock, privacy, data archive, delete confirmation, storage cannot open | `brick-scan-mvp.md` (B9, B13 to B16), `brick-scan-data-export.md` |
| `brick-scan-book-capture.md` | C1 to C12: camera permission, viewfinder, capture tray, ID card and facing-page guides, QR result, import | `brick-scan-capture.md`, `brick-scan-photo-finder.md` |
| `brick-scan-book-editing.md` | E1 to E11: corner editor, review studio, looks with brightness and contrast, page grid, eraser, pen and notes, flattening, facing-page split, page size, discard, trim | `brick-scan-page-editing.md`, `brick-scan-retouch.md` |
| `brick-scan-book-document.md` | D1 to D9: document view, page viewer, rename, info, recognised text, find, recognition progress, business card, more menu | `brick-scan-text.md` |
| `brick-scan-book-export.md` | X1 to X12: share and export, progress, password, merge, split, signatures, redaction, watermark, stamps, print, import refusals | `brick-scan-pdf-tools.md`, `brick-scan-text.md` RB8 |
| `brick-scan-book-observed.md` | Additional rows for C3, C5, C10, E2, D1, L2, L6, X1 and new screen C13 (ID copy result), from operating a commercial scanner as a user on the owner's phone | `brick-scan-capture.md` CB8, the chapters above |
| `brick-scan-book-tools.md` | T1 to T4: tools hub, long picture, pictures from a PDF, counting; C3.45 date stamp, C3.46 review after each picture | every chapter above |

Behaviour ids in the book carry a doubled letter (LBB, CBB, EBB, DBB, XBB) so they never clash with the feature specs' ids. Inventory rows are numbered per screen (for example C3.7) and workflows refer to them by number.

## 2. Navigation map

1. Launch opens L2 Home, after L1 on first launch and after L12 when the app lock is on.
2. From L2: the scan button opens C3 (through C1 or C2 when camera access is not yet granted); the import entry opens C8; a document row opens D1; a folder pill filters L2 in place and its long press or more button opens L4 actions; the search field opens L3; the settings entry opens L11.
3. Capture flows C3 to C4 to E2 Review studio, which saves a new document and lands on D1. Leaving C3 with pages in the tray asks before discarding them.
4. D1 reaches D2, D3, D4, D5, D6, D9, E4 (page grid), E2 for one page, and X1.
5. X1 reaches X2 and X3. Merge (X4), split (X5), signature (X6, X7), redaction (X8), watermark (X9), stamps (X10) and print (X11) are reached from D9 or L5.
6. Hardware back and the platform's back edge swipe always go one level up the order above, never past a confirmation the user has not answered.

## 3. Shared state rules

Every screen in every chapter follows these, and each chapter's States block says only where a screen adds to them.

1. Offline. Brick Scan never needs the network. Every screen behaves identically with the network off, and no screen shows a network error, a sign-in prompt or a waiting indicator for the network.
2. Loading. A screen that waits on storage shows its layout with placeholder rows at once, never a blank screen, and never a spinner alone for more than a moment. A long operation (mvp B12) shows progress as finished units out of a known total and offers cancel.
3. Failure. Each typed failure has its own message in the user's language that says what happened and what the user can do. No failure shows a code alone, a stack trace or an empty screen. The user's data is never deleted to recover.
4. Empty. Every list has an empty state made of a short sentence and at most one main action, using the shared empty-state primitive.
5. Largest text. At text scale 2.0 nothing that carries meaning is cut off: labels wrap, rows grow, toolbars move secondary actions into an overflow menu, and every screen scrolls where its content no longer fits.
6. Theme and direction. Every screen works in light and dark themes and in right-to-left layouts. Image content (pages, thumbnails, the viewfinder) is never mirrored; controls and reading order are.
7. Rotation. Screens keep their state across rotation. Where a screen is locked to one orientation, the chapter says so and why.
8. Backgrounding. Leaving the app and coming back keeps the screen, scroll position and any unsaved input, unless the app lock asks first (mvp B15). The camera is released while the app is in the background.
9. Low storage. An action that writes is refused before it writes anything when storage cannot hold the result, with a message that says how to free space. Reading and exporting what exists keep working.
10. Interruption. A phone call, an alarm or the system killing the app never leaves a partial document, page or file visible as a result (mvp B12.5).
11. Accessibility. Every control has a label in our words, every touch target is at least 48 logical pixels, every gesture has a button or menu alternative, focus follows reading order, and colour is never the only signal (suite rule 54).

## 4. Shared defaults

Chapters add their own defaults tables. These hold everywhere.

| Setting | Default | Changed in | Why |
| --- | --- | --- | --- |
| Automatic capture | On | C3 toggle and C10 | Owner decision; capture CB6 |
| App lock | Off | L11 | mvp B15.1 |
| Network use | None | Not changeable | mvp principle 1 |
| Watermark on export | None | Only by adding one in X9 | mvp principle 8 |
| Theme | Follows the system | L11 | Platform convention |
| Recently deleted keeps documents | 30 days | Not changeable | mvp B13.6 |

## 5. Where Brick Scan differs from typical scanner apps

1. No account, no sign-in, no cloud and no network at all.
2. No advertising, no upsell screens, no trial timers and no locked features; everything is free (mvp B11).
3. No watermark unless the user adds one.
4. Text recognition runs on the device for every document.
5. Everything is stored encrypted on the device, and the user can export all of it in an open format (data-export spec).

## 6. Tools where the user is

Owner feedback on 2026-12-09: tools must sit where the user already is, merge must show the pages being merged, and no tool may need a detour through the editing screen. Every chapter follows these rules.

1. Every document tool (share or export, sign, merge, split, copy text, find, redact, stamps, watermark, print, add pages, rename, move, delete) MUST be one touch away from each place a document is shown: its card on L2, L3 and L4 (quick tools and the long-press menu, L2 and L5), and its own screen (the D1 action bar).
2. Every page tool (rotate, change look, brightness and contrast, adjust corners, trim, erase, mark up, share page, copy page image, delete page) MUST be one touch away from each place a page is shown: the page's long-press menu in D1 and the page viewer D2. Each opens its own focused screen or sheet (E1, E3, E5, E6, X1) and returns to where it was opened, with the change applied and undoable.
3. The review studio E2 is for checking a fresh capture and for working through many pages in a row. No tool is reachable only through it.
4. Every picker that chooses documents for a tool (merge X4, and any later one) MUST show each document's pages as thumbnails and let the user open a full-size preview of any page before committing.
5. The menus that hold these tools list items unavailable for a document with the reason, never hide them.

## 7. Release plan for features beyond the first cut

Owner instruction on 2026-12-09: no good feature is dropped. Each one goes into 1.0 when it is small and into 1.1 when it is large. This table is the list to check before each release; a feature leaves it only by owner decision.

| Feature | Chapter and id | Release |
| --- | --- | --- |
| Nested folders, pinned documents, month headers | Library LBB13, LBB14 | 1.0 |
| Share several documents, one file each | Library decision 4, export decision 10 | 1.0 |
| Look inside a deleted document before restoring (view only) | Library open question 10, recommended yes | 1.0 if confirmed |
| Start a new empty library when storage cannot open | Library open question 11, recommended yes | 1.0 if confirmed |
| Three-state light, remembered guide | Capture decisions 4 and 7 | 1.0 |
| Business card capture guide | Capture decision 10 | 1.0 (M5) |
| Pictures and PDFs shared from other apps | Capture decision 12 | 1.0 (M4) |
| Corner editor after each capture (setting) | Editing decision 1 | 1.0 |
| Add page after the current page | Editing decision 3 | 1.0 |
| Rotate several pages, brightness and contrast, trim | Editing EBB10 to EBB12 | 1.0 |
| Recognition languages remembered per document | Document decision 3 | 1.0 |
| Off switch for automatic recognition | Document decision 4, library L11.20 | 1.0 |
| Card image in contact file, business card hint | Document decisions 5 and 6 | 1.0 |
| Add pages to an imported PDF | Document decision 9 | 1.0 |
| Ready size targets, remembered initials | Export decisions 2 and 8 | 1.0 |
| Rotating placed signatures and stamps | Export decision 11 | 1.0 |
| Tags | Library decision 2 | 1.1 |
| Drag and drop import on tablets | Capture decision 12 | 1.1 |
| Retake for pages of a saved document | Editing decision 4 | 1.1 |
| Searchable note text | Editing decision 10 | 1.1 (with notes) |
| Several business cards in one scan | Document decision 10 | 1.1 |
| Text-only reading mode | Document decision 11 | 1.1 |
| Watermark on image export | Export decision 3 | 1.1 |
| Typed signature and signature from a photo | Export decision 7 | 1.1 |
| Unfinished placements kept as an encrypted draft | Export decision 9 | 1.1 |
| Eraser, flattening, highlighter, pen and notes, photo finder | Retouch and photo finder specs | 1.1, as already planned |
| Title templates, ID expiry reminders, receipt mode | MVP open question 2 | After 1.0, to be placed by the owner |

## 8. Sources

| Source | Used for | Date |
| --- | --- | --- |
| Public help centre pages, user guides, store listings, product pages, release notes and tutorial video descriptions of several mobile document scanner apps, listed on the owner's audit page | Which screens, controls and states a user expects; each chapter's own sources table says what it took | 2026-12-09 |
| Existing Brick Scan feature specs in `specs/` | Decisions, limits, commands, milestones | 2026-12-09 |
| Apple Human Interface Guidelines, Material Design guidance, Android and iOS platform documentation | Back navigation, permissions, accessibility, text scaling | 2026-12-09 |
| WCAG 2.2 | Accessibility rules | 2026-12-09 |

No competitor application, binary, bundle, source code or screenshot was used.
