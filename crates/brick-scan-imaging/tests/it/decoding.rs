use std::io::Cursor;

use brick_scan_imaging::{ImagingError, MAX_IMAGE_BYTES, MAX_IMAGE_PIXELS, RgbImage, decode};
use image::imageops::{flip_horizontal, rotate90, rotate180, rotate270};
use image::{DynamicImage, ImageFormat, Rgb};

fn sample() -> RgbImage {
    RgbImage::from_fn(37, 23, |x, y| Rgb([(x * 6) as u8, (y * 11) as u8, ((x + y) * 3) as u8]))
}

fn encode(image: &RgbImage, format: ImageFormat) -> Vec<u8> {
    let mut bytes = Cursor::new(Vec::new());
    DynamicImage::ImageRgb8(image.clone())
        .write_to(&mut bytes, format)
        .unwrap();
    bytes.into_inner()
}

fn crc32(bytes: &[u8]) -> u32 {
    let mut crc = 0xFFFF_FFFF_u32;
    for &byte in bytes {
        crc ^= u32::from(byte);
        for _ in 0..8 {
            crc = if crc & 1 == 1 {
                (crc >> 1) ^ 0xEDB8_8320
            } else {
                crc >> 1
            };
        }
    }
    !crc
}

fn png_header_claiming(width: u32, height: u32) -> Vec<u8> {
    let mut bytes = vec![0x89, b'P', b'N', b'G', 0x0D, 0x0A, 0x1A, 0x0A];
    let mut chunk = b"IHDR".to_vec();
    chunk.extend(width.to_be_bytes());
    chunk.extend(height.to_be_bytes());
    chunk.extend([8, 2, 0, 0, 0]);
    bytes.extend(13_u32.to_be_bytes());
    bytes.extend(&chunk);
    bytes.extend(crc32(&chunk).to_be_bytes());
    let data = b"IDAT\x78\x9c\x63\x00\x00";
    bytes.extend(5_u32.to_be_bytes());
    bytes.extend(data);
    bytes.extend(crc32(data).to_be_bytes());
    bytes.extend(0_u32.to_be_bytes());
    bytes.extend(b"IEND");
    bytes.extend(crc32(b"IEND").to_be_bytes());
    bytes
}

#[test]
fn a_png_decodes_to_the_same_pixels() {
    let image = sample();
    assert_eq!(decode(&encode(&image, ImageFormat::Png)).unwrap(), image);
}

#[test]
fn a_jpeg_decodes_to_an_image_of_the_same_size() {
    let decoded = decode(&encode(&sample(), ImageFormat::Jpeg)).unwrap();
    assert_eq!(decoded.dimensions(), sample().dimensions());
}

#[test]
fn a_header_over_the_pixel_limit_is_refused_before_decoding() {
    let side = (MAX_IMAGE_PIXELS as f64).sqrt() as u32 + 1;
    let header = png_header_claiming(side, side);
    assert!(matches!(decode(&header), Err(ImagingError::TooManyPixels { .. })));
    let within = png_header_claiming(64, 64);
    assert_eq!(decode(&within), Err(ImagingError::Damaged));
}

#[test]
fn a_file_over_the_byte_limit_is_refused_whatever_it_holds() {
    let mut bytes = encode(&sample(), ImageFormat::Png);
    bytes.resize(usize::try_from(MAX_IMAGE_BYTES).unwrap() + 1, 0);
    assert!(matches!(decode(&bytes), Err(ImagingError::FileTooLarge { .. })));
}

#[test]
fn other_formats_and_random_bytes_are_unsupported() {
    assert_eq!(
        decode(b"\x00\x00\x01\x00\x01\x00\x10\x10"),
        Err(ImagingError::Unsupported)
    );
    assert_eq!(
        decode(b"\x00\x00\x00\x18ftypheic\x00\x00\x00\x00"),
        Err(ImagingError::Unsupported)
    );
    assert_eq!(decode(b"not an image at all"), Err(ImagingError::Unsupported));
    assert_eq!(decode(&[]), Err(ImagingError::Unsupported));
}

