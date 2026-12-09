# Brick Scan spec book, chapter X — export, share and PDF tools

Status: draft for owner review, 2026-12-09. Chapter of `brick-scan-book.md`, written with the `brick-clean-room-spec` skill by an observer session that read no Brick source code. Behaviour only: no code, no algorithm from another implementation, and no wording, artwork, preset or name from another product. Rival apps were studied only through public help pages, user guides and store listings; no app was installed, operated, unpacked or inspected.

MUST, SHOULD and MAY are used as in RFC 2119. Ids from the feature specs are cited as they stand: pdf-tools TW1 to TW8 and TB1 to TB11 (`brick-scan-pdf-tools.md`), text RB8 (`brick-scan-text.md`), retouch XB4 (`brick-scan-retouch.md`), mvp B10, B12 and W6 (`brick-scan-mvp.md`). New behaviour in this chapter uses XBB ids. Anything marked "new in book" is a proposal on top of the feature specs; where it touches a decision already made, it is also listed in Open questions.

## 1. Scope

In scope: the share and export sheet (X1) and every option on it, export progress, cancel and result (X2), the password step (X3), merge (X4), split (X5), the signature pad and saved signatures (X6), placing signatures with drag, pinch to resize and rotate (X7), redaction (X8), watermark (X9), text and date stamps (X10), printing (X11), and the refusal report for PDFs from outside the app (X12).

Out of scope here: the import source sheet and import progress (capture chapter C8, C9; X12 is the PDF part of the report C9 shows), the data archive (library chapter L14, `brick-scan-data-export.md`), business card to contact file (document chapter D8, text RB9), copying recognised text (D5), page markings themselves (editing chapter E6, retouch). Still out of scope as decided: sharing links, cloud destinations, fax, sending to a computer on the local network, certificate-based signatures, form filling, PDF/A, password-protected input, export to spreadsheet or presentation formats.

## 2. Principles

1. Everything in this chapter works with the network off and makes no network request (book §3.1). The system share sheet and print dialog may offer destinations that use the network; those belong to the system and the receiving app, and Brick Scan never waits on them.
2. Inputs are never modified. Merge, split, signing, stamps and redaction make new documents; export makes a file outside the app (pdf-tools principle 2).
3. A tool gives a complete result or none (mvp B12.3).
4. Nothing is added to a page that the user did not add: no watermark, footer, logo or "made with" mark (mvp principle 8, pdf-tools principle 6).
5. Every tool is free, with no limit on the number of exports (mvp B11).
6. Secrets typed for export (passwords) and one-off texts (watermarks, target sizes) are never stored (pdf-tools TB7.3, mvp section 7).
7. Files handed to the system leave encrypted storage only at hand-off, and the app's own copy is removed afterwards (XBB2.6).
8. Clean-room note: this chapter paraphrases what users can expect from public descriptions of document scanner apps and names features by what they do.

## 3. Jobs

- XJ1. When I am done scanning, I want to send or save the document in the format the receiver needs, with as few taps as possible.
- XJ2. When a form or mailbox has a size limit, I want the file under that size without guessing quality levels.
- XJ3. When I send something private, I want a password on it and parts of it blacked out for good.
- XJ4. When papers belong together or apart, I want to combine or cut documents without losing the originals.
- XJ5. When I have to sign, initial or date a page, I want to do it on the phone, place it exactly, and reuse my signature next time.
- XJ6. When I need paper, I want to print straight from the app.
- XJ7. When a PDF from someone else cannot be brought in, I want to know which one and why.

## 4. Screens and controls

Row numbers are per screen (X1.1, X1.2, …). "Platform back" means the Android back button or gesture and the iOS back edge swipe; both behave the same unless a row says otherwise. Volume keys keep their system meaning on every screen in this chapter and are not listed again.

### X1. Share and export sheet

Purpose: choose format and options for one document (or several, XBB1.9), then share, save or print.

Reached from: the share button on D1; "share" on L5 (document actions sheet); "share" in L6 selection mode with one or more documents selected; "export text" on D5 (opens with plain text chosen). Left by: a destination button (goes to X2), close, platform back, or swipe down on the sheet.

Layout: a bottom sheet that grows to full height. From top: a grab handle and title naming the document (or "n documents"); a format chooser of four segments (PDF, Images, Text, Word); the options list for the chosen format; at the bottom, a fixed bar with two main buttons (Share, Save to files) and a print button for PDF.

Options per format:

| Option | PDF | Images | Text | Word |
| --- | --- | --- | --- | --- |
| File name | yes | yes (as a name stem) | yes | yes |
| Page size | yes | no | no | no |
| File size (full quality, or fit under a size) | yes | no | no | no |
| Searchable text layer | yes, when available | no | no | no |
| Include markings (1.1) | yes, when the document has markings | yes, when it has markings | no | no |
| Pages (all or chosen) | no (split covers this) | yes | no | no |
| Image type (JPEG or PNG) | no | yes | no | no |
| Page pictures above text | no | no | no | yes |
| Password | yes | no | no | no |
| Watermark | yes | no | no | no |

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| X1.1 | Grab handle | Top of sheet | drag down | — | Sheet follows the finger; released past half its height it closes, otherwise springs back. Nothing is exported. Option choices made in this opening are lost (XBB1.7) | enabled | Not a focus stop; close button X1.2 is the alternative |
| X1.2 | Close | Top corner, end side | tap | — | Sheet closes; focus returns to the control that opened it | enabled | Button, "Close export options" |
| X1.3 | Sheet title | Top | none | — | Document title, or "n documents" in selection mode; wraps to two lines, then ends with an ellipsis while the full title is read by the screen reader | — | Heading |
| X1.4 | Format: PDF | Format chooser | tap | — | Chooses PDF; options list changes to the PDF set; bottom bar shows print | selected by default | Segmented control item, "PDF", announces selected state |
| X1.5 | Format: Images | Format chooser | tap | — | Chooses one image per page; options list changes; print button hides | enabled | As X1.4, "Images, one file per page" |
| X1.6 | Format: Text | Format chooser | tap | — | Chooses plain text (text RB8.1); a short note says the file holds the words, not the page layout (RB8.3) | disabled with reason "This document has no recognised text yet" when no page has finished recognition and none is queued; otherwise enabled | As X1.4, "Plain text" |
| X1.7 | Format: Word | Format chooser | tap | — | Chooses a Word file (RB8.2); same note as X1.6 | as X1.6 | As X1.4, "Word document" |
| X1.8 | Format chooser | Format chooser | swipe left or right | — | Nothing; the chooser does not scroll by swipe, to avoid changing format by accident | — | — |
| X1.9 | File name field | Options, first row | tap | — | Field takes focus, keyboard opens, the name without extension is selected. The extension for the format is shown after the field and cannot be edited | enabled | Text field, "File name", hint states the extension |
| X1.10 | File name field | Options | keyboard enter | — | Keyboard closes; the name is cleaned as in XBB1.4; focus moves to the next option | enabled; error state when the cleaned name is empty: the field returns to the default name and says so | — |
| X1.11 | Page size row | Options, PDF | tap | — | Opens a small chooser: Fit to each page, A4, US Letter (pdf-tools TW2.2). Choosing closes it and the row shows the choice | default by region (Defaults) | Button showing current value, "Page size, A4" |
| X1.12 | File size row | Options, PDF | tap | — | Opens a choice: Full quality, or Fit under a size with a number field in megabytes (pdf-tools TB6). The row shows "Full quality" or "Under n MB" | Full quality by default | Button with current value |
| X1.13 | Target size field | Inside X1.12 | tap, type, keyboard enter | Fit under a size chosen | Accepts a positive decimal number in the user's locale; enter confirms and closes the choice | error under the field when empty, zero, negative or not a number; Done disabled until valid | Text field, "Largest file size in megabytes", numeric keyboard |
| X1.14 | Text layer switch | Options, PDF | tap | Recognition finished for the document (pdf-tools TW2.2) | Turns the invisible searchable text on or off for this export | on by default; disabled with "Text is still being read, n of m pages" while recognition runs; hidden for an imported PDF that has no recognition requested (its own text is copied as it is, TB2.4) | Switch, "Make text searchable in the PDF" |
| X1.15 | Include markings switch | Options, PDF and Images | tap | Document has markings (retouch, 1.1) | Includes or leaves out highlights, pen and notes (retouch XB4.1). For Images a note says notes are left out (XB4.4) | on by default; hidden when the document has no markings | Switch, "Include highlights, pen and notes" |
| X1.16 | Pages row | Options, Images | tap | — | Opens a page grid with check marks; all are checked at first. Done returns with "n of m pages" | all pages by default; Done disabled when no page is checked | Button, "Pages, all 6" |
| X1.17 | Page check in grid | Inside X1.16 | tap | — | Toggles the page; the count updates | — | Checkbox, "Page 3" |
| X1.18 | Page grid | Inside X1.16 | drag across thumbnails | — | Checks or unchecks every page the finger passes, following the state of the first page touched | — | Alternative: "Select all" and "Select none" buttons at the top |
| X1.19 | Image type row | Options, Images | tap | — | Chooses JPEG (smaller, photos) or PNG (exact, larger); each choice has one line saying so | JPEG by default | Radio group, "Image type" |
| X1.20 | Page pictures switch | Options, Word | tap | — | Adds each page's image above its text (RB8.2) | off by default | Switch, "Put a picture of each page above its text" |
| X1.21 | Password row | Options, PDF | tap | Engine can write protected PDFs (mvp M0 check 1) | Opens X3. On return the row shows "Password set" with a remove button | "Off" by default; hidden when the M0 check failed (TB7.5) | Button, "Password, off" |
| X1.22 | Remove password | Password row, end side | tap | Password set | Clears the password from memory; row shows "Off" | — | Button, "Remove password" |
| X1.23 | Watermark row | Options, PDF | tap | — | Opens X9. On return the row shows the start of the text with a remove button | "None" by default | Button, "Watermark, none" |
| X1.24 | Remove watermark | Watermark row, end side | tap | Watermark set | Clears it; row shows "None" | — | Button, "Remove watermark" |
| X1.25 | Recognition notice | Options, Text and Word | tap "Finish reading first" or "Export what is ready" | Recognition not finished (RB8.5) | First choice queues and waits for recognition inside X2, then exports; second exports now with empty sections for unread pages | shown only while recognition is unfinished | Notice with two buttons |
| X1.26 | Share | Bottom bar | tap | Options valid | Goes to X2, then the system share sheet | disabled with the reason shown above the bar when an option is invalid; "busy" if the same document is already exporting (mvp B12.4) | Button, "Share" |
| X1.27 | Save to files | Bottom bar | tap | Options valid | Goes to X2, then the system save dialog where the user picks a place | as X1.26 | Button, "Save to files" |
| X1.28 | Print | Bottom bar, PDF only | tap | — | Goes to X11 with the current page size, markings and watermark; password and file size are not used for printing and the sheet says so | hidden for other formats | Button, "Print" |
| X1.29 | Options list | Sheet body | swipe up or down | — | Scrolls the options; the bottom bar stays in place | — | Screen reader scrolls by focus |
| X1.30 | Outside the sheet | Dimmed area | tap | — | Closes the sheet as X1.2 | — | Not a focus stop |
| X1.31 | Platform back | System | hardware back, edge swipe | A sub-choice (X1.11, X1.12, X1.16) open | Closes the sub-choice only; another back closes the sheet | — | — |
| X1.32 | Rotation | Device | rotate | — | Sheet keeps format, options and focus; in landscape it scrolls with the bottom bar still visible | — | — |
| X1.33 | Backgrounding | System | leave and return | — | Sheet and choices are kept; a typed password is kept in memory only while the process lives; with the app lock on, the lock shows first (mvp B15) | — | — |
| X1.34 | Low storage | — | none | Storage cannot hold the file | Share and Save stay enabled; the check happens in X2 before writing (XBB2.4) | — | — |

