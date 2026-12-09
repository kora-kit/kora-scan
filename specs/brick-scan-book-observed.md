# Brick Scan spec book, observed addendum: capture, review, ID copies and selection — behavioural specification

Status: draft for owner review, 2026-12-09. Written with the `brick-clean-room-spec` skill by an observer session that read no Brick source code. Unlike the other chapters, this one comes from operating a widely used commercial scanner app as an ordinary user on the owner's phone (named only on the owner's audit page). The app was only tapped, swiped and screen-captured through adb. It was not unpacked, decompiled, instrumented or inspected, and no logcat, view-hierarchy or accessibility dump was taken. Captures stayed in the gitignored `plan/` folder, and every capture that showed personal data was deleted as soon as the notes were written. Wording, artwork, preset names, sizes and timings of that app are not reproduced; behaviour is described in our own words.

MUST, SHOULD and MAY are used as in RFC 2119. Behaviour ids in this chapter are OBB1 to OBB14. Inventory rows extend the screens of the other chapters: a row numbered C3.31 adds to C3 in `brick-scan-book-capture.md`. Rows and behaviours marked "gap" describe something no existing spec covers. Rows marked "differs" describe where the observed app behaves in a way Brick should not copy.

## 1. Scope

In scope: what the viewfinder offers before and during capture (flash states, capture size, look before capture, framing aids, the settings card), how automatic capture shows its progress and what the picture does when it is taken, the batch controls after the first page, the review screen before saving and its rename and naming template, the ID copy flow from choosing the kind of card to the composed page, page selection inside a document, the home list's selection mode and its bulk actions, and the share sheet's page picking.

Out of scope: sign, text recognition, translation, smart erase and the other camera modes the app offers beside scanning; cloud, accounts, sync, links and anything that needs the network (Brick has none, MVP principle 1); subscription and advert screens, which are recorded only as differences.

Not reachable in this session: pinch zoom and lens switching (adb sends one finger only, and the viewfinder showed no zoom-stop or lens buttons, so there was nothing to tap), the spirit level drawing (switched on, but it was not seen while the phone lay flat), orientation lock in use, and saving an ID copy (blocked by a subscription screen, section 9).

## 2. Principles

1. Offline, free and quiet: everything in this chapter works without the network and without a purchase, advert or upsell (MVP B11, capture principle 6).
2. Clean room: behaviour only. No preset names, default titles, suggestion phrases, resolutions or timings from the observed app are reused (suite rule 15).
3. Privacy: an ID copy never leaves the device unless the user shares it; the purpose watermark (OBB9) is the user's own text and is not stored as a preset unless the user saves it.
4. Accessible: every control in this chapter has a label, a non-gesture alternative and works at text scale 2.0, in both themes and right to left (book section 3).

## 3. Jobs

- OJ1. When a page is being taken automatically, I want to see the picture land in the stack, so that I know it was taken and how many I have.
- OJ2. When I start a scan, I want to set the light, the look and the picture size before I shoot, so that I do not fix every page afterwards.
- OJ3. When I copy an ID card, I want both sides on one sheet at true size, so that I can print or send one page that looks like a photocopy.
- OJ4. When I send a copy of my ID, I want to mark it with what it is for, so that it cannot be reused for something else.
- OJ5. When I name a scan, I want a naming pattern I choose, so that titles are useful without typing.
- OJ6. When I tidy my library, I want to tick documents straight from the list and act on all of them.
- OJ7. When I share a document, I want to choose which pages go, without editing the document.

## 4. Screens and controls

