# Brick Scan spec book, area C: capture and import — behavioural specification

Status: draft for owner review. One chapter of the Brick Scan spec book (screens C1 to C12). It builds on `brick-scan-capture.md` (CW1 to CW3, CB1 to CB9), `brick-scan-photo-finder.md` (FW1, FW2, FB1 to FB3), `brick-scan-pdf-tools.md` (TW1, TB1) and `brick-scan-mvp.md` (W1, W2, B1, B10, B12, B14, B16). Where this chapter and those specs disagree, those specs win until the owner decides otherwise (decisions in section 12). Written with the `brick-clean-room-spec` skill. Behaviour only: no code, no algorithm taken from another implementation, and no wording, artwork, preset or feature name from another product. No competitor app was operated, unpacked or inspected; only public help pages, store listings and reviews were read, as a user would.

MUST, SHOULD and MAY are used as in RFC 2119. Behaviour ids in this chapter are CBB1 to CBB16. Proposals that no earlier spec contains are marked "new in book".

## 1. Scope

In scope: every screen a user passes through to get paper or existing pictures into Brick Scan. The camera permission explainer and the denied state; the viewfinder with its live outline, automatic capture and the feedback while the page is held steady; tap to focus, pinch to zoom, the volume keys, the torch; haptics and sound; the session modes (all captures into one document, or each capture its own document); the session tray; the ID card, facing-pages and business card guides; QR code results; the import source sheet for photos and files, import progress and refusals; capture settings; and the entry to the photo finder.

Out of scope here, and owned by other chapters: the corner editor (E1), the review studio after capture (E2), looks (E3), page grid and reorder (E4), splitting facing pages as an edit (E8, page-editing PB6), the business card to contact file screen (D8, text RB9), import of PDFs once stored (D1), and the home screen's scan and import entries (L2). Out of scope for the product, unchanged: accounts, cloud, network, translation, handwriting, non-Latin scripts.

## 2. Principles

1. Offline. Every screen in this chapter behaves the same with the network off and never shows a network error. No capture, preview frame, code content or photo leaves the device (MVP principles 1 and 2).
2. Privacy. The camera runs only while the viewfinder is visible (capture spec principle 1). Captures exist in readable form only for the moment it takes to hand them to the engine (capture spec principle 2, MVP B9.2). Library access is asked only for the photo finder; ordinary photo import uses the system picker, which needs no library permission where the platform offers one.
3. Nothing lost. A page taken is stored encrypted at once and stays until the user decides (capture spec principle 3, CW3).
4. No dead end. Denied camera, no camera, a camera in use elsewhere and low storage all leave a working path to import (capture spec principle 4).
5. Accessible. Every control has a label, the outline and automatic capture states are announced when they change, every gesture has a button or adjustable-action alternative, the screens work at text scale 2.0, in light and dark themes and right to left.
6. Free and quiet. No account, advert, upsell, watermark, scan counter or locked mode on any capture or import screen (MVP B11).
7. Clean room. Behaviour is described in our own words; rival numbers seen in public material are not used (section 11 and the gitignored audit).

## 3. Jobs

- CJ1. When I point the phone at a page, I want it to take the picture by itself once the page is steady, so that I can keep both hands on the paper.
- CJ2. When the phone is waiting for me to hold still, I want to see and feel how close it is to taking the picture, so that I know whether to keep still or adjust.
- CJ3. When the page is small, dim or out of focus, I want to zoom, focus on it and turn on the light, so that the text comes out sharp.
- CJ4. When I scan a stack, I want every page to land in one document in order, or each sheet as its own document, as I choose.
- CJ5. When I see a bad page in the tray, I want to retake or remove it without losing the others.
- CJ6. When the paper is an ID card, a book or a business card, I want a guide that fits it.
- CJ7. When the picture already exists in my photos or files, I want to bring it in and have it treated like a scan.
- CJ8. When some files cannot be imported, I want to know which and why, while the rest come in.
- CJ9. When I cannot or will not use the camera, I still want to get my paper into the app.

## 4. Screens and controls

Inventory columns follow the clean-room skill. Rows are numbered per screen (C3.1, C3.2 …). "Platform back" means the Android back button or gesture, and the iOS edge swipe where the screen is pushed.

### C1. Camera permission explainer

Purpose: say why the camera is needed before the system asks (CB1.2). Reached when the user starts a scan (L2 scan button, folder view, quick action B16) and the camera permission has never been asked. Left to the system request, to C8, or back to where the scan started.

Layout: a full-screen sheet in the app theme. A plain illustration of a phone over a sheet of paper (our own artwork), a heading, two or three short lines (pictures stay on this device and are never uploaded; the camera is used only while scanning; you can import instead), a primary button to continue and a secondary button to import instead. A close control at the top.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| C1.1 | Continue to camera | bottom, primary | tap | permission never asked | system permission request appears; on grant the viewfinder C3 opens; on denial C2 opens | enabled | button, "Allow camera" |
| C1.2 | Import instead | bottom, secondary | tap | none | C8 opens; the permission is not asked | enabled | button, "Import pictures or files instead" |
| C1.3 | Close | top corner | tap | none | sheet closes, user is back where the scan started; nothing asked | enabled | button, "Close" |
| C1.4 | Platform back | system | hardware back / edge swipe | none | as C1.3 | enabled | system |
| C1.5 | Explanation text | middle | none | none | static | — | heading then body text, read in order |
| C1.6 | Rotation | screen | rotate device | none | layout reflows; nothing asked again | — | — |
| C1.7 | Backgrounding | app | leave and return | system request not yet shown | explainer is shown again as it was | — | focus returns to the heading |
| C1.8 | Interrupted request | system dialog | leave app during system request | request shown | on return, the platform's answer decides: granted opens C3, denied opens C2, no answer leaves C1 | — | — |

States: first use is the only time C1 appears. One or many items: not applicable. Loading: none. Failed: if the system request cannot be shown (restricted by device policy), C2 opens with the restricted wording. Offline: identical, no network message. Largest text: the body wraps and the sheet scrolls; both buttons stay full width below the text and are never truncated. Dark theme: follows the app theme. Right to left: text and the close control mirror; the illustration is not mirrored. Low storage: not checked here.

### C2. Camera permission denied

Purpose: keep the user moving when the camera is off for the app (CW1.4, CB1.3) or the device has no usable camera (CW1.5). Reached from C1 after denial, from any scan entry when permission is denied or restricted, and from C3 when the camera cannot be opened. Left to C8, to the system settings, or back.

