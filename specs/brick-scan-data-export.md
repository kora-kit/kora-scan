# Brick Scan data archive — behavioural specification

Status: draft for owner review. Companion to `brick-scan-mvp.md` (principle 7, B9.4, suite rules 28 and 38). Written with the `brick-clean-room-spec` skill. Behaviour only: no code, no algorithm taken from another implementation, no wording, artwork or names from another product. No competitor app was operated, unpacked or inspected to write it.

MUST, SHOULD and MAY are used as in RFC 2119.

## 1. Scope

In scope: exporting all of the user's data, or chosen folders, into one open, versioned archive; importing such an archive; refusing archives from a newer version.

Out of scope: cloud backup, automatic or scheduled export, syncing between devices, partial restore of single pages.

## 2. Principles

1. The user owns their data. The archive is free, never behind the unlock (suite rule 38, MVP B11.1).
2. The format is open: a ZIP container of plain files that a person can read with ordinary tools, described fully in this spec.
3. The archive is versioned. A reader refuses a newer version and names the writer (suite rule 28).
4. The archive is plain, not encrypted, unless the owner decides otherwise (MVP open question 3). The app says so clearly before export, because the archive leaves encrypted storage.
5. Import never deletes or overwrites existing data.

## 3. Jobs

- D1. When I change phones or stop using the app, I want all my documents out in a form I can open anywhere.
- D2. When I come back, I want to bring an archive back in exactly as it was.

## 4. Workflows

### DW1. Export

1. From settings, the user chooses export data, then everything or chosen folders (documents in no folder are a choice of their own).
2. The app explains that the archive is not encrypted and anyone with the file can read it.
3. The user confirms. The archive is built with progress (MVP B12) and can be cancelled; a cancelled export leaves no file.
4. The app hands the finished file to the system save or share sheet. A copy is not kept by the app after hand-off, except in encrypted storage for the duration of the hand-off.

### DW2. Import

1. From settings, the user chooses import data and picks an archive file.
2. The app reads the manifest and shows what it contains: counts of folders, documents and pages, the app version that wrote it, and the date.
3. The user confirms. Import runs with progress and can be cancelled; cancelled import keeps what finished and reports the rest.
4. Folders whose names already exist get the imported documents added; names compare as in W3.1. Documents are always added as new documents, even if an equal document exists.
5. At the end, a report lists what was imported and anything refused, with reasons.

## 5. Behaviours

### DB1. Container

1. The archive is a ZIP file with the extension `.brickscan.zip`.
2. Entries use only relative paths without `..`, absolute paths, links or devices. On import, any other entry makes the whole archive refused as damaged.
3. Paths inside are built from ids, not from titles, so no user text needs escaping in paths.

### DB2. Layout

1. `manifest.json` at the root, always the first entry.
2. For each document, a folder `documents/<document id>/` holding:
   - `document.json` with the document's fields;
   - `pages/<position>-<page id>.<ext>` with each page's original image, or for an imported PDF `source.pdf`;
   - `text/<page id>.json` with the page's recognised text, when it has any;
   - `export.pdf`, the document as exported with its current looks, rotation and text layer, so the archive is useful without this app.
3. `signatures/<signature id>.png` for saved signatures.

### DB3. Manifest

1. Fields: `format` with the fixed value `brick-scan-archive`, `version` (an integer, starting at 1), `writer` (app name and version), `created` (UTC time), counts, and the list of folders with id and name.
2. `document.json` fields: id, folder id or none, title, kind, created and changed times, and pages in order with id, file name, corners, look, quarter turns and source page number for imported PDFs.
3. Text files: language, recogniser version, and lines with box, text and confidence.
4. All numbers are finite (suite rule 28). Times are integers in milliseconds since the Unix epoch, UTC. Text is UTF-8.
5. Unknown fields are ignored on import, so a later minor addition does not break older readers; anything that changes meaning raises `version`.

### DB4. Version rules

1. An archive with a `version` greater than the reader supports is refused before anything is imported, with a message that names the writer and asks the user to update the app (MVP B9.4).
2. An archive with an older version is imported by converting it in memory; the file is not modified.
3. A missing or wrong `format` value is refused as not an archive of this app.

### DB5. Import safety

1. The archive is untrusted. The total uncompressed size and entry count are bounded before extraction; an archive that would exceed the limits of MVP B10 or the free storage is refused before writing.
2. Each image and PDF inside is checked exactly as an import from files (pdf-tools TB1). A refused item is reported and the rest continue.
3. Ids in the archive are not trusted to be unique on this device: imported items get new ids, and references inside the archive are mapped.
4. Stored data is written in the same encrypted form as any other data; nothing extracted is left in readable temporary files.

### DB6. Round trip

1. Exporting everything and importing the archive into an empty app gives the same folders, documents, titles, page order, corners, looks, rotation and text (MVP acceptance 17).
2. Signatures placed on documents are part of those documents' pages and come back with them. Saved signatures come back as saved signatures.

## 6. Commands

From `brick-scan-mvp.md` section 6: `scan.data.export`, `scan.data.import`, `scan.job.cancel`. Added by this spec:

| Command | Input | Output | Failures |
| --- | --- | --- | --- |
| `scan.data.inspect` | archive file | manifest summary: counts, writer, date, version | newer version, not an archive, damaged |

## 7. Data (proposal, human-locked)

No new stored entity. A running export or import is a Job (migration 0007).

## 8. Acceptance checks

1. MVP acceptance 17.
2. An archive whose manifest says a newer version is refused with the writer named, and storage holds the same bytes before and after.
3. An archive containing an entry with `..` in its path is refused and nothing is written.
4. Importing the same archive twice gives two copies of each document and changes no document that existed before.
5. Every `export.pdf` in an archive opens in an independent reader with the document's page count.
6. A cancelled export leaves no file at the chosen place.
7. An archive written by version N and read by a reader of version N gives the same manifest values it was written with.

## 9. Open questions for the owner

1. Plain or passphrase-encrypted archive (also MVP open question 3)? Proposed: plain, with the warning in DW1.2, because an encrypted archive is no longer readable "anywhere".
2. Should the archive include the rendered look images as well as the originals? Proposed: no; `export.pdf` already carries them and originals keep full quality.

## 10. Sources

| Source | Used for | Date |
| --- | --- | --- |
| Owner-approved plan "Brick apps plan", section A | Archive contents and refusal of newer versions | 2026-12-08 |
| PKWARE APPNOTE (ZIP file format specification) | Container, entry paths | 2026-12-08 |
| RFC 8259 (JSON) | Manifest and metadata files | 2026-12-08 |
| Brick suite rules 28 and 38 | Versioning and free export | 2026-12-08 |

No competitor application, binary, bundle, source code or screenshot was used.