### C3. Viewfinder: additional rows

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| C3.31 | Light choice strip | under the top bar | tap the light button | device has a flash | gap. A strip drops under the top bar with four choices: flash only at the moment of capture, off, automatic, and light on all the time. The current one is highlighted by a filled shape and a check, not colour alone. Tapping a choice closes the strip and applies it at once (OBB2) | as C3.3 | radio group "Light" with four options |
| C3.32 | Look before capture | top bar, trailing | tap | none | gap. A grid of the looks from E3 drops over the top of the preview, each tile with its name; the selected tile has a frame and a check. The choice sets the look every following capture in this session is given, and is remembered as the default (same preference as C10.6). Tapping the button again or a tile closes the grid (OBB3) | the button shows the current look by its icon and its accessible value | button "Look for new pages", value is the look name |
| C3.33 | Picture size strip | top bar, trailing | tap | camera offers more than one still size | gap. A strip drops listing the still sizes the camera offers, largest first, each as a megapixel figure with its width by height, the current one highlighted, and an expander to show every size. The choice is remembered (OBB4) | the default is "largest" until the owner decides otherwise (open question 1) | radio group "Picture size" |
| C3.34 | Settings card | top bar, trailing | tap | none | A card slides over the preview with the capture switches (C10 rows, plus C10.11 to C10.13 below) and a link to the full settings page C10. Changes apply at once, the grid lines and the shutter ring change behind the card. differs: automatic capture MUST pause while the card or any strip is open (OBB1.6); the observed app kept firing behind it | — | dialog "Scanner settings", focus moves into it |
| C3.35 | Framing grid lines | preview | none | C10.4 on | lines dividing the preview in thirds appear at once when switched on and stay under the outline | — | not announced |
| C3.36 | Level mark | preview centre | none | C10.11 on, phone held over a flat page | gap. A mark shows how far the phone is from parallel to the page and turns into a "level" state when it is; it never blocks the shutter (OBB5) | hidden when the phone is upright (pointing at a wall) | live region "Phone level" when it becomes level |
| C3.37 | Status pill | centred over the outline | none | automatic capture on | a short pill in the middle of the outline says what the scanner needs: still looking, or hold still. It replaces the status band for these two states while an outline exists (refines CBB2 stage table) | — | live region, polite, on change only |
| C3.38 | Shutter ring fill | round the shutter | none | automatic capture on, page steady | the ring fills round the shutter while the page stays steady and empties if it moves (as CBB2). The ring's resting colour also shows whether automatic capture is on: neutral when on, accent when off (OBB1.3) | — | the switch value C3.15 is the alternative |
| C3.39 | Picture flies to the stack | preview to stack | none | a picture was taken | gap in detail. The straightened page, already cropped to its outline, appears where the page was in the preview, then shrinks and travels to Brick's page stack, the tray thumbnail at the bottom leading corner (C3.12; trailing in right-to-left), where the count rises by one. If no outline was found at the moment of capture, the whole picture makes the same journey instead. Reduced motion: the image fades into the stack without travelling (OBB6) | — | announcement "Picture taken, page N" (C3.10) |
| C3.40 | Page stack | bottom leading corner, the tray thumbnail C3.12 (the observed app had it trailing) | tap | at least one page | the newest page's thumbnail with a count badge and a small "edit" label; tapping opens the review screen E2 at the newest page (the tray C4 is reached from E2's page strip, OBB7) | hidden with no pages | button "Pages in this scan, N, open review" |
| C3.41 | Bottom bar after the first page | bottom | none | at least one page in a multi-page session | the mode chips and the single or multi-page switch hide; the bar becomes: discard all (leading), shutter, done (trailing, accent). The current mode's name stays as a label above the bar | — | — |
| C3.42 | Discard all | bottom bar, leading | tap | at least one page | a confirmation asks whether to throw away every page of this scan, with keep scanning (default focus) and discard N pages (destructive). Discard removes the session captures (`scan.capture.discard`) and the viewfinder returns to its empty state (OBB7.3) | — | button "Discard this scan" |
| C3.43 | Single or multi-page switch | above the mode chips | tap | no pages yet | gap. Two segments: one page (the picture goes straight to review E2 and the session ends) and several pages (the session continues, C3.41). Remembered as a preference (OBB7.1). This is separate from C3.16 one-document-per-capture | hidden once a page is taken | segmented control "Pages per scan" |
| C3.44 | Mode chips swipe | chip row | swipe left or right on the row | none | the row scrolls and the chip that comes to rest in the centre becomes the mode; the top bar shows only the controls that mode uses (as C3.17, C3.18) | — | chips are the alternative |

