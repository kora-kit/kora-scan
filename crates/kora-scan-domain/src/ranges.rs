#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct PageRange {
    pub first: u32,
    pub last: u32,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct RangeProblem {
    pub position: usize,
}

pub const MAX_RANGE_TEXT: usize = 1000;

pub fn parse_ranges(text: &str, page_count: u32) -> Result<Vec<PageRange>, RangeProblem> {
    if text.chars().count() > MAX_RANGE_TEXT {
        return Err(RangeProblem {
            position: MAX_RANGE_TEXT,
        });
    }
    let mut ranges = Vec::new();
    let mut start = 0;
    for part in text.split(',') {
        let position = text[..start].chars().count() + leading_spaces(part);
        ranges.push(parse_one(part, page_count).ok_or(RangeProblem { position })?);
        start += part.len() + 1;
    }
    Ok(ranges)
}

fn leading_spaces(part: &str) -> usize {
    part.chars().take_while(|c| c.is_whitespace()).count()
}

fn parse_one(part: &str, page_count: u32) -> Option<PageRange> {
    let compact: String = part.chars().filter(|c| !c.is_whitespace()).collect();
    let (first, last) = match compact.split_once('-') {
        Some((first, last)) => (first.parse::<u32>().ok()?, last.parse::<u32>().ok()?),
        None => {
            let page = compact.parse::<u32>().ok()?;
            (page, page)
        }
    };
    (first >= 1 && first <= last && last <= page_count).then_some(PageRange { first, last })
}
