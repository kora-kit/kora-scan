use crate::markfont::MarkFont;
use crate::typeset::Run;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub(crate) struct Style {
    pub(crate) strong: bool,
    pub(crate) slanted: bool,
    pub(crate) code: bool,
}

impl Style {
    pub(crate) fn of(run: &Run) -> Self {
        Self {
            strong: run.strong,
            slanted: run.slanted,
            code: run.code,
        }
    }
}

#[derive(Debug, Clone, PartialEq)]
pub(crate) struct Segment {
    pub(crate) style: Style,
    pub(crate) text: String,
    pub(crate) x: f64,
    pub(crate) width: f64,
}

pub(crate) type Line = Vec<Segment>;

pub(crate) struct Wrapper<'a> {
    font: &'a MarkFont,
    size: f64,
    width: f64,
    keep_spaces: bool,
    lines: Vec<Line>,
    pen: f64,
}

impl<'a> Wrapper<'a> {
    pub(crate) fn new(font: &'a MarkFont, size: f64, width: f64, keep_spaces: bool) -> Self {
        Self {
            font,
            size,
            width: width.max(size),
            keep_spaces,
            lines: vec![Vec::new()],
            pen: 0.0,
        }
    }

    pub(crate) fn feed(&mut self, text: &str, style: Style) {
        let mut word = String::new();
        for character in text.chars() {
            match character {
                '\n' => {
                    self.word(&word, style);
                    word.clear();
                    self.new_line();
                }
                ' ' => {
                    self.word(&word, style);
                    word.clear();
                    self.space(style);
                }
                other => word.push(other),
            }
        }
        self.word(&word, style);
    }

    pub(crate) fn finish(self) -> Vec<Line> {
        self.lines
    }

    fn measure(&self, text: &str) -> f64 {
        text.chars().map(|character| self.font.advance(character)).sum::<f64>() * self.size
    }

    fn word(&mut self, word: &str, style: Style) {
        if word.is_empty() {
            return;
        }
        let width = self.measure(word);
        if self.pen > 0.0 && self.pen + width > self.width {
            self.new_line();
        }
        if width <= self.width {
            self.put(word, style, width);
            return;
        }
        let mut buffer = [0_u8; 4];
        for character in word.chars() {
            let one = self.font.advance(character) * self.size;
            if self.pen > 0.0 && self.pen + one > self.width {
                self.new_line();
            }
            self.put(character.encode_utf8(&mut buffer), style, one);
        }
    }

    fn space(&mut self, style: Style) {
        if self.pen == 0.0 && !self.keep_spaces {
            return;
        }
        let width = self.font.advance(' ') * self.size;
        if self.pen + width > self.width {
            self.new_line();
            return;
        }
        self.put(" ", style, width);
    }

    fn new_line(&mut self) {
        self.lines.push(Vec::new());
        self.pen = 0.0;
    }

    fn put(&mut self, text: &str, style: Style, width: f64) {
        let pen = self.pen;
        self.pen += width;
        let Some(line) = self.lines.last_mut() else {
            return;
        };
        match line.last_mut() {
            Some(segment) if segment.style == style => {
                segment.text.push_str(text);
                segment.width += width;
            }
            _ => line.push(Segment {
                style,
                text: text.to_owned(),
                x: pen,
                width,
            }),
        }
    }
}
