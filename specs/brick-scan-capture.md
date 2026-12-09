# Brick Scan capture — behavioural specification

Status: draft for owner review. Companion to `brick-scan-mvp.md` (W1, B1, B2). Written with the `brick-clean-room-spec` skill. Behaviour only: no code, no algorithm taken from another implementation, no wording, artwork or names from another product. No competitor app was operated, unpacked or inspected to write it.

MUST, SHOULD and MAY are used as in RFC 2119.

## 1. Scope

In scope: the camera screen, the camera permission, the live page outline, taking a picture, retaking, the multi-page capture session, what happens when the session is interrupted, and, added on 2026-12-09, automatic capture (M3, moved from version 1.1 by owner decision), batch mode (M3), ID card mode (M3) and QR code reading (M3).

Out of scope: corner adjustment and looks after capture (`brick-scan-page-editing.md`), import from files and photos (`brick-scan-pdf-tools.md` and W2), finding document photos in the photo library (version 1.1, `brick-scan-photo-finder.md`).

## 2. Principles

1. The camera is only active while the capture screen is visible.
2. A capture never exists in readable form outside encrypted storage, not even in a cache or temporary file, longer than it takes to hand it to the engine; any such file is removed before the capture is shown.
3. No capture is lost silently. A failure is shown, and pages already captured in the session are kept until the user decides.
4. Everything is reachable without the camera: denial of permission, missing hardware or a camera in use elsewhere all lead to import.
5. The screen works with a screen reader: the outline state is announced, and capture is a labelled control.

## 3. Jobs

- C1. When I point my phone at a page, I want to see that the app has found it, so that I know the picture will come out straight.
- C2. When a picture is bad, I want to retake it without losing the rest of the pages.
- C3. When a phone call or another app interrupts me, I want to come back to the pages I already took.
- C4. When I refuse the camera, I still want to get my paper into the app another way.

## 4. Workflows

### CW1. Start capture

1. The user chooses to scan from the home screen or from inside a folder. The destination folder is remembered for the session; from the home screen it is "no folder".
2. If the camera permission has never been asked, the app first shows its own explanation: why the camera is needed, that pictures stay on the device, and that import is available instead. The user can continue to the system request or choose import.
3. If permission is granted, the capture screen opens with the live preview.
4. If permission is denied, the app shows a screen that says the camera is off for this app, offers import from files and from photos, and offers a way to open the system settings. The app never asks again on its own; it asks only when the user taps scan again and the platform still allows asking.
5. If the device has no camera, or the camera cannot be opened, the app says so and offers import. It does not show the permission explanation in this case.

### CW2. Take pages

1. The preview fills the available space. A page outline is drawn over it when a page is found with confidence; nothing is drawn otherwise.
2. The user captures with the capture control. Capture works whether or not an outline is shown.
3. After capture, the new page appears at the end of the session tray with its detected corners, or with default corners when none were found (B2.4).
4. The user can open any page in the tray to adjust it (page-editing spec), retake it, or delete it from the session.
5. Retake replaces that page in place: its position in the session stays the same and the replaced capture is discarded.
6. The user finishes the session. All pages, in tray order, become one new document in the destination folder (W1.7). The document title defaults to a title built from the date of the first capture in the user's locale and the page count (MVP B14); the user can rename it later.
7. The user can cancel the session. With one or more pages captured, the app asks whether to discard them or keep them as a document. Discard removes every stored capture of the session.

### CW3. Interruption

1. When the app leaves the foreground, the camera is released at once.
2. Pages already captured are stored encrypted as soon as each capture finishes, so they survive the app being closed by the system.
3. When the user returns to the app within the same run, the capture screen resumes with the same tray.
4. When the app was closed while a session had pages, the next launch offers to resume the session, keep its pages as a document, or discard them. It MUST NOT discard them without the user's choice.
5. A capture in progress when the interruption came is either complete and in the tray, or absent. A half-written capture is never shown.

## 5. Behaviours

### CB1. Permission

1. The camera permission is requested only when the user starts a scan, never at launch.
2. The app's own explanation is shown before the first system request, in plain words, and states that pictures are not uploaded.
3. A denied or restricted permission leads to the import screen described in CW1.4, which is fully usable.
4. If the user grants permission later in system settings, the next scan opens the camera without another explanation.

