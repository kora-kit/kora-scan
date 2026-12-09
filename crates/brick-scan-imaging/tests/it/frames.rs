use brick_scan_imaging::{MAX_FRAME_SIDE, find_outline};

fn frame(width: u32, height: u32, stride: u32) -> Vec<u8> {
    let mut luma = vec![40_u8; (stride * height) as usize];
    for y in height / 5..height * 4 / 5 {
        for x in width / 4..width * 3 / 4 {
            luma[(y * stride + x) as usize] = 235;
        }
    }
    luma
}

#[test]
fn a_bright_page_on_a_dark_desk_is_outlined_in_frame_fractions() {
    let (width, height, stride) = (1280, 720, 1344);
    let quad = find_outline(&frame(width, height, stride), width, height, stride).unwrap();
    for (point, (x, y)) in [
        (quad.top_left, (0.25, 0.2)),
        (quad.top_right, (0.75, 0.2)),
        (quad.bottom_right, (0.75, 0.8)),
        (quad.bottom_left, (0.25, 0.8)),
    ] {
        assert!((point.x - x).abs() < 0.03 && (point.y - y).abs() < 0.03, "{point:?}");
    }
}

#[test]
fn short_or_oversized_frames_are_refused_without_reading_past_the_buffer() {
    let luma = frame(640, 480, 640);
    assert!(find_outline(&luma[..luma.len() - 1], 640, 480, 640).is_none());
    assert!(find_outline(&luma, 640, 480, 600).is_none());
    assert!(find_outline(&luma, MAX_FRAME_SIDE + 1, 1, MAX_FRAME_SIDE + 1).is_none());
    assert!(find_outline(&[], 0, 0, 0).is_none());
}

#[test]
fn an_empty_scene_has_no_outline() {
    assert!(find_outline(&vec![90_u8; 640 * 480], 640, 480, 640).is_none());
}