States:
- First use or empty: the sheet always has a document; a document with no pages cannot exist (mvp `scan.page.delete` refuses the last page).
- One item: one-page document; the Pages row for Images reads "1 of 1" and is not tappable.
- Many items: a 200-page document shows the same options; selection mode with several documents shows "n documents" and the options that apply to all (XBB1.9).
- Loading: the options appear at once; the text layer row shows its state when the recognition state arrives.
- Failed: the document was deleted elsewhere while the sheet was open: the sheet closes and the document view says it no longer exists.
- Offline: identical; no network message (book §3.1).
- Permission denied: no permission is needed; saving goes through the system dialog, which needs none.
- Largest text: option rows wrap to several lines; values move under their labels; the bottom bar buttons stack vertically; the format chooser becomes a vertical list of four rows.
- Dark theme: sheet uses dark surfaces; page thumbnails in X1.16 keep their real colours.
- Right-to-left: rows, chooser order and close button mirror; the file name field follows the direction of what is typed; the extension stays at the end of the name in reading order.
- Rotation, backgrounding, low storage: rows X1.32 to X1.34.
- Interrupted: a call while the sheet is open changes nothing.

### X2. Export progress and result

Purpose: show the export working, allow cancel, then hand the file to the system.

Reached from: X1.26, X1.27, X1.28 (as preparation for X11), and from tools that write a new document (X4 to X10 confirms use the same progress view). Left by: completion (system sheet or dialog opens), cancel, or failure dismissal.

Layout: the X1 sheet's body is replaced by a progress view: a line naming the step ("Preparing page 3 of 12", "Reading text, page 2 of 5", "Making the file smaller, try 2"), a progress bar, and a cancel button. On some failures a message with actions replaces it.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| X2.1 | Step line | Centre | none | — | Names the current unit out of the total (mvp B12.2) | — | Live region; announces at most each finished page, not every fraction |
| X2.2 | Progress bar | Centre | none | — | Fills by finished units; within a page MAY creep by fraction | determinate; indeterminate only while the total is unknown for an instant | Progress indicator with value text "3 of 12 pages" |
| X2.3 | Cancel | Bottom | tap | Running | Stops after the current unit; no file is left anywhere (mvp B12.3); returns to X1 with all options kept | disabled once the hand-off has begun | Button, "Cancel export" |
| X2.4 | Platform back | System | hardware back, edge swipe | Running | Same as cancel, after a confirmation "Stop the export?" with Stop and Keep going | — | Dialog |
| X2.5 | System share sheet | System | any | Share chosen, file ready | Opens with the file; what happens there belongs to the system. When it closes, Brick Scan removes its own copy (XBB2.6) and shows a short confirmation only if the system reports the file was sent or saved | — | System |
| X2.6 | System save dialog | System | any | Save chosen, file ready | The user picks a folder; the default name is the X1 file name. Cancelling the dialog is not an error; the sheet returns to X1 | — | System |
| X2.7 | Done confirmation | Bottom of D1 after close | none, or tap "Show" where the platform can open the saved place | Saved | Says the file was saved, with its size | disappears by itself; also announced | Status message, announced politely |
| X2.8 | Target not reachable | Message | tap "Use smallest" or "Cancel" | File size target set | Says the smallest file the app could make while keeping pages readable, with its size, and that it is above the target (pdf-tools TB6.3). "Use smallest" continues to hand-off; Cancel returns to X1 with the target field focused | — | Dialog, two buttons, size read in words |
| X2.9 | Storage full | Message | tap "OK" | — | Says there is not enough space for the export and that nothing was written; returns to X1 | — | Dialog |
| X2.10 | Busy | Message | tap "OK" | Another export or tool runs on this document | Says another task is running on this document; nothing started (mvp B12.4) | — | Dialog |
| X2.11 | Document gone | Message | tap "OK" | Document deleted meanwhile | Says the document no longer exists; closes X1 | — | Dialog |
| X2.12 | Damaged page | Message | tap "OK" | A stored page cannot be read | Names the page number that could not be read; nothing was written | — | Dialog |
| X2.13 | Protection unavailable | Message | tap "OK" | Password set and the engine refuses at write time | Says the file could not be protected and that no unprotected file was made (TB7.5) | — | Dialog |
| X2.14 | Rotation | Device | rotate | — | Progress continues; view re-lays out | — | — |
| X2.15 | Backgrounding | System | leave and return | Running | Work continues while the platform allows; on return the bar shows the current count. If the system ended the app, at next launch nothing partial exists and D1 shows a one-time notice that the export did not finish (mvp B12.5) | — | Notice announced |
| X2.16 | Interrupted by a call | System | none | Running | As backgrounding | — | — |
| X2.17 | Low storage during export | — | none | Space runs out mid-way | Stops, removes what was written, shows X2.9 | — | — |

States:
- First use or empty: not applicable; progress always has a job.
- One item: a one-page export may finish before the view is drawn; the view then shows only the hand-off.
- Many items: counts run to the document's page count, or to the total across documents in selection mode ("Document 2 of 4, page 3 of 12").
- Loading: the progress view itself is the loading state.
- Failed: X2.8 to X2.13; each is a typed failure with its own message.
- Offline: identical.
- Permission denied: none needed.
- Largest text: step line wraps; cancel stays visible by scrolling the message area above it.
- Dark theme, right-to-left: bar fills from the start side in reading direction.
- Rotation, backgrounding, low storage, interruption: X2.14 to X2.17.

### X3. Password set

Purpose: set a password for this PDF export only (pdf-tools TB7).

Reached from: X1.21. Left by: Done (back to X1 with password set), Cancel or platform back (back to X1, password unchanged).