### C5. ID card guide: additional rows

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| C5.11 | Kind of card | chip row, before the guide starts | tap | first entry to ID mode in a session | gap. Chips for the kind of card: general card, identity card, driving licence, passport, bank card, other certificate. The kind sets the default title (OBB10), the frame shape (passport uses a booklet-page frame) and the example (C5.12). Remembered as the last used kind (OBB8) | identity card by default | radio group "Kind of card" |
| C5.12 | Output example | centre, over the dimmed preview | none | before start | gap. A small drawing of the result: an A4 sheet with the front above the back at true size. It changes with the kind and with the layout choice C5.17 | — | image, described as "Example: front above back on one A4 page" |
| C5.13 | Start | under the chips | tap | none | the example closes and the front step begins (C5.1, C5.2) | — | button "Start ID copy" |
| C5.14 | Back to kinds | bottom bar, leading | tap | front step, nothing taken | returns to C5.11 | — | button "Change kind of card" |
| C5.15 | Side taken | frame | none | a side was taken | a short busy mark in the frame while the side is straightened, then the step label changes from front to back. The front side SHOULD show as a small thumbnail beside the step indicator so the user sees it was kept (differs: the observed app gave no thumbnail) | — | announcement "Front kept. Turn the card over" |
| C5.16 | Import a side | bottom bar, trailing | tap | front step | the system photo picker opens for this side only; the picked picture is outlined as a card and used as that side | hidden on the back step in the observed app; Brick keeps it on both steps | button "Use a photo for this side" |
| C5.17 | Layout of the copy | ID result screen | tap | both sides or front only taken | gap. Choice: both sides on one page at true size (default), both sides on one page enlarged to fill the width, or each side as its own page. The page size follows the region (CB8.3) | — | radio group "Copy layout" |

### C13. ID copy result (new screen, gap)

Purpose: check the composed ID copy, fix a side, mark it, and save. Reached after the back is taken or skipped (C5.3, C5.5). Left by saving (D1 opens) or by discarding.

Layout: top bar with back, the title (kind of card and date, OBB10) with a rename pencil, and a help button. A one-line hint that tapping a side lets you turn or retake it. The composed page fills the middle, white, with both sides at true size and a page chip. A compare button. A bottom bar: adjust sides, look, purpose watermark, save (accent).

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| C13.1 | Side on the page | page | tap | none | the side editor C13.6 opens at that side | — | button "Front side" / "Back side" |
| C13.2 | Compare | over the page, trailing | press and hold | look applied | the page shows without its look while held (as OBB11) | — | toggle button "Show without look" |
| C13.3 | Look | bottom bar | tap | none | E3 opens for the composed page | — | button |
| C13.4 | Purpose watermark | bottom bar | tap | none | C13.10 opens | shows a mark when a watermark is set | button "Add purpose", value is the text |
| C13.5 | Save | bottom bar, trailing | tap | none | the ID copy is saved as a new document (`scan.page.compose_id_card` then `scan.document.create`), D1 opens; no purchase or advert step (differs) | disabled while a side is still being straightened | button "Save ID copy" |
| C13.6 | Side editor | full screen | none | from C13.1 | a horizontal pager of the two raw sides with a "k of 2" pill; each shows its outline with handles as E1 | — | — |
| C13.7 | Side editor bar | bottom | tap | side editor open | retake this side (C5 at that step), turn left, turn right, detected outline, whole picture, confirm | — | buttons |
| C13.8 | Rename | top bar | tap | none | the rename sheet D3 (and OBB12 pattern link) | — | button "Rename" |
| C13.9 | Back | top bar / system | tap / back | nothing saved | confirmation: keep editing (default focus) or discard this ID copy; discarding returns to C5 front step with the same kind | — | — |
| C13.10 | Purpose watermark sheet | bottom sheet over keyboard | type, tap | none | gap. A field for the purpose text, empty with a hint, a clear button, and suggestion chips written by us (for example "copy for <who>", "only for <purpose>", "not valid as original") that fill the field; cancel and add. Added text is drawn as repeated diagonal light lines across the whole page, over both sides, so it cannot be cropped away (OBB9) | add disabled while the field is empty | text field "Purpose of this copy", chips as buttons |
| C13.11 | Rotation, backgrounding | device | rotate / leave | none | the composed page and any watermark text are kept | — | — |