Layout: a full-screen panel. A heading that says the camera is off for this app (or, without camera hardware, that no camera could be used), one line saying import still works, buttons for import from photos and import from files, and, only for denial, a button to open the system settings for this app.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| C2.1 | Import from photos | middle | tap | none | system photo picker opens (C8.1 behaviour) | enabled | button, "Import from photos" |
| C2.2 | Import from files | middle | tap | none | system file picker opens (C8.2 behaviour) | enabled | button, "Import from files" |
| C2.3 | Open settings | bottom | tap | permission denied, platform allows opening app settings | system settings for Brick Scan open | hidden when no camera hardware or when restricted by policy | button, "Open camera settings" |
| C2.4 | Close | top corner | tap | none | back to where the scan started | enabled | button, "Close" |
| C2.5 | Platform back | system | hardware back / edge swipe | none | as C2.4 | enabled | system |
| C2.6 | Return from settings | app | come back to app | user changed the permission | if now granted, C3 opens at once without C1 (CB1.4); if still denied, C2 stays | — | announcement "Camera allowed" when C3 opens |
| C2.7 | Rotation | screen | rotate | none | layout reflows | — | — |

States: permission denied (with settings button), restricted (no settings button, says a device rule blocks the camera), no camera (no settings button, CW1.5). The app never asks again on its own (CW1.4); tapping scan again asks only if the platform still allows. Offline: identical. Largest text: wraps and scrolls; buttons stack. Dark, RTL: as C1. Low storage: import buttons still work; storage is checked during import (C9).

### C3. Viewfinder

Purpose: take pages. Reached from C1 after grant, from any scan entry with permission granted, from E2 to add a page or retake one, and from the quick action (B16). Left by close (C3.1), by finishing (C3.13), or by opening the tray (C3.12).

Layout, portrait phone: the preview fills the screen on a dark background whatever the app theme. A top bar over the preview: close at the leading edge; torch, and a settings shortcut at the trailing edge. Under the top bar a one-line status band, shown only when there is something to say. The live outline drawn over the preview. Above the bottom controls, a row of mode chips (Document, ID card, Book, Business card; the last only if the owner accepts C12). A bottom bar: the tray thumbnail with a page count badge at the leading side, the shutter in the centre with a ring around it, and Done at the trailing side. An import button sits in the bottom bar between the tray and the shutter, or in the top bar on narrow screens. A session-mode switch (one document / one document per capture) and the automatic capture switch sit together in a small pill above the shutter.

Outline and status visual states, which are the answer to "what does the user see while the page is held steady" (CBB2):

| Stage | Outline | Shutter ring | Status band (our words, final text through translations) | Screen reader (on change only, CB2.5) |
|---|---|---|---|---|
| Looking | none | empty | "Point at a page" after a short wait with nothing found | "Looking for a page" |
| Found, moving | thin outline following the page, partly transparent | empty | "Hold still" | "Page found" |
| Steady, counting | outline solid and filled with a light tint | fills steadily round the shutter while the page stays steady | "Hold still" | "Page steady, taking picture" |
| Firing | outline flashes once | full | none | "Picture taken, page N" |
| Waiting for next | outline thin again | empty, a small mark shows automatic capture has paused | "Next page" | "Ready for the next page" |
| Too dark | as above | as above | "It's dark — the light may help", torch button pulses once | "Low light" |
| Blurred or too far | as above | does not fill | "Move closer" or "Hold still" | same words |
| Not found for long | none | empty | "Can't find the edges — take it with the button" | same words |
| Automatic capture off | outline as found or steady | no ring | none | outline states only |

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| C3.1 | Close | top bar, leading | tap | none | with no pages, the camera stops and the user returns to where the scan started; with pages, a choice appears: keep as document, discard, keep scanning (CW2.7) | enabled | button, "Close scanner" |
| C3.2 | Platform back | system | hardware back / edge swipe | none | as C3.1; on iOS the edge swipe is not a navigation gesture on this full-screen view, the close button is used | enabled | system |
| C3.3 | Light | top bar, trailing | tap | device has a torch | cycles auto → on → off → auto (CBB8); the choice is remembered between scans; the icon shows the state by shape, not only colour; the light turns off when C3 closes or the app is backgrounded (CB4.1) | hidden with no torch; disabled with a short reason when the system refuses it (heat, low battery); pulses once when the "too dark" hint shows | toggle button, "Light", value on or off |
| C3.4 | Settings shortcut | top bar, trailing | tap | none | C10 opens as a sheet over the paused preview; closing it returns to C3 | enabled | button, "Scanner settings" |
| C3.5 | Preview | whole screen | tap | camera running | focus and exposure move to the tapped point; a small square appears there and fades; the outline and automatic capture keep working; no picture is taken (CBB4) | disabled while a capture is being stored | image, "Camera view"; the adjustable action "Focus on page" refocuses on the outline centre |
| C3.6 | Preview | whole screen | double tap | camera running | nothing beyond C3.5; no zoom jump | — | — |
| C3.7 | Preview | whole screen | pinch | camera supports zoom | preview zooms in or out within the camera's range; a small zoom readout appears near the shutter and fades; the outline follows the zoomed view (CBB5) | stops at the range ends | adjustable "Zoom" on the zoom readout, increase and decrease |
| C3.8 | Preview | whole screen | long press | camera running | holds focus and exposure at the point until the next tap or until the page changes; a lock mark replaces the square (new in book, decision 6) | — | adjustable action "Hold focus" |
| C3.9 | Preview | whole screen | swipe left or right | none | moves to the next or previous mode chip, as C3.18 | — | the chips are the alternative |
| C3.10 | Shutter | bottom centre | tap | camera running, under the page limit | a picture is taken at once whether or not an outline is shown (CW2.2); the screen dims briefly, a thumbnail of the page shrinks into the tray, the count rises by one, one haptic tap and, where allowed, a shutter sound (CB3.2, CBB7) | disabled while storing (CB3.3); disabled at the 200-page limit with the reason in the status band (CB3.6); disabled while the camera is lost | button, "Take picture", hint states page count |
| C3.11 | Shutter | bottom centre | long press | none | same as tap; no burst | as C3.10 | — |
| C3.12 | Tray thumbnail | bottom, leading | tap | at least one page | C4 opens with the session pages (CBB10) | hidden with no pages; shows the newest page and the count badge | button, "Pages in this scan, N" |
| C3.13 | Done | bottom, trailing | tap | at least one page | camera stops; in one-document mode the review studio E2 opens with the session; in one-document-per-capture mode the user returns to where the scan started with a short note of how many documents were made (CB7) | hidden with no pages | button, "Done, N pages" |
| C3.14 | Import | bottom bar | tap | none | C8 opens as a sheet; the preview pauses; picked images join this session (CBB12) | enabled | button, "Add from photos or files" |
| C3.15 | Automatic capture switch | pill above shutter | tap | none | turns automatic capture off or on at once (CB6.1); the ring appears or disappears; the choice is remembered (CBB1) | on by default | switch, "Take pictures automatically", value on or off |
| C3.16 | Session mode switch | pill above shutter | tap | no pages yet in this session, or confirm | switches between "all pages in one document" and "each picture its own document" (CB7.1); with pages already taken, a note says the change applies from the next picture (CBB9) | enabled | switch, "Each picture a separate document", value on or off |
| C3.17 | Mode chip | chip row | tap | none | changes the capture guide: Document (default), ID card (C5), Book (C6), Business card (C12); with pages already in a Document session, switching to ID card asks whether to finish the current pages first (CBB11) | selected chip marked by weight and an outline, not only colour | radio buttons in a group, "Scan type" |
| C3.18 | Chip row | chip row | swipe horizontally | more chips than fit | the row scrolls | — | list |
| C3.19 | Volume up or down | device | volume key | C3 visible, no sheet open | takes a picture as C3.10; the system volume does not change; works on platforms that let the app receive the key while the camera is shown, including a dedicated camera button where the device has one (CBB6) | ignored while storing or at the limit | the shutter remains the labelled alternative |
| C3.20 | Volume key | device | volume key held | as C3.19 | one picture per press; holding does not repeat | — | — |
| C3.21 | Keyboard | hardware keyboard | enter or space | shutter has focus | takes a picture | as C3.10 | standard |
| C3.22 | Status band | under top bar | none | something to say | text as in the stage table; at most two lines | — | live region, polite |
| C3.23 | Retake banner | top, replaces status band | tap on its cancel | opened from E2 retake of page k | banner says which page will be replaced; the next picture replaces page k in place (CW2.5) and E2 reopens on page k; cancel returns to E2 with page k unchanged | — | banner text and a "Cancel retake" button |
| C3.24 | Limit note | status band | none | 200 pages in session (B10.2) | says the document is full, shutter disabled, Done stays | — | live region |
| C3.25 | Camera lost | preview | tap "Try again" | another app took the camera, or a hardware error (CB5.1) | preview shows the camera stopped and a retry button; tray kept | — | alert text and "Try camera again" button |
| C3.26 | Rotation | device | rotate | none | the controls stay along the bottom edge; their icons and labels turn to stay upright; the picture's orientation follows the device at the moment of capture. On a tablet the layout rotates fully with the controls along the trailing side | — | focus kept on the same control |
| C3.27 | Backgrounding | app | leave and return | none | camera and torch are released at once (CW3.1); on return the preview restarts with the same tray, mode, zoom reset to the starting level, light back in its chosen state | — | focus returns to the shutter |
| C3.28 | Interruption during capture | app | call, alarm, system camera claim | capture in progress | the capture is either complete and in the tray or absent; never half shown (CW3.5) | — | announcement of the result on return |
| C3.29 | Low storage | status band | none | free space below what one capture needs | shutter disabled; status says storage is full and offers Done for the pages taken (CB5.2); import is also disabled | — | live region |
| C3.30 | Screen timeout | device | none | C3 visible | the screen stays awake while the viewfinder is visible and the camera runs | — | — |