Layout: a sheet with a warning line at the top that a forgotten password cannot be recovered and that the receiver needs the password from you by another route; two password fields; a show-password toggle; Cancel and Done.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| X3.1 | Recovery warning | Top | none | — | States that the app keeps no copy and cannot recover it (TB7.4) | — | Text, read first |
| X3.2 | Password field | Body | tap, type | — | Typed characters are hidden by default | — | Secure text field, "Password" |
| X3.3 | Password field | Body | keyboard enter | — | Focus moves to the repeat field | — | — |
| X3.4 | Repeat field | Body | tap, type | — | Hidden characters; as soon as it is as long as the first field and differs, a message under it says the two do not match | error state on mismatch, shown with text and an icon, not colour alone | Secure text field, "Repeat password" |
| X3.5 | Repeat field | Body | keyboard enter | Both match and not empty | Same as Done | when not matching, enter keeps focus and announces the mismatch | — |
| X3.6 | Show password | Beside fields | tap | — | Shows or hides the characters of both fields | off by default | Toggle button, "Show password", announces state |
| X3.7 | Done | Bottom | tap | Both fields equal and not empty (TB7.1) | Returns to X1; row X1.21 shows "Password set" | disabled until valid | Button, "Use this password" |
| X3.8 | Cancel | Bottom | tap | — | Returns to X1; nothing changes | — | Button, "Cancel" |
| X3.9 | Platform back | System | hardware back, edge swipe | — | As Cancel | — | — |
| X3.10 | Rotation | Device | rotate | — | Fields keep their content and focus | — | — |
| X3.11 | Backgrounding | System | leave and return | — | Fields keep their content in memory; the system app switcher preview MUST NOT show the characters (they are hidden unless shown, and with the app lock on the preview is covered, mvp B15.3) | — | — |

States: empty: both fields empty, Done disabled. One or many items: not applicable. Loading: none. Failed: mismatch (X3.4). Offline: identical. Permission: none. Largest text: warning wraps; fields grow in height; buttons stack. Dark theme: as the sheet. Right-to-left: fields follow typed direction; the show toggle mirrors. Rotation and backgrounding: X3.10, X3.11. Low storage: not applicable, nothing is written. Interrupted: as backgrounding.

### X4. Merge picker

Purpose: combine two or more documents into one new document in a chosen order (pdf-tools TW3, TB3).

Reached from: L6 selection mode with two or more documents, "merge"; L5 and D9 "merge with other documents" and the D1 action bar (the current document is pre-selected first). Left by: confirm (lands on D1 of the new document), close, platform back.

Layout, two steps on one screen stack:
1. Choose: a document list grouped by folder with check boxes, a search field at the top, and a footer showing "n documents, m pages" with Next. Each row shows a strip of its page thumbnails that scrolls sideways, so the user sees what is inside before choosing (owner feedback 2026-12-09).
2. Order: the chosen documents as rows (page thumbnail strip, title, page count) with drag handles; above them, a preview strip of every page of the result in merged order, numbered, updating as rows move; a title field and a destination folder row; a footer with the total pages and Merge.

Tapping any page thumbnail, in either step, opens a full-size preview (X4.21).

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| X4.1 | Search field | Choose step, top | tap, type | — | Filters the list by title and recognised text as L3 does; chosen documents stay chosen when hidden by the filter | — | Search field, "Find documents to merge" |
| X4.2 | Search field | Choose step | keyboard enter | — | Closes the keyboard; focus to first result | — | — |
| X4.3 | Document row | Choose step | tap | — | Checks or unchecks it; footer updates | documents in Recently deleted are not listed (mvp B13.2) | Checkbox row, "Title, 4 pages, in folder Bills" |
| X4.4 | Document row | Choose step | long press | — | Same as tap; no other action, so the gesture is not a trap | — | — |
| X4.5 | Folder header | Choose step | tap | — | Folds or unfolds that folder's documents | unfolded by default | Button, "Folder Bills, 5 documents, expanded" |
| X4.6 | List | Choose step | swipe up or down | — | Scrolls | — | — |
| X4.7 | Next | Choose footer | tap | Two or more chosen (TB3.3) | Goes to the order step | disabled with "Choose at least two" | Button, "Next, order 3 documents" |
| X4.8 | Drag handle | Order step row, end side | drag up or down | — | Row lifts with a light haptic, others make room; release drops it | — | Handle, "Reorder Title"; alternative X4.9 |
| X4.9 | Move up / Move down | Order step row menu, and screen reader actions | tap | Not already first or last | Row moves one place; focus stays on it; announces the new position "2 of 3" | disabled at the ends | Custom actions on the row |
| X4.10 | Remove from merge | Order step row | tap (row menu) or swipe toward the start side | — | Row leaves the list; an undo prompt appears briefly | if this leaves one document, Merge disables with "Choose at least two" | Button, "Remove Title from merge" |
| X4.11 | Add more | Order step, below list | tap | — | Returns to the choose step with current choices | — | Button, "Add documents" |
| X4.12 | Title field | Order step | tap, type, keyboard enter | — | Pre-filled per XBB4.3; enter closes keyboard; invalid titles (empty, over 80 characters, mvp B10.4) show an error and disable Merge | — | Text field, "Title of the merged document" |
| X4.13 | Destination folder row | Order step | tap | — | Opens L9 (move to folder sheet) as a chooser; returns with the folder | default: folder of the first document in the order | Button, "Save in folder Bills" |
| X4.14 | Page total | Order footer | none | — | "m pages in total"; over the document limit it says the limit and that the merge cannot be made (TB3.5) | error state over limit | Text, announced when it changes |
| X4.15 | Merge | Order footer | tap | Two or more, total within limit, valid title | Runs with X2 progress; on success opens D1 of the new document and announces it; inputs unchanged (B6.2) | disabled with reason otherwise | Button, "Merge 3 documents" |
| X4.16 | Close | Top | tap | — | Leaves without changes; if choices were made, asks "Discard this merge?" | — | Button, "Close merge" |
| X4.17 | Platform back | System | hardware back, edge swipe | — | From order step to choose step; from choose step as close | — | — |
| X4.18 | Rotation | Device | rotate | — | Choices, order and title kept | — | — |
| X4.19 | Backgrounding | System | leave and return | — | Choices kept; a merge in progress continues as X2.15 | — | — |
| X4.21 | Page thumbnail | Row strip or result strip | tap | — | A full-size preview of that page opens over the picker; swipe left or right moves through that document's pages (or the merged result's pages from the result strip); pinch zooms; back or swipe down returns with choices unchanged | thumbnails show placeholders while rendering | image button, "Page 2 of Title, preview" |
| X4.22 | Row strip | Choose and order rows | swipe left or right | more pages than fit | Scrolls that row's thumbnails without moving the list | — | screen readers reach pages through "preview pages" on the row |
| X4.23 | Preview | Over the picker | tap "choose" in the preview | choose step, document not chosen | Chooses that document and returns | hidden when already chosen | button, "Choose Title" |
| X4.24 | Result strip | Order step, top | none | two or more chosen | Shows the merged page order with numbers; changes as X4.8 to X4.10 change the order | — | list, "Merged pages, m in total" |
| X4.20 | Low storage | — | none | — | Checked before writing; X2.9 | — | — |

Failures shown after Merge: a protected or damaged input is named and nothing is made (TB3.4); busy; storage full; an input deleted meanwhile is named.

States:
- Empty: no other documents exist: from D9 the entry is disabled with "There are no other documents to merge with"; the choose step shows the shared empty state if the filter matches nothing.
- One item: only one chosen: Next disabled.
- Many items: the list scrolls; the order step handles up to the number that fits the page limit.
- Loading: placeholder rows while documents load.
- Failed: as above.
- Offline: identical.
- Permission: none.
- Largest text: rows grow; page counts move under titles; footer wraps; drag handles stay at least 48 pixels.
- Dark theme: thumbnails keep real colours.
- Right-to-left: handles and swipe-to-remove mirror; order reads top to bottom regardless.
- Rotation, backgrounding, low storage: rows X4.18 to X4.20. Interrupted: as X2.

### X5. Split chooser

Purpose: make new documents from page ranges of one document (pdf-tools TW4, TB4).

Reached from: D9 "split"; E4 page grid with pages selected, "make a new document from these pages" (one range, new in book). Left by: confirm (back to the folder view L4 or L2 with the new documents highlighted), close, platform back.