### E2. Review studio: additional rows

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| E2.31 | Page pager | middle | swipe left or right | two or more pages | one page at a time, fitted, with the neighbouring pages peeking at both edges; a "k of N" pill with previous and next arrows sits under the page | arrows disabled at the ends | pager, "Page k of N" |
| E2.32 | Delete on page | page corner, leading | tap | none | the page leaves the session with an undo bar (as C4.7) | — | button "Remove page k" |
| E2.33 | Add tile | after the last page | tap | under the page limit | returns to the viewfinder to add pages to this session (as E2 add) | — | button "Add pages" |
| E2.34 | Compare | under the page, trailing | press and hold | a look other than the original | gap. While held, the page shows the original capture without its look; on release the look returns. A tap toggles for users who cannot hold (OBB11) | — | toggle button "Show without look" |
| E2.35 | Look strip | above the tool bar | tap a tile | none | the looks of E3 shown as small previews rendered from the current page; tapping one applies it to the current page at once | — | radio group |
| E2.36 | Use for every page | above the look strip | tap | two or more pages | a check that applies the chosen look to every page of the session (E3 "use this look for every page" brought onto E2) | hidden with one page | checkbox "Use this look for every page" |
| E2.37 | Tool bar | bottom, scrolls | tap | none | retake, turn left, adjust corners, copy text, sign, page grid; save stays fixed at the trailing end, outside the scrolling part | — | toolbar |
| E2.38 | Title | top bar | tap the pencil | none | the rename sheet opens over the keyboard with the whole title selected, a clear button, cancel and save, and a link to naming patterns (OBB12) | — | button "Rename", value is the title |
| E2.39 | Save details | above the save button, or a sheet from save | tap | none | gap, owner request 2026-12-09. Before anything is stored, done in C3 always lands here, and the user can change the file name (E2.38) and the format the document is kept and shared as by default: PDF with all pages, PDF with each picture as a page (ID copies: each side its own page, C5.17), or pictures. Save stores the document and opens D1 | PDF by default | button "Save options", value is name and format |

### D1. Document view: additional rows

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| D1.31 | Suggested action | action bar, last slot | tap | the pages look like an ID card | gap. The last action becomes "move to ID cards" (a folder chosen by the user once), and goes back to its usual action otherwise (OBB13) | — | button |
| D1.32 | Page selection | page grid E4 | long press a page | none | selection mode with "N selected" and select all; a hint that holding and dragging reorders; selected pages have an accent frame, a check and their number in a filled chip | — | as E4 |
| D1.33 | Page selection bar | bottom | tap | one or more pages selected | gap for the last three: share, save pictures to the phone's photos, copy or move pages to another document, delete. Copy or move opens a document picker that shows pages (book section 6.4) | — | buttons with counts |

### L2 and L6. Home list selection: additional rows

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| L2.31 | Row check box | every row, trailing | tap | none | gap. Selection mode L6 starts with that row already selected, in one tap; the search field, shortcuts and bottom navigation slide away and the list keeps its scroll position (OBB14) | unchecked square on every row in normal mode | checkbox "Select <title>" |
| L6.14 | Selected row | list | none | selected | the row is tinted and its check box filled; colour is not the only sign | — | — |
| L6.15 | Rename in bar | bottom bar | tap | exactly one selected | gap. Rename sits in the bar while one document is selected; with two or more selected its place shows merge (L6.8 rules still apply: merge is listed with its reason when unavailable) | — | button |
| L6.16 | More | bottom bar, trailing | tap | one or more selected | gap. A sheet with two groups: save page pictures to the phone's photos, print; add a shortcut to the home screen (one selected), tags (1.1), lock this document, hide from recents | items unavailable for the selection listed with their reason | menu |
| L6.17 | Select all label | top bar | tap | all selected | changes to "select none"; the count includes every document under the current pill, not only those on screen | — | — |

### X1. Share sheet: additional rows

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| X1.31 | Title | top of sheet | tap the pencil | none | rename before sharing; the shared file takes the new title | — | button "Rename" |
| X1.32 | Page strip | under the title | tap a page | two or more pages | gap. Every page is shown with a check; unticking leaves it out of this share only; a count and select all or none sit above the strip | sharing disabled with zero pages ticked | checkbox per page "Page k" |
| X1.33 | Share as | list | tap | none | PDF, pictures, or text; each format goes to the system share sheet. No paid formats and no watermark row (differs) | — | buttons |

