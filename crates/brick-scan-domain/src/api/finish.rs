use brick_scan_imaging::{Adjustments, Trim, TrimProblem};

use crate::api::types::ScanFailure;
use crate::commands::{LookPreview, Refusal};

#[derive(Debug, Clone, Copy)]
pub struct ScanTrim {
    pub x: f64,
    pub y: f64,
    pub width: f64,
    pub height: f64,
}

impl From<Trim> for ScanTrim {
    fn from(trim: Trim) -> Self {
        Self {
            x: trim.x,
            y: trim.y,
            width: trim.width,
            height: trim.height,
        }
    }
}

impl From<ScanTrim> for Trim {
    fn from(trim: ScanTrim) -> Self {
        Self {
            x: trim.x,
            y: trim.y,
            width: trim.width,
            height: trim.height,
        }
    }
}

#[derive(Debug, Clone)]
pub struct ScanLookPreview {
    pub image: Vec<u8>,
    pub ink_threshold: Option<u8>,
}

impl From<LookPreview> for ScanLookPreview {
    fn from(preview: LookPreview) -> Self {
        Self {
            image: preview.image,
            ink_threshold: preview.ink_threshold,
        }
    }
}

pub(crate) fn adjustments_from(brightness: i32, contrast: i32) -> Result<Adjustments, ScanFailure> {
    Adjustments::new(brightness, contrast).ok_or_else(|| Refusal::InvalidAdjustment.into())
}

pub(crate) fn trim_problem_code(problem: TrimProblem) -> &'static str {
    match problem {
        TrimProblem::TooSmall => "too_small",
        _ => "outside_page",
    }
}