Layout: a mode chooser (Type ranges, Pick pages, Every page alone); the input for the mode; a live result list ("3 documents: pages 1–2, 3–6, 7"); Split button.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| X5.1 | Mode: Type ranges | Top chooser | tap | — | Shows the ranges field | selected by default from D9 | Segmented item |
| X5.2 | Mode: Pick pages | Top chooser | tap | — | Shows the page grid with group colours and numbers | selected by default from E4 | Segmented item |
| X5.3 | Mode: Every page alone | Top chooser | tap | Two or more pages | Result list shows one document per page (new in book) | — | Segmented item |
| X5.4 | Ranges field | Body | tap, type | Type ranges mode | Parses as typed (TB4.1, `scan.pdf.parse_ranges`); the result list updates; an invalid entry is marked by its position ("the third entry, 9–12, goes past page 8") | error state; Split disabled while invalid | Text field, "Page ranges, for example 1-2, 3-6", keyboard with digits, comma and dash |
| X5.5 | Ranges field | Body | keyboard enter | — | Closes keyboard; focus to result list | — | — |
| X5.6 | Page thumbnail | Pick pages grid | tap | — | Adds the page to the current group or removes it; the badge shows the group number and a pattern, not colour alone | — | Checkbox, "Page 4, in group 2" |
| X5.7 | Page grid | Pick pages | drag across thumbnails | — | Adds every page passed to the current group | — | Alternative: tap each |
| X5.8 | New group | Pick pages, toolbar | tap | Current group not empty | Starts the next group | — | Button, "Start group 3" |
| X5.9 | Page thumbnail | Pick pages grid | double tap or pinch out | — | Opens a large preview of that page; back returns | — | Alternative: "Preview" in the thumbnail's actions |
| X5.10 | Result row | Result list | tap | — | Shows that result's pages in the grid; in Type mode, puts the cursor at that entry | — | Button, "Document 2, pages 3 to 6, 4 pages" |
| X5.11 | Keep original note | Above Split | none | — | Says the original stays as it is (TB principle 2) | — | Text |
| X5.12 | Split | Bottom | tap | At least one valid range | Runs with X2 progress; new documents appear in the source's folder titled per XBB5.3 | disabled while invalid or empty | Button, "Make 3 documents" |
| X5.13 | Close | Top | tap | — | Leaves; asks to discard if ranges or groups were made | — | Button |
| X5.14 | Platform back | System | hardware back, edge swipe | — | As close | — | — |
| X5.15 | Rotation | Device | rotate | — | Mode, text and groups kept; grid reflows | — | — |
| X5.16 | Backgrounding | System | leave and return | — | Kept | — | — |
| X5.17 | Low storage | — | none | — | Checked before writing; X2.9 | — | — |

States: empty: ranges field empty, result list says "Type ranges or pick pages". One item: one-page document: split is disabled in D9 with "A one-page document cannot be split". Many items: a 200-page grid scrolls; the field accepts long lists. Loading: thumbnails show placeholders. Failed: invalid range (inline), too many results (XBB5.5), busy, storage full, document gone. Offline: identical. Permission: none. Largest text: the mode chooser becomes a vertical list; result rows wrap; grid shows fewer columns. Dark theme: as X4. Right-to-left: grid fills from the start side; numbers in the ranges field are typed left to right inside the field. Rotation, backgrounding, low storage: X5.15 to X5.17. Interrupted: as X2.

### X6. Signature pad and saved signatures

Purpose: choose a saved signature or draw a new one (pdf-tools TW5.2, TB5).

Reached from: X7 "add signature", or D9 "sign" when no placement is open yet (opens X6 first, then X7). Left by: choosing or finishing a signature (goes to X7 with it), close, platform back.

Layout: two parts. Saved signatures: a list, newest first, each a picture of the signature on a paper-coloured tile, with a delete button; "Draw a new signature" at the top. Pad: a wide paper-coloured drawing area with a baseline, a colour choice of two inks (new in book), Undo stroke, Clear, a "Keep for next time" switch and Done. The pad prefers landscape on phones; when the device is upright it uses the full width and the user may rotate.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| X6.1 | Saved signature tile | Saved list | tap | — | Selects it and goes to X7 with it placed | — | Button, "Saved signature from 3 December" (date it was made; the picture has no text the reader can read) |
| X6.2 | Delete saved signature | Tile, end side | tap | — | Asks "Delete this saved signature? Documents already signed keep it." with Delete and Cancel (TB5.3) | — | Button, "Delete saved signature from 3 December" |
| X6.3 | Saved signature tile | Saved list | long press | — | Same choices as its menu: Use, Delete | — | Custom actions |
| X6.4 | Draw a new signature | Top of saved list | tap | — | Opens the pad | — | Button |
| X6.5 | Drawing area | Pad | drag (one finger or stylus) | — | Draws ink following the finger; stylus pressure changes width where available (TB5.1); palm touches while a stylus is drawing are ignored | — | Canvas, "Signature drawing area". Non-gesture alternative: X10 text stamp with the user's name (see Open questions 7) |
| X6.6 | Drawing area | Pad | two-finger touch | — | Ignored; no zoom on the pad, so a resting second finger does not draw | — | — |
| X6.7 | Ink choice | Pad toolbar | tap | — | Chooses dark or blue ink from design-system tokens; strokes already drawn change with it | dark by default | Radio buttons with names, "Dark ink", "Blue ink" |
| X6.8 | Undo stroke | Pad toolbar | tap | At least one stroke | Removes the last stroke | disabled when empty | Button, "Undo last stroke" |
| X6.9 | Clear | Pad toolbar | tap | At least one stroke | Removes all strokes; can be undone once by Undo stroke | disabled when empty | Button, "Clear drawing" |
| X6.10 | Keep for next time | Pad footer | tap | — | When on, Done also saves the signature (`scan.signature.save`); when off, it is used once and not kept (TB5.7) | on by default (Open questions 5) | Switch, "Save this signature for next time" |
| X6.11 | Done | Pad footer | tap | Not empty (TB5.2) | Crops to the strokes, makes the background clear, saves if X6.10 is on, goes to X7 | disabled with "Draw your signature first" when empty | Button, "Use signature" |
| X6.12 | Close | Top | tap | — | Leaves; with strokes on the pad, asks "Discard this drawing?" | — | Button |
| X6.13 | Platform back | System | hardware back, edge swipe | — | From pad to saved list (with the same discard question if strokes exist); from the list as close | — | — |
| X6.14 | Rotation | Device | rotate | — | Strokes are kept and scaled to the new pad shape without changing their proportions | — | — |
| X6.15 | Backgrounding | System | leave and return | — | Strokes kept in memory | — | — |
| X6.16 | Low storage | — | none | Saving a signature | Saving is refused with the storage message; the signature can still be used once | — | Dialog |
| X6.17 | Edge swipe from the screen edge while drawing | System | edge swipe | Drawing | The platform's back gesture is suppressed inside the drawing area where the platform allows, so a stroke near the edge is not taken as back; back stays available through X6.12 and X6.13 | — | — |

States: empty: no saved signatures: the list shows the shared empty state with one action, "Draw a signature", and the pad opens directly. One item: one tile. Many items: the list scrolls; there is a limit on saved signatures (XBB6.4). Loading: tiles show placeholders. Failed: empty drawing (Done disabled), storage full (X6.16), saved signature damaged (tile shows "Cannot show this signature" with Delete only). Offline: identical. Permission: none. Largest text: toolbar labels move under icons or into a menu; the pad keeps its drawing area at least half the screen height in landscape. Dark theme: the pad and tiles stay paper-coloured so the ink is seen as it will appear on the page; the frame around them follows the dark theme. Right-to-left: toolbar mirrors; the drawing is never mirrored. Rotation, backgrounding, low storage: X6.14 to X6.16. Interrupted: a call while drawing keeps the strokes.

### X7. Signature placement

Purpose: put one or more signatures (and stamps, X10) on pages, then make the signed document (pdf-tools TW5, TB5, TB11).

Reached from: X6 with a chosen signature; D9 "sign" when saved signatures exist (opens X6 list first). Left by: Finish (new document, D1), close, platform back.