### C10. Capture settings: additional rows

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| C10.11 | Level mark | list | tap | device has a motion sensor | gap. Shows C3.36 | off by default | switch |
| C10.12 | Keep the screen upright | list | tap | phone | gap. Three choices: follow the phone, keep portrait, keep landscape; applies to the viewfinder only | follow the phone by default | radio group |
| C10.13 | Open into the camera | list | tap | none | gap. Launching the app opens C3 straight away; closing C3 shows L2 | off by default | switch |
| C10.14 | Also keep a copy in Photos | list | tap | none | gap. Each saved scan also writes its page pictures to the phone's photo library; asks for photo permission the first time it is switched on, with a plain explanation (suite rule 55) and a note that those copies are not encrypted | off by default | switch |
| C10.15 | Focus again before each picture | list | tap | none | gap. The camera refocuses before every picture, slower but sharper | off by default | switch |
| C10.16 | Adjust corners after each picture | list | tap | multi-page session | as editing decision 1: E1 opens after each capture | off by default | switch |

## 5. Workflows

### OW1. Several pages, hands free, watching them land

1. Viewfinder C3 with several pages (C3.43) and automatic capture on (C3.15). The ring is in its neutral resting colour (C3.38).
2. The outline finds the page; the pill says still looking, then hold still (C3.37). The ring fills.
3. The picture is taken: sound and haptic where allowed, the straightened page appears where the page was and flies to the stack, count +1 (C3.39). The bottom bar changes to discard all, shutter, done (C3.41).
4. Automatic capture waits for the page to change (CB6.3, OBB1.4) before it fires again.
5. Tapping the stack opens review E2 (C3.40); done saves through E2.

Branch: no outline at the moment of capture, the whole picture flies to the stack and the page is marked for corner adjustment in E2. Branch: discard all (C3.42).

### OW2. Copy an ID card on one sheet

1. ID mode chip. First time in the session: kind chips and the output example (C5.11, C5.12); start (C5.13).
2. Front in the card frame, by shutter or automatically (C5.3, C5.4). Busy mark, front kept (C5.15). Back the same way, or skip.
3. C13 opens with both sides on one page at true size. Tap a side to fix it (C13.6). Choose layout (C5.17), look (C13.3), purpose watermark (C13.10).
4. Save (C13.5): one document, titled from the kind and the date (OBB10), D1 opens.

### OW3. Name scans by a pattern

1. In E2 or C13, the rename sheet (E2.38) links to naming patterns.
2. The pattern editor (OBB12) shows the pattern as text with date and time parts as chips; tapping an unused part appends it; a live sample shows the resulting title.
3. Saving the pattern applies it to new scans; existing titles do not change.

### OW4. Tick several documents and act on them

1. On L2, tap the check box of a row (L2.31). Selection mode starts with it selected.
2. Tick more rows, or select all (L6.3, L6.17).
3. Bottom bar: share, move, rename (one) or merge (two or more), delete, more (L6.15, L6.16). Each action ends selection when it finishes.

## 6. Behaviours

### OBB1. Automatic capture feedback (refines CBB1, CBB2)

1. MUST show its state by both the shutter ring and the pill: neutral ring at rest when automatic capture is on, accent ring when it is off, filling ring while steady.
2. MUST show the "still looking" and "hold still" states as text in the middle of the outline, short enough to fit one line at the default text size and wrapping at larger sizes.
3. MUST NOT rely on the ring colour alone: the switch C3.15 and its value are always reachable.
4. MUST NOT fire twice on the same unchanged page. differs: the observed app kept adding copies of one card left under the camera until stopped by hand. After a picture, automatic capture waits until the outline is lost or the content inside it changes (CB6.3), and SHOULD say so in the pill ("next page").
5. SHOULD stop and say so when it has fired many times in a row without the user touching anything, offering to keep going.
6. MUST pause while any sheet, strip, card or dialog is over the viewfinder, and resume when it closes.

### OBB2. Light choices (refines CBB8)

1. The light offers four states: flash only when a picture is taken, off, automatic, and light on all the time. Automatic decides per picture from the scene.
2. The choice is remembered between scans. The light turns off when C3 closes or the app goes to the background (CB4.1).

### OBB3. Look before capture

