use brick_scan_pdf::{
    Block, MAX_TABLE_COLUMNS, MAX_TYPESET_PAGES, PdfError, Run, SheetSize, inspect, page_texts, render_page, typeset,
};

const FONT: &[u8] = include_bytes!("../../../brick-scan-imaging/assets/fonts/NotoSans-Regular.ttf");

fn plain(text: &str) -> Vec<Run> {
    vec![Run {
        text: text.to_owned(),
        ..Run::default()
    }]
}

fn paragraph(text: &str) -> Block {
    Block::Paragraph { runs: plain(text) }
}

fn ink(bytes: &[u8], page: usize) -> usize {
    render_page(bytes, page, 600)
        .unwrap()
        .pixels()
        .filter(|pixel| pixel.0[0] < 128)
        .count()
}

fn dark_columns(bytes: &[u8]) -> (u32, u32, u32) {
    let image = render_page(bytes, 0, 800).unwrap();
    let dark: Vec<u32> = (0..image.width())
        .filter(|x| (0..image.height()).any(|y| image.get_pixel(*x, y).0[0] < 128))
        .collect();
    (*dark.first().unwrap(), *dark.last().unwrap(), image.width())
}

#[test]
fn a_paragraph_becomes_one_page_of_the_chosen_size_with_its_words() {
    for (size, points) in [(SheetSize::A4, (595.276, 841.89)), (SheetSize::Letter, (612.0, 792.0))] {
        let bytes = typeset(&[paragraph("Rent is due on the first.")], size, FONT).unwrap();
        let outline = inspect(&bytes, 10).unwrap();
        assert_eq!(outline.pages.len(), 1);
        assert!(
            (outline.pages[0].width - points.0).abs() < 0.01,
            "{:?}",
            outline.pages[0]
        );
        assert!(
            (outline.pages[0].height - points.1).abs() < 0.01,
            "{:?}",
            outline.pages[0]
        );
        assert!(page_texts(&bytes)[0].contains("Rent is due on the first."));
        assert!(ink(&bytes, 0) > 50);
    }
}

#[test]
fn long_text_wraps_inside_the_margins() {
    let words = "margin ".repeat(400);
    let bytes = typeset(&[paragraph(&words)], SheetSize::A4, FONT).unwrap();
    assert_eq!(inspect(&bytes, 10).unwrap().pages.len(), 1);
    let (first, last, width) = dark_columns(&bytes);
    assert!(first > width / 20, "{first} of {width}");
    assert!(last < width - width / 20, "{last} of {width}");
    assert!(last - first > width / 2, "{first}..{last} of {width}");
}

#[test]
fn a_word_wider_than_the_page_is_broken_and_nothing_is_lost() {
    let word = "x".repeat(700);
    let bytes = typeset(&[paragraph(&word)], SheetSize::A4, FONT).unwrap();
    let (_, last, width) = dark_columns(&bytes);
    assert!(last < width - width / 20, "{last} of {width}");
    let shown: usize = page_texts(&bytes)[0].chars().filter(|c| *c == 'x').count();
    assert_eq!(shown, 700);
}

#[test]
fn text_runs_on_to_as_many_pages_as_it_needs() {
    let blocks: Vec<Block> = (0..200)
        .map(|n| paragraph(&format!("Paragraph number {n} ends here.")))
        .collect();
    let bytes = typeset(&blocks, SheetSize::A4, FONT).unwrap();
    let pages = inspect(&bytes, 100).unwrap().pages.len();
    assert!((4..=12).contains(&pages), "{pages}");
    let texts = page_texts(&bytes);
    assert!(texts[0].contains("Paragraph number 0 ends here."));
    assert!(texts[pages - 1].contains("Paragraph number 199 ends here."));
    for page in 0..pages {
        assert!(ink(&bytes, page) > 50, "page {page}");
    }
}

#[test]
fn lines_keep_their_breaks_and_their_leading_spaces() {
    let lines = vec!["one".to_owned(), String::new(), "    indented".to_owned()];
    let flat = typeset(
        &[Block::Lines {
            lines: vec!["indented".to_owned()],
            code: false,
        }],
        SheetSize::A4,
        FONT,
    )
    .unwrap();
    let kept = typeset(
        &[Block::Lines {
            lines: vec!["    indented".to_owned()],
            code: false,
        }],
        SheetSize::A4,
        FONT,
    )
    .unwrap();
    assert!(dark_columns(&kept).0 > dark_columns(&flat).0);
    let bytes = typeset(&[Block::Lines { lines, code: false }], SheetSize::A4, FONT).unwrap();
    let text = &page_texts(&bytes)[0];
    assert!(text.contains("one") && text.contains("indented"), "{text:?}");
}