States. First use: C3 opens with automatic capture on and a one-time line in the status band saying pictures will be taken by themselves and the switch turns that off (shown once, not a modal). Empty session: no tray thumbnail, no Done. One page: tray shows one, Done says one page. Many pages: tray badge shows the count; up to 200. Loading: while the camera starts, a dark preview with a small progress mark; the shutter is disabled until the first frame. Failed: camera lost (C3.25); storage full (C3.29); picture could not be decoded (CB5.3, status band says the picture could not be read, nothing added); page limit (C3.24). Offline: identical. Permission revoked while open (Android settings change): C3 closes to C2, tray kept as pending pages (CW3.4). Largest text: the status band wraps to two lines over a backdrop; chip labels never shrink, the chip row scrolls; the pill shows icons with labels below them that wrap; nothing that carries meaning is cut. Dark theme: the viewfinder is always dark; sheets opened over it follow the app theme. Right to left: close moves to the trailing edge and torch to the leading edge, the tray to the trailing side and Done to the leading side; the shutter stays centred; page numbers remain numbers. Screen reader on: automatic capture still works and announces each stage change; the shutter is the first focus after the close button.

### C4. Capture tray

Purpose: see and fix the pages of the current session without leaving it (CW2.3, CW2.4, CB3.5). Reached from C3.12. Left back to C3, or to E2 (review studio) or E1 (corners) for a page.

Layout: a sheet rising over the lower part of the viewfinder, the preview paused behind it. A header with the page count and Done. A horizontal strip of thumbnails in session order, each with its position number and, while a page's corners are being found again on the full image (CB3.4), a small progress mark. Below the strip, actions for the selected thumbnail: open, retake, delete. In one-document-per-capture mode the header counts documents and each thumbnail is a document.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| C4.1 | Thumbnail | strip | tap | none | selects it; actions apply to it | selected marked by a border and a check, not only colour | button, "Page k of N", selected state |
| C4.2 | Thumbnail | strip | double tap | none | opens E2 at that page (one-document mode) or that document's page (per-capture mode) | — | the Open action is the alternative |
| C4.3 | Thumbnail | strip | long press then drag | one-document mode, two or more pages | the page lifts and moves; dropping it reorders the session; one haptic tick on lift (new in book, CBB10.4) | disabled in per-capture mode | actions "Move earlier", "Move later" |
| C4.4 | Thumbnail | strip | swipe up on it | none | same as Delete (C4.7) with undo | — | Delete action is the alternative |
| C4.5 | Open | actions | tap | page selected | E2 opens at that page; the session continues when E2 returns here | — | button, "Edit page k" |
| C4.6 | Retake | actions | tap | page selected | C3 opens in retake state for that page (C3.23) | — | button, "Retake page k" |
| C4.7 | Delete | actions | tap | page selected | the page leaves the strip; a short bar offers undo until the next action or the sheet closes; in per-capture mode the document goes to Recently deleted (CB7.3) | — | button, "Remove page k"; undo bar is announced |
| C4.8 | Undo bar | bottom | tap undo | right after a delete | the page returns at its position | — | button, "Undo remove" |
| C4.9 | Strip | strip | swipe horizontally | more pages than fit | the strip scrolls | — | list with N items |
| C4.10 | Done | header | tap | at least one page | as C3.13 | — | button, "Done, N pages" |
| C4.11 | Sheet handle | top of sheet | drag down / tap outside | none | sheet closes, preview resumes | — | button, "Back to camera" |
| C4.12 | Platform back | system | hardware back | none | as C4.11 | — | system |
| C4.13 | Rotation | device | rotate | none | strip keeps the selection and scroll position | — | — |
| C4.14 | Backgrounding | app | leave and return | none | tray as it was; camera restarts when the sheet closes | — | — |
| C4.15 | Last page deleted | strip | delete the only page | one page | the sheet closes to C3 with no tray; undo still offered there | — | announcement "No pages" |

