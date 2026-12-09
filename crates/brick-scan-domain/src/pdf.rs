use pdf_writer::{Content, Filter, Finish, Name, Pdf, Rect, Ref, TextStr};

pub const A4_POINTS: (f32, f32) = (595.276, 841.89);
pub const LETTER_POINTS: (f32, f32) = (612.0, 792.0);
pub const MARGIN_POINTS: f32 = 24.0;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum Paper {
    FitImage,
    A4,
    Letter,
}

impl Paper {
    pub fn from_name(name: &str) -> Option<Self> {
        match name {
            "fit_image" => Some(Self::FitImage),
            "a4" => Some(Self::A4),
            "letter" => Some(Self::Letter),
            _ => None,
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Placement {
    pub page: (f32, f32),
    pub origin: (f32, f32),
    pub size: (f32, f32),
}

pub fn place(paper: Paper, width: u32, height: u32, physical: Option<(f32, f32)>) -> Placement {
    let (w, h) = (width.max(1) as f32, height.max(1) as f32);
    let sheet = match paper {
        Paper::FitImage if let Some(page) = physical => {
            return Placement {
                page,
                origin: (0.0, 0.0),
                size: page,
            };
        }
        Paper::FitImage => {
            let scale = A4_POINTS.1 / w.max(h);
            return Placement {
                page: (w * scale, h * scale),
                origin: (0.0, 0.0),
                size: (w * scale, h * scale),
            };
        }
        Paper::A4 => A4_POINTS,
        Paper::Letter => LETTER_POINTS,
    };
    let room = (sheet.0 - 2.0 * MARGIN_POINTS, sheet.1 - 2.0 * MARGIN_POINTS);
    let scale = (room.0 / w).min(room.1 / h);
    let size = (w * scale, h * scale);
    Placement {
        page: sheet,
        origin: ((sheet.0 - size.0) / 2.0, (sheet.1 - size.1) / 2.0),
        size,
    }
}

pub struct PdfBuilder {
    pdf: Pdf,
    paper: Paper,
    next: i32,
    pages: Vec<Ref>,
    placements: Vec<Placement>,
}

const CATALOG: Ref = Ref::new(1);
const PAGE_TREE: Ref = Ref::new(2);
const INFO: Ref = Ref::new(3);
const IMAGE: Name<'static> = Name(b"Im1");

impl PdfBuilder {
    pub fn new(paper: Paper) -> Self {
        Self {
            pdf: Pdf::new(),
            paper,
            next: 4,
            pages: Vec::new(),
            placements: Vec::new(),
        }
    }

    pub fn placements(&self) -> &[Placement] {
        &self.placements
    }

    fn allocate(&mut self) -> Ref {
        let id = Ref::new(self.next);
        self.next += 1;
        id
    }

    pub fn add_jpeg_page(&mut self, jpeg: &[u8], width: u32, height: u32, physical: Option<(f32, f32)>) {
        let (page_id, image_id, content_id) = (self.allocate(), self.allocate(), self.allocate());
        let placement = place(self.paper, width, height, physical);
        let mut page = self.pdf.page(page_id);
        page.media_box(Rect::new(0.0, 0.0, placement.page.0, placement.page.1));
        page.parent(PAGE_TREE);
        page.contents(content_id);
        page.resources().x_objects().pair(IMAGE, image_id);
        page.finish();
        let mut image = self.pdf.image_xobject(image_id, jpeg);
        image.filter(Filter::DctDecode);
        image.width(i32::try_from(width).unwrap_or(i32::MAX));
        image.height(i32::try_from(height).unwrap_or(i32::MAX));
        image.color_space().device_rgb();
        image.bits_per_component(8);
        image.finish();
        let mut content = Content::new();
        content.save_state();
        content.transform([
            placement.size.0,
            0.0,
            0.0,
            placement.size.1,
            placement.origin.0,
            placement.origin.1,
        ]);
        content.x_object(IMAGE);
        content.restore_state();
        self.pdf.stream(content_id, &content.finish());
        self.pages.push(page_id);
        self.placements.push(placement);
    }

    pub fn finish(mut self, title: &str, producer: &str) -> Vec<u8> {
        self.pdf.catalog(CATALOG).pages(PAGE_TREE);
        let count = i32::try_from(self.pages.len()).unwrap_or(i32::MAX);
        self.pdf.pages(PAGE_TREE).kids(self.pages.iter().copied()).count(count);
        self.pdf
            .document_info(INFO)
            .title(TextStr(title))
            .producer(TextStr(producer));
        self.pdf.finish()
    }
}
