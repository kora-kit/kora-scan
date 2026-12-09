const EDGE_FLOOR: f32 = 6.0;
const EDGE_OVER_TYPICAL: f32 = 1.5;
const LEVELS_PER_UNIT: f32 = 4.0;
const LEVELS: usize = 1024;

pub(crate) struct Luma {
    pub width: usize,
    pub height: usize,
    pub values: Vec<u8>,
}

#[derive(Debug, Clone, Copy)]
pub(crate) struct Edge {
    pub strength: f32,
    pub nx: f32,
    pub ny: f32,
}

pub(crate) struct Edges {
    pub width: usize,
    pub height: usize,
    cells: Vec<Option<Edge>>,
}

struct Field {
    width: usize,
    height: usize,
    values: Vec<f32>,
}

impl Field {
    fn at(&self, x: usize, y: usize) -> f32 {
        self.values.get(y * self.width + x).copied().unwrap_or(0.0)
    }

    fn smoothed(&self, across: bool) -> Self {
        let (w, h) = (self.width, self.height);
        let mut values = Vec::with_capacity(w * h);
        for y in 0..h {
            for x in 0..w {
                let (before, after) = if across {
                    (self.at(x.saturating_sub(1), y), self.at((x + 1).min(w - 1), y))
                } else {
                    (self.at(x, y.saturating_sub(1)), self.at(x, (y + 1).min(h - 1)))
                };
                values.push((before + 2.0 * self.at(x, y) + after) / 4.0);
            }
        }
        Self {
            width: w,
            height: h,
            values,
        }
    }
}

impl Edges {
    pub(crate) fn find(luma: &Luma) -> Self {
        let (w, h) = (luma.width, luma.height);
        let mut cells = vec![None; w * h];
        if w < 3 || h < 3 || luma.values.len() < w * h {
            return Self {
                width: w,
                height: h,
                cells,
            };
        }
        let field = Field {
            width: w,
            height: h,
            values: luma.values.iter().map(|&v| f32::from(v)).collect(),
        };
        let soft = field.smoothed(true).smoothed(false).smoothed(true).smoothed(false);
        let (gx, gy, strength) = gradients(&soft);
        let floor = EDGE_FLOOR.max(EDGE_OVER_TYPICAL * typical(&strength));
        for y in 1..h - 1 {
            for x in 1..w - 1 {
                let s = strength.at(x, y);
                if s < floor {
                    continue;
                }
                let (nx, ny) = (gx.at(x, y) / s, gy.at(x, y) / s);
                let (dx, dy) = (nx.round() as isize, ny.round() as isize);
                let ahead = strength.at(x.saturating_add_signed(dx), y.saturating_add_signed(dy));
                let behind = strength.at(x.saturating_add_signed(-dx), y.saturating_add_signed(-dy));
                if s >= ahead
                    && s > behind
                    && let Some(cell) = cells.get_mut(y * w + x)
                {
                    *cell = Some(Edge { strength: s, nx, ny });
                }
            }
        }
        Self {
            width: w,
            height: h,
            cells,
        }
    }

    pub(crate) fn at(&self, x: f64, y: f64) -> Option<Edge> {
        if x < 0.0 || y < 0.0 {
            return None;
        }
        let (x, y) = (x as usize, y as usize);
        if x >= self.width || y >= self.height {
            return None;
        }
        self.cells.get(y * self.width + x).copied().flatten()
    }

    pub(crate) fn each(&self) -> impl Iterator<Item = (usize, usize, Edge)> + '_ {
        let width = self.width.max(1);
        self.cells
            .iter()
            .enumerate()
            .filter_map(move |(index, cell)| cell.map(|edge| (index % width, index / width, edge)))
    }
}

fn gradients(soft: &Field) -> (Field, Field, Field) {
    let (w, h) = (soft.width, soft.height);
    let blank = || Field {
        width: w,
        height: h,
        values: vec![0.0; w * h],
    };
    let (mut gx, mut gy, mut strength) = (blank(), blank(), blank());
    for y in 1..h - 1 {
        for x in 1..w - 1 {
            let column = |cx: usize| soft.at(cx, y - 1) + 2.0 * soft.at(cx, y) + soft.at(cx, y + 1);
            let row = |ry: usize| soft.at(x - 1, ry) + 2.0 * soft.at(x, ry) + soft.at(x + 1, ry);
            let dx = (column(x + 1) - column(x - 1)) / 4.0;
            let dy = (row(y + 1) - row(y - 1)) / 4.0;
            let index = y * w + x;
            if let (Some(a), Some(b), Some(c)) = (
                gx.values.get_mut(index),
                gy.values.get_mut(index),
                strength.values.get_mut(index),
            ) {
                *a = dx;
                *b = dy;
                *c = dx.hypot(dy);
            }
        }
    }
    (gx, gy, strength)
}

fn typical(strength: &Field) -> f32 {
    let mut counts = vec![0_usize; LEVELS];
    for &value in &strength.values {
        let level = ((value * LEVELS_PER_UNIT) as usize).min(LEVELS - 1);
        if let Some(count) = counts.get_mut(level) {
            *count += 1;
        }
    }
    let half = strength.values.len() / 2;
    let mut seen = 0;
    for (level, count) in counts.iter().enumerate() {
        seen += count;
        if seen > half {
            return (level as f32 + 0.5) / LEVELS_PER_UNIT;
        }
    }
    0.0
}
