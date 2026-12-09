# Brick Scan book, area L: library and app shell — behavioural specification

Status: draft for owner review. One chapter of the BrickScan spec book (areas L, C, E, D, X). Written with the `brick-clean-room-spec` skill by an observer session that opened no BrickScan, brick-core or brick-ui source code. Behaviour only: no code, no algorithm taken from another implementation, and no wording, artwork, feature names or measured numbers from another product. No other app was operated, unpacked or inspected; behaviour expected by users was gathered from public help pages and store listings (see Sources).

MUST, SHOULD and MAY are used as in RFC 2119. Behaviour ids in this chapter are `LBB<n>.<m>`. Statements marked "new in book" are proposals that no earlier spec makes; everything else restates or refines a decision already in `brick-scan-mvp.md` or a companion spec, which wins where it is more specific.

## 1. Scope

In scope: the first launch, the home screen and its document list, folders, search entry and results list, the per-document actions sheet, selection of several documents, sort and view options, folder creation and renaming, moving documents, deletion with its confirmation, Recently deleted (MVP B13), default titles (MVP B14), settings, the app lock (MVP B15), the home-screen quick action (MVP B16), privacy, about and licences, the entry to the data archive (`brick-scan-data-export.md`), and what the app shows when its encrypted storage cannot be opened.

Out of scope, owned by other chapters: the camera and import flows (area C), page editing and retouch (area E), the document view, page viewer, rename sheet with title suggestions and recognised text (area D), and export, sharing and PDF tools (area X). This chapter links to their screens by id (for example C3, D1, D3, X1).

Out of scope for the product (MVP section 1): accounts, cloud sync or backup, sharing links, any network request, tags and a paid tier. Nested folders, pinned documents and month headers are in scope by owner decision on 2026-12-09 (section 12).

## 2. Principles

1. Offline always. Every screen in this chapter behaves the same with the network off and never shows a network error (MVP principle 1).
2. Private by default. No title, thumbnail, page or text leaves encrypted storage except by an export the user starts (MVP B9.2). With the app lock on, nothing of the library is drawn before the user is authenticated (MVP B15.3).
3. Nothing is lost by one tap. Deleting moves documents to Recently deleted for 30 days (MVP B13), and every delete states what it removes before it happens.
4. Everything is free. No screen in this chapter shows an offer, a locked state, an advert or a sign-in (MVP B11).
5. Accessible. Every control has a label and role, every gesture has a button alternative, the screens work at text scale 2.0, in light and dark themes and right to left (MVP principle 6).
6. Clean room. Behaviour is described in our own words from public user documentation; no other product's wording, layout, numbers or names are used.

## 3. Jobs

- LJ1. When I open the app, I want to see my documents at once and start a scan with one tap, so that scanning is never slower than taking a photo.
- LJ2. When I have many documents, I want folders, sorting and search, so that I can find one again in seconds.
- LJ3. When I delete something by mistake, I want to get it back, so that a slip of the thumb costs nothing.
- LJ4. When someone else holds my phone, I want my scanned papers hidden behind the device's own lock, so that they cannot browse my documents.
- LJ5. When I am in a hurry, I want to start a scan from the home screen of my phone without going through the app's library.
- LJ6. When I check what the app does with my data, I want a plain statement and the licences, so that I can trust it.

## 4. Screens and controls

Conventions for every table: "Where" names a region of the screen; "Touch" is one of the touches of the skill; "Back" means the Android back button or gesture and the iOS edge swipe from the leading edge; in right-to-left layouts every left/right in this chapter is mirrored. A haptic is a light system tick that follows the system haptics setting. A notice is a short message at the bottom of the screen that disappears by itself and is announced to the screen reader; a notice with an action stays long enough to be reached by screen reader and keyboard (platform rules for timed messages).

Common states for every screen, unless a screen says otherwise:

