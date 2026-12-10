use std::collections::HashMap;
use std::sync::{Arc, Mutex};

use image::imageops::{self, FilterType};
use tract_onnx::prelude::{
    DatumExt, Framework, InferenceFact, InferenceModel, InferenceModelExt, IntoRunnable, Tensor, TypedRunnableModel,
    tract_ndarray, tvec,
};

use crate::decode::{characters, greedy};
use crate::regions::{Region, regions};
use crate::{OcrError, Recogniser, RgbImage, TextLine};

const FINDER: &[u8] = include_bytes!("../assets/models/PP-OCRv5_mobile_det/inference.onnx");
const READER: &[u8] = include_bytes!("../assets/models/latin_PP-OCRv5_mobile_rec/inference.onnx");
const READER_CONFIG: &str = include_str!("../assets/models/latin_PP-OCRv5_mobile_rec/inference.yml");
const VERSION: &str = "pp-ocrv5-mobile-latin/1";
const LANGUAGES: &[&str] = &[
    "en", "fr", "de", "es", "it", "pt", "nl", "sv", "da", "nb", "fi", "pl", "tr", "ro", "hu",
];
const LONG_SIDE: u32 = 960;
const GRID: u32 = 32;
const MIN_PAGE_SIDE: u32 = 32;
const MAX_PAGE_SIDE: u32 = 12_000;
const LINE_HEIGHT: u32 = 48;
const LINE_STEP: u32 = 80;
const MAX_LINE_WIDTH: u32 = 1600;
const MEAN: [f32; 3] = [0.485, 0.456, 0.406];
const SPREAD: [f32; 3] = [0.229, 0.224, 0.225];

type Plan = Arc<TypedRunnableModel>;

pub struct BundledRecogniser {
    finder: InferenceModel,
    reader: InferenceModel,
    characters: Vec<String>,
    finders: Mutex<HashMap<(u32, u32), Plan>>,
    readers: Mutex<HashMap<u32, Plan>>,
}

impl BundledRecogniser {
    pub fn load() -> Result<Self, OcrError> {
        let characters = characters(READER_CONFIG);
        if characters.is_empty() {
            return Err(OcrError::Models);
        }
        Ok(Self {
            finder: parsed(FINDER)?,
            reader: parsed(READER)?,
            characters,
            finders: Mutex::default(),
            readers: Mutex::default(),
        })
    }

    fn finder(&self, width: u32, height: u32) -> Result<Plan, OcrError> {
        let mut plans = self.finders.lock().map_err(|_| OcrError::Failed)?;
        if let Some(plan) = plans.get(&(width, height)) {
            return Ok(Arc::clone(plan));
        }
        let plan = planned(&self.finder, width, height)?;
        plans.insert((width, height), Arc::clone(&plan));
        Ok(plan)
    }

    fn reader(&self, width: u32) -> Result<Plan, OcrError> {
        let mut plans = self.readers.lock().map_err(|_| OcrError::Failed)?;
        if let Some(plan) = plans.get(&width) {
            return Ok(Arc::clone(plan));
        }
        let plan = planned(&self.reader, width, LINE_HEIGHT)?;
        plans.insert(width, Arc::clone(&plan));
        Ok(plan)
    }

    fn find(&self, page: &RgbImage) -> Result<Vec<Region>, OcrError> {
        let scale = f64::from(LONG_SIDE) / f64::from(page.width().max(page.height()));
        let width = on_grid(f64::from(page.width()) * scale);
        let height = on_grid(f64::from(page.height()) * scale);
        let small = imageops::resize(page, width, height, FilterType::Triangle);
        let input = tract_ndarray::Array4::from_shape_fn((1, 3, height as usize, width as usize), |(_, c, y, x)| {
            (f32::from(small.get_pixel(x as u32, y as u32)[2 - c]) / 255.0 - MEAN[c]) / SPREAD[c]
        });
        let output = self
            .finder(width, height)?
            .run(tvec!(Tensor::from(input).into()))
            .map_err(|_| OcrError::Failed)?;
        let map = output
            .first()
            .ok_or(OcrError::Failed)?
            .to_plain_array_view::<f32>()
            .map_err(|_| OcrError::Failed)?;
        let values: Vec<f32> = map.iter().copied().collect();
        if values.len() != (width * height) as usize {
            return Err(OcrError::Failed);
        }
        Ok(regions(&values, width as usize, height as usize))
    }