Layout: the page in the middle, fit to the screen; a strip of page thumbnails at the bottom with a marker on pages that have placements; a toolbar with Add signature, Add text, Add date, Undo, and Finish. The selected placement shows a frame with corner handles, a rotation handle above it, and a small bar with Delete, Copy to other pages and More (nudges).

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| X7.1 | Placement | Page | tap | — | Selects it; frame and handles appear; light haptic | selected / not selected | Button, "Signature on page 2, near the bottom right, selected" |
| X7.2 | Placement | Page | drag | — | Moves with the finger; stops at the page edges so it stays inside (TB5.4); undoable | — | Alternative: X7.13 nudges |
| X7.3 | Corner handle | Selected frame | drag | — | Resizes keeping proportions (TW5.3), between the minimum and the page size (TB5.4) | — | Alternative: X7.13 bigger and smaller |
| X7.4 | Placement | Page | pinch | Selected, or both fingers on it | Resizes around its centre keeping proportions; same limits | — | As X7.3 |
| X7.5 | Placement | Page | two-finger rotate | Selected (new in book) | Turns it; it settles on upright and on each quarter turn when close, with a light haptic; the whole turned frame must stay inside the page, so it slides inward if needed | — | Alternative: X7.13 turn left and turn right |
| X7.6 | Rotation handle | Above selected frame | drag around | Selected (new in book) | Turns it as X7.5 | — | As X7.5 |
| X7.7 | Delete placement | Selected bar | tap | Selected | Removes it; undoable | — | Button, "Remove signature from page" |
| X7.8 | Copy to other pages | Selected bar | tap | Selected, document has more than one page (new in book) | Opens a page chooser (all, or chosen pages); places a copy at the same position and size on each chosen page | — | Button, "Copy to other pages" |
| X7.9 | Page | Empty area of page | tap | A placement selected | Deselects | — | — |
| X7.10 | Page | Empty area | double tap | — | Zooms in around the point; double tap again fits the page | — | Alternative: zoom buttons in More |
| X7.11 | Page | Empty area | pinch | Nothing selected | Zooms the page view (not the placement) | — | As X7.10 |
| X7.12 | Page | Empty area | swipe left or right | Not zoomed, nothing selected | Goes to the next or previous page | — | Alternative: thumbnail strip X7.14 |
| X7.13 | Nudge controls | More in selected bar; screen reader actions; keyboard arrows | tap, or arrow keys | Selected | Move up, down, start, end by a small step (larger with shift); bigger, smaller; turn by a quarter left or right; each announces the new position in words ("near the bottom right") (TW5.3) | — | Custom actions on the placement |
| X7.14 | Page thumbnail | Bottom strip | tap | — | Shows that page; marker shows pages with placements | current page highlighted with an outline, not colour alone | Button, "Page 3, 1 signature" |
| X7.15 | Add signature | Toolbar | tap | — | Opens X6; the chosen signature is placed in the middle of the visible page, selected | — | Button |
| X7.16 | Add text | Toolbar | tap | — | Opens X10 for a text stamp | — | Button |
| X7.17 | Add date | Toolbar | tap | — | Opens X10 with date chosen | — | Button |
| X7.18 | Undo | Toolbar | tap | Something changed | Undoes the last add, move, resize, turn, copy or delete | disabled when nothing to undo | Button, "Undo" |
| X7.19 | Finish | Toolbar | tap | At least one placement | Shows a short confirmation "Make a signed copy? The original stays as it is." with Make copy and Cancel; Make copy runs X2 progress and opens D1 of the new document (`scan.document.stamp`) | disabled with "Add a signature or text first" when none | Button, "Finish and make signed copy" |
| X7.20 | Close | Top | tap | — | With placements, asks "Discard your signatures on this document?"; otherwise leaves | — | Button |
| X7.21 | Platform back | System | hardware back, edge swipe | — | As close | — | — |
| X7.22 | Keyboard enter | Keyboard | keyboard enter | Placement focused | Selects it; with a placement selected, enter deselects | — | — |
| X7.23 | Rotation | Device | rotate | — | Page refits; placements keep their position relative to the page, not the screen | — | — |
| X7.24 | Backgrounding | System | leave and return | — | Placements kept in memory; if the system ended the app, they are lost and nothing was written (TB principle 4); see Open questions 9 | — | — |
| X7.25 | Low storage | — | none | — | Checked before Finish writes; X2.9 | — | — |

A certified-signature notice: when the source is an imported PDF that carries a certificate-based signature, X7 shows a notice that the signed copy will not keep that signature valid (XBB7.6).

States: empty: no placements: the first time X7 opens it shows a one-line hint "Drag to move, pinch to resize, turn with two fingers". One item: one-page document: the thumbnail strip is hidden. Many items: strip scrolls; up to the page limit; there is a limit on placements per document (XBB7.5). Loading: page shows a placeholder while rendering. Failed: out of page bounds cannot happen through touch (the app keeps it inside); busy; storage full; document gone; too many placements. Offline: identical. Permission: none. Largest text: toolbar labels collapse into icons with labels in a menu; hint text wraps. Dark theme: the page keeps its real colours; frames and handles use a high-contrast accent with an outline so they show on both white and dark pages. Right-to-left: toolbar and strip mirror; "start" and "end" nudges follow reading direction; the page is not mirrored. Rotation, backgrounding, low storage: X7.23 to X7.25. Interrupted: as backgrounding.

### X8. Redaction

Purpose: black out areas for good in a new document (pdf-tools TW6, TB9).

Reached from: D9 "black out parts" ; L5 for one document. Left by: Finish (new document, then the source offer), close, platform back.

Layout: as X7 (page, thumbnail strip, toolbar), with toolbar: Draw box, Tap words (when recognised or PDF text exists), Find words (new in book), Undo, Finish. Boxes show as solid black with a thin outline when selected.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| X8.1 | Page | Empty area | drag | Draw box mode (default) | Draws a box from the starting point to the finger; boxes below the minimum size are dropped with a short note (TB9.6) | — | Alternative: X8.10 "Add box in the middle" then nudge |
| X8.2 | Box | Page | tap | — | Selects it; handles appear | — | Button, "Black box 2 on page 1, selected" |
| X8.3 | Box | Page | drag | — | Moves inside the page | — | Alternative: nudges X8.10 |
| X8.4 | Box corner or side handle | Selected box | drag | — | Resizes freely (not proportionally) | — | Alternative: wider, narrower, taller, shorter in X8.10 |
| X8.5 | Delete box | Selected bar | tap | — | Removes it; undoable | — | Button |
| X8.6 | Word or line | Page | tap | Tap words mode; text with positions exists | Adds a box over the word; a second tap on a boxed word removes it; long press boxes the whole line | — | The text of the page is offered as a list of lines in which each line and word can be chosen |
| X8.7 | Find words | Toolbar | tap, type, keyboard enter | Text exists (new in book) | The user types words; every match on every page gets a box, and the count is shown ("7 places on 3 pages"); a notice asks the user to check each page because recognised text can miss words | — | Search field; result count announced |
| X8.8 | Page | Empty area | pinch, double tap | — | Zooms the page view for precise boxes | — | Zoom buttons in More |
| X8.9 | Page | Empty area | swipe left or right | Not zoomed, not drawing | Changes page; in Draw box mode a swipe that starts on the page draws instead, so page change uses the strip or two-finger swipe | — | Thumbnail strip |
| X8.10 | Nudge controls | More, screen reader actions, arrows | tap, arrow keys | Selected | Move, resize and "add box in the middle of the page" | — | Custom actions |
| X8.11 | Page thumbnail | Strip | tap | — | Goes to the page; marker shows the box count | — | Button, "Page 2, 3 black boxes" |
| X8.12 | Undo | Toolbar | tap | Something changed | Undoes the last change | — | Button |
| X8.13 | Finish | Toolbar | tap | At least one box (TB9.6) | Shows a confirmation: a new document will be made with the boxed parts removed for good; the original stays and still shows them. Make copy runs X2 progress | disabled with "Add at least one box" | Button |
| X8.14 | Source offer | After success | tap "Move original to Recently deleted" or "Keep original" | — | First moves the source to L10 (mvp B13); second leaves it (TW6.4, pdf-tools open question 2) | — | Dialog with two buttons |
| X8.15 | Close | Top | tap | — | With boxes, asks to discard | — | Button |
| X8.16 | Platform back | System | hardware back, edge swipe | — | As close | — | — |
| X8.17 | Rotation | Device | rotate | — | Boxes keep their place on the page | — | — |
| X8.18 | Backgrounding | System | leave and return | — | Boxes kept in memory; app switcher preview follows mvp B15.3 | — | — |
| X8.19 | Low storage | — | none | — | Checked before writing; X2.9 | — | — |

States: empty: no boxes; hint "Drag over what to hide". One item: one page, strip hidden. Many items: strip scrolls. Loading: page placeholder. Failed: busy, storage full, document gone, empty redaction (Finish disabled), Find words with no match ("No matches"). Offline: identical. Permission: none. Largest text: as X7. Dark theme: boxes are black on the page in every theme; selected boxes get a light outline so they are visible on dark paper. Right-to-left: as X7. Rotation, backgrounding, low storage: X8.17 to X8.19. Interrupted: as X7.

### X9. Watermark

Purpose: type a watermark for this PDF export (pdf-tools TB8).

Reached from: X1.23. Left by: Done (back to X1 with it set), Cancel, platform back.

Layout: a text field; a preview of the first page with the text drawn across it, partly transparent; Cancel and Done.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| X9.1 | Watermark text field | Top | tap, type | — | Preview updates as the user types; a counter shows characters left (XBB9.2) | error when over the limit | Text field, "Watermark text, for example who this copy is for" |
| X9.2 | Watermark text field | Top | keyboard enter | Not empty | Same as Done | — | — |
| X9.3 | Preview | Body | none, or swipe left and right | — | Shows the first page; swipe shows other pages | — | Image, "Preview of page 1 with the watermark" |
| X9.4 | Done | Bottom | tap | Not empty after trimming | Returns to X1 with the watermark set for this export only | disabled when empty | Button |
| X9.5 | Cancel | Bottom | tap | — | Returns without changes | — | Button |
| X9.6 | Platform back | System | hardware back, edge swipe | — | As Cancel | — | — |
| X9.7 | Rotation | Device | rotate | — | Text kept; preview refits | — | — |
| X9.8 | Backgrounding | System | leave and return | — | Text kept in memory | — | — |

States: empty: field empty, Done disabled, preview shows the page without a watermark. One or many items: preview swipes through pages. Loading: preview placeholder. Failed: too long (inline). Offline: identical. Permission: none. Largest text: field grows; preview shrinks but stays visible by scrolling. Dark theme: preview keeps the page's real colours. Right-to-left: right-to-left watermark text is drawn in its own direction on the page. Rotation and backgrounding: X9.7, X9.8. Low storage and interruption: nothing is written here.

### X10. Text and date stamps

Purpose: add a short text, a date or initials as a stamp (pdf-tools TW7, TB11).

Reached from: X7.16 or X7.17; D9 "add text or date" opens X7 with X10 on top. Left by: Place (returns to X7 with the stamp placed and selected), Cancel, platform back.

