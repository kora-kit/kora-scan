use std::fmt::Write as _;
use std::io::{Cursor, Write};

use zip::ZipWriter;
use zip::write::SimpleFileOptions;

const TEXT_WIDTH_EMU: u64 = 5_731_510;
const MAX_IMAGE_HEIGHT_EMU: u64 = 7_200_000;

pub struct DocxImage {
    pub jpeg: Vec<u8>,
    pub width: u32,
    pub height: u32,
}

pub struct DocxPage {
    pub lines: Vec<String>,
    pub image: Option<DocxImage>,
}

const CONTENT_TYPES: &str = "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>\n\
<Types xmlns=\"http://schemas.openxmlformats.org/package/2006/content-types\">\
<Default Extension=\"rels\" ContentType=\"application/vnd.openxmlformats-package.relationships+xml\"/>\
<Default Extension=\"xml\" ContentType=\"application/xml\"/>\
<Default Extension=\"jpeg\" ContentType=\"image/jpeg\"/>\
<Override PartName=\"/word/document.xml\" \
ContentType=\"application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml\"/>\
</Types>";

const ROOT_RELATIONS: &str = "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>\n\
<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">\
<Relationship Id=\"rId1\" \
Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument\" \
Target=\"word/document.xml\"/>\
</Relationships>";

const DOCUMENT_OPEN: &str = "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>\n\
<w:document xmlns:w=\"http://schemas.openxmlformats.org/wordprocessingml/2006/main\" \
xmlns:r=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships\" \
xmlns:wp=\"http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing\" \
xmlns:a=\"http://schemas.openxmlformats.org/drawingml/2006/main\" \
xmlns:pic=\"http://schemas.openxmlformats.org/drawingml/2006/picture\"><w:body>";

const DOCUMENT_CLOSE: &str = "<w:sectPr><w:pgSz w:w=\"11906\" w:h=\"16838\"/>\
<w:pgMar w:top=\"1440\" w:right=\"1440\" w:bottom=\"1440\" w:left=\"1440\" w:header=\"708\" w:footer=\"708\" \
w:gutter=\"0\"/></w:sectPr></w:body></w:document>";

pub fn docx(pages: &[DocxPage]) -> Option<Vec<u8>> {
    let mut body = String::from(DOCUMENT_OPEN);
    let mut relations = String::from(
        "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>\n\
         <Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">",
    );
    for (index, page) in pages.iter().enumerate() {
        let number = index + 1;
        if index > 0 {
            body.push_str("<w:p><w:r><w:br w:type=\"page\"/></w:r></w:p>");
        }
        if let Some(image) = &page.image {
            write!(
                relations,
                "<Relationship Id=\"rId{number}\" \
                 Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/image\" \
                 Target=\"media/page{number}.jpeg\"/>"
            )
            .ok()?;
            picture(&mut body, number, image)?;
        }
        for line in &page.lines {
            write!(
                body,
                "<w:p><w:r><w:t xml:space=\"preserve\">{}</w:t></w:r></w:p>",
                escaped(line)
            )
            .ok()?;
        }
    }
    body.push_str(DOCUMENT_CLOSE);
    relations.push_str("</Relationships>");

    let mut zip = ZipWriter::new(Cursor::new(Vec::new()));
    let packed = SimpleFileOptions::default().compression_method(zip::CompressionMethod::Deflated);
    let stored = SimpleFileOptions::default().compression_method(zip::CompressionMethod::Stored);
    let mut put = |name: &str, options: SimpleFileOptions, bytes: &[u8]| -> Option<()> {
        zip.start_file(name, options).ok()?;
        zip.write_all(bytes).ok()
    };
    put("[Content_Types].xml", packed, CONTENT_TYPES.as_bytes())?;
    put("_rels/.rels", packed, ROOT_RELATIONS.as_bytes())?;
    put("word/document.xml", packed, body.as_bytes())?;
    put("word/_rels/document.xml.rels", packed, relations.as_bytes())?;
    for (index, page) in pages.iter().enumerate() {
        if let Some(image) = &page.image {
            put(&format!("word/media/page{}.jpeg", index + 1), stored, &image.jpeg)?;
        }
    }
    Some(zip.finish().ok()?.into_inner())
}

fn picture(body: &mut String, number: usize, image: &DocxImage) -> Option<()> {
    let (width, height) = (u64::from(image.width.max(1)), u64::from(image.height.max(1)));
    let mut cx = TEXT_WIDTH_EMU;
    let mut cy = cx * height / width;
    if cy > MAX_IMAGE_HEIGHT_EMU {
        cy = MAX_IMAGE_HEIGHT_EMU;
        cx = cy * width / height;
    }
    write!(
        body,
        "<w:p><w:r><w:drawing><wp:inline distT=\"0\" distB=\"0\" distL=\"0\" distR=\"0\">\
         <wp:extent cx=\"{cx}\" cy=\"{cy}\"/><wp:docPr id=\"{number}\" name=\"Page {number}\"/>\
         <a:graphic><a:graphicData uri=\"http://schemas.openxmlformats.org/drawingml/2006/picture\">\
         <pic:pic><pic:nvPicPr><pic:cNvPr id=\"{number}\" name=\"page{number}.jpeg\"/><pic:cNvPicPr/></pic:nvPicPr>\
         <pic:blipFill><a:blip r:embed=\"rId{number}\"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill>\
         <pic:spPr><a:xfrm><a:off x=\"0\" y=\"0\"/><a:ext cx=\"{cx}\" cy=\"{cy}\"/></a:xfrm>\
         <a:prstGeom prst=\"rect\"><a:avLst/></a:prstGeom></pic:spPr></pic:pic>\
         </a:graphicData></a:graphic></wp:inline></w:drawing></w:r></w:p>"
    )
    .ok()
}

fn escaped(text: &str) -> String {
    let mut out = String::with_capacity(text.len());
    for character in text.chars() {
        match character {
            '&' => out.push_str("&amp;"),
            '<' => out.push_str("&lt;"),
            '>' => out.push_str("&gt;"),
            '\t' => out.push(' '),
            other if other.is_control() || matches!(other, '\u{fffe}' | '\u{ffff}') => {}
            other => out.push(other),
        }
    }
    out
}
