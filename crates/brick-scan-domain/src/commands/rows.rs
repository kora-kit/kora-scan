use brick_engine::sql::{Error as SqlError, Row};
use brick_scan_imaging::{Adjustments, Finish, Look, PageSize, Point, Quad, Trim};

pub(super) fn look_name(look: Look) -> &'static str {
    match look {
        Look::ShadowFree => "shadow_free",
        Look::CleanColour => "clean_colour",
        Look::Greyscale => "greyscale",
        Look::BlackWhite => "black_white",
        Look::Whiteboard => "whiteboard",
        Look::Original => "original",
    }
}

pub(super) fn look_from_name(name: &str) -> Option<Look> {
    match name {
        "original" => Some(Look::Original),
        "shadow_free" => Some(Look::ShadowFree),
        "clean_colour" => Some(Look::CleanColour),
        "greyscale" => Some(Look::Greyscale),
        "black_white" => Some(Look::BlackWhite),
        "whiteboard" => Some(Look::Whiteboard),
        _ => None,
    }
}

pub(super) fn size_name(size: PageSize) -> &'static str {
    match size {
        PageSize::A4 => "a4",
        PageSize::Letter => "letter",
        PageSize::IdCard => "id_1",
        PageSize::Passport => "id_3",
    }
}

pub(super) fn size_from_name(name: &str) -> Option<PageSize> {
    match name {
        "a4" => Some(PageSize::A4),
        "letter" => Some(PageSize::Letter),
        "id_1" => Some(PageSize::IdCard),
        "id_3" => Some(PageSize::Passport),
        _ => None,
    }
}

pub(super) fn finish_at(row: &Row<'_>, first: usize) -> Result<Finish, SqlError> {
    let brightness: i8 = row.get(first)?;
    let contrast: i8 = row.get(first + 1)?;
    let x: Option<f64> = row.get(first + 2)?;
    let y: Option<f64> = row.get(first + 3)?;
    let width: Option<f64> = row.get(first + 4)?;
    let height: Option<f64> = row.get(first + 5)?;
    Ok(Finish {
        adjustments: Adjustments { brightness, contrast },
        trim: match (x, y, width, height) {
            (Some(x), Some(y), Some(width), Some(height)) => Some(Trim { x, y, width, height }),
            _ => None,
        },
    })
}

pub(super) fn corner_values(corners: Option<Quad>) -> [Option<f64>; 8] {
    match corners {
        None => [None; 8],
        Some(q) => [
            Some(q.top_left.x),
            Some(q.top_left.y),
            Some(q.top_right.x),
            Some(q.top_right.y),
            Some(q.bottom_right.x),
            Some(q.bottom_right.y),
            Some(q.bottom_left.x),
            Some(q.bottom_left.y),
        ],
    }
}

pub(super) fn corners_at(row: &Row<'_>, first: usize) -> Result<Option<Quad>, SqlError> {
    let mut values = [0.0_f64; 8];
    for (offset, value) in values.iter_mut().enumerate() {
        match row.get::<_, Option<f64>>(first + offset)? {
            Some(v) => *value = v,
            None => return Ok(None),
        }
    }
    let [a, b, c, d, e, f, g, h] = values;
    Ok(Some(Quad::new(
        Point::new(a, b),
        Point::new(c, d),
        Point::new(e, f),
        Point::new(g, h),
    )))
}
