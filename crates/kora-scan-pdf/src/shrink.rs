use std::collections::BTreeSet;
use std::io::Cursor;

use image::codecs::jpeg::{JpegDecoder, JpegEncoder};
use image::imageops::FilterType;
use image::{DynamicImage, GrayImage, ImageDecoder, Limits, RgbImage};
use lopdf::{Dictionary, Document, Object, ObjectId, Stream};
use miniz_oxide::inflate::decompress_to_vec_zlib_with_limit;

use crate::PdfError;

const MAX_IMAGE_PIXELS: u64 = 64_000_000;
const MAX_IMAGES: usize = 10_000;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Shrink {
    pub max_side: u32,
    pub quality: u8,
}

pub fn shrink_images(bytes: &[u8], shrink: Shrink) -> Result<Vec<u8>, PdfError> {
    let mut document = Document::load_mem(bytes).map_err(|_| PdfError::Damaged)?;
    if document.is_encrypted() {
        return Err(PdfError::Protected);
    }
    let masks = soft_masks(&document);
    let candidates: Vec<ObjectId> = document
        .objects
        .iter()
        .filter(|(id, object)| !masks.contains(id) && matches!(object, Object::Stream(s) if is_plain_image(&s.dict)))
        .map(|(id, _)| *id)
        .take(MAX_IMAGES)
        .collect();
    for id in candidates {
        let Some(Object::Stream(stream)) = document.objects.get(&id) else {
            continue;
        };
        if let Some(smaller) = reencoded(stream, shrink) {
            document.objects.insert(id, Object::Stream(smaller));
        }
    }
    let mut out = Vec::new();
    document.save_to(&mut out).map_err(|_| PdfError::Damaged)?;
    Ok(out)
}

fn soft_masks(document: &Document) -> BTreeSet<ObjectId> {
    document
        .objects
        .values()
        .filter_map(|object| match object {
            Object::Stream(stream) => stream.dict.get(b"SMask").ok()?.as_reference().ok(),
            _ => None,
        })
        .collect()
}

fn is_plain_image(dict: &Dictionary) -> bool {
    let named = |key: &[u8], value: &[u8]| dict.get(key).and_then(Object::as_name).is_ok_and(|name| name == value);
    named(b"Subtype", b"Image")
        && !dict.get(b"ImageMask").and_then(Object::as_bool).unwrap_or(false)
        && !dict.has(b"Mask")
        && !dict.has(b"Decode")
        && dict
            .get(b"BitsPerComponent")
            .and_then(Object::as_i64)
            .is_ok_and(|bits| bits == 8)
        && colour(dict).is_some()
        && match filter(dict) {
            Some(Filter::Jpeg) => true,
            Some(Filter::Flate) => !dict.has(b"DecodeParms"),
            None => false,
        }
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Colour {
    Grey,
    Rgb,
}

fn colour(dict: &Dictionary) -> Option<Colour> {
    match dict.get(b"ColorSpace").and_then(Object::as_name).ok()? {
        b"DeviceGray" => Some(Colour::Grey),
        b"DeviceRGB" => Some(Colour::Rgb),
        _ => None,
    }
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Filter {
    Jpeg,
    Flate,
}

fn filter(dict: &Dictionary) -> Option<Filter> {
    let name = match dict.get(b"Filter").ok()? {
        Object::Name(name) => name.as_slice(),
        Object::Array(items) if items.len() == 1 => items.first()?.as_name().ok()?,
        _ => return None,
    };
    match name {
        b"DCTDecode" => Some(Filter::Jpeg),
        b"FlateDecode" => Some(Filter::Flate),
        _ => None,
    }
}

fn reencoded(stream: &Stream, shrink: Shrink) -> Option<Stream> {
    let dict = &stream.dict;
    let width = u32::try_from(dict.get(b"Width").and_then(Object::as_i64).ok()?).ok()?;
    let height = u32::try_from(dict.get(b"Height").and_then(Object::as_i64).ok()?).ok()?;
    if width == 0 || height == 0 || u64::from(width) * u64::from(height) > MAX_IMAGE_PIXELS {
        return None;
    }
    let colour = colour(dict)?;
    let image = match filter(dict)? {
        Filter::Jpeg => decode_jpeg(&stream.content, width, height)?,
        Filter::Flate => raw_pixels(&inflate(&stream.content, width, height, colour)?, width, height, colour)?,
    };
    let image = fit(image, shrink.max_side);
    let jpeg = encode(&image, shrink.quality)?;
    if jpeg.len() >= stream.content.len() {
        return None;
    }
    let mut dict = dict.clone();
    dict.set("Filter", Object::Name(b"DCTDecode".to_vec()));
    dict.remove(b"DecodeParms");
    dict.set("Width", i64::from(image.width()));
    dict.set("Height", i64::from(image.height()));
    dict.set(
        "ColorSpace",
        Object::Name(match image {
            DynamicImage::ImageLuma8(_) => b"DeviceGray".to_vec(),
            _ => b"DeviceRGB".to_vec(),
        }),
    );
    Some(Stream::new(dict, jpeg).with_compression(false))
}

fn decode_jpeg(bytes: &[u8], width: u32, height: u32) -> Option<DynamicImage> {
    let mut decoder = JpegDecoder::new(Cursor::new(bytes)).ok()?;
    let mut limits = Limits::default();
    limits.max_image_width = Some(width.max(1));
    limits.max_image_height = Some(height.max(1));
    decoder.set_limits(limits).ok()?;
    let image = DynamicImage::from_decoder(decoder).ok()?;
    match image {
        DynamicImage::ImageLuma8(_) | DynamicImage::ImageRgb8(_) => Some(image),
        _ => None,
    }
}

fn inflate(content: &[u8], width: u32, height: u32, colour: Colour) -> Option<Vec<u8>> {
    let channels = if colour == Colour::Rgb { 3 } else { 1 };
    let needed = usize::try_from(u64::from(width) * u64::from(height) * channels).ok()?;
    decompress_to_vec_zlib_with_limit(content, needed).ok()
}

fn raw_pixels(pixels: &[u8], width: u32, height: u32, colour: Colour) -> Option<DynamicImage> {
    match colour {
        Colour::Grey => {
            let needed = usize::try_from(u64::from(width) * u64::from(height)).ok()?;
            GrayImage::from_raw(width, height, pixels.get(..needed)?.to_vec()).map(DynamicImage::ImageLuma8)
        }
        Colour::Rgb => {
            let needed = usize::try_from(u64::from(width) * u64::from(height) * 3).ok()?;
            RgbImage::from_raw(width, height, pixels.get(..needed)?.to_vec()).map(DynamicImage::ImageRgb8)
        }
    }
}

fn fit(image: DynamicImage, max_side: u32) -> DynamicImage {
    let longest = image.width().max(image.height());
    if longest <= max_side || max_side == 0 {
        return image;
    }
    let scale = f64::from(max_side) / f64::from(longest);
    let side = |n: u32| ((f64::from(n) * scale).round() as u32).max(1);
    image.resize_exact(side(image.width()), side(image.height()), FilterType::Triangle)
}

fn encode(image: &DynamicImage, quality: u8) -> Option<Vec<u8>> {
    let mut out = Vec::new();
    JpegEncoder::new_with_quality(&mut out, quality.clamp(1, 100))
        .encode_image(image)
        .ok()?;
    Some(out)
}