#[test]
fn headings_strong_slanted_and_code_text_all_draw_differently() {
    let run = |strong, slanted, code| {
        vec![Run {
            text: "Same words here".to_owned(),
            strong,
            slanted,
            code,
        }]
    };
    let page = |block: Block| render_page(&typeset(&[block], SheetSize::A4, FONT).unwrap(), 0, 900).unwrap();
    let normal = page(Block::Paragraph {
        runs: run(false, false, false),
    });
    let strong = page(Block::Paragraph {
        runs: run(true, false, false),
    });
    let slanted = page(Block::Paragraph {
        runs: run(false, true, false),
    });
    let code = page(Block::Paragraph {
        runs: run(false, false, true),
    });
    let heading = page(Block::Heading {
        level: 1,
        runs: run(false, false, false),
    });
    let dark = |image: &image::RgbImage| image.pixels().filter(|pixel| pixel.0[0] < 128).count();
    let tinted = |image: &image::RgbImage| image.pixels().filter(|pixel| (200..250).contains(&pixel.0[0])).count();
    assert!(dark(&strong) > dark(&normal), "{} {}", dark(&strong), dark(&normal));
    assert_ne!(slanted, normal);
    assert!(tinted(&code) > tinted(&normal) + 100);
    assert!(dark(&heading) > dark(&strong));
}

#[test]
fn list_items_hang_after_their_markers_and_nest_by_depth() {
    let item = |depth, marker: &str| Block::Item {
        depth,
        marker: marker.to_owned(),
        runs: plain("Bring the signed copy"),
    };
    let outer = typeset(&[item(0, "1.")], SheetSize::A4, FONT).unwrap();
    let inner = typeset(&[item(2, "\u{2022}")], SheetSize::A4, FONT).unwrap();
    assert!(dark_columns(&inner).0 > dark_columns(&outer).0);
    let text = &page_texts(&outer)[0];
    assert!(
        text.contains("1.") && text.contains("Bring the signed copy"),
        "{text:?}"
    );
}

#[test]
fn a_table_shows_every_cell_and_a_code_block_is_shaded() {
    let cell = |text: &str| plain(text);
    let table = Block::Table {
        rows: vec![
            vec![cell("Item"), cell("Price")],
            vec![cell("Paper"), cell("4.20")],
            vec![cell("Ink that needs a rather long description to wrap"), cell("19.00")],
        ],
    };
    let code = Block::Lines {
        lines: vec!["fn main() {".to_owned(), "    run();".to_owned(), "}".to_owned()],
        code: true,
    };
    let bytes = typeset(&[table, Block::Rule, code], SheetSize::Letter, FONT).unwrap();
    let text = &page_texts(&bytes)[0];
    for word in ["Item", "Price", "Paper", "4.20", "description", "19.00", "run();"] {
        assert!(text.contains(word), "{word} in {text:?}");
    }
    let image = render_page(&bytes, 0, 900).unwrap();
    let shaded = image.pixels().filter(|pixel| (200..250).contains(&pixel.0[0])).count();
    assert!(shaded > 2000, "{shaded}");
}

#[test]
fn a_character_the_font_cannot_show_is_refused_instead_of_dropped() {
    for text in ["Total \u{4EF7}\u{683C}", "Fine \u{1F600}", "bell \u{7} here"] {
        assert_eq!(
            typeset(&[paragraph(text)], SheetSize::A4, FONT),
            Err(PdfError::UnsupportedText),
            "{text:?}"
        );
    }
    let accents = "Zażółć gęślą jaźń, Ελληνικά, Кириллица, façade — “quoted” €";
    let bytes = typeset(&[paragraph(accents)], SheetSize::A4, FONT).unwrap();
    assert!(page_texts(&bytes)[0].contains("Ελληνικά"));
}

#[test]
fn nothing_to_show_and_too_much_to_show_are_both_refused() {
    assert_eq!(typeset(&[], SheetSize::A4, FONT), Err(PdfError::NoPages));
    let lines = vec![String::from("line"); 60 * (MAX_TYPESET_PAGES + 2)];
    assert!(matches!(
        typeset(&[Block::Lines { lines, code: false }], SheetSize::A4, FONT),
        Err(PdfError::TooManyPages { .. })
    ));
}

#[test]
fn a_table_too_wide_or_with_a_row_taller_than_a_page_is_refused() {
    let wide = Block::Table {
        rows: vec![vec![plain("a"); MAX_TABLE_COLUMNS + 1]],
    };
    assert_eq!(typeset(&[wide], SheetSize::A4, FONT), Err(PdfError::TableTooLarge));
    let widest = Block::Table {
        rows: vec![vec![plain("a"); MAX_TABLE_COLUMNS]],
    };
    assert!(typeset(&[widest], SheetSize::A4, FONT).is_ok());
    let tall = Block::Table {
        rows: vec![vec![plain(&"word ".repeat(4000)), plain("b")]],
    };
    assert_eq!(typeset(&[tall], SheetSize::A4, FONT), Err(PdfError::TableTooLarge));
}

#[test]
fn a_heading_is_not_left_alone_at_the_foot_of_a_page() {
    let mut blocks = vec![Block::Lines {
        lines: vec![String::from("filler"); 46],
        code: false,
    }];
    blocks.push(Block::Heading {
        level: 2,
        runs: plain("Next part"),
    });
    blocks.push(paragraph("Body under the heading."));
    let bytes = typeset(&blocks, SheetSize::A4, FONT).unwrap();
    let texts = page_texts(&bytes);
    assert_eq!(texts.len(), 2);
    assert!(texts[1].contains("Next part") && texts[1].contains("Body under the heading."));
}