States. Empty: not reachable. One item: strip of one; reorder unavailable. Many: scrolls; position numbers stay visible. Loading: per-thumbnail progress while full-image corners are found. Failed: a page whose stored capture cannot be read shows a broken-page mark and offers only Retake and Delete. Offline: identical. Largest text: header wraps; action labels sit under icons and wrap; thumbnails keep their size. Dark: sheet follows the app theme. Right to left: the strip runs from the trailing edge; position numbers do not change. Low storage: delete still works; nothing else writes. Interrupted: a reorder interrupted by backgrounding is either applied or not; never a half order.

### C5. ID card guide

Purpose: capture the front and then the back of an ID-1 card and compose one page (CB8). Reached from the ID card chip (C3.17). Left by finishing both sides, by skipping the back, or by switching chip.

Layout: the viewfinder with a card-shaped frame in the centre and a line naming the side being taken ("Front" or "Back"), a two-step indicator, and a Skip back button once the front is taken.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| C5.1 | Card frame | centre | none | none | shows where to place the card; the outline drawn inside follows the card as in C3 | — | described in the step label |
| C5.2 | Step indicator | top | none | none | first step marked while taking the front, second for the back | — | text "Side 1 of 2, front" |
| C5.3 | Shutter | bottom | tap | camera running | takes the current side; after the front, the frame flips with a short turn to say "Back"; after the back, E2 opens on the composed page | as C3.10 | button, "Take front" or "Take back" |
| C5.4 | Automatic capture | — | none | switch on | fires for each side as in C3; after the front it waits for the card to leave and return (CB6.3) so the turn-over is not captured twice | — | announcement "Turn the card over" |
| C5.5 | Skip back | bottom | tap | front taken | composes a page with the front only (CB8.5); E2 opens | — | button, "No back side" |
| C5.6 | Retake front | step indicator | tap on step 1 | front taken, back not | returns to the front step; the front capture is discarded when the new one is taken | — | button, "Retake front" |
| C5.7 | Volume key | device | volume key | as C3.19 | as C5.3 | — | — |
| C5.8 | Mode chip | chip row | tap another chip | front taken | asks whether to keep the front as a page or discard it | — | dialog |
| C5.9 | Close | top bar | tap | none | as C3.1; a front already taken counts as a page | — | as C3.1 |
| C5.10 | Rotation, backgrounding | device | rotate / leave | none | as C3.26, C3.27; the step reached is kept | — | — |

States. The card frame fits the screen width at the largest text; step text wraps. Failed: card not found leaves manual capture available as in C3. Default paper size for the composed page follows the region (CB8.3). Session: the composed page joins the session like any page, so an ID card can be followed by Document pages in the same document after confirming.

### C6. Facing-pages (book) guide

Purpose: capture an open book or booklet so that each picture becomes two pages (new in book, built on PB6). Reached from the Book chip. Left by Done or chip change.

Layout: the viewfinder with a vertical centre guide line over the preview and a short line asking to line the fold up with it. A page-order toggle (left page first or right page first). The status band suggests turning the phone sideways when the outline is much wider than tall.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| C6.1 | Centre guide | preview | none | none | dotted line where the fold should be | — | described in the hint |
| C6.2 | Shutter | bottom | tap | camera running | takes the spread; it is stored as one capture and split at once into two pages with the split at the guide (PB6.4, `scan.page.split_facing`); the count rises by two | as C3.10 | button, "Take two pages" |
| C6.3 | Page order toggle | above shutter | tap | none | switches left-first or right-first for following captures (PB6.3); remembered as a UI preference | left first by default; right first by default when the app language is right to left | switch, "Right page first" |
| C6.4 | Automatic capture | — | none | switch on | fires as in C3; after firing it waits for the spread to change (a page turn changes the content inside the outline) before firing again (CB6.3) | — | announcement "Turn the page" |
| C6.5 | Volume key | device | volume key | as C3.19 | as C6.2 | — | — |
| C6.6 | Rotation | device | rotate | none | landscape is encouraged; controls stay upright as C3.26 | — | — |
| C6.7 | One page only | status band | tap "Only one page" | the outline looks like a single page | the next capture is kept as one page | — | button |

States. Split line can be moved later in E8. Imported images are never split automatically. Facing pages count as two against the 200-page limit; with one page left, the shutter in this mode is disabled and the reason shown.

### C7. QR result sheet

Purpose: show the content of QR codes found in a capture or page (CB9). Reached from a small "codes found" chip that appears in C3 after a capture or in E2 on a page with codes. Left by closing.

Layout: a sheet listing each code found with its kind (web address, text, phone number, Wi-Fi settings, contact card) and its full content as plain text, with Copy and Share per item, and Open in browser for a web address.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| C7.1 | Codes found chip | C3 above tray, or E2 | tap | at least one code decoded in the page | C7 opens; capture is never interrupted (CB9.1) | fades after the next capture | button, "N codes found" |
| C7.2 | Code row | list | none | none | kind and full content, wrapped, never shortened (CB9.4) | — | text |
| C7.3 | Copy | row | tap | none | content on the clipboard; short confirmation | — | button, "Copy" |
| C7.4 | Share | row | tap | none | system share sheet with the text | — | button, "Share" |
| C7.5 | Open in browser | row | tap | content is a web address | a confirmation shows the full address; confirming opens the system browser (CB9.4) | only for web addresses | button, "Open address" |
| C7.6 | Close | sheet | tap / drag down / back | none | sheet closes | — | button |
| C7.7 | Unreadable code | row | none | a code found but not decoded | says the code could not be read (CB9.6) | — | text |

States: no codes means no chip. Largest text: rows wrap; long content scrolls inside the sheet. Offline: identical; opening a web address hands it to the system browser, which is the user's explicit act.

### C8. Import source sheet

Purpose: choose where existing pictures or documents come from (W2, TW1). Reached from L2 import, from C2, from C1.2 and from C3.14. Left to a system picker, to C11, or closed.

Layout: a sheet with three rows: From photos; From files (pictures and PDFs); Find document photos (opens C11, version 1.1). When reached from C3, a note says the pictures will be added to this scan, and PDFs become their own documents.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| C8.1 | From photos | row | tap | none | the system photo picker opens, several pictures may be chosen; no library permission is asked where the platform offers a picker (FW1.5); on return C9 starts | — | button, "From photos" |
| C8.2 | From files | row | tap | none | the system file picker opens filtered to pictures and PDFs, several may be chosen; on return C9 starts | — | button, "From files" |
| C8.3 | Find document photos | row | tap | version 1.1 | C11 opens (photo finder FW1) | hidden before 1.1 | button, "Find document photos in my library" |
| C8.4 | Close | sheet | tap outside / drag down / back | none | sheet closes; from C3 the preview resumes | — | button |
| C8.5 | Picker cancelled | system | cancel in picker | none | back to C8 with nothing changed | — | — |
| C8.6 | Rotation, backgrounding | device | rotate / leave | picker open | the system picker keeps its own state; on return with nothing chosen nothing happens | — | — |