#[test]
fn a_truncated_image_is_damaged() {
    for format in [ImageFormat::Png, ImageFormat::Jpeg] {
        let bytes = encode(&sample(), format);
        assert_eq!(decode(&bytes[..bytes.len() / 2]), Err(ImagingError::Damaged));
    }
}

const NEW_FORMATS: [ImageFormat; 4] = [ImageFormat::WebP, ImageFormat::Gif, ImageFormat::Bmp, ImageFormat::Tiff];

fn flat() -> RgbImage {
    RgbImage::from_fn(
        40,
        24,
        |x, _| if x < 20 { Rgb([200, 30, 30]) } else { Rgb([30, 30, 200]) },
    )
}

fn set_tiff_size(bytes: &mut [u8], side: u16) {
    let little = &bytes[..2] == b"II";
    let read16 = |b: &[u8]| {
        if little {
            u16::from_le_bytes([b[0], b[1]])
        } else {
            u16::from_be_bytes([b[0], b[1]])
        }
    };
    let read32 = |b: &[u8]| {
        let four = [b[0], b[1], b[2], b[3]];
        if little {
            u32::from_le_bytes(four)
        } else {
            u32::from_be_bytes(four)
        }
    };
    let directory = read32(&bytes[4..8]) as usize;
    let count = usize::from(read16(&bytes[directory..]));
    for entry in 0..count {
        let at = directory + 2 + entry * 12;
        let tag = read16(&bytes[at..]);
        if tag != 256 && tag != 257 && tag != 278 {
            continue;
        }
        let kind = read16(&bytes[at + 2..]);
        let value = if little { side.to_le_bytes() } else { side.to_be_bytes() };
        let wide = if little {
            u32::from(side).to_le_bytes()
        } else {
            u32::from(side).to_be_bytes()
        };
        if kind == 3 {
            bytes[at + 8..at + 10].copy_from_slice(&value);
        } else {
            bytes[at + 8..at + 12].copy_from_slice(&wide);
        }
    }
}

fn claiming_too_many_pixels(format: ImageFormat) -> Vec<u8> {
    let mut bytes = encode(&flat(), format);
    match format {
        ImageFormat::Bmp => {
            bytes[18..22].copy_from_slice(&20_000_i32.to_le_bytes());
            bytes[22..26].copy_from_slice(&20_000_i32.to_le_bytes());
        }
        ImageFormat::Gif => {
            bytes[6..8].copy_from_slice(&u16::MAX.to_le_bytes());
            bytes[8..10].copy_from_slice(&u16::MAX.to_le_bytes());
        }
        ImageFormat::Tiff => set_tiff_size(&mut bytes, u16::MAX),
        ImageFormat::WebP => {
            let at = bytes.windows(4).position(|w| w == b"VP8L").unwrap() + 9;
            let kept = u32::from_le_bytes([bytes[at], bytes[at + 1], bytes[at + 2], bytes[at + 3]]) & 0xF000_0000;
            bytes[at..at + 4].copy_from_slice(&(kept | 0x0FFF_FFFF).to_le_bytes());
        }
        _ => bytes.clear(),
    }
    bytes
}

#[test]
fn webp_gif_bmp_and_tiff_decode_to_the_picture_that_was_stored() {
    for format in NEW_FORMATS {
        let decoded = decode(&encode(&flat(), format)).unwrap();
        assert_eq!(decoded.dimensions(), flat().dimensions(), "{format:?}");
        assert_eq!(decoded.get_pixel(5, 12).0, [200, 30, 30], "{format:?}");
        assert_eq!(decoded.get_pixel(35, 12).0, [30, 30, 200], "{format:?}");
    }
}

#[test]
fn a_gif_with_several_frames_decodes_to_its_first_frame() {
    use image::codecs::gif::GifEncoder;
    use image::{Delay, Frame, RgbaImage};
    let frame = |shade: u8| {
        Frame::from_parts(
            RgbaImage::from_pixel(16, 12, image::Rgba([shade, shade, shade, 255])),
            0,
            0,
            Delay::from_numer_denom_ms(100, 1),
        )
    };
    let mut bytes = Vec::new();
    GifEncoder::new(&mut bytes)
        .encode_frames([frame(0), frame(255)])
        .unwrap();
    let decoded = decode(&bytes).unwrap();
    assert_eq!(decoded.dimensions(), (16, 12));
    assert_eq!(decoded.get_pixel(8, 6).0, [0, 0, 0]);
}

