# Brick Scan photo finder — behavioural specification

Status: draft for owner review, version 1.1. Companion to `brick-scan-mvp.md` (W2, B2, B11, section 12), `brick-scan-pdf-tools.md` (TW1, TB1) and `brick-scan-capture.md` (CB1). Written with the `brick-clean-room-spec` skill. Behaviour only: no code, no algorithm taken from another implementation, no wording, artwork or names from another product. No competitor app was operated, unpacked or inspected to write it.

MUST, SHOULD and MAY are used as in RFC 2119.

## 1. Scope

In scope, version 1.1 and free (MVP B11): looking through the device's photo library, on the device, for photos that show documents, receipts, cards or whiteboards; listing them; and importing the ones the user picks as scans.

Out of scope: deleting, moving or editing photos in the library; watching the library in the background; screenshots and videos; cloud-only photos that are not on the device; recognising what kind of document a photo shows.

## 2. Principles

1. The library is read only. The app never deletes, changes, moves or tags a photo in it.
2. Everything runs on the device with no network request (MVP principle 1). Photos that exist only in a cloud library are skipped, never downloaded.
3. Nothing about a photo leaves the library except what the user imports. Thumbnails shown during review are kept in memory or encrypted storage only (MVP B9.2).
4. Permission is asked at the moment of use, with an explanation first, and limited or denied access leads to a usable screen (suite rule 49).
5. Finding only proposes. A photo becomes a document only when the user picks it.

## 3. Jobs

- F1. When I took photos of papers months ago with the normal camera, I want the app to find them, so that I can keep them as proper scans.
- F2. When I am done reviewing, I want the app to stop suggesting photos I already turned down.

## 4. Workflows

### FW1. Find

1. From import, the user chooses find documents in photos.
2. The first time, the app explains what it does: it looks through photos on this device, on the device only, and changes nothing in the library. The user continues to the system request or cancels.
3. With full access, the app looks through the library, newest first, with progress as photos checked out of total, and can be stopped at any time. Results appear as they are found.
4. With limited access (the platform lets the user share only some photos), the app looks only through the shared photos, says that it can see only those, and offers the system way to change the selection.
5. With access denied, the app says the photo library is off for this app, offers the ordinary import of chosen photos (pdf-tools TW1), which works without library access on platforms that offer a system picker, and offers the system settings.
6. The user can limit the search to a date range before starting. The default is the last 12 months.

### FW2. Review and import

1. Results are a grid of thumbnails with the detected page outline drawn on each, newest first, grouped by month.
2. The user selects photos and chooses import. Photos picked together can become one document each (the default) or one document together, in date order.
3. Imported photos go through corner detection and the page editor exactly as other imported images (MVP W2, pdf-tools TW1.3), and are checked by the same limits (MVP B10, pdf-tools TB1).
4. The user can dismiss photos. Dismissed and imported photos are not proposed again by later searches. The user can clear this memory in settings.
5. Leaving the results keeps nothing but the imported documents and the dismissed and imported marks.

## 5. Behaviours

### FB1. What counts as a document photo

1. A photo is proposed when page detection (MVP B2) finds a page-like quadrilateral covering a substantial part of the photo, and the area inside has the high-contrast, line-structured appearance of printed or written text.
2. The check runs on a reduced copy of each photo; full images are read only when the user imports.
3. The check SHOULD find at least nine in ten photos of a single flat document against a contrasting background in the acceptance set, and SHOULD propose no more than one in ten photos of scenes without documents.
4. A photo already imported into the app, or dismissed, is not proposed again (FW2.4). Matching is by the platform's photo identifier, not by content.

### FB2. Running

1. Finding runs only while the app is open and the find screen or its progress is visible; it does not run as a background service (as text spec RB1.2).
2. It reads photos one at a time with bounded memory, so a library of 50,000 photos can be searched without running out of memory.
3. Checking a photo SHOULD take under 50 ms on a mid-range phone, so 1,000 photos take under a minute.
4. Stopping keeps the results found so far. Starting again continues where the last search stopped within the same date range, unless the user starts afresh.
5. Photos the platform cannot deliver (cloud only, unreadable, unsupported type) are skipped and counted as skipped, not reported one by one.

### FB3. Privacy

1. The photo identifiers of dismissed and imported photos are stored encrypted. No thumbnail, location or other photo metadata is stored.
2. Photo location and camera data are not copied into imported documents or their exports (pdf-tools TB2.7).
3. Results of a search are not stored; they are rebuilt by searching again.

## 6. Commands

| Command | Input | Output | Failures |
| --- | --- | --- | --- |
| `scan.finder.check` | reduced photo image | page corners or none, and whether it looks like a document | damaged |
| `scan.finder.mark` | photo identifiers, imported or dismissed | — | — |
| `scan.finder.known` | photo identifiers | the subset already imported or dismissed | — |
| `scan.finder.forget` | — | count cleared | — |

Walking the library and reading photos is platform work done in the app's data layer behind a repository interface with an in-memory fake (suite rule 18); each reduced photo is handed to `scan.finder.check`. Import uses `scan.import.batch` (pdf-tools section 6) with the picked photos.

## 7. Data (proposal, human-locked)

| Entity | Fields |
| --- | --- |
| Known photo | platform photo identifier, state (imported or dismissed), marked time |

Identifiers are per device; the data archive does not carry this entity, because identifiers do not move between devices.

## 8. Acceptance checks

1. Against a generated set of document photos and scene photos placed in a test photo source, the finder proposes the document photos and not the scenes, within the FB1.3 rates.
2. After a search and an import, the test photo source holds the same photos with the same bytes as before.
3. A dismissed photo is not proposed by a second search; after forgetting, it is.
4. With limited access, only the shared photos are checked.
5. With access denied, the ordinary import of chosen photos completes.
6. Stopping halfway and starting again checks only the photos not yet checked.
7. The finder runs with the network disabled, and a photo marked as cloud only is skipped and counted.
8. No file in the app's storage contains a marker taken from a photo that was checked but not imported.

## 9. Open questions for the owner

None blocking. Calls made under the owner's delegation on 2026-12-09, with the recommended option:

1. The check uses the existing page detection plus a simple text-appearance test, with no trained model (as retouch spec principle 6).
2. Default search window is the last 12 months, so a first search is quick; the user can widen it.
3. Library access in Flutter: use an existing plugin only if its licence and its dependencies' licences are in the `deny.toml` allowlist (suite rule 12) and it reads without network access; otherwise write a small platform channel. The implementer records the check in the commit that adds it (suite rule 14).

## 10. Sources

| Source | Used for | Date |
| --- | --- | --- |
| Owner-approved feature review of public store listings, help pages and published reviews | The feature and its place in 1.1 | 2026-12-09 |
| Apple developer documentation, PhotoKit and limited photo library access | Full and limited access, cloud-only assets | 2026-12-09 |
| Android developer documentation, photo picker and partial access to media (Android 14) | Partial access and the system picker | 2026-12-09 |
| Apple Human Interface Guidelines and Android documentation on permission requests | Asking at the moment of use | 2026-12-09 |

No competitor application, binary, bundle, source code or screenshot was used.
