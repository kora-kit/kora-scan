use brick_scan_domain::MAX_TEXT_FILE_BYTES;
use brick_scan_domain::text_blocks::{decode_text, markdown_blocks, plain_blocks};
use brick_scan_pdf::{Block, Run};

use crate::documents::{failure_code, stored_files};
use crate::open;
use crate::pdf_import::write;

const NOTES: &str = "# Moving day\n\nBring the **signed** lease and the *spare* keys.\n\n\
- boxes\n- tape\n  1. wide\n  2. narrow\n\n```\nkeys = 2\n  spare = 1\n```\n\n---\n\n\
| Room | Boxes |\n| --- | --- |\n| Kitchen | 12 |\n| Hall | 3 |\n";

fn plain(text: &str) -> Run {
    Run {
        text: text.to_owned(),
        ..Run::default()
    }
}

fn dark_pixels(jpeg: &[u8]) -> usize {
    image::load_from_memory(jpeg)
        .unwrap()
        .to_rgb8()
        .pixels()
        .filter(|pixel| pixel.0[0] < 128)
        .count()
}

#[test]
fn a_text_file_becomes_a_document_whose_page_shows_and_finds_its_words() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let path = write(
        dir.path(),
        "note.txt",
        b"Meter reading\r\n\r\nElectricity 48213 on Monday\r\n",
    );
    let document = engine
        .import_text(path, None, "Meter".into(), "a4".into(), false)
        .unwrap();
    assert!(document.imported_pdf);
    assert_eq!(document.page_count, 1);
    let page = engine.get_document(document.id.clone()).unwrap().pages.remove(0);
    assert!(page.from_pdf);
    assert!(page.height > page.width);
    assert!(dark_pixels(&engine.render_page(page.id, 600).unwrap()) > 100);
    let hits = engine.search_text("48213".into(), None).unwrap();
    assert_eq!(hits.len(), 1);
    assert_eq!(hits[0].document.id, document.id);
}

#[test]
fn markdown_becomes_a_document_with_every_part_findable() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let path = write(dir.path(), "notes.md", NOTES.as_bytes());
    let document = engine
        .import_text(path, None, "Notes".into(), "letter".into(), true)
        .unwrap();
    let page = engine.get_document(document.id).unwrap().pages.remove(0);
    let ratio = f64::from(page.height) / f64::from(page.width);
    assert!((ratio - 792.0 / 612.0).abs() < 0.01, "{ratio}");
    for word in ["Moving", "signed", "spare", "tape", "narrow", "keys", "Kitchen", "Hall"] {
        assert_eq!(engine.search_text(word.into(), None).unwrap().len(), 1, "{word}");
    }
}

#[test]
fn a_long_text_file_runs_over_several_pages() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let text: String = (0..300).map(|n| format!("Line {n} of the inventory\n")).collect();
    let path = write(dir.path(), "long.txt", text.as_bytes());
    let document = engine
        .import_text(path, None, "Inventory".into(), "a4".into(), false)
        .unwrap();
    assert!((5..=9).contains(&document.page_count), "{}", document.page_count);
}

#[test]
fn the_received_text_is_kept_only_in_encrypted_storage() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let path = write(dir.path(), "secret.txt", b"The safe code is 7731");
    engine
        .import_text(path, None, "Safe".into(), "a4".into(), false)
        .unwrap();
    let stored = stored_files(&dir);
    assert_eq!(stored.len(), 1);
    assert!(!stored[0].windows(5).any(|w| w == b"%PDF-"));
    assert!(!stored[0].windows(4).any(|w| w == b"7731"));
}

