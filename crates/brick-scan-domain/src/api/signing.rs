use brick_scan_imaging::{InkColour, InkPoint, LiftRegion};

use crate::api::types::{ScanFailure, ScanInkPoint};
use crate::commands::{LiftedSignature, PhotoLift};

#[derive(Debug, Clone, PartialEq)]
pub struct ScanDrawing {
    pub strokes: Vec<Vec<ScanInkPoint>>,
    pub stroke_width: f32,
    pub ink: String,
}

#[derive(Debug, Clone, Copy, PartialEq)]
pub struct ScanInkRegion {
    pub left: f32,
    pub top: f32,
    pub right: f32,
    pub bottom: f32,
}

#[derive(Debug, Clone, PartialEq)]
pub struct ScanLiftedInk {
    pub png: Vec<u8>,
    pub width: u32,
    pub height: u32,
    pub region: ScanInkRegion,
}

impl From<LiftedSignature> for ScanLiftedInk {
    fn from(lifted: LiftedSignature) -> Self {
        Self {
            png: lifted.png,
            width: lifted.width,
            height: lifted.height,
            region: ScanInkRegion {
                left: lifted.region.left,
                top: lifted.region.top,
                right: lifted.region.right,
                bottom: lifted.region.bottom,
            },
        }
    }
}

pub(crate) fn ink_from_code(code: &str) -> Result<InkColour, ScanFailure> {
    match code {
        "black" => Ok(InkColour::Black),
        "blue" => Ok(InkColour::Blue),
        _ => Err(ScanFailure {
            code: "scan.signature.unknown_ink".to_owned(),
            message: "this ink colour does not exist".to_owned(),
        }),
    }
}

pub(crate) fn strokes_from(strokes: Vec<Vec<ScanInkPoint>>) -> Vec<Vec<InkPoint>> {
    strokes
        .into_iter()
        .map(|stroke| stroke.into_iter().map(Into::into).collect())
        .collect()
}

pub(crate) fn photo_lift(
    path: String,
    strength: f32,
    ink: &str,
    region: Option<ScanInkRegion>,
) -> Result<PhotoLift, ScanFailure> {
    Ok(PhotoLift {
        path,
        strength,
        region: region.map(|region| LiftRegion {
            left: region.left,
            top: region.top,
            right: region.right,
            bottom: region.bottom,
        }),
        ink: ink_from_code(ink)?,
    })
}