Layout: a sheet with a chooser (Text, Date, Initials), the input for the choice, a live preview of the stamp, and Place.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| X10.1 | Kind: Text | Chooser | tap | — | Shows a one-line text field | selected by default from X7.16 | Segmented item |
| X10.2 | Kind: Date | Chooser | tap | — | Shows today's date in the user's locale and a "Change date" button | selected by default from X7.17 | Segmented item |
| X10.3 | Kind: Initials | Chooser | tap | — | Shows a short field for initials; not remembered (Open questions 8) | — | Segmented item |
| X10.4 | Text field | Body | tap, type | Text or Initials | Preview updates; counter shows characters left of 100 (TB11.1) | error over the limit | Text field |
| X10.5 | Text field | Body | keyboard enter | Not empty | Same as Place | — | — |
| X10.6 | Change date | Body | tap | Date | Opens the platform date picker; the chosen date shows in the preview | — | Button, "Change date, 9 December 2026" |
| X10.7 | Place | Bottom | tap | Not empty | Returns to X7 with the stamp in the middle of the visible page, selected; size follows its box (TW7.3) | disabled when empty | Button, "Place on page" |
| X10.8 | Cancel | Bottom | tap | — | Returns to X7 without a stamp | — | Button |
| X10.9 | Platform back | System | hardware back, edge swipe | — | As Cancel | — | — |
| X10.10 | Rotation | Device | rotate | — | Kept | — | — |
| X10.11 | Backgrounding | System | leave and return | — | Kept; a date stamp keeps the date chosen when it was placed even across midnight (TB11.3) | — | — |

A placed stamp is then moved, resized, turned, copied and deleted exactly as a signature in X7 (X7.1 to X7.13). Tapping a placed text stamp twice (select, then tap again) reopens X10 to edit its text (new in book).

States: empty: field empty, Place disabled. One or many items: not applicable. Loading: none. Failed: too long. Offline: identical. Permission: none. Largest text: preview and field wrap; chooser becomes a list. Dark theme: preview shows the stamp on a paper-coloured tile, as it will be on the page. Right-to-left: text is set in its own direction; dates follow the locale. Rotation and backgrounding: X10.10, X10.11. Low storage and interruption: nothing is written here.

### X11. Print

Purpose: send the document to a printer through the system (pdf-tools TW8, TB10).