States: offline identical (the platform picker may itself show cloud items; the app takes only what the picker delivers on the device and reports others as unavailable, FB2.5). Largest text: rows wrap to two lines. RTL: icons lead on the trailing side. Low storage: the sheet opens; storage is checked in C9 before writing (B10.6).

### C9. Import progress and refusals

Purpose: show import progress and say which files were refused and why (TW1.5, TW1.6, TB1). Reached after the picker returns. Left to E2 (images, one-document), to the new documents (PDFs), or back to C3 when importing into a session.

Layout: a sheet with a progress line "k of N files" and a bar, a Cancel button; when finished, a summary: imported items, then refused items, each by file name with one reason.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| C9.1 | Progress | top | none | running | count of files finished out of total, and a bar (B12.2) | — | progress, value spoken on change of count |
| C9.2 | Cancel | bottom | tap | running | stops after the current file; files already imported stay; the summary lists the rest as not imported (TW1.6) | — | button, "Stop importing" |
| C9.3 | Summary list | middle | none | finished | imported count; refused files each with one reason: unsupported type, damaged, password-protected, too large, too many pages, storage full (TB1.3) | — | list |
| C9.4 | Review pages | bottom | tap | at least one image imported | E2 opens with the imported pictures in picked order, corners detected (TW1.3); from C3 the pictures join the session tray instead and C3 resumes | — | button, "Review pages" |
| C9.5 | Open document | summary row | tap | a PDF imported | D1 opens for that document | — | button |
| C9.6 | Close | bottom | tap / back | finished | imported items are already saved (TW1.5); the user returns to where import started | — | button, "Close" |
| C9.7 | Backgrounding | app | leave | running | import continues while the app is alive; if the system ends the app, files finished stay, nothing partial shows (B12.5) | — | — |
| C9.8 | Rotation | device | rotate | any | progress and summary kept | — | — |

States: one file shows no list, only a result line; all refused shows only the refusal list and Close; storage full stops the batch with the remaining files listed as not imported. Largest text: file names wrap, never truncated in the middle; reasons wrap below names. RTL: names keep their own direction; reasons follow the app direction. Offline: identical.

### C10. Capture settings

Purpose: the capture defaults (section 7). Reached from C3.4 and from L11. Left by close or back.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| C10.1 | Take pictures automatically | list | tap | none | same setting as C3.15 | on by default | switch |
| C10.2 | Start each scan as | list | tap | none | choice: all pages in one document / each picture its own document (CB7.5) | one document by default | radio group |
| C10.3 | Light | list | tap | device has a torch | choice: auto, on or off; the same remembered choice as C3.3 (CBB8) | auto by default | radio group |
| C10.4 | Framing grid | list | tap | none | shows thirds lines over the preview | off by default | switch |
| C10.5 | Shutter sound | list | tap | the platform and region allow silencing | on or off | on by default; shown as on and disabled with a reason where the region requires a sound | switch |
| C10.6 | Look for new pages | list | tap | none | choose the look given to new captures (E3 list) | see section 7 | radio group |
| C10.7 | Find edges of imported pictures | list | tap | none | on: imported pictures get detected corners; off: they keep the full picture | on by default | switch |
| C10.8 | Forget dismissed photos | list | tap | version 1.1 | confirmation, then the photo finder memory is cleared (FW2.4, `scan.finder.forget`) | — | button |
| C10.9 | Close / back | top / system | tap / back | none | returns to C3 or L11; all changes apply at once | — | button |

States: settings are UI preferences, not database data (MVP section 7). Largest text: rows wrap, switches stay at the trailing edge. RTL: mirrored. Offline identical.

### C11. Photo finder

Behaviour as `brick-scan-photo-finder.md` FW1, FW2, FB1 to FB3; reached from C8.3. This chapter adds only the inventory for its entry and results screens.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| C11.1 | Explanation, continue | first use | tap | library access never asked | system library request (FW1.2) | — | button, "Look through my photos" |
| C11.2 | Date range | top | tap | not running | picker for the window; last 12 months by default (FW1.6) | disabled while running | button, value spoken |
| C11.3 | Start / stop | top | tap | none | starts or stops the search; results kept on stop (FB2.4) | — | button, "Start looking" / "Stop looking" |
| C11.4 | Progress | top | none | running | photos checked out of total, skipped count (FB2.5) | — | progress |
| C11.5 | Result thumbnail | grid | tap | none | toggles selection | selected marked by a check | checkbox, "Photo from date" |
| C11.6 | Result thumbnail | grid | long press | none | opens a larger view with the outline | — | action "Preview" |
| C11.7 | Import selected | bottom | tap | one or more selected | choice: one document each (default) or one together (FW2.2); then C9 | disabled with none selected | button, "Import N" |
| C11.8 | Dismiss selected | bottom | tap | one or more selected | photos leave the results and are not proposed again (FW2.4) | — | button, "Not documents" |
| C11.9 | Limited access note | top | tap "Change selection" | limited access | system selection changer (FW1.4) | — | button |
| C11.10 | Denied | panel | tap | access denied | ordinary photo import (C8.1) and settings (FW1.5) | — | buttons |
| C11.11 | Backgrounding | app | leave | running | search pauses (FB2.1); on return it continues | — | — |

### C12. Business card capture (new in book, if the owner accepts it)

Purpose: take one business card and go straight to making a contact file (text RB9). Reached from the Business card chip. Left to D8 or back to C3.

| # | Element (our words) | Where | Touch | Precondition | Result the user sees | States | Accessibility |
|---|---|---|---|---|---|---|---|
| C12.1 | Card frame | centre | none | none | card-shaped frame as C5.1, one side only | — | hint "Place the card in the frame" |
| C12.2 | Shutter | bottom | tap | camera running | takes the card; a one-page document is made with the ID-1 preset (PB7); recognition runs for it first; when text is ready D8 opens with proposed fields | as C3.10 | button, "Take card" |
| C12.3 | Back of card | after capture | tap "Add back" | front taken | takes a second page in the same document | — | button |
| C12.4 | Volume key, rotation, backgrounding | device | as C3 | as C3 | as C3.19, C3.26, C3.27 | — | — |

States: recognition progress is shown as in D7; if no text is found, the document is kept and D8 says no contact details were found.

## 5. Workflows

### CBW1. Scan a stack into one document, hands free

1. The user taps scan on L2. First time: C1, then the system request. Granted: C3 opens with automatic capture on (CBB1).
2. The user places a page. The outline appears thin (Found, moving), then solid as the phone steadies; the ring round the shutter fills (CBB2).
3. If the user moves, the ring empties and the status says "Hold still". If the page stays steady, the picture is taken: dim, thumbnail into the tray, count +1, one haptic tap, sound where allowed (C3.10).
4. Automatic capture pauses until the outline is lost and found again (CB6.3). The user swaps the page; steps 2 and 3 repeat.
5. The user can tap the shutter or press a volume key at any time (C3.10, C3.19).
6. The user taps Done (C3.13). E2 opens with all pages in order; finishing there creates one document (CW2.6) in the folder where the scan started.

