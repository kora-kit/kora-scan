use std::io::Cursor;

use image::metadata::Orientation;
use image::{DynamicImage, ImageDecoder, ImageFormat, ImageReader, Limits, RgbImage};

use crate::ImagingError;

pub const MAX_IMAGE_BYTES: u64 = 50_000_000;
pub const MAX_IMAGE_PIXELS: u64 = 100_000_000;
const MAX_DECODED_BYTES_PER_PIXEL: u64 = 8;

pub fn decode(bytes: &[u8]) -> Result<RgbImage, ImagingError> {
    let (mut image, orientation) = read(bytes)?;
    image.apply_orientation(orientation);
    Ok(image.into_rgb8())
}

pub fn decode_upright(bytes: &[u8]) -> Result<RgbImage, ImagingError> {
    decode(bytes)
}

fn read(bytes: &[u8]) -> Result<(DynamicImage, Orientation), ImagingError> {
    let size = u64::try_from(bytes.len()).unwrap_or(u64::MAX);
    if size > MAX_IMAGE_BYTES {
        return Err(ImagingError::FileTooLarge {
            bytes: size,
            limit: MAX_IMAGE_BYTES,
        });
    }
    let format = supported_format(bytes)?;
    let mut header = ImageReader::with_format(Cursor::new(bytes), format);
    header.no_limits();
    let (width, height) = header.into_dimensions().map_err(|_| ImagingError::Damaged)?;
    let pixels = u64::from(width) * u64::from(height);
    if pixels > MAX_IMAGE_PIXELS {
        return Err(ImagingError::TooManyPixels {
            pixels,
            limit: MAX_IMAGE_PIXELS,
        });
    }
    if pixels == 0 {
        return Err(ImagingError::Damaged);
    }
    let allowed = pixels.saturating_mul(MAX_DECODED_BYTES_PER_PIXEL);
    let mut limits = Limits::default();
    limits.max_image_width = Some(width);
    limits.max_image_height = Some(height);
    limits.max_alloc = Some(allowed);
    let mut reader = ImageReader::with_format(Cursor::new(bytes), format);
    reader.limits(limits);
    let mut decoder = reader.into_decoder().map_err(|_| ImagingError::Damaged)?;
    if decoder.total_bytes() > allowed {
        return Err(ImagingError::Damaged);
    }
    let orientation = decoder.orientation().unwrap_or(Orientation::NoTransforms);
    let decoded = DynamicImage::from_decoder(decoder).map_err(|_| ImagingError::Damaged)?;
    if (decoded.width(), decoded.height()) != (width, height) {
        return Err(ImagingError::Damaged);
    }
    Ok((decoded, orientation))
}

fn supported_format(bytes: &[u8]) -> Result<ImageFormat, ImagingError> {
    match image::guess_format(bytes) {
        Ok(
            format @ (ImageFormat::Jpeg
            | ImageFormat::Png
            | ImageFormat::WebP
            | ImageFormat::Gif
            | ImageFormat::Bmp
            | ImageFormat::Tiff),
        ) => Ok(format),
        _ => Err(ImagingError::Unsupported),
    }
}