1. The look chosen in C3.32 is applied to every following capture of the session and becomes the default for new scans.
2. Changing it never re-renders pages already taken; E2 offers "use for every page" for that (E2.36).

### OBB4. Picture size

1. The user can choose among the still sizes the camera offers. Brick's default is the largest size within the B10 limits (capture spec 76) until the owner decides otherwise.
2. A size above the B10 limits is not offered.

### OBB5. Level mark

1. When on, the level mark reflects the phone's tilt against a flat page in real time and is hidden when the phone points at a wall.
2. It is a hint only: it never blocks the shutter or automatic capture.

### OBB6. Picture travels to the stack

1. Each picture taken MUST be shown landing in the page stack: the straightened page from where it was in the view to the stack, or the whole picture when no outline was found.
2. The count rises when the image arrives, not before.
3. With reduced motion on, the image fades into the stack without travelling.
4. The animation never delays the next capture.

### OBB7. Single page and several pages

1. One page: the first picture goes straight to E2 and the session ends after saving or leaving. Several pages: the session continues until done.
2. Leaving E2 with an unsaved single page asks: keep editing or leave without saving (E10 session variant).
3. Discard all (C3.42) states how many pages will be removed and cannot be undone.

### OBB8. ID copy kinds

1. Kinds: general card, identity card, driving licence, passport, bank card, other certificate. All except passport use the ID-1 card frame; passport uses a booklet-page frame.
2. The last used kind is remembered.

### OBB9. Purpose watermark on ID copies

1. The user MAY add a text saying what the copy is for. It is drawn as repeated diagonal lines across the whole page, light enough to read the card through, so that cropping one side does not remove it.
2. Nothing is added unless the user adds it (export principle 4). Suggestions are our own words and only fill the field.
3. The text is stored with the document as a page marking (retouch markings), so it can be changed or removed later; it is burned into exported files.

### OBB10. Default titles

1. A new scan's default title is the date and time in the user's locale; an ID copy's is the kind of card followed by the date. Brick MUST NOT put an app or product name in a default title.

### OBB11. Compare with the original

1. Wherever a look is shown (E2, C13), pressing and holding shows the original capture; releasing returns. A tap toggles for users who cannot hold, and screen readers get a toggle.

### OBB12. Naming patterns (title templates)

1. A pattern is free text with parts for day, month, year, hour, minute, second and, from 1.1, tag. Parts are shown as chips; separators are typed text.
2. A live sample shows the resulting title for now. Save applies the pattern to new scans only.
3. An empty pattern falls back to OBB10.

### OBB13. Suggested move for ID cards

1. When a saved document's pages look like an ID card (the ID-1 shape), D1's last action slot MAY suggest moving it to the folder the user chose for ID cards. It never moves anything by itself.

### OBB14. One-tap selection on the home list

1. Every row shows a check box at the trailing edge. Tapping it starts selection with that row selected; long press keeps working (L6.5).
2. Opening or sharing a document MUST NOT reorder the list unless the list is sorted by last opened. differs: in the observed app merely opening the share sheet moved the document to the top of recents.

### OBB15. Owner-reported BrickScan problems, 2026-12-09

The owner tried the current BrickScan build with a card in document mode and reported:

1. MUST: document mode outlines any page-like rectangle, including an ID-1 card on a busy background, not only A4-sized pages. Today the outline appears only in ID card mode. The card guide changes framing and output, never whether a card can be found.
2. MUST: automatic capture must not loop on an unchanged page (OBB1.4); the owner saw it keep firing.
3. MUST: each automatic or manual capture shows the picture travelling into the tray (OBB6).
4. MUST: done never saves straight away; it opens the review studio E2 with name and format (E2.39).
5. MUST: an ID copy can be saved as one sheet with both sides or as a PDF with each side as its own page (C5.17).
6. MUST: the home list offers selection with bulk actions from each row (L2.31, L6.14 to L6.17).

## 7. Commands

No new commands are needed for the capture rows; they are UI preferences or use `scan.capture.*` from `brick-scan-capture.md`. Proposed additions:

