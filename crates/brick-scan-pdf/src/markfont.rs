use std::collections::BTreeMap;
use std::fmt::Write as _;

use ab_glyph::{Font, FontRef};
use lopdf::{Dictionary, Document, Object, ObjectId, Stream, StringFormat};
use subsetter::GlyphRemapper;

use crate::PdfError;

const BASE_FONT: &[u8] = b"BRICKM+NotoSans-Regular";

pub(crate) struct MarkFont {
    pub(crate) id: ObjectId,
    glyphs: BTreeMap<char, (u16, f64)>,
}

pub(crate) struct Shown {
    pub(crate) hex: String,
    pub(crate) run_em: f64,
}

impl MarkFont {
    pub(crate) fn shown(&self, text: &str) -> Shown {
        let mut hex = String::from("<");
        let mut run_em = 0.0;
        for character in text.chars() {
            if let Some((code, width)) = self.glyphs.get(&character) {
                let _ = write!(hex, "{code:04X}");
                run_em += width;
            }
        }
        hex.push('>');
        Shown { hex, run_em }
    }

    pub(crate) fn advance(&self, character: char) -> f64 {
        self.glyphs.get(&character).map_or(0.0, |(_, width)| *width)
    }
}

pub(crate) fn embed(
    document: &mut Document,
    font_bytes: &[u8],
    characters: impl Iterator<Item = char>,
    every_character: bool,
) -> Result<MarkFont, PdfError> {
    let font = FontRef::try_from_slice(font_bytes).map_err(|_| PdfError::UnsupportedText)?;
    let em = f64::from(font.units_per_em().ok_or(PdfError::UnsupportedText)?);
    let mut remapper = GlyphRemapper::new();
    let mut glyphs = BTreeMap::new();
    for character in characters {
        let glyph = font.glyph_id(character);
        if glyph.0 == 0 || character.is_control() {
            if every_character {
                return Err(PdfError::UnsupportedText);
            }
            continue;
        }
        let width = f64::from(font.h_advance_unscaled(glyph)) / em;
        glyphs.insert(character, (remapper.remap(glyph.0), width));
    }
    let subset = subsetter::subset(font_bytes, 0, &remapper).map_err(|_| PdfError::UnsupportedText)?;
    let mut by_code: BTreeMap<u16, (f64, char)> = BTreeMap::new();
    for (character, (code, width)) in &glyphs {
        by_code.entry(*code).or_insert((*width, *character));
    }
    let (ascent, descent) = (
        f64::from(font.ascent_unscaled()) / em,
        f64::from(font.descent_unscaled()) / em,
    );

    let mut file = Dictionary::new();
    file.set(
        "Length1",
        Object::Integer(i64::try_from(subset.len()).map_err(|_| PdfError::Damaged)?),
    );
    let file = document.add_object(Stream::new(file, subset));

    let mut descriptor = Dictionary::new();
    descriptor.set("Type", name("FontDescriptor"));
    descriptor.set("FontName", Object::Name(BASE_FONT.to_vec()));
    descriptor.set("Flags", Object::Integer(4));
    descriptor.set(
        "FontBBox",
        Object::Array(vec![
            thousandths(-1.0),
            thousandths(descent),
            thousandths(3.0),
            thousandths(ascent),
        ]),
    );
    descriptor.set("ItalicAngle", Object::Integer(0));
    descriptor.set("Ascent", thousandths(ascent));
    descriptor.set("Descent", thousandths(descent));
    descriptor.set("CapHeight", thousandths(ascent * 0.67));
    descriptor.set("StemV", Object::Integer(80));
    descriptor.set("FontFile2", Object::Reference(file));
    let descriptor = document.add_object(descriptor);

    let mut system = Dictionary::new();
    system.set("Registry", Object::String(b"Adobe".to_vec(), StringFormat::Literal));
    system.set("Ordering", Object::String(b"Identity".to_vec(), StringFormat::Literal));
    system.set("Supplement", Object::Integer(0));
    let mut descendant = Dictionary::new();
    descendant.set("Type", name("Font"));
    descendant.set("Subtype", name("CIDFontType2"));
    descendant.set("BaseFont", Object::Name(BASE_FONT.to_vec()));
    descendant.set("CIDSystemInfo", Object::Dictionary(system));
    descendant.set("FontDescriptor", Object::Reference(descriptor));
    descendant.set("DW", Object::Integer(1000));
    descendant.set(
        "W",
        Object::Array(
            by_code
                .iter()
                .flat_map(|(code, (width, _))| {
                    [
                        Object::Integer(i64::from(*code)),
                        Object::Array(vec![thousandths(*width)]),
                    ]
                })
                .collect(),
        ),
    );
    descendant.set("CIDToGIDMap", name("Identity"));
    let descendant = document.add_object(descendant);

    let unicode = document.add_object(Stream::new(Dictionary::new(), to_unicode(&by_code)?));
    let mut top = Dictionary::new();
    top.set("Type", name("Font"));
    top.set("Subtype", name("Type0"));
    top.set("BaseFont", Object::Name(BASE_FONT.to_vec()));
    top.set("Encoding", name("Identity-H"));
    top.set("DescendantFonts", Object::Array(vec![Object::Reference(descendant)]));
    top.set("ToUnicode", Object::Reference(unicode));
    Ok(MarkFont {
        id: document.add_object(top),
        glyphs,
    })
}

fn name(value: &str) -> Object {
    Object::Name(value.as_bytes().to_vec())
}

fn thousandths(em: f64) -> Object {
    Object::Integer((em * 1000.0).round() as i64)
}

fn to_unicode(by_code: &BTreeMap<u16, (f64, char)>) -> Result<Vec<u8>, PdfError> {
    let mapped: Vec<(u16, char)> = by_code
        .iter()
        .map(|(code, (_, character))| (*code, *character))
        .collect();
    let mut map = String::from(
        "/CIDInit /ProcSet findresource begin\n12 dict begin\nbegincmap\n\
         /CIDSystemInfo << /Registry (Adobe) /Ordering (UCS) /Supplement 0 >> def\n\
         /CMapName /Adobe-Identity-UCS def\n/CMapType 2 def\n\
         1 begincodespacerange\n<0000> <FFFF>\nendcodespacerange\n",
    );
    for chunk in mapped.chunks(100) {
        writeln!(map, "{} beginbfchar", chunk.len()).map_err(|_| PdfError::Damaged)?;
        for (code, character) in chunk {
            write!(map, "<{code:04X}> <").map_err(|_| PdfError::Damaged)?;
            let mut units = [0_u16; 2];
            for unit in character.encode_utf16(&mut units) {
                write!(map, "{unit:04X}").map_err(|_| PdfError::Damaged)?;
            }
            map.push_str(">\n");
        }
        map.push_str("endbfchar\n");
    }
    map.push_str("endcmap\nCMapName currentdict /CMap defineresource pop\nend\nend\n");
    Ok(map.into_bytes())
}