Branches: no page found for long, the status suggests taking it by hand (CB6.2: automatic capture never fires without an outline). Dark scene: on auto the light comes on by itself; on off, the hint and a pulse on the light button (C3.3, CBB8). Page limit reached: C3.24. Storage full: C3.29. Camera taken by another app: C3.25. App ended by the system: next launch offers resume, keep or discard (CW3.4).

### CBW2. Each sheet its own document

1. In C3 the user turns on "each picture its own document" (C3.16) or has it as the default (C10.2).
2. Each capture is saved at once as a new document with a default title (CB7.2, B14.2). The tray counts documents.
3. Done returns the user to the folder, with a short note of how many documents were made.

### CBW3. Fix a page during the session

1. The user taps the tray (C3.12); C4 opens.
2. Select a page; Retake (C4.6) opens C3 in retake state; the next picture replaces it in place (CW2.5). Or Delete (C4.7) with undo. Or drag to reorder (C4.3). Or Open (C4.5) to adjust corners and look in E2/E1.

### CBW4. ID card

1. ID card chip (C3.17). Front is taken by hand or automatically (C5.3, C5.4).
2. The guide asks for the back. The user turns the card; automatic capture waits for the card to leave and return.
3. Back taken, or Skip back (C5.5). E2 opens on the composed page (CB8.3).

### CBW5. Book

1. Book chip (C3.17), phone turned sideways, fold on the guide.
2. Each capture adds two pages in the chosen order (C6.2, C6.3). Automatic capture waits for the page to be turned (C6.4).
3. Done; E2 shows the pages; E8 can move a split line later.

### CBW6. Import from photos or files

1. From L2 import (or C2, C1.2, C3.14), C8 opens. The user chooses photos or files.
2. The system picker returns one or more items. C9 shows progress.
3. Images: corners found (unless turned off, C10.7); they become one document in the order picked (TW1.3), or, from C3, join the session tray. PDFs: each becomes its own document (TW1.4).
4. Refused files are listed with reasons (TB1.3); the rest are imported (MVP acceptance 18).
5. Review pages (C9.4) opens E2.

### CBW7. No camera

1. Permission denied, restricted or no camera: C2.
2. Import from photos or files works as CBW6 (acceptance check 1 of the capture spec).

## 6. Behaviours

### CBB1. Automatic capture default

1. Automatic capture MUST be on the first time the scanner opens, on every device, by owner decision (commit "Start with auto-snap on until the person turns it off"). CB6.1 and MVP B1.4 now say the same.
2. Turning it off (C3.15 or C10.1) MUST take effect at once and MUST be remembered across sessions and launches. Turning it back on is remembered the same way.
3. The first time C3 opens, the app SHOULD say once, in the status band, that pictures are taken by themselves and where the switch is. It MUST NOT show a blocking dialog for this.
4. All of CB6.2 to CB6.5 apply unchanged: never fires without an outline, waits for a lost-and-found outline before firing again, manual capture always works, same feedback as a manual capture.
5. Automatic capture MUST NOT fire while any sheet, dialog or the tray is open over the viewfinder, while a capture is being stored, or at the page limit.

### CBB2. Feedback while the page is held steady (new in book)

