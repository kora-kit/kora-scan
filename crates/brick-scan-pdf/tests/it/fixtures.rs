use lopdf::encryption::{EncryptionState, EncryptionVersion};
use lopdf::{Document, Object, Permissions, StringFormat};
use pdf_writer::{Content, Finish, Pdf, Rect, Ref};

pub fn red_box_pdf(pages: usize, width: f32, height: f32) -> Vec<u8> {
    box_pdf(pages, width, height, [1.0, 0.0, 0.0])
}

pub fn box_pdf(pages: usize, width: f32, height: f32, rgb: [f32; 3]) -> Vec<u8> {
    let mut pdf = Pdf::new();
    let catalog = Ref::new(1);
    let tree = Ref::new(2);
    let page_ids: Vec<Ref> = (0..pages).map(|i| Ref::new(10 + 2 * i as i32)).collect();
    pdf.catalog(catalog).pages(tree);
    pdf.pages(tree).kids(page_ids.iter().copied()).count(pages as i32);
    for (i, id) in page_ids.iter().enumerate() {
        let content = Ref::new(11 + 2 * i as i32);
        let mut page = pdf.page(*id);
        page.media_box(Rect::new(0.0, 0.0, width, height))
            .parent(tree)
            .contents(content);
        page.finish();
        let mut drawing = Content::new();
        drawing
            .set_fill_rgb(rgb[0], rgb[1], rgb[2])
            .rect(0.0, 0.0, width / 2.0, height)
            .fill_nonzero();
        pdf.stream(content, &drawing.finish());
    }
    pdf.finish()
}

pub fn encrypted(bytes: &[u8], user_password: &str) -> Vec<u8> {
    let mut document = Document::load_mem(bytes).unwrap();
    let id = Object::String(b"brick-scan-fixture".to_vec(), StringFormat::Hexadecimal);
    document.trailer.set("ID", Object::Array(vec![id.clone(), id]));
    let version = EncryptionVersion::V2 {
        document: &document,
        owner_password: "owner",
        user_password,
        key_length: 128,
        permissions: Permissions::default(),
    };
    let state = EncryptionState::try_from(version).unwrap();
    document.encrypt(&state).unwrap();
    let mut out = Vec::new();
    document.save_to(&mut out).unwrap();
    out
}