| Command | Input | Output | Errors |
|---|---|---|---|
| `scan.page.compose_id_card` (exists in capture CB8, extended with a layout) | front page id, optional back page id, layout (one page true size, one page fitted, separate pages), page size | composed page ids | `capture.not_found`, `idcard.side_missing`, `storage.full` |
| `scan.marking.add_purpose` | page ids, text | marking id | `marking.text_empty`, `marking.text_too_long` |
| `scan.title.pattern_set` | pattern parts | stored pattern | `title.pattern_invalid` |
| `scan.title.pattern_preview` | pattern parts, time | title text | `title.pattern_invalid` |
| `scan.page.copy_to` / `scan.page.move_to` | page ids, target document id, position | new page ids | `document.not_found`, `document.page_limit`, `storage.full` |
| `scan.document.hide_from_recents` | document ids | count | `document.not_found` |

## 8. Data

Proposal, human-locked; nothing here changes a committed migration.

- Title pattern: one per app, ordered parts (kind: text, day, month, year, hour, minute, second, tag; text value for text parts), updated time.
- Purpose watermark: a page marking of kind "purpose" with its text, stored like other markings (retouch spec).
- Hidden from recents: a flag on the document, never a delete.
- UI preferences only (not database): light choice, look for new scans, picture size, single or several pages, level mark, upright lock, open into camera, keep a copy in Photos, refocus, last ID kind.

## 9. Where Brick differs

1. No advert after saving and no subscription screen when saving an ID copy; the observed app showed a full-screen advert after a save and a trial offer before an ID copy could be saved.
2. No brand watermark on shared pages and no paid share formats.
3. Automatic capture does not take duplicates of an unchanged page and pauses under sheets (OBB1.4 to OBB1.6).
4. Default titles never contain a product name (OBB10).
5. Opening a document does not reorder the list (OBB14.2).
6. The front of an ID card is shown as kept before the back is taken (C5.15).
7. Merge is listed with its reason when fewer than two documents are selected, rather than appearing and disappearing (book section 6.5).
8. A copy kept in Photos is off by default and warned as unencrypted (C10.14).

## 10. Acceptance checks

1. Leaving the same page under the camera with automatic capture on for a long time adds exactly one page.
2. Opening the settings card while a page is steady adds no page until the card closes.
3. With reduced motion on, taking a picture adds one page and shows no travelling image.
4. A composed ID copy in the true-size layout has each side's width, measured on the page, equal to the ID-1 width at the page's scale, within tolerance.
5. A purpose watermark is present in every region of an exported ID copy page larger than one card side.
6. A title pattern of day, month and year gives the same title as the locale's date for the same moment, and changing the pattern leaves earlier titles unchanged.
7. Unticking a page in the share sheet gives an exported file with one page fewer and the document unchanged.
8. Tapping a row's check box on the home list gives selection mode with a count of one.
9. Opening a document and coming back leaves the list order unchanged when sorted by name or by date created.

## 11. Open questions for the owner

1. Picture size: keep "always the largest within limits" (capture spec) and hide the size choice, or offer the choice (C3.33)? Recommendation: offer it, default largest.
2. Should the level mark and upright lock be in 1.0 or 1.1? Recommendation: 1.1.
3. ID copy layouts: is "each side its own page" wanted alongside one-page layouts? Recommendation: yes, it is small.
4. Purpose watermark in 1.0 with ID copies, or 1.1 with export watermark (export decision 3)? Recommendation: 1.0 for ID copies only.
5. "Also keep a copy in Photos": allow it at all, given the unencrypted copy? Recommendation: allow, off by default, with the warning.
6. Naming patterns move from "after 1.0" to 1.0? Recommendation: 1.0, without the tag part.
7. Should the page stack in the viewfinder open review E2 (observed) or the tray C4 (book)? Recommendation: E2, with the tray as E2's strip.

## 12. Sources

| Source | Used for | Date |
|---|---|---|
| Observed on the owner's OnePlus CPH2747 (Android), a widely used commercial scanner app at the version installed that day, operated as a user through adb taps and screen captures, with the owner's own card as input; app named on the owner's audit page | Every row and behaviour in this chapter | 2026-12-09 |
| Existing Brick Scan spec book and feature specs in `specs/` | Ids, limits, decisions referred to | 2026-12-09 |
| ISO/IEC 7810 (ID-1 card size) | ID copy true-size layout | 2026-12-09 |
