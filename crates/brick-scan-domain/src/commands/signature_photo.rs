use brick_engine::{Command, CommandError};
use brick_scan_imaging::{ImagingError, InkColour, LiftRegion, RgbaImage, decode_upright, encode_ink, lift_ink};

use super::context::ScanContext;
use super::import::{read_bounded, refusal_for};
use super::refusal::{Outcome, Refusal};
use super::signature::{Signature, store_signature};

#[derive(Debug, Clone, PartialEq)]
pub struct PhotoLift {
    pub path: String,
    pub strength: f32,
    pub region: Option<LiftRegion>,
    pub ink: InkColour,
}

pub struct LiftSignature {
    pub lift: PhotoLift,
}

#[derive(Debug, Clone, PartialEq)]
pub struct LiftedSignature {
    pub png: Vec<u8>,
    pub width: u32,
    pub height: u32,
    pub region: LiftRegion,
}

impl Command for LiftSignature {
    const NAME: &'static str = "scan.signature.lift";
    type Output = Outcome<LiftedSignature>;
}

pub struct ImportSignature {
    pub lift: PhotoLift,
}

impl Command for ImportSignature {
    const NAME: &'static str = "scan.signature.import";
    type Output = Outcome<Signature>;
}

fn lifted(lift: &PhotoLift) -> Outcome<(RgbaImage, LiftRegion)> {
    let bytes = read_bounded(&lift.path)?;
    let photo = decode_upright(&bytes).map_err(refusal_for)?;
    let region = lift.region.unwrap_or(LiftRegion::WHOLE);
    match lift_ink(&photo, lift.strength, region, lift.ink) {
        Ok(found) => Ok((found.ink, found.region)),
        Err(ImagingError::NoInk) => Err(Refusal::NoInkFound),
        Err(_) => Err(Refusal::InvalidLift),
    }
}

pub(super) fn lift_signature(command: &LiftSignature) -> Result<Outcome<LiftedSignature>, CommandError> {
    let (ink, region) = match lifted(&command.lift) {
        Ok(found) => found,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let png = encode_ink(&ink).map_err(|e| CommandError::failed::<LiftSignature>(e.to_string()))?;
    Ok(Ok(LiftedSignature {
        png,
        width: ink.width(),
        height: ink.height(),
        region,
    }))
}

pub(super) fn import_signature(
    context: &ScanContext,
    command: &ImportSignature,
) -> Result<Outcome<Signature>, CommandError> {
    let (ink, _) = match lifted(&command.lift) {
        Ok(found) => found,
        Err(refusal) => return Ok(Err(refusal)),
    };
    let bytes = encode_ink(&ink).map_err(|e| CommandError::failed::<ImportSignature>(e.to_string()))?;
    store_signature::<ImportSignature>(context, &bytes, ink.width(), ink.height()).map(Ok)
}