#[test]
fn each_file_that_cannot_be_set_is_refused_with_its_reason_and_stores_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let too_large = vec![b'a'; usize::try_from(MAX_TEXT_FILE_BYTES).unwrap() + 1];
    let too_long = "line\n".repeat(60 * 502);
    let wide_table = format!("{}\n{}\n", "| a ".repeat(9), "| - ".repeat(9));
    let cases: Vec<(&str, Vec<u8>, bool, &str)> = vec![
        ("large.txt", too_large, false, "scan.text_file.too_large"),
        (
            "latin1.txt",
            vec![b'c', b'a', b'f', 0xE9],
            false,
            "scan.text_file.not_text",
        ),
        (
            "binary.txt",
            vec![b'a', 0, b'b', 0, 0, 1],
            false,
            "scan.text_file.not_text",
        ),
        (
            "odd.txt",
            vec![0xFF, 0xFE, b'a', 0, b'b'],
            false,
            "scan.text_file.not_text",
        ),
        ("blank.txt", b" \n\t\r\n ".to_vec(), false, "scan.text_file.empty"),
        ("blank.md", b"\n\n   \n".to_vec(), true, "scan.text_file.empty"),
        ("empty.txt", Vec::new(), false, "scan.text_file.empty"),
        (
            "cjk.txt",
            "Total 价格 12".as_bytes().to_vec(),
            false,
            "scan.text_file.characters",
        ),
        (
            "smile.md",
            "# Done 😀".as_bytes().to_vec(),
            true,
            "scan.text_file.characters",
        ),
        ("long.txt", too_long.into_bytes(), false, "scan.text_file.too_long"),
        ("wide.md", wide_table.into_bytes(), true, "scan.text_file.table"),
    ];
    for (name, bytes, markdown, code) in cases {
        let path = write(dir.path(), name, &bytes);
        let refused = engine.import_text(path, None, "Title".into(), "a4".into(), markdown);
        assert_eq!(
            refused.err().map(|failure| failure.code).as_deref(),
            Some(code),
            "{name}"
        );
    }
    let good = write(dir.path(), "good.txt", b"fine");
    let attempts = [
        (good.clone(), None, "Title", "fit_image", "scan.pdf.unknown_paper"),
        (good.clone(), None, "Title", "a3", "scan.pdf.unknown_paper"),
        (good.clone(), None, "  ", "a4", "scan.document.invalid_title"),
        (
            good.clone(),
            Some("missing".to_owned()),
            "Title",
            "a4",
            "scan.folder.not_found",
        ),
        (format!("{good}.gone"), None, "Title", "a4", "scan.image.not_found"),
        (
            dir.path().to_string_lossy().into_owned(),
            None,
            "Title",
            "a4",
            "scan.image.not_found",
        ),
    ];
    for (path, folder, title, paper, code) in attempts {
        assert_eq!(
            failure_code(engine.import_text(path, folder, title.into(), paper.into(), false)),
            code,
            "{paper} {title:?}"
        );
    }
    assert!(engine.list_documents(None).unwrap().is_empty());
    assert!(stored_files(&dir).is_empty());
}

#[test]
fn a_file_at_the_size_limit_is_read() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let mut text = "word ".repeat(usize::try_from(MAX_TEXT_FILE_BYTES).unwrap() / 5);
    text.truncate(usize::try_from(MAX_TEXT_FILE_BYTES).unwrap());
    let path = write(dir.path(), "limit.txt", text.as_bytes());
    let document = engine
        .import_text(path, None, "Limit".into(), "a4".into(), false)
        .unwrap();
    assert!(document.page_count > 50, "{}", document.page_count);
}

#[test]
fn text_is_decoded_from_utf8_and_utf16_and_tidied() {
    assert_eq!(decode_text(b"a\r\nb\rc\td").unwrap(), "a\nb\nc    d");
    assert_eq!(decode_text(b"\xEF\xBB\xBFcaf\xC3\xA9").unwrap(), "café");
    assert_eq!(decode_text(b"\xFF\xFEh\x00i\x00").unwrap(), "hi");
    assert_eq!(decode_text(b"\xFE\xFF\x00h\x00i").unwrap(), "hi");
    assert_eq!(decode_text(b"bell\x07 and \x1b[0m").unwrap(), "bell and [0m");
    assert_eq!(decode_text(b"caf\xE9"), None);
    assert_eq!(decode_text(b"a\x00b"), None);
    assert_eq!(decode_text(b"\xFF\xFEh\x00i"), None);
}