### CB2. Live outline

1. The outline is computed from preview frames on a reduced image; its result is scaled to the preview.
2. The outline is shown only when the same page has been found in consecutive frames over at least a short settling period, so it does not flicker. A single frame without a page does not hide a shown outline; a sustained absence does.
3. The outline follows the page as the phone moves, with a visible lag of no more than a few frames.
4. Outline detection MUST NOT slow the preview: when detection is slower than the frame rate, frames are skipped, not queued.
5. The outline state (no page, page found, page steady) is announced to the screen reader when it changes, not on every frame.
6. Preview frames used for detection are never written to storage.

### CB3. Capture

1. Capture takes the highest resolution still image the camera offers, within the B10 limits. If the full resolution would exceed them, the largest allowed resolution is used.
2. Capture gives feedback that it happened: a visual change and, when the user's system settings allow, a sound or haptic tap.
3. The capture control is disabled while a capture is being stored, so one tap gives one page.
4. A captured page's corners are detected again on the full image; the preview outline is not reused as the final answer.
5. The session tray shows the page count, and each page in it is reachable and labelled by position for a screen reader.
6. A session MUST accept pages up to the document limit (B10.2). At the limit, capture is disabled and the reason is shown.

### CB4. Lighting

1. The user can turn the torch on and off when the device has one. The torch turns off when the capture screen closes.
2. The light has three states the user chooses: auto, on and off. On auto the app turns the torch on while the preview is too dark. The choice is remembered. Changed 2026-12-09 by owner decision (capture book CBB8).

### CB5. Failures

1. Camera lost during the session (another app took it, hardware error): the preview shows that the camera stopped and offers to retry; the tray is kept.
2. Storage full while storing a capture: the capture is not added, a plain message says storage is full, and the tray is kept.
3. A capture that cannot be decoded is not added, and the message says the picture could not be read.
4. None of these failures removes pages already in the tray.

### CB6. Automatic capture (M3)

1. On by default (owner decision 2026-12-09, recorded in commit 7a1d6d0), turned off by the user with a switch on the capture screen; the choice is remembered between sessions. Turning it off takes effect at once.
2. Fires only when the outline has been steady (CB2.2) for a settling period and the phone is still. Never fires without an outline.
3. After it fires, it waits for the outline to be lost and found again before it can fire again, so one page is not captured twice.
4. The user can always capture by hand while it is on.
5. Each automatic capture gives the same feedback as a manual one (CB3.2), and its state (on, waiting for a steady page) is announced to the screen reader.

### CB7. Batch mode (M3)

1. The capture screen offers two session modes: one document (the default, CW2) and one document per capture.
2. In one document per capture, every capture is saved at once as its own new document in the destination folder, with its detected corners or default corners, and a default title (MVP B14). No review step is required; each document can be edited later.
3. The tray shows how many documents the session has made. Retake and delete in the tray act on that capture's document, and deleting it moves it to Recently deleted (MVP B13).
4. Automatic capture works in both modes.
5. The chosen mode is remembered between sessions and is a UI preference.

### CB8. ID card mode (M3)

1. In ID card mode the app asks for the front and then the back of a card, each with its own outline and capture.
2. Each side is straightened to the ID-1 card proportions (ISO/IEC 7810, about 85.6 by 54 mm), with its own corners that the user can adjust later.
3. Both sides are placed on one page of the region's default paper size (A4 or US Letter), front above back, each at the card's real size, so the page prints at true size.
4. The result is one document with one page. Each side's original capture is kept, so its corners and look can be changed again and the page is composed again.
5. The user can skip the back, which gives a page with the front only.
6. A passport page uses the ID-3 size preset of page-editing PB7 rather than this mode.

### CB9. QR code reading (M3)

1. When a capture, or a page the user opens, contains one or more QR codes, the app MAY show that codes were found; the user opens them to see their content. Finding codes never interrupts capture.
2. Decoding runs on the device with no network request, from the page image.
3. Content is shown as plain text. The user can copy it or share it.
4. When the content is a web address, the app shows the full address and opens it in the system browser only when the user chooses to; it never opens an address by itself. Other kinds of content (phone numbers, Wi-Fi settings, contact cards) are shown as text and never acted on automatically.
5. Code contents are untrusted input: they are bounded in length, never executed, and not stored apart from the page image that contains them.
6. A code that cannot be decoded is reported as unreadable; it is not an error for the page.