1. The viewfinder MUST show which stage automatic capture is in: looking, found, steady and counting, fired, waiting for the next page (stage table in C3).
2. While the page is steady, a ring around the shutter SHOULD fill continuously so the user can see how close the picture is. Losing steadiness MUST empty the ring at once. The ring MUST NOT show seconds or numbers.
3. The outline MUST look different between found and steady by more than colour alone (line weight and fill).
4. A short word hint SHOULD appear in the status band when the user can do something about it: hold still, move closer, use the light, take it by hand. Hints appear only after the condition lasts, so they do not flicker, and never more than one at a time.
5. Each stage change is announced to the screen reader once (CB2.5, CB6.5); the counting stage is announced in words, not by a repeating sound.
6. The settling period is about one second of a steady outline with a still phone (decision 2: Brick's own value, tuned on our own test pages, not taken from any other app). The relation that matters: the ring fills over the same period that automatic capture waits, so a full ring always means a picture.
7. The steadiness check MAY use the device's motion sensors as well as the outline. Motion data is never stored.

### CBB3. Lighting and sharpness hints (new in book)

1. The preview assessment (section 8, `scan.capture.detect_preview`) MAY report the page as too dark, glared or blurred. These are hints only and MUST NOT block manual capture.
2. When the preview is too dark for a while, the torch button pulses once and the hint suggests the light. With the light on auto, the app turns it on by itself instead (CBB8.2).
3. When the preview is blurred, automatic capture waits; the ring does not fill. Manual capture still works.

### CBB4. Tap to focus (new in book)

1. A tap on the preview MUST move focus and exposure to that point where the camera supports it, and MUST NOT take a picture.
2. A small focus mark appears at the point and fades. The camera returns to continuous focus when the scene changes a lot (a new page), so the next page is not stuck at the old focus.
3. With a screen reader, the preview offers an action to focus on the page outline's centre.
4. On a camera that does not support focus at a point, a tap does nothing visible and there is no error.

### CBB5. Zoom (new in book)

1. Pinch on the preview MUST zoom within the camera's supported range; the outline and automatic capture work on the zoomed view.
2. A zoom readout appears while zooming, as a multiplier, and fades; it is an adjustable control for screen reader and keyboard users.
3. Zoom resets to the starting level each time the scanner opens and on return from background.
4. Zoom MUST NOT reduce the stored picture below what the camera's sensor gives at that zoom; where the camera only zooms digitally, the stored picture is the full frame and the zoomed area becomes the starting corners (decision 5).

### CBB6. Volume keys and camera buttons (new in book)

1. While C3, C5, C6 or C12 is visible and no sheet is open, a press of either volume key MUST take a picture as the shutter does, on platforms that let an app receive the key while its camera is shown. A dedicated camera button on the device does the same.
2. The press MUST NOT change the system volume while it takes a picture. Outside these screens the keys keep their normal meaning.
3. One press gives one picture; holding does not repeat.
4. Where the platform does not deliver the key, the keys keep their normal meaning and nothing in the app suggests otherwise.

### CBB7. Haptics and sound

1. Each capture, manual or automatic, gives one short haptic tap where the device and the user's system settings allow (CB3.2). Starting a drag in the tray gives one light tick.
2. The app SHOULD NOT vibrate during counting; the ring is the feedback (decision 3).
3. The shutter sound plays by default; the user can turn it off in C10 except where the platform or region requires it. With the device on silent, the sound follows the system.
4. No haptic or sound is the only signal of anything: every one has a visual and screen reader counterpart.

### CBB8. Torch states

1. The light has three states the user chooses, as in a phone camera: auto, on and off (owner decision 2026-12-09, decision 4; capture CB4 changed to match).
2. Auto: the app turns the torch on while the preview stays too dark and off again when it is bright enough, so the picture still matches the preview. The status band says when auto has turned the light on.
3. The chosen state is remembered between scans and launches as a UI preference (C10.3 sets the same choice). Auto is the default.
4. During a capture the light stays as it is; the app does not fire a separate flash burst, so the picture matches the preview. The light button is hidden with no torch, disabled with a short reason when the system refuses (heat, low battery), and the torch is off whenever the viewfinder is not visible.

### CBB9. Session modes

1. The two modes of CB7.1 are offered by a switch on the viewfinder (C3.16) and a default in C10.2. "One document" is the default (CB7).
2. Changing the mode with pages already taken applies from the next picture. Pages already in a one-document session stay together; documents already made per capture stay made.
3. In one-document mode, Done opens the review studio E2; in per-capture mode, no review is needed (CB7.2).
4. Automatic capture works in both modes (CB7.4).

### CBB10. Session tray

1. The tray thumbnail shows the newest page and the count (CB3.5); it appears with the first page.
2. The tray sheet C4 shows every page in session order with its position, and offers open, retake and delete (CW2.4).
3. Delete in the tray offers undo while the tray is open; once the tray closes, the delete is final for a pending page (the pending capture is removed, as CW2.7 discard for one page). In per-capture mode delete moves that document to Recently deleted (CB7.3).
4. Reorder by drag and by move earlier and later SHOULD be offered in one-document mode (new in book, `scan.capture.reorder`).
5. Retake replaces in place (CW2.5, `scan.capture.replace`).
6. The tray and its order survive backgrounding and the app being ended (CW3.2 to CW3.4).

### CBB11. Capture guides

1. The mode chips choose a guide: Document (default), ID card (CB8), Book (new in book), Business card (new in book, if accepted). The chosen guide is remembered between scans as a UI preference (owner decision 2026-12-09, decision 7). When the scanner opens on a guide other than Document, the status band says which guide is on for a moment, so an ID card or book guide is never a surprise.
2. ID card and Book guides work in both session modes. In per-capture mode an ID card makes one document with one page; a book capture makes one document with two pages.
3. Switching guide with pages already taken keeps them; only ID card asks first, because its front and back belong together.
4. Book capture splits at the guide line using the same split as E8 (PB6), so the split can be moved afterwards. Imported images are never split automatically.

### CBB12. Import into a session (new in book)

1. Pictures picked from C3.14 join the current session tray in the order picked, with corners found as for a capture, and count against the page limit.
2. PDFs picked from C3.14 become their own documents (TW1.4) and are listed in C9; they do not join the session.
3. All TB1 checks and B10 limits apply; a refused file leaves the session unchanged.

### CBB13. Import from photos and files

1. Photos come through the system photo picker, several at a time. Where the platform offers a picker that needs no library permission, the app MUST NOT ask for library permission for this (only the photo finder asks).
2. Files come through the system file picker, filtered to pictures and PDFs, several at a time.
3. Behaviour follows TW1 and TB1 exactly: type from content, size checked before parsing, one reason per refused file, others imported, cancel after the current file.
4. Imported pictures keep the order the picker returned, which is the order the user picked where the platform says so.
5. Location and camera data in imported pictures are not copied into documents or exports (FB3.2).
6. Corner finding on import can be turned off (C10.7); then each picture keeps its full frame as its corners.

### CBB14. Look for new pages

1. New captures and imported pictures take the look chosen in C10.6. The default is cleaned colour (decision 8). Changing the setting never changes pages already taken.

### CBB15. Interruption and storage

1. CW3 applies to every guide and mode, including ID card halfway (a front taken is kept as a pending page) and book captures.
2. Before each capture, the app checks that there is room for it; if not, the shutter is disabled with the storage message (C3.29), and pages already taken are kept (CB5.4).
3. A permission revoked while the scanner is open ends the camera and keeps the session as pending pages.

### CBB16. Quick action and screen reader

1. The home-screen quick action (B16) opens C3 directly, through C1 or C2 as needed, with the same defaults.
2. With a screen reader on, automatic capture stays on unless turned off; each stage is announced once, and the shutter and the automatic capture switch are the first two focus stops after close.

## 7. Defaults

| Setting | Default | Where the user changes it | Why |
| --- | --- | --- | --- |
| Automatic capture | On | C3.15, C10.1 | Owner decision ("Start with auto-snap on until the person turns it off"); hands stay on the paper |
| Session mode | All pages in one document | C3.16, C10.2 | CB7.1: the common job is one multi-page document |
| Capture guide | Document on first use, then the last one chosen | C3.17 | Owner decision 2026-12-09 |
| Light | Auto, remembered | C3.3, C10.3 | Owner decision 2026-12-09: works like a phone camera |
| Framing grid | Off | C10.4 | The outline already frames the page |
| Shutter sound | On, where the system allows | C10.5 | Confirms a picture without looking; some regions require it |
| Haptic on capture | Follows system settings | System settings | No separate app switch needed |
| Zoom | Starting level each scan | Pinch, C3.7 | Avoids surprise from a stale zoom |
| Focus | Continuous, tap to move | C3.5 | Works hands free; tap when needed |
| Book page order | Left first; right first in right-to-left languages | C6.3 | PB6.3 |
| ID card back | Asked for, can be skipped | C5.5 | CB8.5 |
| Look for new pages | Cleaned colour | C10.6 | Decision 8: readable pages without a step |
| Find edges of imported pictures | On | C10.7 | TW1.3 |
| Destination folder | Where the scan started; no folder from home | — | CW2 step 1 |
| Photo finder window | Last 12 months | C11.2 | Photo finder FW1.6 |

## 8. Commands

Existing commands used, unchanged: `scan.capture.detect_preview`, `scan.capture.pending`, `scan.capture.discard`, `scan.capture.save_single`, `scan.page.compose_id_card`, `scan.page.read_codes` (capture spec section 6); `scan.page.import`, `scan.page.detect_edges`, `scan.pdf.import`, `scan.document.create`, `scan.job.cancel` (MVP section 6); `scan.import.batch` (pdf-tools section 6); `scan.page.split_facing`, `scan.page.set_size_preset` (page-editing section 6); `scan.finder.check`, `scan.finder.mark`, `scan.finder.known`, `scan.finder.forget` (photo finder section 6); recognition and contact commands of the text spec for C12.

Proposed, new in book:

| Command | Input | Output | Failures |
| --- | --- | --- | --- |
| `scan.capture.detect_preview` (extended) | reduced preview frame | four corners or none, and hints: too dark, glare, blurred, or none | damaged |
| `scan.capture.reorder` (new) | pending pages of a session, in a new order | session order | order is not a permutation |
| `scan.capture.replace` (new) | pending page, new captured image | pending page at the same position | not found, storage full, damaged |
| `scan.capture.remove` (new) | live pending page | the page leaves the session and is held for undo; any earlier held page becomes final | not found |
| `scan.capture.restore` (new) | pending page held for undo | the page is back in the session at its position | not found, too many pages |
| `scan.capture.finalise_removed` (new) | none | every page held for undo is removed with its file, as `scan.capture.discard`; also run when the app opens | — |
| `scan.capture.read_codes` (new) | live pending page | codes found in its picture, each with its text or unreadable (feeds C7.1 while the page is still pending) | not found, damaged |

The hints extend the existing `scan.capture.detect_preview` rather than adding a command (decision 9). Steadiness across frames, focus, zoom, torch, volume keys and haptics are platform work in the app and need no command.

## 9. Data (proposal, human-locked)

Nothing new in the database. Pending pages and their session order are as capture spec section 7. A pending page held for undo after a tray delete is marked by the pending capture's state (`live` or `deleted_undoable`, migration 0013); every read of the session ignores held pages. These are UI preferences: automatic capture on or off, session mode default, light state, last capture guide, framing grid, shutter sound, look for new pages, find edges of imported pictures, book page order. Preview frames, motion data, focus points and hints are never stored.

## 10. Acceptance checks

1. On a fresh install, the first scanner screen has automatic capture on; after turning it off and relaunching, it is still off.
2. With a synthetic preview sequence of one steady page, automatic capture fires exactly once, and the shutter ring reaches full in the same frame that fires; with any frame in which the page moves beyond the stillness condition, the ring empties.
3. With any sheet open over the viewfinder, a steady-page sequence fires nothing.
4. A tap on the preview produces no new page.
5. A volume key press on the viewfinder produces exactly one page and leaves the system volume unchanged.
6. The torch is off after leaving the viewfinder, after backgrounding and after closing; the chosen light state is kept for the next scan.
7. In book mode, N captures give 2N pages in the chosen order, each referring to its capture's original.
8. In per-capture mode with an ID card guide, one front and back give one document of one page.
9. Reordering a session by any permutation gives the same set of pending pages; a non-permutation changes nothing.
10. Replacing page k of N keeps N pages and changes only page k (as capture acceptance 3).
11. Importing a mix of valid pictures, one unsupported file and one PDF from the viewfinder adds the pictures to the session in picked order, makes one PDF document, and lists the unsupported file with one reason.
12. Photo import through the system picker completes with the photo library permission denied.
13. Every screen in this chapter completes its workflow with the network disabled and shows no network message.
14. At text scale 2.0, every label in C1 to C12 is fully readable without truncation of meaning (checked by widget tests that find each label's full text).
15. No haptic or sound event occurs without a matching visual change and screen reader announcement.

## 11. Where Brick differs

1. No account, sign-in or cloud step anywhere in capture or import; pictures never leave the device.
2. No advert, upsell, locked mode, scan counter or watermark on any capture or import screen; every guide (ID card, book, business card) and import is free.
3. The app turns the light on only when the user chose auto; there is no separate flash burst, so the picture matches what the user sees.
4. Photo import needs no library permission; only the optional photo finder asks, and it never changes the library.
5. QR codes never open anything by themselves; web addresses are shown in full and opened only on request.
6. The steady feedback is a filling ring and plain words, never a numeric countdown.
7. Business card details are read on the device and become a contact file the user hands to the system; the app never touches contacts (RB9.4).
8. Captures are encrypted the moment they are stored; a half-written capture is never shown.

## 12. Decisions

Recorded 2026-12-09 from the owner's comments on the audit page.

1. Automatic capture starts on (capture CB6.1, MVP B1.4).
2. Settling period: about one second of steady outline with a still phone, Brick's own value tuned on our own test pages (CBB2.6).
3. Haptic: on capture only, not when the page becomes steady (CBB7).
4. Light: three states, auto, on and off, like a phone camera; auto by default; the choice is remembered (CBB8). Capture CB4 changed to match.
5. Digital zoom keeps the full frame and the zoomed area becomes the starting corners (CBB5.4).
6. Long press on the preview holds focus and exposure (C3.8).
7. The chosen capture guide is remembered between scans, and the scanner says which guide is on when it opens on one other than Document (CBB11.1).
8. Default look for new pages: cleaned colour (C10.6).
9. Preview hints extend `scan.capture.detect_preview`; no new command.
10. Business card capture is a guide in the scanner, in M5 with the contact file (C12).
11. The book guide comes in M3, building on PB6.
12. Pictures and PDFs shared from other apps or opened with Brick Scan come in M4 through the C9 checks; drag and drop later.
13. Picking more than 200 pictures imports up to the page limit and refuses the rest with the reason.

## 13. Sources

| Source | Used for | Date |
| --- | --- | --- |
| Existing Brick Scan specs: capture, photo finder, pdf-tools, page-editing, text, MVP | Decisions, ids, limits, commands this chapter builds on | 2026-12-09 |
| Owner decision recorded in the Brick Scan commit history ("Start with auto-snap on until the person turns it off") and the book brief | Automatic capture on by default | 2026-12-09 |
| Public help centre pages, store listings and user guides of four mobile document scanner apps (listed on the owner's audit page) | Which capture features users expect: automatic capture with a steady stage, manual and automatic switch, volume key capture, torch states, batch counting, tray of recent captures, ID card front and back, book split, photo import with multiple selection | 2026-12-09 |
| Public help pages of two platform-bundled document scanners (listed on the owner's audit page) | Automatic and manual modes, volume key capture, retake and keep | 2026-12-09 |
| Public news and blog posts about scanner apps' page-turn capture and countdown feedback (listed on the owner's audit page) | That users expect visible feedback before an automatic picture | 2026-12-09 |
| Apple Human Interface Guidelines: camera experiences, playing haptics, privacy and permission requests | Haptic restraint, permission explanation | 2026-12-09 |
| Apple developer documentation on capture events from hardware buttons | Volume and camera buttons as a shutter | 2026-12-09 |
| Android developer documentation: CameraX tap to focus and zoom, key events, haptic feedback, photo picker | Tap to focus, pinch zoom, volume keys, permission-free photo picker | 2026-12-09 |
| Material Design guidance on sheets, chips and switches | Layout vocabulary | 2026-12-09 |
| WCAG 2.2 (status messages, non-text contrast, reflow, use of colour) | Announcements, text scale, not relying on colour | 2026-12-09 |
| ISO/IEC 7810 public summary | ID-1 card guide | 2026-12-09 |

No competitor application, binary, bundle, source code or screenshot was used.