Reached from: X1.28 (with X1's page size, markings and watermark); D9 "print" (with defaults). Left by: the system print dialog closing.

Layout: X2's progress view while the print file is prepared ("Preparing page n of m"), then the system print dialog, which owns printer choice, copies, page range, paper and colour.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| X11.1 | Preparing progress | Sheet | none | — | As X2.1 and X2.2 | — | As X2 |
| X11.2 | Cancel | Sheet | tap | Preparing | Stops; the prepared file is removed | — | Button, "Cancel printing" |
| X11.3 | System print dialog | System | any | Prepared | The system shows printers it can reach; Brick Scan does nothing on the network itself (TB10.1) | — | System |
| X11.4 | System print dialog cancel | System | tap | — | Returns to where print was started; no error (TB10.3); the prepared file is removed (TB10.2) | — | — |
| X11.5 | Print sent | After dialog | none | The system reports the job was handed over | A short status "Sent to the printer"; the app's copy is removed | — | Status, announced |
| X11.6 | No print service | Message | tap "OK" | The device has no print service | Says printing is not available on this device and offers "Save as PDF" instead (goes to X1 with PDF chosen) | — | Dialog |
| X11.7 | Platform back | System | hardware back, edge swipe | Preparing | As cancel | — | — |
| X11.8 | Rotation, backgrounding | Device, system | rotate, leave and return | — | Preparing continues as X2.14 and X2.15; the system dialog keeps its own state | — | — |
| X11.9 | Low storage | — | none | — | X2.9 before preparing | — | — |

States: empty: not applicable. One item: one page. Many items: preparation counts pages. Loading: the progress. Failed: X11.6, storage full, document gone, busy. Offline: identical; printers on the local network may be listed by the system. Permission: none requested by Brick Scan. Largest text: as X2. Dark theme: the print file is never in dark colours; pages print as they are. Right-to-left: as X2. Rotation, backgrounding, low storage: X11.8, X11.9. Interrupted: a call during preparation as X2.16; during the system dialog, the system decides.

### X12. PDF import refusals

Purpose: tell the user which PDFs from outside the app could not be brought in and why (pdf-tools TW1.5, TB1; mvp B10). This is the PDF part of the import summary that C9 shows; images refused for their own reasons are covered in the capture chapter.

Reached from: the end of an import batch in C9; a PDF opened in Brick Scan from another app ("open with" or the system share sheet into Brick Scan), which goes through the same import. Left by: Done, platform back.

Layout: a summary sheet: a line "4 imported, 2 not imported"; a list of imported documents (tap to open); a list of refused files, each with its file name and one reason in plain words, and an icon that is not the only signal.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| X12.1 | Summary line | Top | none | — | Counts imported and not imported | — | Heading, announced on open |
| X12.2 | Imported row | List | tap | — | Opens D1 of that document | — | Button, "Open Title, 12 pages" |
| X12.3 | Refused row | List | tap | — | Expands to one more sentence on what the user can do (XBB12.2) | — | Button, "file name, not imported: it has a password" |
| X12.4 | Refused row | List | long press | — | Same as tap | — | — |
| X12.5 | Done | Bottom | tap | — | Closes; imported items are already saved (TW1.5) | — | Button |
| X12.6 | Platform back | System | hardware back, edge swipe | — | As Done | — | — |
| X12.7 | List | Body | swipe up or down | — | Scrolls | — | — |
| X12.8 | Rotation, backgrounding | Device, system | rotate, leave and return | — | Kept | — | — |

Reasons, one per file, each a typed failure (TB1.3, B10): not a PDF or image Brick Scan can read; damaged; has a password or is encrypted; larger than the size limit (200 MB, B10.3); more pages than the limit (500, B10.3); not enough storage; stopped because the import was cancelled (TW1.6). A file name longer than fits wraps; it is shown as received, and the app keeps no reference to its outside location (TB1.5).

States: empty: never shown with nothing to report. One item: a single refused PDF opened from another app shows the sheet with that one row and no imported list. Many items: lists scroll; refused files are listed first. Loading: shown only after the batch ends; while it runs, C9 shows progress. Failed: as the reasons above. Offline: identical. Permission: none for files; photo access belongs to C8. Largest text: rows wrap; reasons stay whole. Dark theme, right-to-left: as the shared rules; file names follow their own direction. Rotation and backgrounding: X12.8. Low storage: appears as a reason. Interrupted: the import itself follows TW1.6.

## 5. Workflows

### XW1. Share a document as PDF

1. On D1 the user taps share. X1 opens with PDF chosen and default options (X1.4, Defaults).
2. The user MAY change page size (X1.11), file size (X1.12, X1.13), text layer (X1.14), markings (X1.15), password (X1.21, X3), watermark (X1.23, X9) and file name (X1.9).
3. The user taps Share (X1.26). X2 shows progress. With a size target the step line says when it is trying smaller settings.
4. Branch: target not reachable: X2.8; the user accepts the smallest file or goes back.
5. Branch: storage full, busy, document gone, damaged page, protection unavailable: X2.9 to X2.13; nothing is written.
6. Branch: cancel (X2.3): back to X1, options kept.
7. The system share sheet opens (X2.5). When it closes, the app's copy is removed.

### XW2. Save images, text or Word

1. In X1 the user chooses Images (X1.5), Text (X1.6) or Word (X1.7).
2. Images: the user MAY choose pages (X1.16) and type (X1.19). Text and Word: when recognition is not finished, X1.25 offers to finish first or export what is ready.
3. The user taps Save to files (X1.27). X2 runs, then the system save dialog opens (X2.6). Images give one file per chosen page, named from the file name stem and the page number (XBB1.5).
4. Branches as XW1 steps 5 and 6. Cancelling the system dialog returns to X1 (X2.6).

### XW3. Merge

1. From L6 with documents selected, from L5 or D9, or from the D1 action bar, the user opens X4.
2. The user checks documents (X4.3), MAY open any page full size to check it (X4.21), taps Next (X4.7), orders them (X4.8, X4.9) while watching the result strip (X4.24), and MAY change title and folder (X4.12, X4.13).
3. Branch: total over the page limit: X4.14 disables Merge until the user removes documents.
4. The user taps Merge (X4.15). X2 progress; on success D1 of the new document opens.
5. Branch: a protected or damaged input: named, nothing made (TB3.4).

### XW4. Split

1. From D9, or from E4 with pages selected, the user opens X5.
2. The user types ranges (X5.4), picks groups (X5.6 to X5.8) or chooses every page alone (X5.3). The result list updates.
3. Branch: an invalid range is marked by position; Split stays disabled.
4. The user taps Split (X5.12). X2 progress; the new documents appear in the source's folder.

### XW5. Sign

1. From D9 the user chooses sign. With no saved signatures, X6 opens on the pad; otherwise on the saved list.
2. The user picks a saved signature (X6.1) or draws one (X6.5 to X6.11).
3. X7 opens with the signature in the middle of the current page, selected. The user moves (X7.2), resizes (X7.3, X7.4), turns (X7.5, X7.6), or uses nudges (X7.13).
4. The user MAY add more signatures (X7.15), text (X7.16) or a date (X7.17), on this or other pages (X7.14), or copy one to other pages (X7.8).
5. The user taps Finish (X7.19) and confirms. X2 progress; D1 of the signed copy opens. The source is unchanged.
6. Branch: closing with placements asks to discard (X7.20).

### XW6. Black out parts

1. From D9 the user opens X8.
2. The user draws boxes (X8.1), taps words (X8.6) or finds words (X8.7), on one or more pages.
3. The user taps Finish (X8.13) and confirms. X2 progress; D1 of the new document opens.
4. X8.14 offers to move the original to Recently deleted or keep it.

### XW7. Print

1. From D9 (defaults) or X1 (current options) the user chooses print.
2. X11 prepares the file with progress, then the system print dialog opens.
3. Branch: no print service (X11.6) offers saving as PDF instead.
4. Cancelling either step returns without an error.

### XW8. A PDF cannot be imported

1. The user imports files (C8) or opens a PDF in Brick Scan from another app.
2. Each file is checked (TB1). Refused PDFs appear in X12 with one reason each; the others are imported.
3. The user opens an imported one (X12.2) or closes the summary (X12.5).

## 6. Behaviours

### XBB1. Share and export sheet

1. X1 MUST open with the format and options of the Defaults table, except that the last format and page size chosen MAY be remembered as UI preferences (Open questions 1). Password, file size target and watermark MUST NOT be remembered (pdf-tools TW2.6).
2. X1 MUST show only the options that apply to the chosen format (the table in X1). Switching format and back MUST keep the choices made for the first format in this opening.
3. The default file name MUST be the document title with characters unsafe in file names replaced (pdf-tools TW2.5). It MUST NOT contain anything else from the document (no recognised text, no date unless the title holds it).
4. A file name typed by the user MUST be cleaned the same way, trimmed, and limited to the title length limit (mvp B10.4). An empty result MUST fall back to the default name, and the field says so.
5. Image export file names MUST be the name stem followed by the page number, padded so that files sort in page order.
6. A file size target MUST be a positive number. When the full-quality file is already at or under the target, the full-quality file MUST be used without loss.
7. Closing X1 MUST discard the password, watermark and target typed in that opening.
8. The text layer option MUST follow pdf-tools TW2.2 and TB2.3: available once recognition has finished; while it runs, the row says how many pages are done.
9. New in book: with several documents selected in L6, X1 MUST export one file per document with the same options, in one X2 run with a combined count, and hand all files to the system sheet together. Merge is offered as a separate action, not as an option here.
10. Share and Save MUST both be available on both platforms. Save MUST let the user pick the place through the system and MUST NOT write anywhere the user did not choose.
11. For an imported PDF document, the PDF export MUST copy page content as received with the document's edits (TB2.4); the file size target then re-encodes only images (TB6.5).

### XBB2. Export progress and result

1. X2 MUST report progress as finished pages out of the total (mvp B12.2); for Text and Word, recognition still needed is counted first as its own step.
2. Cancel MUST leave no file at any place, inside or outside the app (mvp B12.3, data-export acceptance 6 by analogy).
3. Only one export or tool runs on a document at a time; a second is refused as busy without starting (mvp B12.4).
4. The storage check MUST happen before writing, from an estimate of the result's size; running out of space mid-way MUST remove what was written and show the storage failure.
5. A size target that cannot be met MUST offer the smallest readable result with its size and let the user accept or cancel (pdf-tools TB6.3).
6. The file handed to the system MUST be prepared in encrypted storage and the app's own copy removed when the system sheet, save dialog or print dialog closes, or at next launch if the app was ended first (pdf-tools TB10.2, mvp B9.2). What the receiver keeps is outside the app's control, and the app does not claim otherwise.
7. A system sheet or dialog closed without sending or saving MUST NOT be shown as a failure.
8. The confirmation after saving MUST state the file's size.

### XBB3. Password

1. Done MUST stay disabled until both fields match and are not empty (TB7.1).
2. The password MUST be held in memory only, never written to storage, logs, preferences, file names or metadata (TB7.3).
3. The recovery warning MUST be shown before the password can be set (TB7.4).
4. If protection cannot be applied, export MUST fail and no unprotected file MUST be produced (TB7.5).
5. The password fields MUST hide characters by default and offer a show toggle.

### XBB4. Merge

1. The picker MUST list only documents not in Recently deleted, from every folder.
2. The order step MUST offer a non-drag way to reorder (X4.9).
3. The default title MUST be the first document's title followed by a word meaning "merged", worded through translations, within the title limit.
4. The page total MUST be shown before confirm and MUST block confirm over the document page limit (TB3.5).
5. Merge MUST follow TB3 and B6: inputs unchanged, sum of pages, chosen order, failure names a bad input.
6. New in book: recognised text of finished pages MUST be copied to the new document; pages whose recognition is unfinished are queued in the new document.
7. Owner feedback 2026-12-09: every row in both steps MUST show its pages as thumbnails, any page MUST open full size before the merge is confirmed (X4.21), and the order step MUST show the merged page order as it will be (X4.24).

### XBB5. Split

1. The result list MUST show how many documents and how many pages each, before anything is written (TW4.3).
2. Invalid ranges MUST be reported by position before writing (TB4.2).
3. Each new document's title MUST be the source title with its page range, worded through translations, within the title limit; an over-long title is shortened at the source title, never at the range.
4. New in book: "every page alone" MUST produce one document per page in page order.
5. The number of new documents from one split MUST NOT exceed the source's page count (Open questions 4).
6. New documents MUST land in the source's folder; recognised text of their pages MUST be copied.

### XBB6. Signature pad and saved signatures

1. TB5.1 to TB5.3 and TB5.7 apply.
2. New in book: the user MAY choose between two ink tokens; the stored drawing keeps the chosen ink.
3. Saved signatures MUST be stored encrypted (mvp B8.1) and listed newest first.
4. There MUST be a limit on the number of saved signatures; reaching it MUST refuse saving with a reason and still allow one-time use (Open questions 6 for the value).
5. The pad MUST ignore touches with two or more fingers.
6. The app MUST call the result a drawn signature and never a certified or digital signature (TB5.6, B8.3).

### XBB7. Placement

1. TB5.4, TB5.5, TB11.2 apply to every placement.
2. New in book: a placement MAY be turned to any angle; the whole turned box MUST stay inside the page; it settles on upright and quarter turns when close.
3. Every touch on a placement MUST have a non-gesture alternative (X7.13) that announces the result in words.
4. One Finish MUST give one new document with all placements (TW5.5, TW7.4); the source is unchanged.
5. There MUST be a limit on placements per document, refused with a reason when reached (Open questions 6).
6. When the source is an imported PDF that carries a certificate-based signature, the app MUST say before Finish that the copy will not keep that signature valid. The source keeps it.
7. Undo MUST cover add, move, resize, turn, copy and delete within the screen; it ends when the screen closes.

### XBB8. Redaction

1. TB9 applies in full.
2. The confirmation MUST say that a new document is made, that the hidden parts cannot be recovered from it, and that the original still shows them.
3. New in book: "find words" MUST box every match the stored text knows about, MUST show the count, and MUST tell the user to check the pages because recognition can miss or misread words.
4. Tap-to-box MUST use word positions when known, otherwise the whole line (as text RB6.1).
5. After success the app MUST offer, not perform, moving the source to Recently deleted (TW6.4).

### XBB9. Watermark

1. TB8 applies.
2. The watermark text MUST be at most 100 characters, as stamps (TB11.1) (new in book, Open questions 3).
3. The preview MUST show the watermark as it will be drawn.
4. The watermark MUST be drawn in a font bundled with the app, in the text's own direction.

### XBB10. Stamps

1. TB11 applies.
2. A date stamp MUST default to today in the user's locale; the user MAY choose another date. The text is fixed when placed.
3. New in book: a placed text stamp MAY be edited until Finish; its size and position are kept.

### XBB11. Print

1. TB10 applies.
2. Print from D9 MUST use the region's default paper size, include markings when present, and no watermark. Print from X1 MUST use X1's page size, markings and watermark.
3. A password and a file size target MUST NOT apply to printing.
4. A device with no print service MUST be told so and offered PDF export instead.

### XBB12. PDF import refusals

1. TB1 and B10 apply; each refused file has exactly one reason.
2. Each reason MUST add one sentence on what the user can do: for a password, open it in another app that knows the password and save an unprotected copy; for too large or too many pages, split it elsewhere first; for damaged, ask the sender for a new copy; for storage, free space and try again.
3. A refused file MUST leave storage unchanged; imported files of the same batch stay imported (TB1.4).
4. The report MUST NOT be needed to keep the imported documents (TW1.5).

## 7. Commands

Existing commands used as they are: `scan.pdf.export` (extended in pdf-tools section 6), `scan.page.export_images`, `scan.text.export_plain`, `scan.text.export_word`, `scan.pdf.merge`, `scan.pdf.split`, `scan.pdf.parse_ranges`, `scan.signature.save`, `scan.signature.list`, `scan.signature.delete`, `scan.signature.place` or `scan.document.stamp`, `scan.document.redact`, `scan.pdf.prepare_print`, `scan.import.batch`, `scan.pdf.import`, `scan.job.cancel`, `scan.text.status`, `scan.text.search`, `scan.trash` commands through `scan.document.delete`.

| Command | Status | Input | Output | Failures |
| --- | --- | --- | --- | --- |
| `scan.document.stamp` | extended | placements now carry a turn angle as well as page, position and size | new document | as before, plus too many placements |
| `scan.pdf.export` | extended | adds: include markings (retouch already implies it), file name | as before | as before, plus not found, busy, damaged page |
| `scan.export.batch` | new | documents, format, options | progress stream across documents, then files for hand-off | not found (naming the document), busy, storage full, cancelled |
| `scan.export.release` | new | hand-off file reference, or all | — | not found |
| `scan.text.find_boxes` | new | document, words | boxes per page where the words appear | not found, not recognised |
| `scan.pdf.split` | extended | adds the "every page alone" form, or the caller passes one range per page | new documents | as before, plus too many results |

`scan.export.release` removes the app's own hand-off copy (XBB2.6); `scan.data.export` and `scan.pdf.prepare_print` MAY use it too. No command fails with "needs unlock" (mvp B11).

## 8. Data (proposal, human-locked)

No new entity. Saved signatures use Signature (0006); the chosen ink is part of the stored drawing. Placement angles, redaction boxes, watermark texts, passwords and size targets are not stored; they live in memory until the tool finishes. A remembered last export format and page size, if the owner agrees (Open questions 1), are UI preferences. Hand-off files are Stored files (0002) removed after hand-off.

## 9. Defaults

| Setting | Default | Where the user changes it | Why |
| --- | --- | --- | --- |
| Export format | PDF | X1 format chooser | The most common need; pdf-tools TW2 |
| Page size | A4 or US Letter by device region | X1.11 | Owner decision 2026-12-09 (TW2.2) |
| File size | Full quality | X1.12 | Nothing lost unless the user asks |
| Searchable text layer | On when recognition has finished | X1.14 | pdf-tools TW2.2 |
| Include markings (1.1) | On | X1.15 | retouch XB4.1 |
| Image pages | All | X1.16 | pdf-tools TW2.3 |
| Image type | JPEG | X1.19 | Smaller for photos of paper; PNG one tap away |
| Word page pictures | Off | X1.20 | text RB8.2 |
| Password | Off, never remembered | X1.21, X3 | TB7.3 |
| Watermark | None, never remembered | X1.23, X9 | mvp principle 8, TB8.3 |
| File name | Document title, cleaned | X1.9 | TW2.5 |
| Merge order | Order chosen in the list | X4 order step | TW3.2 |
| Merge destination | First document's folder | X4.13 | Keeps related papers together |
| Split mode | Type ranges from D9; Pick pages from E4 | X5 chooser | Matches where the user came from |
| Ink | Dark | X6.7 | Readable on every look |
| Keep new signature | On | X6.10 | Signatures are reused; one-time use stays possible (TB5.7) |
| Date stamp | Today, user's locale | X10.6 | TW7.2 |
| Print paper | Region default from D9; X1's page size from X1 | System dialog | TW8.2 |
| After redaction | Keep original, with an offer to move it | X8.14 | TW6.4 |

## 10. Acceptance checks

1. pdf-tools acceptance 1 to 16 and text acceptance 10 and 11 hold through the screens in this chapter.
2. Opening X1, setting a password, closing X1 and opening it again shows no password, and the marker password is in no file or log.
3. A file name typed with characters unsafe in file names gives a saved file whose name has none of them and whose stem is otherwise the typed name.
4. An image export of chosen pages gives files whose count equals the chosen count and whose names sort in page order.
5. A size target larger than the full-quality file gives a file equal in page images to the full-quality export.
6. Cancelling X2 at any page leaves no file at the chosen place and no hand-off copy in app storage.
7. After the system share sheet closes, app storage holds no hand-off copy; after a forced stop during hand-off, the copy is gone after next launch.
8. Exporting three selected documents gives three files, each with its document's page count.
9. A merge whose total exceeds the page limit cannot be confirmed, and storage is unchanged.
10. Split "every page alone" on an n-page document gives n one-page documents in order, and the source is unchanged.
11. A signature turned to any angle near a page corner is wholly inside the page in the signed copy.
12. Copying a placement to all pages gives a copy in which every page differs from the source only inside the placement's box.
13. "Find words" on a document with a marker word on two pages boxes it on both, and after Finish no extractor finds the word in the new document.
14. Printing from D9 hands the system a file whose pages have the region's paper size and no watermark text.
15. A batch with one password-protected PDF shows exactly one refused row with the password reason, and every other file is imported.
16. Every screen in this chapter renders at text scale 2.0 without cutting off text that carries meaning, in light and dark themes and right to left.
17. Every action in X4, X7 and X8 that has a gesture can be done with the screen reader's custom actions alone.
18. Every workflow in this chapter completes with the network disabled.

## 11. Where Brick differs

1. No watermark, footer or app mark is ever added; a watermark exists only when the user types one.
2. Password protection, size targets, merge, split, signatures, stamps, redaction, Word export and printing are free, with no export count limit.
3. No cloud destinations, sharing links or accounts are built in; files go through the system share sheet or save dialog only, and the app keeps no copy afterwards.
4. Signatures are stored encrypted on the device only; they are never synced.
5. Redaction removes content for good in a new document and says so, instead of drawing boxes over content that stays underneath.
6. Passwords use AES-256 as ISO 32000-2 describes, and are never stored, not even as a convenience default.
7. Size reduction asks for a target size the user understands, instead of quality levels to guess between.
8. The app never calls a drawn signature a digital or certified one.

## 12. Open questions for the owner

1. Should X1 remember the last format and page size between exports (UI preference)? Proposed: yes for format and page size, never for password, target or watermark.
2. Should X1 offer a few ready size targets (for example for common mail limits) in addition to typing one? Proposed: no ready values until the owner picks them; typing is enough for 1.0.
3. Watermark length limit: proposed the same 100 characters as stamps (XBB9.2). And should watermarks apply to image export too? Proposed: PDF only, as TB8.
4. Split result limit: proposed no more new documents than source pages (XBB5.5).
5. Should "keep for next time" be on by default on the pad? Proposed: on, with one-time use still one tap away.
6. Limits on saved signatures and on placements per document: values needed (XBB6.4, XBB7.5).
7. A screen reader user cannot draw easily. Should the pad offer a typed signature (the user's name set in a bundled handwriting-style font, OFL licensed), or importing a signature picture from photos? Proposed: typed signature in 1.1; picture import not in 1.0.
8. Should initials be remembered for stamps? They are personal data and would need encrypted storage (a schema change). Proposed: not remembered in 1.0.
9. Placements and redaction boxes are lost if the system ends the app while X7 or X8 is open. Should they be kept as a draft in encrypted storage? Proposed: not in 1.0.
10. Selection mode share of several documents (XBB1.9, `scan.export.batch`): agree to one file per document, and no archive or zip?
11. Rotation of placements (XBB7.2) extends pdf-tools TW5.3, which says move and resize only. Agree?
12. Should PDF export also allow choosing pages (all or some), as images do? Proposed: no; split covers it and keeps X1 short.
13. When a password-protected export is shared, should X2 remind the user to send the password by another route? Proposed: yes, one line in X3 (as X3.1), not again after.

## 13. Sources

| Source | Used for | Date |
| --- | --- | --- |
| Public help centre pages, store listings and user guides of five mobile document scanner apps and two mobile PDF and markup tools (listed on the owner's audit page) | What a user expects of export options, password per export, size reduction, signatures with saved copies, redaction, merge and split | 2026-12-09 |
| Existing Brick Scan specs: `brick-scan-pdf-tools.md`, `brick-scan-text.md` RB8, `brick-scan-mvp.md`, `brick-scan-retouch.md` XB4, `brick-scan-data-export.md`, `brick-scan-book.md` | Decisions, limits, commands, defaults and shared rules | 2026-12-09 |
| ISO 32000-2 (PDF 2.0), public summaries of the standard security handler, annotations and page content | Password protection, redaction leaving nothing underneath, certificate signatures becoming invalid after change | 2026-12-09 |
| Apple Human Interface Guidelines and Material Design guidance on sheets, share and print, back navigation and gestures | Sheet behaviour, system share and print hand-off, edge swipe conflicts | 2026-12-09 |
| WCAG 2.2 | Non-gesture alternatives, target sizes, not relying on colour | 2026-12-09 |

No competitor application, binary, bundle, source code or screenshot was used.