#[test]
fn a_truncated_webp_gif_bmp_or_tiff_is_damaged() {
    for format in NEW_FORMATS {
        let bytes = encode(&sample(), format);
        assert_eq!(
            decode(&bytes[..bytes.len() / 2]),
            Err(ImagingError::Damaged),
            "{format:?}"
        );
    }
}

#[test]
fn a_webp_gif_bmp_or_tiff_claiming_too_many_pixels_is_refused_before_decoding() {
    for format in NEW_FORMATS {
        let refused = decode(&claiming_too_many_pixels(format));
        assert!(
            matches!(refused, Err(ImagingError::TooManyPixels { .. })),
            "{format:?}: {refused:?}"
        );
    }
}

#[test]
fn a_webp_gif_bmp_or_tiff_over_the_byte_limit_is_refused() {
    for format in NEW_FORMATS {
        let mut bytes = encode(&flat(), format);
        bytes.resize(usize::try_from(MAX_IMAGE_BYTES).unwrap() + 1, 0);
        assert!(
            matches!(decode(&bytes), Err(ImagingError::FileTooLarge { .. })),
            "{format:?}"
        );
    }
}

fn marked_scene() -> RgbImage {
    RgbImage::from_fn(64, 40, |x, y| {
        if x < 32 && y < 20 {
            Rgb([240, 240, 240])
        } else {
            Rgb([20, 20, 20])
        }
    })
}

fn with_orientation_tag(jpeg: &[u8], orientation: u8) -> Vec<u8> {
    let mut exif = b"Exif\0\0MM\0*".to_vec();
    exif.extend(8_u32.to_be_bytes());
    exif.extend(1_u16.to_be_bytes());
    exif.extend(0x0112_u16.to_be_bytes());
    exif.extend(3_u16.to_be_bytes());
    exif.extend(1_u32.to_be_bytes());
    exif.extend([0, orientation, 0, 0]);
    exif.extend(0_u32.to_be_bytes());
    let mut bytes = jpeg[..2].to_vec();
    bytes.extend([0xFF, 0xE1]);
    bytes.extend(u16::try_from(exif.len() + 2).unwrap().to_be_bytes());
    bytes.extend(exif);
    bytes.extend(&jpeg[2..]);
    bytes
}

fn mean_light(image: &RgbImage, x: std::ops::Range<u32>, y: std::ops::Range<u32>) -> u32 {
    let count = (x.end - x.start) * (y.end - y.start);
    let sum: u32 = y
        .flat_map(|py| x.clone().map(move |px| (px, py)))
        .map(|(px, py)| u32::from(image.get_pixel(px, py).0[1]))
        .sum();
    sum / count
}

#[test]
fn a_jpeg_turned_by_its_orientation_tag_decodes_upright() {
    let scene = marked_scene();
    let stored: [(u8, RgbImage); 5] = [
        (1, scene.clone()),
        (2, flip_horizontal(&scene)),
        (3, rotate180(&scene)),
        (6, rotate270(&scene)),
        (8, rotate90(&scene)),
    ];
    for (orientation, pixels) in stored {
        let jpeg = with_orientation_tag(&encode(&pixels, ImageFormat::Jpeg), orientation);
        let decoded = decode(&jpeg).unwrap();
        assert_eq!(decoded.dimensions(), scene.dimensions(), "orientation {orientation}");
        assert!(mean_light(&decoded, 4..28, 4..16) > 200, "orientation {orientation}");
        assert!(mean_light(&decoded, 36..60, 4..16) < 60, "orientation {orientation}");
        assert!(mean_light(&decoded, 4..28, 24..36) < 60, "orientation {orientation}");
    }
}

#[test]
fn a_jpeg_without_an_orientation_tag_keeps_its_stored_layout() {
    let turned = rotate90(&marked_scene());
    let decoded = decode(&encode(&turned, ImageFormat::Jpeg)).unwrap();
    assert_eq!(decoded.dimensions(), turned.dimensions());
}