    fn read(&self, page: &RgbImage, region: Region) -> Result<Option<TextLine>, OcrError> {
        let (page_width, page_height) = (page.width() as f32, page.height() as f32);
        let left = (region.x * page_width).floor() as u32;
        let top = (region.y * page_height).floor() as u32;
        let width = ((region.width * page_width).ceil() as u32).min(page.width().saturating_sub(left));
        let height = ((region.height * page_height).ceil() as u32).min(page.height().saturating_sub(top));
        if width < 2 || height < 2 || height > width.saturating_mul(2) {
            return Ok(None);
        }
        let crop = imageops::crop_imm(page, left, top, width, height).to_image();
        let scaled =
            (u64::from(width) * u64::from(LINE_HEIGHT) / u64::from(height)).clamp(8, u64::from(MAX_LINE_WIDTH));
        let scaled = scaled as u32;
        let line = imageops::resize(&crop, scaled, LINE_HEIGHT, FilterType::Triangle);
        let padded = scaled.div_ceil(LINE_STEP) * LINE_STEP;
        let input =
            tract_ndarray::Array4::from_shape_fn((1, 3, LINE_HEIGHT as usize, padded as usize), |(_, c, y, x)| {
                if (x as u32) < scaled {
                    (f32::from(line.get_pixel(x as u32, y as u32)[2 - c]) / 255.0 - 0.5) / 0.5
                } else {
                    0.0
                }
            });
        let output = self
            .reader(padded)?
            .run(tvec!(Tensor::from(input).into()))
            .map_err(|_| OcrError::Failed)?;
        let scores = output
            .first()
            .ok_or(OcrError::Failed)?
            .to_plain_array_view::<f32>()
            .map_err(|_| OcrError::Failed)?;
        let shape = scores.shape();
        if shape.len() != 3 {
            return Err(OcrError::Failed);
        }
        let steps = scores.outer_iter().next().ok_or(OcrError::Failed)?;
        let best = steps.outer_iter().map(|step| {
            step.iter().copied().enumerate().fold(
                (0, f32::MIN),
                |best, (class, score)| if score > best.1 { (class, score) } else { best },
            )
        });
        let read = greedy(best, &self.characters);
        Ok((!read.text.is_empty()).then(|| TextLine {
            text: read.text,
            confidence: read.confidence,
            x: left as f32 / page_width,
            y: top as f32 / page_height,
            width: width as f32 / page_width,
            height: height as f32 / page_height,
        }))
    }
}

impl Recogniser for BundledRecogniser {
    fn version(&self) -> &str {
        VERSION
    }

    fn languages(&self) -> &[&'static str] {
        LANGUAGES
    }

    fn recognise(&self, page: &RgbImage) -> Result<Vec<TextLine>, OcrError> {
        let (shortest, longest) = (page.width().min(page.height()), page.width().max(page.height()));
        if shortest < MIN_PAGE_SIDE || longest > MAX_PAGE_SIDE {
            return Err(OcrError::PageSize);
        }
        let mut lines = Vec::new();
        for region in self.find(page)? {
            if let Some(line) = self.read(page, region)? {
                lines.push(line);
            }
        }
        Ok(lines)
    }
}

fn parsed(mut bytes: &[u8]) -> Result<InferenceModel, OcrError> {
    tract_onnx::onnx()
        .with_ignore_value_info(true)
        .model_for_read(&mut bytes)
        .map_err(|_| OcrError::Models)
}

fn planned(model: &InferenceModel, width: u32, height: u32) -> Result<Plan, OcrError> {
    let fact: InferenceFact = f32::fact([1, 3, height as usize, width as usize]).into();
    model
        .clone()
        .with_input_fact(0, fact)
        .and_then(InferenceModelExt::into_optimized)
        .and_then(|model| model.into_runnable())
        .map_err(|_| OcrError::Models)
}

fn on_grid(side: f64) -> u32 {
    ((side / f64::from(GRID)).round() as u32).max(1) * GRID
}