## 6. Commands

The capture screen uses the commands of `brick-scan-mvp.md` section 6. It adds one:

| Command | Input | Output | Failures |
| --- | --- | --- | --- |
| `scan.capture.detect_preview` | reduced preview frame | four corners or none | damaged |

A capture session is held as pages stored with no document yet. Finishing calls `scan.document.create` with those pages; discarding deletes them. Two more commands follow from CW3.4:

| Command | Input | Output | Failures |
| --- | --- | --- | --- |
| `scan.capture.pending` | — | pages stored without a document, in capture order | — |
| `scan.capture.discard` | pages | — | not found |

Added on 2026-12-09:

| Command | Input | Output | Failures |
| --- | --- | --- | --- |
| `scan.capture.save_single` | one captured page, destination folder | new document (batch mode, CB7) | storage full, document limit |
| `scan.page.compose_id_card` | front capture, back capture or none, paper size | page | invalid corners, not found |
| `scan.page.read_codes` | page or captured image | list of decoded code contents, possibly empty | damaged |

## 7. Data (proposal, human-locked)

A captured page before the session finishes is a Page (migration 0004) with no document, plus its session order. The owner decides whether this is a nullable document on Page or a separate pending-capture entity. Pending pages are removed only by finishing, discarding, or the user's choice at next launch.

ID card mode (CB8) needs a page that refers to two source captures, each with its original and corners (MVP section 7, M3 row). Batch mode and QR reading store nothing new.

## 8. Acceptance checks

1. With camera permission denied, every scan entry point leads to a screen from which import completes.
2. Capturing N pages and finishing gives a document with N pages in tray order.
3. Retaking page k of N keeps N pages and changes only page k.
4. Discarding a session leaves storage holding the same set of files as before the session started.
5. Ending the app with K pages in a session and relaunching offers those K pages, and choosing "keep" gives a document with K pages.
6. No readable image file exists in the app's storage or cache after a capture is shown (checked with a marker pattern in the captured scene, as in MVP acceptance 9).
7. A synthetic sequence of preview frames where the page is missing from one frame keeps the outline shown; a sequence where it is missing for the settling period hides it.
8. The capture screen opened without a camera device offers import and does not show the permission explanation.
9. With automatic capture on, a synthetic frame sequence with no outline never fires a capture, and a sequence with one steady page fires exactly one.
10. In batch mode, N captures give N documents of one page each, in the destination folder.
11. An ID card page made from synthetic front and back cards has two card areas whose proportions match ID-1 within rounding, and each area matches its side.
12. A generated QR code with known text decodes to that text with the network disabled, and a page with no code returns an empty list.

## 9. Open questions for the owner

1. Answered 2026-12-09: the default title is built from the date and the page count (MVP B14).
2. Should a capture sound be played at all, given platform rules differ by country?
3. Answered 2026-12-09: automatic capture is on by default, with an off switch (CB6.1).

## 10. Sources

| Source | Used for | Date |
| --- | --- | --- |
| Owner-approved plan "Brick apps plan", section A | Scope of this spec, automatic capture deferred | 2026-12-08 |
| Apple Human Interface Guidelines, privacy and permission requests | Asking at the moment of use with a prior explanation | 2026-12-08 |
| Android developer documentation, requesting runtime permissions | Denial and "don't ask again" handling | 2026-12-08 |
| WCAG 2.2 | Announcing state changes, labelled controls | 2026-12-08 |
| Owner-approved feature review of public store listings, help pages and published reviews | Automatic capture in M3, batch mode, ID card mode, QR code reading | 2026-12-09 |
| ISO/IEC 7810 (identification card sizes), public summary | ID-1 and ID-3 proportions | 2026-12-09 |
| ISO/IEC 18004 (QR code), public summary | What a QR code holds | 2026-12-09 |

No competitor application, binary, bundle, source code or screenshot was used.