#[test]
fn plain_text_keeps_every_line_and_blank_text_gives_nothing() {
    assert_eq!(
        plain_blocks("one\n\n  two\n\n"),
        vec![Block::Lines {
            lines: vec!["one".into(), String::new(), "  two".into()],
            code: false
        }]
    );
    assert!(plain_blocks(" \n \n").is_empty());
    assert!(plain_blocks("").is_empty());
}

#[test]
fn markdown_is_read_into_headings_text_lists_code_rules_and_tables() {
    let blocks = markdown_blocks(NOTES);
    let strong = Run {
        strong: true,
        ..plain("signed")
    };
    let slanted = Run {
        slanted: true,
        ..plain("spare")
    };
    let item = |depth, marker: &str, text: &str| Block::Item {
        depth,
        marker: marker.into(),
        runs: vec![plain(text)],
    };
    let cell = |text: &str| vec![plain(text)];
    assert_eq!(
        blocks,
        vec![
            Block::Heading {
                level: 1,
                runs: vec![plain("Moving day")]
            },
            Block::Paragraph {
                runs: vec![
                    plain("Bring the "),
                    strong,
                    plain(" lease and the "),
                    slanted,
                    plain(" keys.")
                ]
            },
            item(0, "\u{2022}", "boxes"),
            item(0, "\u{2022}", "tape"),
            item(1, "1.", "wide"),
            item(1, "2.", "narrow"),
            Block::Lines {
                lines: vec!["keys = 2".into(), "  spare = 1".into()],
                code: true
            },
            Block::Rule,
            Block::Table {
                rows: vec![
                    vec![cell("Room"), cell("Boxes")],
                    vec![cell("Kitchen"), cell("12")],
                    vec![cell("Hall"), cell("3")],
                ]
            },
        ]
    );
}

#[test]
fn markdown_outside_the_subset_keeps_its_words() {
    let text = |blocks: &[Block]| -> String {
        blocks
            .iter()
            .map(|block| match block {
                Block::Heading { runs, .. } | Block::Paragraph { runs } | Block::Item { runs, .. } => {
                    runs.iter().map(|run| run.text.as_str()).collect::<String>()
                }
                Block::Lines { lines, .. } => lines.join("\n"),
                _ => String::new(),
            })
            .collect::<Vec<_>>()
            .join("|")
    };
    assert_eq!(
        text(&markdown_blocks(
            "See [the form](https://example.org/f) and <https://example.org>."
        )),
        "See the form (https://example.org/f) and https://example.org."
    );
    assert_eq!(
        text(&markdown_blocks("> quoted words\n\n![a plan](plan.png)")),
        "quoted words|a plan"
    );
    assert_eq!(text(&markdown_blocks("first  \nsecond\nthird")), "first\nsecond third");
    assert_eq!(
        text(&markdown_blocks("a <b>raw</b> tag\n\n<div>block</div>\n")),
        "a <b>raw</b> tag|<div>block</div>\n"
    );
    assert_eq!(text(&markdown_blocks("use `let x`; ~~gone~~")), "use let x; ~~gone~~");
    assert_eq!(text(&markdown_blocks("7. seven\n8. eight")), "seven|eight");
    assert_eq!(
        markdown_blocks("7. seven\n8. eight")
            .iter()
            .filter_map(|block| match block {
                Block::Item { marker, .. } => Some(marker.as_str()),
                _ => None,
            })
            .collect::<Vec<_>>(),
        ["7.", "8."]
    );
    assert_eq!(
        text(&markdown_blocks("- one\n\n  still one\n- two")),
        "one|still one|two"
    );
}
