use brick_scan_pdf::{Block, Run};
use pulldown_cmark::{Event, Options, Parser, Tag, TagEnd};

const BULLET: &str = "\u{2022}";

pub fn decode_text(bytes: &[u8]) -> Option<String> {
    let text = match bytes {
        [0xEF, 0xBB, 0xBF, rest @ ..] => std::str::from_utf8(rest).ok()?.to_owned(),
        [0xFF, 0xFE, rest @ ..] => wide(rest, u16::from_le_bytes)?,
        [0xFE, 0xFF, rest @ ..] => wide(rest, u16::from_be_bytes)?,
        _ => std::str::from_utf8(bytes).ok()?.to_owned(),
    };
    if text.contains('\0') {
        return None;
    }
    Some(cleaned(&text))
}

fn wide(bytes: &[u8], unit: fn([u8; 2]) -> u16) -> Option<String> {
    let (pairs, rest) = bytes.as_chunks::<2>();
    if !rest.is_empty() {
        return None;
    }
    let units: Vec<u16> = pairs.iter().map(|pair| unit(*pair)).collect();
    String::from_utf16(&units).ok()
}

fn cleaned(text: &str) -> String {
    let mut out = String::with_capacity(text.len());
    let mut characters = text.chars().peekable();
    while let Some(character) = characters.next() {
        match character {
            '\r' if characters.peek() == Some(&'\n') => {}
            '\r' | '\n' => out.push('\n'),
            '\t' => out.push_str("    "),
            '\u{FEFF}' => {}
            other if other.is_control() => {}
            other => out.push(other),
        }
    }
    out
}

pub fn plain_blocks(text: &str) -> Vec<Block> {
    let lines: Vec<String> = text.trim_end().split('\n').map(str::to_owned).collect();
    if lines.iter().all(|line| line.trim().is_empty()) {
        return Vec::new();
    }
    vec![Block::Lines { lines, code: false }]
}

pub fn markdown_blocks(text: &str) -> Vec<Block> {
    let mut builder = Builder::default();
    for event in Parser::new_ext(text, Options::ENABLE_TABLES) {
        builder.event(event);
    }
    builder.flush();
    builder.blocks
}

#[derive(Default)]
struct Builder {
    blocks: Vec<Block>,
    runs: Vec<Run>,
    strong: u32,
    slanted: u32,
    heading: Option<u8>,
    lists: Vec<Option<u64>>,
    marker: Option<String>,
    code: Option<String>,
    rows: Vec<Vec<Vec<Run>>>,
    row: Vec<Vec<Run>>,
    links: Vec<(String, usize)>,
}

impl Builder {
    fn event(&mut self, event: Event<'_>) {
        match event {
            Event::Start(tag) => self.start(tag),
            Event::End(tag) => self.end(tag),
            Event::Text(text)
            | Event::Html(text)
            | Event::InlineHtml(text)
            | Event::InlineMath(text)
            | Event::DisplayMath(text) => self.text(&text, false),
            Event::Code(text) => self.text(&text, true),
            Event::SoftBreak => self.text(" ", false),
            Event::HardBreak => self.text("\n", false),
            Event::Rule => {
                self.flush();
                self.blocks.push(Block::Rule);
            }
            _ => {}
        }
    }

    fn start(&mut self, tag: Tag<'_>) {
        match tag {
            Tag::Heading { level, .. } => {
                self.flush();
                self.heading = Some(level as u8);
            }
            Tag::CodeBlock(_) => {
                self.flush();
                self.code = Some(String::new());
            }
            Tag::List(first) => {
                self.flush();
                self.lists.push(first);
            }
            Tag::Item => {
                self.flush();
                self.marker = Some(self.next_marker());
            }
            Tag::Table(_) => self.flush(),
            Tag::Emphasis => self.slanted += 1,
            Tag::Strong => self.strong += 1,
            Tag::Link { dest_url, .. } => self.links.push((dest_url.to_string(), self.runs.len())),
            _ => {}
        }
    }

    fn end(&mut self, tag: TagEnd) {
        match tag {
            TagEnd::CodeBlock => self.end_code(),
            TagEnd::List(_) => {
                self.flush();
                self.lists.pop();
            }
            TagEnd::TableCell => self.row.push(std::mem::take(&mut self.runs)),
            TagEnd::TableHead | TagEnd::TableRow => self.rows.push(std::mem::take(&mut self.row)),
            TagEnd::Table => self.blocks.push(Block::Table {
                rows: std::mem::take(&mut self.rows),
            }),
            TagEnd::Emphasis => self.slanted = self.slanted.saturating_sub(1),
            TagEnd::Strong => self.strong = self.strong.saturating_sub(1),
            TagEnd::Link => self.end_link(),
            TagEnd::Paragraph | TagEnd::Heading(_) | TagEnd::Item | TagEnd::HtmlBlock | TagEnd::BlockQuote(_) => {
                self.flush();
            }
            _ => {}
        }
    }

    fn text(&mut self, text: &str, code: bool) {
        if let Some(block) = &mut self.code {
            block.push_str(text);
            return;
        }
        self.runs.push(Run {
            text: text.to_owned(),
            strong: self.strong > 0,
            slanted: self.slanted > 0,
            code,
        });
    }

    fn end_code(&mut self) {
        let Some(code) = self.code.take() else {
            return;
        };
        let lines = code.trim_end_matches('\n').split('\n').map(str::to_owned).collect();
        self.blocks.push(Block::Lines { lines, code: true });
    }

    fn end_link(&mut self) {
        let Some((address, from)) = self.links.pop() else {
            return;
        };
        let shown: String = self.runs.iter().skip(from).map(|run| run.text.as_str()).collect();
        let bare = address.strip_prefix("mailto:").unwrap_or(&address);
        if address.is_empty() || shown == address || shown == bare {
            return;
        }
        self.text(&format!(" ({address})"), false);
    }

    fn next_marker(&mut self) -> String {
        match self.lists.last_mut() {
            Some(Some(number)) => {
                let marker = format!("{number}.");
                *number = number.saturating_add(1);
                marker
            }
            _ => BULLET.to_owned(),
        }
    }

    fn flush(&mut self) {
        let runs = std::mem::take(&mut self.runs);
        let heading = self.heading.take();
        if runs.iter().all(|run| run.text.trim().is_empty()) {
            return;
        }
        let block = match (heading, self.lists.len()) {
            (Some(level), _) => Block::Heading { level, runs },
            (None, 0) => Block::Paragraph { runs },
            (None, depth) => Block::Item {
                depth: u8::try_from(depth - 1).unwrap_or(u8::MAX),
                marker: self.marker.take().unwrap_or_default(),
                runs,
            },
        };
        self.blocks.push(block);
    }
}
