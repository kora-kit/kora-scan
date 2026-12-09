use time::{Date, Month};

pub const MAX_HEADING_CHARS: usize = 80;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct FoundDate {
    pub year: i32,
    pub month: u8,
    pub day: u8,
}

pub struct TitleLine<'a> {
    pub text: &'a str,
    pub y: f64,
    pub height: f64,
}

pub fn headings(lines: &[TitleLine<'_>]) -> Vec<String> {
    let mut usable: Vec<&TitleLine<'_>> = lines
        .iter()
        .filter(|line| line.text.chars().filter(|c| c.is_alphabetic()).count() >= 3)
        .collect();
    usable.sort_by(|a, b| weight(b).total_cmp(&weight(a)));
    let mut found: Vec<String> = Vec::new();
    for line in usable {
        let heading: String = line
            .text
            .split_whitespace()
            .collect::<Vec<_>>()
            .join(" ")
            .chars()
            .take(MAX_HEADING_CHARS)
            .collect();
        if !found.contains(&heading) {
            found.push(heading);
        }
        if found.len() == 2 {
            break;
        }
    }
    found
}

fn weight(line: &TitleLine<'_>) -> f64 {
    line.height * if line.y < 0.4 { 1.5 } else { 1.0 }
}

const MONTHS: [(&str, u8); 24] = [
    ("january", 1),
    ("february", 2),
    ("march", 3),
    ("april", 4),
    ("may", 5),
    ("june", 6),
    ("july", 7),
    ("august", 8),
    ("september", 9),
    ("october", 10),
    ("november", 11),
    ("december", 12),
    ("janvier", 1),
    ("fevrier", 2),
    ("mars", 3),
    ("avril", 4),
    ("mai", 5),
    ("juin", 6),
    ("juillet", 7),
    ("aout", 8),
    ("septembre", 9),
    ("octobre", 10),
    ("novembre", 11),
    ("decembre", 12),
];

pub fn first_date(lines: &[&str]) -> Option<FoundDate> {
    lines.iter().find_map(|line| date_in(line))
}

fn date_in(line: &str) -> Option<FoundDate> {
    let plain = crate::words::normalised(line);
    let parts: Vec<&str> = plain.split(' ').collect();
    for window in parts.windows(3) {
        let number = |text: &str| text.parse::<u32>().ok().filter(|_| text.len() <= 4);
        let month_named = |text: &str| {
            MONTHS
                .iter()
                .find(|(name, _)| *name == text)
                .map(|(_, month)| u32::from(*month))
        };
        let found = match (number(window[0]), number(window[1]), number(window[2])) {
            (Some(year), Some(month), Some(day)) if window[0].len() == 4 => valid(year, month, day),
            (Some(first), Some(second), Some(year)) if window[2].len() == 4 => {
                valid(year, second, first).or_else(|| valid(year, first, second))
            }
            (Some(day), None, Some(year)) => month_named(window[1]).and_then(|month| valid(year, month, day)),
            (None, Some(day), Some(year)) => month_named(window[0]).and_then(|month| valid(year, month, day)),
            _ => None,
        };
        if found.is_some() {
            return found;
        }
    }
    None
}

fn valid(year: u32, month: u32, day: u32) -> Option<FoundDate> {
    if !(1900..=2100).contains(&year) {
        return None;
    }
    let (year, month, day) = (
        i32::try_from(year).ok()?,
        u8::try_from(month).ok()?,
        u8::try_from(day).ok()?,
    );
    Date::from_calendar_date(year, Month::try_from(month).ok()?, day).ok()?;
    Some(FoundDate { year, month, day })
}