- Offline: identical behaviour; no network error is ever shown.
- Dark theme: follows the theme setting (L11 row 5); thumbnails of pages are shown as they are, not inverted.
- Right to left: the layout mirrors; titles are shown in their own text direction; dates and numbers use the user's locale.
- Largest text (2.0): text wraps rather than truncating when it carries meaning (titles wrap to two lines then end with an ellipsis only in lists, and the full title is in the row's accessibility label and on the document screen); toolbars move overflowing actions into a more menu; sheets scroll.
- Rotation: the screen keeps its state (scroll position, selection, typed text, open sheet); wide layouts MAY show more columns.
- Backgrounding and return: state is kept. With the app lock on, the lock cover is drawn as the app leaves the foreground and L12 is shown on return when the delay has passed (LBB9).
- Low storage: screens that only read stay usable; an operation that would write fails with the typed failure "storage full", the screen says so in plain words and offers to open Recently deleted, whose emptying frees space (LBB12.2).
- Interrupted operation: a long operation (MVP B12) started from the screen is either complete or absent after an interruption; no half result is shown.

### L1. First launch

Purpose: say what the app is and promise what it will not do, then get out of the way.

Reached: the first time the app opens on this device after install, or after the app's data was cleared. Never again after it is left by its main button. Left: by the main button to L2, or by the quick action (L2 is then skipped for C1/C3, and L1 is shown again on the next ordinary launch).

Layout: a single scrolling page. Top: the app's name and icon. Middle: three short statements with simple drawings: works without internet, documents stay encrypted on this phone, no account and no adverts. Bottom: one main button to start, and a smaller link to the privacy page.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| L1.1 | App name and icon | top | none | — | — | — | heading, "BrickScan" |
| L1.2 | Three promises | middle | none | — | Each promise is a short line of text with a drawing; drawings are decorative | — | text; drawings hidden from the screen reader |
| L1.3 | Start button | bottom | tap | — | L1 is marked seen; L2 appears empty (L2 state "first use"). No permission is asked here (capture CB1.1) | enabled | button, "Start using the app" |
| L1.4 | Start button | bottom | keyboard enter | focus on button | as L1.3 | — | — |
| L1.5 | Privacy link | bottom | tap | — | L13 opens at its privacy section; back returns to L1 | enabled | link, "Read how your data is handled" |
| L1.6 | Page | main surface | swipe up/down | text larger than screen | The page scrolls; the start button stays at the bottom, above the scrolled text | — | scrollable |
| L1.7 | Back | system | back | — | The app closes as on any root screen; L1 is not marked seen and shows again next launch | — | — |

States: first use is the only state. Loading: while encrypted storage opens (B9), the start button shows a small progress mark and is disabled; if storage cannot open, L16 replaces L1. Failed: none other. Largest text: the page scrolls; the button wraps its label onto two lines. Rotation and backgrounding: nothing to keep beyond scroll position. Low storage: L1 writes only the "seen" preference; if that write fails, L2 opens anyway and L1 shows again next time.

### L2. Home

Purpose: the library. See recent documents, switch folders, search, start a scan or an import.

Reached: every ordinary launch after L1, back from any screen opened from it, after finishing a capture (the new document is at the top and briefly marked as new). Left: to C1/C3 (scan), C8 (import), L3 (search), L4 (folder pill), D1 (open document), L5, L6, L7, L8, L10, L11.

Layout, top to bottom: a top bar with the app name, a search field (looks like a field; tapping it opens L3), a sort and view button, and a more button. Under it, a row of folder pills that scrolls sideways: "All", "No folder", each folder by name, then a pill to add a folder. Then the document list (or grid). At the bottom a large scan button, and next to it a smaller import button. Under the top bar, a one-line banner area used only for important states (unfinished capture session, storage full, recognition running).

Each document row shows: the first page's thumbnail, the title, the date it was last changed in the user's locale, the page count, the folder name when the "All" pill is selected, and a small labelled recognition state when recognition is queued, running, stopped or failed (text RW1.2). Nothing is shown when recognition is done. Each row also carries quick tools at its trailing edge: share, sign and more (book index section 6, owner feedback 2026-12-09). In grid view the same three sit under the thumbnail.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| L2.1 | Search field | top bar | tap | — | L3 opens with the keyboard up and scope matching the selected pill (text RW4.1) | enabled | search field, "Search documents and their text" |
| L2.2 | Sort and view button | top bar | tap | — | L7 opens as a sheet | enabled | button, "Sort and view, currently <order>" |
| L2.3 | More button | top bar | tap | — | A menu: Select documents (L6), Recently deleted (L10, with its count when not empty), Settings (L11) | enabled | button, "More options" |
| L2.4 | "All" pill | pill row | tap | — | The list shows every live document in every folder and in no folder; pill shows selected | selected / not | tab, "All documents, <n>" |
| L2.5 | "No folder" pill | pill row | tap | — | The list shows documents in no folder; scanning now saves to no folder | selected / not; hidden when there are no folders yet | tab, "Documents in no folder, <n>" |
| L2.6 | Folder pill | pill row | tap | — | L4 for that folder (same screen, filtered, with the folder's header) | selected / not | tab, "<folder name>, <n> documents" |
| L2.7 | Folder pill | pill row | long press | — | A short menu: Rename (L8), Delete folder (L15 folder variant). Haptic on open | — | custom actions "Rename folder", "Delete folder" |
| L2.8 | Add folder pill | pill row end | tap | — | L8 in "new folder" mode | enabled | button, "New folder" |
| L2.9 | Pill row | pill row | swipe left/right | more pills than fit | The row scrolls; the selected pill is kept in view | — | scrollable list |
| L2.10 | Document row | list | tap | — | D1 opens for that document | enabled; dimmed with a busy mark while a long operation runs on it (MVP B12.4), still openable | button, "<title>, <n> pages, changed <date>, <folder>, <recognition state>" |
| L2.11 | Document row | list | long press | — | L5 opens as a menu over a large preview of the first page, with every document tool; a haptic tick on open; "Select" in it starts L6 with this document selected (owner feedback 2026-12-09) | — | custom actions on the row list the same tools |
| L2.12 | Document row more button | row trailing edge | tap | — | L5 for this document | enabled | button, "More actions for <title>" |
| L2.13 | Document row | list | long press then drag onto a folder pill | at least one folder | The row lifts under the finger; the pill under it highlights; dropping moves the document there with a notice and an Undo action (LBB4.4). Dropping elsewhere cancels. New in book | — | alternative: L5 "Move" |
| L2.14 | Document row | list | swipe toward the leading edge | — | No action. Swipe-to-delete is deliberately not offered (LBB5.6) | — | — |
| L2.15 | List | main surface | swipe up/down | — | The list scrolls; the top bar stays; scroll position is kept when returning from D1 | — | scrollable list, "Documents, <n>" |
| L2.16 | List | main surface | pull down at top | — | Nothing is fetched (no network); the list simply bounces. No refresh control is shown | — | — |
| L2.17 | Scan button | bottom | tap | — | Capture starts with the destination of the selected pill (capture CW1.1): C1 on the first scan, C2 if denied, C3 otherwise | enabled; when an unfinished capture session exists, it resumes it (capture CW3.3) | button, "Scan a document" |
| L2.18 | Scan button | bottom | long press | — | Same as tap; a tooltip shows the label | — | — |
| L2.19 | Import button | bottom | tap | — | C8 opens, destination as for L2.17 | enabled | button, "Import images or PDFs" |
| L2.20 | Unfinished session banner | banner | tap | capture session left with pages at last close (capture CW3.4) | The choice of capture CW3.4: resume, keep as a document, or discard (discard asks first, L15) | shown once per launch until a choice is made | alert region, "An unfinished scan has <n> pages" |
| L2.21 | Recognition banner | banner | tap | recognition running or queued | D7 for the document being recognised | shown while running; hidden at text scale 2.0 if it would push the list below the fold, the row states remain | status, "Reading text, <done> of <total> pages" |
| L2.22 | Storage full banner | banner | tap | the last write failed with storage full | L11 storage section, which shows space used and a button to L10 | shown until a write succeeds | alert, "Phone storage is full" |
| L2.23 | New document mark | row | none | document just made | The row is marked "new" until the user opens it or leaves L2 | — | announced once: "Saved <title>" |
| L2.24 | Back | system | back | no sheet open | Android: the app goes to the background as on any root screen. iOS: no action | — | — |
| L2.25 | Back | system | back | a folder pill other than "All" selected | The "All" pill is selected; a second back leaves the app | — | — |
| L2.26 | Keyboard shortcut | hardware keyboard | Ctrl or Cmd + F | — | As L2.1 | — | — |
| L2.27 | Keyboard shortcut | hardware keyboard | Ctrl or Cmd + N | — | As L2.17 | — | — |
| L2.28 | Rotation | screen | rotate | — | Layout reflows; in landscape or on a wide screen the grid view MAY show more columns; selected pill, scroll and banner kept | — | — |
| L2.29 | Background and return | system | — | — | State kept; the list refreshes from storage on return, so a document finished in the background appears; with the lock on, L12 first | — | — |
| L2.31 | Quick share | row trailing edge | tap | — | X1 for this document, without opening it | disabled with reason while busy (MVP B12.4) | button, "Share <title>" |
| L2.32 | Quick sign | row trailing edge | tap | — | X6 then X7 for this document, without opening it; finishing returns to L2 with the row marked as changed | disabled with reason while busy | button, "Sign <title>" |
| L2.30 | Low storage | screen | — | free space too low for a new capture | The scan and import buttons stay enabled; the failure is reported by the capture or import step with its typed reason, and L2.22 appears | — | — |

States:

- First use / empty: no pills other than "All" and the add-folder pill; the list area shows one drawing, a line saying there are no documents yet, and two buttons that do the same as L2.17 and L2.19. The sort button is disabled.
- One item: one row; no empty message.
- Many items: the list loads progressively as it scrolls; a list of several thousand documents scrolls without pauses; thumbnails appear when decoded and keep their space meanwhile.
- Loading: at launch while storage opens, rows are shown as neutral placeholders with no text; no spinner longer than the open itself (commit "report a vault that cannot open instead of spinning").
- Failed: storage cannot open (key missing, wrong key, newer version) replaces L2 with L16. A single thumbnail that fails to decode shows a neutral page mark; the row still opens.
- Permission denied: not applicable to L2; a camera denial is shown by C2 and the import button stays available.
- Largest text: rows grow in height; title wraps to two lines; date and page count go on their own line; the pill row scrolls; the scan and import buttons stack if they do not fit side by side.
- Interrupted operation: a document whose creation was interrupted does not appear (MVP B12.5); the unfinished-session banner appears instead when capture left pages.

### L3. Search results

Purpose: find a document by a word in its title or recognised text (MVP W4, text RW4, RB5).

Reached: L2.1 or L4's search field. Left: back or the cancel button to where it came from; a result to D1 (opening on the first matching page with highlights, text RW4.4, owned by D6).

Layout: the search field at the top with a clear button and a cancel button; under it a scope chip ("This folder" or "All folders") when reached from a folder; then the results list; a line at the end about documents not yet read.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| L3.1 | Search field | top | type | — | After a short pause in typing, results update (RW4.2); the words typed so far are kept if the user leaves and returns within the same run | focused on open | search field with the current result count announced after each update |
| L3.2 | Search field | top | keyboard enter | — | Results update at once; the keyboard closes; focus moves to the first result | — | — |
| L3.3 | Clear button | inside field | tap | text present | Field empties; results list empties; keyboard stays | hidden when empty | button, "Clear search" |
| L3.4 | Cancel | top trailing | tap | — | Returns to the previous screen; typed words are dropped | — | button, "Close search" |
| L3.5 | Scope chip | under field | tap | reached from a folder | Toggles between that folder and all folders; results update | selected scope shown | toggle button, "Search in <folder> only, on/off" |
| L3.6 | Result row | list | tap | — | D1 opens at the first matching page with matches highlighted (RW4.4, D6) | — | button, "<title>, <folder>, match: <excerpt>" |
| L3.7 | Result row | list | long press | — | L5 for that document | — | custom action "More actions" |
| L3.8 | Excerpt | result row | none | text match | A short excerpt around the first match; matched words shown by weight and underline as well as colour (RW4.3) | — | read as plain text |
| L3.9 | List | main surface | swipe up/down | — | Scrolls; the keyboard closes on scroll | — | — |
| L3.10 | Not-yet-read line | list end | tap | some documents not recognised yet | D7 list of pending recognition | shown only then (RW4.5) | button, "<n> documents searched by title only so far" |
| L3.11 | Back | system | back | keyboard open | Keyboard closes; a second back leaves L3 | — | — |
| L3.12 | Rotation, background | — | — | — | Typed words, scope and scroll kept | — | — |

States: empty query shows nothing but a hint line ("type a word from the title or the page"), not a list of every document. No results: a line saying nothing matched, plus the not-yet-read line when it applies (RW4.5). One or many results: ordered as text RB5.6. Loading: the previous results stay visible with a slim progress line under the field while a new query runs. Failed: search never fails visibly; an internal failure shows "Search is not available right now" with a retry button. Largest text: excerpts wrap to three lines. Low storage: search writes nothing and is unaffected. Documents in Recently deleted are never in results (MVP B13.2).

### L4. Folder view

Purpose: the library filtered to one folder, with the folder's own actions.

Reached: L2.6 (a folder pill). Left: another pill, back (to "All"), D1, C1/C3, C8.

Layout: as L2, with the folder pill selected and a header line under the pills showing the folder name, its document count and a folder more button.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| L4.1 | Folder header | under pills | none | — | Folder name (wraps) and count | — | heading, "<name>, <n> documents" |
| L4.2 | Folder more button | header | tap | — | Menu: Rename folder (L8), Select documents (L6), Delete folder (L15 folder variant) | — | button, "Folder options" |
| L4.3 | Search field | top bar | tap | — | L3 scoped to this folder (RW4.1) | — | search field, "Search in <name>" |
| L4.4 | Scan button | bottom | tap | — | Capture with this folder as destination (CW1.1) | — | button, "Scan into <name>" |
| L4.5 | Import button | bottom | tap | — | C8 with this folder as destination | — | button, "Import into <name>" |
| L4.6 | Document rows | list | as L2.10 to L2.15 | — | as on L2, without the folder name on each row | — | as L2 |
| L4.8 | Path | header, above the name | tap a folder in it | the folder is inside another | Opens that ancestor folder's view; the path reads from the top folder down, separated by a direction-aware mark | the path scrolls sideways when long | each step is a button, "Open <name>" |
| L4.9 | Subfolder row | above the documents | tap | the folder holds folders | Opens that subfolder's view (L4 again, one level down); back returns here | shows name and count of documents inside it and its subfolders | button, "Folder <name>, <n> documents" |
| L4.10 | Subfolder row | above the documents | long press | as L4.9 | Menu: Rename (L8), Move folder (L9 in folder mode), Delete folder (L15) | — | custom actions with the same names |
| L4.11 | New subfolder | folder more menu and the end of the subfolder rows | tap | depth below the limit (LBB13.2) | L8 in new mode, creating inside this folder | disabled with the limit named at the deepest level | button, "New folder inside <name>" |
| L4.12 | Document row | list | long press then drag onto a subfolder row or a path step | — | Moves the document there with a notice and Undo, as L2.13 | — | alternative: L5 Move |
| L4.7 | Back | system | back | — | "All" selected (as L2.25) | — | — |

States: empty folder: a line saying the folder is empty, with scan and import buttons that target it. Renamed elsewhere (for example on another screen in the same run): the header updates. Deleted while open (from L2.7 long press): the view returns to "All" with a notice. All other states as L2.

### L5. Document actions sheet

Purpose: every tool for one document without opening it (book index section 6).

Reached: long press on a row (L2.11 and the same row in L3 and L4), the row's more button (L2.12, L3.7), screen reader custom actions on a row. Left: an action, a tap outside, a swipe down, or back.

Layout: a large preview of the first page with title, page count and folder, then the tools grouped as: share and sign; text (copy text, find); PDF tools (merge, split, redact, stamps, watermark, print); pages (add pages); document (rename, move, select, delete). On a phone it is a sheet that can be pulled to full height; on a wide screen it is a menu beside the row.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| L5.1 | Header | top | none | — | Thumbnail, title (wraps), page count, folder | — | heading, "<title>" |
| L5.2 | Open | list | tap | — | D1 | — | button |
| L5.3 | Rename | list | tap | — | D3 rename sheet (area D) with title suggestions when available (text RB7) | — | button, "Rename" |
| L5.4 | Share or export | list | tap | — | X1 for this document | disabled with reason while a long operation of the same kind runs (MVP B12.4) | button |
| L5.5 | Move to folder | list | tap | — | L9 | — | button |
| L5.6 | Merge with others | list | tap | — | X4 opens with this document chosen first (pdf-tools TW3) | — | button |
| L5.7 | Delete | list | tap | — | L15 single-document variant | — | button, "Delete", marked as destructive |
| L5.8 | Sheet | outside | tap | — | Sheet closes; nothing changes | — | the scrim has a "Close" label |
| L5.9 | Sheet | sheet | swipe down | — | Sheet closes | — | close button available to the screen reader |
| L5.10 | Back | system | back | — | Sheet closes | — | — |
| L5.12 | Sign | list | tap | — | X6 then X7 for this document | disabled with reason while busy | button |
| L5.13 | Split | list | tap | more than one page | X5 | disabled with reason on one page | button |
| L5.14 | Copy text | list | tap | some page has recognised or PDF text | All text copied as D5 copy all does, with the count of unsure lines left out (DBB5); a notice confirms | disabled with reason while no text exists | button |
| L5.15 | Find in document | list | tap | — | D1 opens with D6 active | — | button |
| L5.16 | Redact | list | tap | — | X8 | disabled with reason while busy | button |
| L5.17 | Stamps | list | tap | — | X10 | as L5.16 | button |
| L5.18 | Watermark | list | tap | — | X1 with the watermark option opened (X9) | — | button |
| L5.19 | Print | list | tap | — | X11 | — | button |
| L5.20 | Add pages | list | tap | under the page limit | C3 in "add to this document" mode; done returns here with the document updated | disabled with the limit named | button |
| L5.21 | Select | list | tap | — | L6 with this document selected | — | button |
| L5.23 | Pin or unpin | list | tap | — | Pinned: the document moves to the pinned group at the top of every list it appears in, with a pin mark; unpinned: it returns to its sorted place; a notice offers Undo | label shows the current state | button, "Pin to top" / "Unpin" |
| L5.22 | Preview | top | tap | — | D2 at page 1 | — | image button, "Open <title>" |
| L5.11 | Rotation, background | — | — | — | Sheet stays open with the same document; if the document was deleted meanwhile, the sheet closes with a notice | — | — |

States: largest text: the sheet scrolls and can be dragged to full height. Busy document: actions that would start a second long operation of the same kind are disabled with "busy" (MVP B12.4); open, rename and move stay enabled. Imported PDF: the same actions. Failed: an action that fails shows its typed reason in a notice and the sheet stays open.

### L6. Selection mode

Purpose: act on several documents at once: move, delete, merge (TW3) and share.

Reached: L5.21 "Select", L2.3 or L4.2 "Select documents", L5.6. Left: the close button, back, or finishing an action.

Layout: the top bar changes to a close button, a count of selected documents, and a select-all button. Rows show a check mark. The bottom bar replaces the scan and import buttons with: Move, Merge, Share, Delete. The pill row stays and can be changed; selection is kept across pills (a selected document stays selected when its folder is not shown, and the count says so).

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| L6.1 | Close selection | top bar | tap | — | Selection ends; the normal top and bottom bars return | — | button, "Cancel selection" |
| L6.2 | Count | top bar | none | — | "<n> selected" | — | live region, announced on change |
| L6.3 | Select all | top bar | tap | — | Every document under the current pill is selected; the button becomes "Select none" | — | button |
| L6.4 | Row | list | tap | — | Toggles the row's check mark; light haptic | selected / not | checkbox, "<title>, selected/not selected" |
| L6.5 | Row | list | long press | — | Same as tap | — | — |
| L6.6 | Row | list | drag down/up starting on a check mark | — | Selects every row passed over, as a range. New in book | — | alternative: tap each row or select all |
| L6.7 | Move | bottom bar | tap | one or more selected | L9 for all selected | disabled when none selected | button, "Move <n> documents" |
| L6.8 | Merge | bottom bar | tap | two or more selected | The merge order screen of pdf-tools TW3.2 (area X, X4) | disabled with reason when fewer than two are selected, or when one is busy | button, "Merge <n> documents" |
| L6.9 | Share | bottom bar | tap | one or more selected | One selected: X1. Several: X1 in its several-documents form (area X); decision 4 | disabled when none selected | button, "Share <n> documents" |
| L6.10 | Delete | bottom bar | tap | one or more selected | L15 several-documents variant | disabled when none selected | button, "Delete <n> documents", destructive |
| L6.11 | Folder pills | pill row | tap | — | Changes the visible folder; selection is kept | — | — |
| L6.12 | Back | system | back | — | As L6.1 | — | — |
| L6.13 | Rotation, background | — | — | — | Selection kept; documents deleted meanwhile drop out of the count | — | — |

States: none selected: actions disabled except close and select all. One selected: merge disabled with the reason "choose at least two". Many selected: counts shown in the action labels. Largest text: the bottom bar shows icons with labels below; if four do not fit, Share and Merge move into a more button. Failed: a move or delete of several documents is all-or-nothing (LBB4.3, LBB5.2); a failure leaves every document where it was and the selection still active.

### L7. Sort and view options

Purpose: choose how the list is ordered and shown. New in book; no existing spec defines sort order.

Reached: L2.2. Left: a choice (the sheet closes), outside tap, swipe down, back.

Layout: a short sheet with two groups. Order: date changed, date created, title. Direction: each order has a direction toggle (newest or oldest first; A to Z or Z to A). View: list or grid.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| L7.1 | Date changed | order group | tap | — | List reorders by last change; sheet stays open so direction can be set | selected / not | radio, "Order by date changed" |
| L7.2 | Date created | order group | tap | — | List reorders by creation | selected / not | radio |
| L7.3 | Title | order group | tap | — | List reorders by title, using the user's locale collation, ignoring case and accents | selected / not | radio |
| L7.4 | Direction toggle | beside the selected order | tap | — | Reverses the order | shows the current direction in words | toggle button, "Newest first" / "Oldest first" / "A to Z" / "Z to A" |
| L7.5 | List view | view group | tap | — | Rows with thumbnail and text | selected / not | radio, "List" |
| L7.6 | Grid view | view group | tap | — | Tiles with a larger thumbnail and the title under it; page count and date are in the tile's label | selected / not | radio, "Grid" |
| L7.8 | Month headers | view group | tap | order is by date changed or date created | Turns month headers on or off; on, the list is grouped under a header per month (LBB14) | on by default; hidden while ordering by title | switch, "Group by month" |
| L7.7 | Sheet | outside / swipe down / back | tap, swipe, back | — | Closes; choices already applied are kept | — | close button for the screen reader |

States: choices are remembered between launches and apply to every folder alike (LBB3.2). Disabled when the library is empty. Largest text: grid view shows fewer, larger tiles and titles wrap to three lines.

### L8. New or rename folder sheet

Purpose: name a folder (MVP W3.1, B10.4).

Reached: L2.8 (new), L2.7 or L4.2 (rename), L9.4 (new, then move). Left: save, cancel, back, outside tap.

Layout: a sheet with a title ("New folder" or "Rename folder"), one text field, an error line under the field, and Cancel and Save buttons.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| L8.1 | Name field | middle | type | — | Text appears; the error line updates as the user types (empty, too long, name taken ignoring case) | focused with keyboard on open; in rename mode pre-filled and fully selected | text field, "Folder name" with the error read as its hint |
| L8.2 | Name field | middle | keyboard enter | name valid | As L8.3 | — | — |
| L8.3 | Save | bottom | tap | name valid | New: the folder is made (`scan.folder.create`) and selected as the pill; when reached from L9, the documents move into it. Rename: `scan.folder.rename`; the pill and header update. Sheet closes, notice confirms | disabled while invalid; shows progress while saving | button, "Create folder" / "Save name" |
| L8.4 | Cancel | bottom | tap | — | Sheet closes; nothing changes | — | button |
| L8.5 | Outside, swipe down, back | — | tap, swipe, back | text changed | Sheet closes without saving. No confirmation: a folder name is cheap to retype | — | — |
| L8.6 | Rotation, background | — | — | — | Typed text kept | — | — |

States: failed: "name taken" and "invalid name" are shown on the error line before save; a race (another screen made the same name) shows the same error after save, with the sheet still open. Storage full: an error line with the plain reason; nothing is made. Largest text: the sheet grows; buttons stack. Right to left: the field accepts and shows mixed-direction text correctly; leading and trailing spaces are removed (B10.4).

### L9. Move to folder sheet

Purpose: put one or more documents, or one folder, in a folder or at the top level (`scan.document.move`, `scan.folder.move`). Folders are shown as a tree the user walks into, with the path at the top (LBB13).

Reached: L5.5, L6.7. Left: choosing a destination, cancel, back.

Layout: a sheet titled "Move <n> documents", a list: "No folder", each folder (current folder marked and not selectable when every selected document is already there), and "New folder".

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| L9.1 | No folder | list top | tap | — | Documents move out of their folder; sheet closes; notice "Moved <n> to No folder" with Undo | disabled when all are already in no folder | button |
| L9.2 | Folder row | list | tap | — | Documents move there; sheet closes; notice with Undo (LBB4.4) | the current folder is marked "current" and disabled when it holds all selected documents | button, "<name>, <n> documents" |
| L9.3 | List | list | swipe up/down | many folders | Scrolls | — | — |
| L9.4 | New folder | list end | tap | — | L8 in new mode; saving it moves the documents into it | — | button, "Move into a new folder" |
| L9.5 | Cancel, outside, back | — | tap, back | — | Sheet closes; nothing moves | — | — |
| L9.7 | Folder row chevron | list | tap | the folder holds folders | Shows that folder's subfolders in the sheet, with the path above; back in the path goes up a level; a "Move here" button moves into the folder being shown | — | button, "Show folders inside <name>" |
| L9.8 | Folder mode | sheet | — | opened to move a folder | The folder being moved and everything inside it are shown disabled, with the reason that a folder cannot go inside itself | — | — |
| L9.6 | Undo in notice | notice | tap | within the notice's life | Documents return to their previous folders | — | button, "Undo move" |

States: no folders yet: only "No folder" and "New folder". Failed: a move fails as a whole (LBB4.3), with a notice and nothing moved. Largest text: rows wrap folder names.

### L10. Recently deleted

Purpose: get back what was deleted in the last 30 days, or remove it for good (MVP B13).

Reached: L2.3 more menu, L11 "Recently deleted", the storage banner path (L2.22), the Undo-less path after a notice expires. Left: back, or opening nothing (documents here do not open in D1; see LBB6.6).

Layout: top bar with back, title and an "Empty" button. A line explaining that documents here are removed for good 30 days after deletion. Then a list, newest deletion first (B13.3), each row with thumbnail, title, the folder it came from, and the days left.

On open, expired documents are removed first (B13.6); the list appears after that.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| L10.1 | Back | top bar / system | tap, back | — | Returns to where it came from | — | button, "Back" |
| L10.2 | Explanation line | under bar | none | — | States the 30-day rule | — | text |
| L10.3 | Empty | top bar | tap | list not empty | L15 "empty Recently deleted" variant; after confirming, every document here is removed for good (B13.5) with progress | disabled when empty | button, "Delete all permanently", destructive |
| L10.4 | Row | list | tap | — | A small sheet: Restore, Delete permanently, Cancel | — | button, "<title>, from <folder>, <d> days left" |
| L10.5 | Row | list | long press | — | Selection mode for this list: rows get check marks; bottom bar offers Restore and Delete permanently for the selected rows. Haptic | — | custom actions "Restore", "Delete permanently" on each row |
| L10.6 | Restore | row sheet / bottom bar | tap | — | `scan.trash.restore`; the row leaves the list; notice "Restored to <folder>" or, when the folder no longer exists, "Restored to No folder because <folder> was deleted" (B13.4) | — | button |
| L10.7 | Delete permanently | row sheet / bottom bar | tap | — | L15 permanent variant; after confirming, `scan.trash.purge`; rows leave | — | button, destructive |
| L10.8 | Days left | row | none | — | "<d> days left"; "less than a day left" on the last day | — | part of the row label |
| L10.9 | List | main surface | swipe up/down | — | Scrolls | — | — |
| L10.10 | Row | list | swipe sideways | — | No action (no swipe-to-purge) | — | — |
| L10.11 | Rotation, background | — | — | — | Selection and scroll kept. Returning does not rerun expiry while a restore is in progress (B13.6) | — | — |

States: empty: one line, "Nothing deleted in the last 30 days", and the Empty button disabled. One or many: as above; many rows load progressively. Loading: a slim progress line while expired documents are removed on open. Failed: a restore that fails (document already removed) shows "This document is no longer here" and removes the row. Interrupted purge: documents not yet removed stay listed; nothing half-removed is shown (MVP B12.5). Low storage: restore needs no new space and works; permanent removal frees space and the storage banner clears when a write next succeeds. Largest text: rows wrap; days left goes on its own line.

### L11. Settings

Purpose: the few choices the app has, and the ways to its data and privacy pages.

Reached: L2.3. Left: back.

Layout: a scrolling list in groups. Appearance: theme. Security: app lock, lock delay. Scanning: capture settings (C10), recognition languages (text RB3.2, area D). Library: Recently deleted, photo finder memory (photo-finder spec), storage used. Your data: export data, import data (L14). About: privacy, about and licences (L13).

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| L11.1 | Back | top bar / system | tap, back | — | Returns to L2 | — | button |
| L11.2 | List | main surface | swipe up/down | — | Scrolls | — | — |
| L11.3 | Theme | appearance | tap | — | A choice of follow the system, light, dark; applies at once | — | button, "Theme, <current>" |
| L11.4 | Theme choice | theme sheet | tap | — | The app redraws in the chosen theme; the choice is remembered | selected / not | radio |
| L11.5 | App lock switch | security | tap | device has a passcode or biometrics | Turning on: the device asks the user to authenticate (LBB9.2); on success the switch is on and the lock delay row appears. Turning off: the device asks again; on success the switch is off. A cancelled or failed authentication leaves the switch as it was, with a notice | on / off; disabled with the reason "Set a screen lock on this device to use this" when the device has none (B15.5) | switch, "Lock the app with your device's screen lock, on/off" |
| L11.6 | Lock delay | security | tap | lock on | A choice: at once, after 1 minute, after 5 minutes (B15.2) | hidden when the lock is off | button, "Lock after, <current>" |
| L11.7 | Lock delay choice | delay sheet | tap | — | Remembered at once | selected / not | radio |
| L11.8 | Capture settings | scanning | tap | — | C10 (area C) | — | button |
| L11.9 | Recognition languages | scanning | tap | — | The language choice of text RB3.2 (area D) | — | button, "Text languages, <list>" |
| L11.10 | Recently deleted | library | tap | — | L10 | shows the count when not empty | button, "Recently deleted, <n>" |
| L11.11 | Photo finder memory | library | tap | photo finder present (1.1) | The clear-memory confirmation of the photo-finder spec (`scan.finder.forget`) | — | button |
| L11.12 | Storage used | library | none | — | Space used by documents, space held by Recently deleted, free space on the device (LBB12.1) | loading while counted | text |
| L11.13 | Free space now | library | tap | Recently deleted not empty | L15 "empty Recently deleted" variant | hidden when empty | button, "Empty Recently deleted to free <size>" |
| L11.14 | Export data | your data | tap | — | L14 export flow (data-export DW1) | disabled with reason when the library is empty | button |
| L11.15 | Import data | your data | tap | — | L14 import flow (data-export DW2) | — | button |
| L11.20 | Read text automatically | scanning | tap | — | Switch: on, new and imported documents are recognised by themselves; off, recognition runs only when asked in D7 (document book decision 4) | on by default | switch, "Read text automatically" |
| L11.16 | Stop all recognition | scanning | tap | recognition queued or running | Stops recognition for all documents (text RW3.1) | hidden when nothing runs | button |
| L11.17 | Privacy | about | tap | — | L13 privacy section | — | button |
| L11.18 | About and licences | about | tap | — | L13 | — | button |
| L11.19 | Rotation, background | — | — | — | Scroll kept; an authentication prompt that was open is cancelled by the system and the switch stays as it was | — | — |

States: app lock unavailable: row L11.5 disabled with its reason, and L11.6 hidden. Largest text: every row's label and value stack on two lines. Failed: a preference that cannot be saved shows a notice and the control returns to its previous value. Nothing here is a paid or locked option (B11).

### L12. App lock screen

Purpose: keep the library out of sight until the device's owner authenticates (MVP B15).

Reached: launch, quick action, opening a file shared from another app, or return to the foreground after the chosen delay, when the lock is on. Left: successful authentication, to the screen that was showing (or to the destination of the quick action).

Layout: a plain cover in the app's background colour with the app icon, a line saying the app is locked, and one unlock button. No title, thumbnail, count or notification text of the library is drawn underneath or around it (B15.3). The platform's own authentication prompt appears over it on arrival.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| L12.1 | Automatic prompt | on arrival | none | lock on | The platform prompt for biometrics or device passcode opens by itself once per arrival | — | the platform prompt is accessible by the platform |
| L12.2 | Unlock button | middle | tap | prompt not showing | The platform prompt opens again | enabled; disabled while the prompt is showing | button, "Unlock" |
| L12.3 | Unlock button | middle | keyboard enter | focused | As L12.2 | — | — |
| L12.4 | Authentication succeeds | platform | — | — | The cover fades and the screen that was showing appears as it was; focus goes to that screen's first element | — | announced, "Unlocked" |
| L12.5 | Authentication cancelled or failed | platform | — | — | The cover stays; a line says it is still locked; the unlock button is offered. No data is deleted or hidden because of failures (B15.4); there is no counter of attempts in the app (the platform keeps its own) | — | live region, "Still locked" |
| L12.6 | Platform locks biometrics out after many failures | platform | — | — | The platform falls back to the device passcode; the app shows nothing different | — | — |
| L12.7 | Back | system | back | — | Android: the app goes to the background, still locked. iOS: no action | — | — |
| L12.8 | App switcher | system | — | lock on | The switcher shows the cover, never the library (B15.3); on Android, screenshots of the app are blocked while the lock is on | — | — |
| L12.9 | Rotation | screen | rotate | — | The cover redraws; the prompt is kept by the platform | — | — |
| L12.10 | Device screen lock removed while the app lock is on | platform | — | — | At next arrival, the app cannot ask the device; it shows a line explaining that the device has no screen lock, and offers to open device settings. It does not turn the app lock off by itself and does not let the user in without authentication. Decision 5 | — | alert |

States: largest text: the line wraps; the button grows. Dark theme: the cover follows the theme. Interrupted operation: long operations that were running keep running under the cover (recognition, export); their results are only shown after unlock. A capture session interrupted by the lock keeps its pages (capture CW3). Low storage: unaffected.

### L13. Privacy, about and licences

Purpose: say plainly what the app does with data, show the version, and list every open-source licence and bundled model (suite rule 19, `ATTRIBUTION.md`).

Reached: L1.5, L11.17, L11.18. Left: back.

Layout: three sections on one scrolling page, each reachable by its own entry: Privacy (no network, no account, no analytics, no adverts, encryption on the device, what leaves only by export, what the app lock does and does not do, the archive is not encrypted), About (app name, version, the licence of the app, the source code address as text), Licences (a list of components and models with their licences; each opens its full text).

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| L13.1 | Back | top bar / system | tap, back | — | Returns | — | button |
| L13.2 | Page | main surface | swipe up/down | — | Scrolls | — | — |
| L13.3 | Version | about | long press | — | The version text is copied to the clipboard with a notice, for bug reports | — | custom action "Copy version" |
| L13.4 | Source code address | about | tap | — | A confirmation that this opens the system browser, which uses the internet; continuing hands the address to the system browser. The app itself makes no request | — | link, "Source code, opens your browser" |
| L13.5 | Licence row | licences | tap | — | The full licence text of that component opens in a scrolling page | — | button, "<component>, <licence>" |
| L13.6 | Licence text | licence page | swipe, back | — | Scrolls; back returns to the list | — | — |

States: all content is bundled; nothing loads from the network. Largest text: long licence texts wrap and scroll; code-like texts may also scroll sideways. Right to left: licence texts keep their own direction.

### L14. Data archive export and import

Purpose and behaviour: as `brick-scan-data-export.md` DW1 and DW2. This chapter adds only the screen shape and touches.

Reached: L11.14, L11.15. Left: back, or the end report.

Layout, export: choice of everything or chosen folders (with a "No folder" entry), a plain warning that the archive is not encrypted (data-export principle 4), a Continue button, then progress with Stop, then the system save or share sheet. Import: the system file picker, then the summary of data-export DW2.2 with Import and Cancel, then progress with Stop, then the report.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| L14.1 | Everything / chosen folders | export | tap | — | Chooses scope; folder checkboxes appear for "chosen" | selected / not | radio, then checkboxes |
| L14.2 | Folder checkbox | export | tap | chosen folders | Toggles | checked / not | checkbox, "<folder>, <n> documents" |
| L14.3 | Continue | export | tap | at least one document in scope | The unencrypted warning is acknowledged and the archive is built with progress (MVP B12) | disabled when nothing chosen | button |
| L14.4 | Stop | progress | tap | running | Building stops; no file is left (data-export acceptance 6) | — | button, "Stop" |
| L14.5 | System save or share sheet | platform | — | built | The platform sheet; cancelling it discards the archive | — | platform |
| L14.6 | Pick archive | import | tap | — | The system file picker | — | button |
| L14.7 | Import | summary | tap | archive readable | Import runs with progress (DW2.3) | — | button, "Import <n> documents" |
| L14.8 | Cancel | summary | tap | — | Nothing is imported | — | button |
| L14.9 | Report | end | none / swipe | — | Counts imported and refused, each refusal with its reason (DW2.5) | — | list |
| L14.10 | Back | system | back | running | Asks whether to stop the export or import; does not stop silently | — | — |
| L14.11 | Background | system | — | running | Work continues while the app is open; if the system ends the app, nothing partial is visible (MVP B12.5); on return with the lock on, L12 first | — | — |

States: failed typed outcomes: newer version (names the writer and asks to update, DB4.1), not an archive, damaged, too large, storage full; each shown as one plain line, with nothing written. Low storage: export refuses before building when free space is too low, with the storage-full reason. Interrupted: as MVP B12.

### L15. Delete confirmation

Purpose: say exactly what a delete will do before it happens (MVP W3.3, B13.5).

Reached: L5.7, L6.10, L2.7 / L4.2 (folder), L10.3, L10.7, L2.20 (discard an unfinished capture). Left: confirm or cancel.

Layout: a dialog with a title naming the action, one or two lines saying what is removed and where it goes, and buttons. The destructive button is styled as destructive and is never the default focus.

Variants:

1. One document: "Delete <title>? It moves to Recently deleted for 30 days." Buttons: Delete, Cancel.
2. Several documents: "Delete <n> documents? They move to Recently deleted for 30 days." Buttons: Delete, Cancel.
3. Empty folder: "Delete the folder <name>?" Buttons: Delete folder, Cancel.
4. Folder with documents or folders (W3.3, LBB13.7): "The folder <name> holds <n> documents in <k> folders." Choices: Move everything up to the parent (or No folder at the top level) and delete the folder; Delete the folder and its documents (to Recently deleted); Cancel.
5. Permanent, one or several (B13.5): "Delete permanently? This cannot be undone." Buttons: Delete permanently, Cancel.
6. Empty Recently deleted: "Delete <n> documents permanently? This cannot be undone." Buttons: Delete all, Cancel.
7. Discard an unfinished capture (capture CW2.7, CW3.4): "Discard <n> captured pages? They are not kept anywhere." Buttons: Discard, Cancel.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| L15.1 | Destructive button | dialog | tap | — | The action runs; the dialog closes; for variants 1, 2 and 4 (second choice) a notice offers Undo (LBB5.4); for 5, 6 and 7 no undo is offered | shows progress for many documents | button, destructive, label repeats the count |
| L15.2 | Move out and delete folder | dialog, variant 4 | tap | — | Documents and subfolders go up one level (to No folder and the top level from a top-level folder); the folder is removed; notice without undo (a folder is cheap to recreate); decision 3 | — | button |
| L15.3 | Cancel | dialog | tap | — | Nothing changes; focus returns to the control that opened the dialog | default focus | button |
| L15.4 | Outside tap | scrim | tap | — | As cancel | — | — |
| L15.5 | Back | system | back | — | As cancel | — | — |
| L15.6 | Keyboard enter | dialog | keyboard enter | — | Activates the focused button, which is Cancel by default | — | — |
| L15.7 | Rotation, background | — | — | — | The dialog stays with the same content; if the target vanished meanwhile, it closes with a notice | — | — |

States: largest text: the dialog scrolls and buttons stack. Failed: a delete fails as a whole and says why; nothing moves to Recently deleted. Interrupted: a permanent removal of many documents interrupted by the app closing leaves each document either fully present in Recently deleted or fully removed (MVP B12.5, B13.7).

### L16. Storage cannot open

Purpose: say plainly why the library cannot be shown, never spin forever, and never delete anything (MVP B9.3, B9.4). New screen in book; the behaviour is decided in the MVP spec and the commit "report a vault that cannot open instead of spinning".

Reached: launch, when opening encrypted storage fails. Left: retry success to L1 or L2; or the app is closed.

Layout: an icon, a title, one or two lines of reason, and buttons.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| L16.1 | Reason, key unavailable | middle | none | the keystore did not give the key | Says the documents cannot be unlocked on this device right now, that nothing has been deleted, and suggests restarting the phone | — | alert |
| L16.2 | Reason, newer data | middle | none | data written by a newer app version | Says the data comes from a newer version and asks the user to update the app; nothing is changed (B9.4) | Retry hidden | alert |
| L16.3 | Reason, storage damaged | middle | none | the database cannot be read | Says the stored data cannot be read and that nothing was deleted; suggests updating the app or contacting support through the source code address | — | alert |
| L16.4 | Try again | bottom | tap | key or damage reasons | Tries to open storage again; on success, L1 or L2 | shows progress while trying | button |
| L16.5 | Back | system | back | — | The app closes | — | — |

States: there is no "reset" or "delete all data" button on this screen; see open question 11. Offline: identical. Largest text: lines wrap and the page scrolls.

## 5. Workflows

### LW1. First launch

1. The app opens storage while drawing (L1 loading). If storage fails, L16.
2. L1 shows the promises. The user taps start (L1.3).
3. L2 shows the empty state. The user taps scan (L2.17) or import (L2.19), and area C takes over.
4. After the first document is saved, L2 shows one row marked new (L2.23).

### LW2. Open and browse

1. Launch with the app lock off: L2 with the remembered sort, view and "All" pill. With the lock on: L12 first (LW7).
2. The user taps a folder pill (L2.6): L4. Back (L4.7) returns to "All".
3. The user taps a row (L2.10): D1. Back from D1 returns to L2 at the same scroll position.

### LW3. Find

1. The user taps the search field (L2.1 or L4.3): L3 with the keyboard.
2. The user types; results update (L3.1). Inside a folder, the scope chip can widen the search (L3.5).
3. The user taps a result (L3.6): D1 at the first matching page (D6).
4. No results: L3 says so, and says when some documents are searched by title only (L3.10).

### LW4. Organise

1. New folder: L2.8, type a name (L8.1), save (L8.3). A taken name or an invalid one keeps the sheet open with the reason.
2. Move one document: row more (L2.12), Move (L5.5), pick a folder (L9.2). A notice offers Undo (L9.6).
3. Move several: long press a row (L2.11), Select (L5.21), tap others (L6.4), Move (L6.7), pick (L9.2).
4. Rename a folder: long press its pill (L2.7) or the folder more button (L4.2), Rename, edit (L8.1), save.
5. Delete a folder: as step 4 but Delete; L15 variant 3 or 4.
6. Sort and view: L2.2, choose (L7.1 to L7.6).

### LW5. Delete and get it back

1. The user deletes a document (L5.7) or several (L6.10). L15 variant 1 or 2 says they move to Recently deleted.
2. The user confirms (L15.1). Rows leave the list; a notice offers Undo. Undo restores them where they were (LBB5.4).
3. Later, the user opens Recently deleted (L2.3 or L11.10). Expired documents are removed first (B13.6).
4. The user taps a row (L10.4) and Restore (L10.6). The document returns to its folder, or to No folder with a notice when its folder is gone.
5. Or the user deletes it permanently (L10.7, L15 variant 5), or empties the list (L10.3, L15 variant 6).
6. Failure: storage cannot be written; nothing moves and a notice says why.

### LW6. Turn on the app lock

1. L11, tap the app lock switch (L11.5).
2. The platform asks the user to authenticate. On success the switch is on and the delay row appears with "at once" selected (LBB9.3).
3. On cancel or failure the switch stays off and a notice says the lock was not turned on.
4. Device without a screen lock: the switch is disabled with its reason, and step 2 cannot start.

### LW7. Open the app with the lock on

1. Launch, quick action, or return after the delay: L12 cover, then the platform prompt (L12.1).
2. Success: the cover goes and the intended screen appears (L12.4). For the quick action, that screen is the camera (LW8).
3. Cancel or failure: still locked, unlock button offered (L12.5). The user can try again any number of times; the platform may fall back to the passcode (L12.6).
4. Return within the delay: no cover, no prompt.

### LW8. Quick action

1. The user long presses the app icon on the phone's home screen and picks the scan action (B16.1).
2. If the app lock is on, L12 first (B16.2).
3. If L1 has never been completed, it is skipped for this run and the camera opens; L1 shows on the next ordinary launch (LBB10.3).
4. The camera permission flow of capture CW1 applies: C1 on the first scan, C2 if denied, C3 otherwise. The destination is No folder.
5. If a capture session is already open in this run, the quick action returns to it rather than starting another (LBB10.4).
6. If storage cannot open, L16 replaces the camera.
7. Finishing the capture lands on L2 with the new document marked new, so the user is in the normal library afterwards.

## 6. Behaviours

### LBB1. First launch

1. L1 MUST appear on the first launch and MUST NOT appear again once its start button was used.
2. L1 MUST NOT ask for any permission, account, email, name or rating.
3. L1 MUST state, in the user's language, that the app works without the internet, keeps documents encrypted on the device, and has no account or adverts.
4. The quick action MAY skip L1 for one run (LBB10.3).

### LBB2. Library list

1. L2 MUST list every live document under the selected pill, and MUST NOT list documents in Recently deleted (B13.2).
2. Each row MUST show the title, the first page's thumbnail, the date changed, and the page count, and SHOULD show the recognition state when it is not done (text RW1.2).
3. Counts on pills and headers count live documents only (B13.2).
4. The list MUST update without user action when a document is created, changed, moved, deleted or restored anywhere in the app during the same run.
5. Opening a row MUST NOT be blocked by a long operation running on that document (MVP B12.4 blocks only a second operation of the same kind).
6. Thumbnails are read from encrypted storage (B9.2) and MUST NOT be written to a readable cache.
7. Placeholders are shown while storage opens; a failed open MUST lead to L16 at once rather than an endless wait.
8. New in book: the list MUST stay smooth with at least the number of documents a user can make within the B10 limits; it loads progressively.

### LBB3. Sort and view

New in book.

1. The user MAY order the list by date changed, date created or title, each in either direction, and MAY choose list or grid.
2. The choice is a UI preference, remembered between launches, and the same for every folder.
3. Ordering by title uses the user's locale collation and ignores case and accents, consistent with search (text RB5.3).
4. Documents with equal keys are ordered by date created, newest first, so the order is stable.
5. Search results keep their own order (text RB5.6) and ignore this choice.

### LBB4. Folders and moving

1. Folder names follow B10.4: 1 to 80 characters after surrounding spaces are removed. A name is unique ignoring case among folders with the same parent (MVP W3.1 as changed 2026-12-09). Errors are shown before save.
2. Folders MAY hold folders (owner decision 2026-12-09; LBB13). A document is in exactly one folder or none (MVP W3.1).
3. Moving several documents is all-or-nothing: either all move or none do.
4. After a move, a notice MUST offer Undo while it is shown; Undo puts each document back in the folder it came from. New in book.
5. Folder pills show top-level folders only, ordered by name using the locale collation; "All" and "No folder" come first. Subfolders are reached inside L4.
6. The "No folder" pill SHOULD be hidden while no folder exists, because then every document is in no folder.

### LBB13. Nested folders (owner decision 2026-12-09)

1. A folder holds documents and folders. The top level holds folders and documents in no folder.
2. Nesting MUST be bounded: a folder MAY be created or moved only when the result is no deeper than eight levels. The limit is Brick's own choice for readable paths; the refusal names it.
3. A folder MUST NOT be moved into itself or into any folder inside it; L9 shows those targets disabled with the reason.
4. A folder's count includes the documents in it and in every folder inside it. Pills and rows show that count.
5. Opening a folder shows its subfolders first, then its documents in the chosen order and grouping.
6. Search inside a folder covers that folder and every folder inside it; the scope chip (L3.5) can widen to all.
7. Deleting a folder that holds folders or documents asks once, for everything inside it: move all of it up to the folder's parent (or the top level) and delete the folder, or delete the folder with everything inside it, documents going to Recently deleted. Nothing is removed silently.
8. A document deleted from inside a nested folder remembers that folder by identity; restore follows B13.4.
9. Scanning or importing from a folder view saves into that folder.
10. The data archive keeps the tree (data-export DB2 is extended by a folder parent field; owner to lock with the migration).

### LBB14. Pinned documents and month headers (owner decision 2026-12-09)

1. A pinned document MUST be listed in a pinned group at the top of every list it appears in (L2, L4 and its folder), above any month header, and keep its own place in search results ordered by relevance.
2. Pinned documents within the group are ordered by the time they were pinned, newest first.
3. Pin and unpin are reachable from L5, from L6 for several documents, and from D9; each change offers Undo.
4. Pinning is stored with the document and travels in the data archive.
5. While ordering by date changed or date created, and month headers are on, the list MUST group documents under one header per month in the user's locale and calendar, in the order of the list; ordering by title shows no headers.
6. Headers are announced as headings by screen readers and stay readable at text scale 2.0 by wrapping.

### LBB5. Deleting

1. Every delete from the library MUST go through L15, which names the document or the count and says that documents move to Recently deleted for 30 days (MVP W3.3, B13.1).
2. Deleting several documents is all-or-nothing.
3. Deleting a folder with documents MUST ask whether to move them to No folder or delete them with the folder (W3.3). Documents deleted with a folder remember the folder they came from (B13.4).
4. After a delete to Recently deleted, a notice MUST offer Undo while it is shown; Undo is a restore (`scan.trash.restore`) of exactly those documents to the folders they came from. New in book.
5. Permanent deletion and emptying MUST say that they cannot be undone and offer no Undo (B13.5).
6. The library MUST NOT delete on a swipe; deletion is always an explicit action with confirmation. New in book, by choice: list rows are dense and a swipe is easy to make by accident.
7. Cancel is the default focus of every delete dialog.

### LBB6. Recently deleted

As MVP B13, plus:

1. The days left shown on a row are whole days rounded down, with a separate wording for the last day; the number never goes below zero.
2. Opening L10 runs expiry (B13.6) before showing the list, and the list never shows a document that has expired.
3. Restoring several documents is all-or-nothing.
4. Restoring a document whose folder name now exists again as a new folder restores it to No folder, as B13.4 says (the folder is matched by identity, not by name). Decision 3.
5. A restored document keeps its title, pages, looks, text and its recognition state.
6. Documents in Recently deleted cannot be opened, edited, exported, merged or searched; to see one, the user restores it. New in book; see open question 10.
7. Recently deleted MUST be reachable both from the home more menu and from settings.

### LBB7. Default titles

As MVP B14, plus:

1. A default title is built from the date and time of the first capture in the user's locale and the page count, worded through the app's translations (B14.1). The time is included only when needed to tell documents of the same day apart (B14.2) — decision 6.
2. New in book: while a document still has its default title (the user never renamed it and accepted no suggestion), the page-count part follows the document's page count when pages are added or removed. Once renamed, the title never changes by itself.
3. Titles need not be unique; only folder names must be (W3.1).
4. An imported PDF keeps its file name without extension (B14.3); a name that is empty after removing spaces gets a default title instead, and a name over 80 characters is shortened at a character boundary to the B10.4 limit.
5. A title shown in a list that does not fit is shortened with an ellipsis only in lists; the full title is in the accessibility label and on D1.
6. Title suggestions (text RB7) appear in D3 and never rename a document by themselves (B14.4).

### LBB8. Settings and preferences

1. Settings MUST contain only free choices; no row is locked or advertises a purchase (B11).
2. Theme, sort, view, app lock and lock delay are UI preferences, not database data (MVP section 7), and are not part of the data archive (data-export DB2).
3. A change MUST take effect at once and be remembered between launches.
4. Settings MUST show the space used by live documents and by Recently deleted, and the device's free space. New in book.

### LBB9. App lock

As MVP B15, plus:

1. The lock covers every way into the app: ordinary launch, quick action, a file shared or opened from another app, and return to the foreground.
2. Turning the lock on and turning it off MUST each require a successful device authentication first. New in book: otherwise someone holding the unlocked app could turn it off.
3. When turned on, the delay starts at "at once" (the strictest choice). Decision 5.
4. The cover MUST be drawn when the app leaves the foreground, before the system takes its switcher picture, so the switcher never shows the library (B15.3). On Android the app's window is also protected from screenshots while the lock is on.
5. The delay is measured from when the app left the foreground. Returning after the delay shows L12; returning sooner shows the app as it was.
6. SHOULD: leaving the app for a hand-off the app started itself (system share sheet, file picker, print dialog, device settings from C2) and coming back within that hand-off does not show the lock, even with "at once", so that exporting does not ask twice. Decision 5.
7. The app never deletes, hides or wipes data because of failed attempts (B15.4), and keeps no attempt counter of its own.
8. The lock does not change storage encryption, and the database key is never derived from or gated by it (B15.6). Long operations continue under the cover.
9. Notices and banners are not shown on the cover; a finished export or recognition while locked is reported after unlock.
10. If the device's screen lock is removed while the app lock is on, the app stays locked and explains why it cannot ask; it MUST NOT let the user in without authentication. Decision 5.

### LBB10. Quick action

As MVP B16, plus:

1. The scan quick action is registered whenever the app is installed and has been opened once (platform rule: the app registers it at first run).
2. Its label is our own short wording, translated, and its icon is the app's own scan icon.
3. A quick action before L1 has been completed opens the camera without L1 for that run.
4. A quick action while a capture session is open in this run resumes that session; it never starts a second session.
5. The scan saves to No folder (capture CW1.1, as from the home screen with "All" selected).
6. With the app lock on, the lock comes first (B16.2); after unlocking, the camera opens directly.

### LBB11. About, privacy and licences

1. Every bundled component and model with its licence is listed, matching `ATTRIBUTION.md` and `NOTICE` (suite rule 19).
2. The privacy section MUST state that the app makes no network request, has no account, no analytics and no adverts, that documents are encrypted on the device, that the data archive is not encrypted, and what the app lock does and does not protect.
3. The only way off the device from this screen is the source code address, which is handed to the system browser after the user confirms; the app itself makes no request.

### LBB12. Storage and failures

1. The storage figures (LBB8.4) are counted on open of settings; counting does not block the screen.
2. When a write fails with "storage full", the user sees the plain reason and a way to Recently deleted; emptying it frees the space its documents held.
3. A storage that cannot be opened leads to L16 with a typed reason (key unavailable, newer version, damaged). L16 MUST NOT offer to delete or reset data (B9.3).
4. Every typed failure in this chapter is shown in plain words in the user's language and never as a crash or a raw error code.

## 7. Commands

Reused from the MVP spec section 6 and companions: `scan.folder.create`, `scan.folder.list`, `scan.folder.rename`, `scan.folder.delete`, `scan.document.list`, `scan.document.get`, `scan.document.move`, `scan.document.rename`, `scan.document.delete`, `scan.trash.list`, `scan.trash.restore`, `scan.trash.purge`, `scan.trash.purge_expired`, `scan.text.search`, `scan.text.status`, `scan.text.cancel`, `scan.text.suggest_titles`, `scan.capture.pending`, `scan.capture.discard`, `scan.data.export`, `scan.data.inspect`, `scan.data.import`, `scan.finder.forget`, `scan.job.cancel`.

Proposed by this chapter:

| Command | Input | Output | Failures | Status |
| --- | --- | --- | --- | --- |
| `scan.document.list` (extended) | folder, no folder, or all; order (changed, created, title) and direction | document summaries: id, title, whether the title is still the default, folder, page count, created and changed times, first-page thumbnail reference, recognition summary, busy flag | not found | new |
| `scan.folder.list` (extended) | — | folders by name, each with its count of live documents, plus the count in no folder and in all | — | new |
| `scan.document.move` (extended) | list of documents, folder or none | the documents with their previous folders, for undo | not found (nothing moves), storage full | new |
| `scan.document.delete` (extended) | list of documents | the documents now in Recently deleted, for undo | not found (nothing is deleted), storage full | new |
| `scan.trash.restore` (extended) | list of documents | each document with the folder it landed in and whether that was a fallback to no folder | not found (nothing is restored) | new |
| `scan.folder.create` (extended) | name, parent folder or top level | folder | invalid name, name taken in that parent, too deep | new |
| `scan.folder.move` | folder, new parent or top level | folder with its previous parent, for undo | not found, into itself, name taken in that parent, too deep | new |
| `scan.folder.list` (tree) | parent or top level | that level's folders by name, each with its count including subfolders | not found | new |
| `scan.folder.delete` (extended) | folder, move contents up or delete with contents | documents moved or sent to Recently deleted, for undo | not found | new |
| `scan.document.pin` | list of documents, pinned or not | the documents with their previous state, for undo | not found | new |
| `scan.storage.usage` | — | bytes used by live documents, bytes held by Recently deleted, free bytes on the device | — | new |

The app lock, quick action, theme, sort and view are platform and UI preference work behind repository interfaces with in-memory fakes; they need no engine command. Keeping the default title's page count in step (LBB7.2) is done by the engine inside the page commands that change a page count; it needs no command of its own.

No command in this chapter fails with "needs unlock" (MVP B11).

## 8. Data (proposal, human-locked)

- Document: whether the title is still the default (yes/no). Needed by LBB7.2 and text RB7.1. New in book.
- Folder: parent folder or none (top level). Name uniqueness moves from all folders to folders with the same parent. Needed by LBB13. Owner decision 2026-12-09.
- Document: pinned time, or none when not pinned. Needed by LBB14. Owner decision 2026-12-09.
- UI preference: month headers on or off.
- Document: the folder it was deleted from, kept for restore (already added with Recently deleted, per commit "keep deleted scans in Recently deleted for 30 days").
- UI preferences, not database data and not in the archive: first launch seen, theme, sort order and direction, list or grid, app lock on or off, lock delay.
- Nothing about the lock (attempts, times) is stored beyond the time the app last left the foreground, kept in memory for the delay.

## 9. Defaults

| Setting | Default | Where the user changes it | Why |
| --- | --- | --- | --- |
| Theme | Follow the system | L11.3 | Matches the rest of the phone |
| Sort order | Date changed, newest first | L7 | The document just scanned or edited is at the top |
| View | List | L7 | Titles and dates are readable at large text; grid is a choice |
| Selected pill at launch | All | L2 pills | The library is always seen whole first |
| Destination of a scan from home | The selected pill's folder; No folder from "All" | L2 pills, L4 | Capture CW1.1 |
| App lock | Off | L11.5 | MVP B15.1 |
| Lock delay when the lock is turned on | At once | L11.6 | Strictest choice first; owner decision 2026-12-09 |
| Recently deleted retention | 30 days, not changeable | — | MVP B13.6 |
| Quick action | Present | Platform home screen | MVP B16 |
| Automatic capture | On | C3, C10 | Owner decision (capture CB6.1) |
| Month headers | On while ordering by date | L7.8 | Owner decision 2026-12-09 |
| Haptics | Follow the system | Device settings | No separate switch in the app |
| Text size | Follow the system | Device settings | MVP principle 6 |

## 10. Acceptance checks

1. After the start button of L1 is used once, a relaunch never shows L1.
2. With the network disabled, every screen of this chapter opens and every control in its inventory works.
3. A document moved to Recently deleted is absent from L2, L3 and L4 counts and lists, and present in L10.
4. Deleting N documents and tapping Undo gives the same N documents in the same folders as before.
5. Moving N documents and tapping Undo gives each document its previous folder.
6. A move or delete of several documents where one is missing changes none of them.
7. Restoring a document whose folder was deleted places it in no folder and says so; restoring one whose folder exists places it there.
8. Opening L10 removes every document deleted 30 or more days ago by the device clock, and none deleted less than 30 days ago.
9. Sorting by title with any mix of case and accents gives the same order as sorting the same titles folded by the search normalisation, with ties broken by creation time.
10. The chosen sort and view survive a relaunch and apply to every folder.
11. A folder name equal to an existing one ignoring case is refused before anything is stored.
12. A document whose title is still the default shows a page count in its title equal to its page count after pages are added or removed; a renamed document's title never changes by itself.
13. With the app lock on, no document title, thumbnail or count is drawn on any frame before authentication succeeds, including the app switcher picture.
14. With the app lock on, a cancelled or failed authentication leaves stored data byte-for-byte unchanged.
15. Turning the app lock on or off without successful authentication leaves the setting as it was.
16. The quick action with the lock on shows L12 first and then the camera; with the lock off, the camera directly; with a session open, that same session.
17. At text scale 2.0, no title, count, reason or button label on any screen of this chapter is cut off without its full text being available on the same screen or in its accessibility label.
18. Every gesture in the inventories has a non-gesture alternative reachable by screen reader.
19. L16 for each typed reason changes no bytes in storage and offers no delete or reset.
20. No screen of this chapter shows an offer, a lock badge, an advert or a sign-in.

## 11. Where Brick differs

- No account, no sign-in, no cloud. The library lives only on the device; L1 asks for nothing.
- No adverts, no upsell, no paid tier, no "premium" badge anywhere in the library or settings (MVP B11).
- The app lock is free and uses only the device's own authentication; there is no separate app passcode to forget, and failed attempts never wipe data.
- Recently deleted is local and encrypted, with a fixed 30-day rule; some scanner apps delete for good at once, others recover only through their cloud.
- No swipe-to-delete, and every delete names what it removes; Undo is offered right after every move and every delete to Recently deleted.
- Search covers recognised text on the device, with no network, for free.
- The privacy page states what the app does not do, and the licences page lists every component and model.
- Folders can nest, but there are no tags, keeping the library simple (decision 2).

## 12. Decisions and open questions

Decisions recorded 2026-12-09 from the owner's comments on the audit page.

1. Automatic capture starts on (capture CB6.1, MVP B1.4, capture book CBB1).
2. Nested folders: yes (LBB13). Tags: not in 1.0.
3. Restore matches the folder by identity; a folder deleted and recreated under the same name is a different folder, so the document returns to no folder and the app says so (LBB6.4). Moving a folder's contents out when deleting it offers no Undo.
4. Sharing several documents at once: yes, one file per document through the system share sheet, with one format choice applied to all (export XBB1.9).
5. App lock: locks at once by default; the app's own share sheet, file picker and print do not lock it on return (LBB9.6); if the device screen lock is later removed, the app stays locked and explains how to set a screen lock again (LBB9.10).
6. Default title: the date always, the time only when two documents share a day; the page count follows while the title is the default (LBB7.1, LBB7.2).
7. Quick action: scan only (B16).
8. Month headers: yes, on by default while ordering by date (LBB14).
9. Pinned documents: yes (LBB14).

Still open, explained to the owner on 2026-12-09:

10. Looking inside a deleted document. Today a document in Recently deleted shows only its title, first-page thumbnail and days left; to see its pages the user must restore it first (LBB6.6). The question is whether tapping it should instead open a view-only copy of its pages, with Restore and Delete buttons, so the user can check it is the right one. Proposed: yes, view only, no editing, sharing or searching until restored.
11. Starting over when storage cannot open. L16 appears when the encrypted library cannot be opened, for example after moving to a new phone through a backup that did not bring the device's secret key. The documents are then unreadable for good. Today L16 offers no way out except reinstalling the app. The question is whether L16 should offer "start a new empty library", which sets the unreadable data aside untouched and lets the user scan again at once. Proposed: yes, after a confirmation that says the old documents cannot be recovered on this phone.

## 13. Sources

| Source | Used for | Date |
| --- | --- | --- |
| `brick-scan-mvp.md`, `brick-scan-capture.md`, `brick-scan-text.md`, `brick-scan-pdf-tools.md`, `brick-scan-data-export.md`, `brick-scan-photo-finder.md`, `brick-scan-page-editing.md` | Decisions, limits, commands and behaviour ids this chapter builds on | 2026-12-09 |
| Commit messages of the BrickScan repository (not code) | Built behaviour of Recently deleted, the app lock, the quick action and the storage failure screen | 2026-12-09 |
| Public help centre pages, store listings, community forum answers and user guides of four mobile document scanner apps (listed on the owner's audit page) | Which library features users expect: folders, sorting by name or date, list and grid, multi-select move and delete, search scopes, app lock with device authentication, the absence or presence of a trash area, home-screen shortcuts | 2026-12-09 |
| Apple Human Interface Guidelines: home screen quick actions, alerts, destructive actions, privacy | L12, L15, LBB9, LBB10 | 2026-12-09 |
| Android documentation: app shortcuts, BiometricPrompt and device credential, secure windows, predictive back | L12, LBB9, LBB10, back rows | 2026-12-09 |
| Material Design guidance on snackbars with an undo action, bottom sheets and selection | Notices with Undo, L5, L6 | 2026-12-09 |
| WCAG 2.2 (timing adjustable, reflow, target size, non-text contrast) | Notices, text scale 2.0, accessibility column | 2026-12-09 |

No other application was operated, and no binary, bundle, source code or screenshot of another product was used.
