pub(crate) fn characters(config: &str) -> Vec<String> {
    let mut listed = Vec::new();
    let mut inside = false;
    for line in config.lines() {
        if line.trim_end() == "  character_dict:" {
            inside = true;
        } else if inside {
            match line.strip_prefix("  - ") {
                Some(entry) => listed.push(unquoted(entry)),
                None => break,
            }
        }
    }
    listed
}

fn unquoted(entry: &str) -> String {
    match entry.strip_prefix('\'').and_then(|rest| rest.strip_suffix('\'')) {
        Some(inner) => inner.replace("''", "'"),
        None => entry.to_owned(),
    }
}

pub(crate) struct Read {
    pub(crate) text: String,
    pub(crate) confidence: f32,
}

pub(crate) fn greedy(steps: impl Iterator<Item = (usize, f32)>, characters: &[String]) -> Read {
    let mut text = String::new();
    let (mut total, mut kept, mut previous) = (0.0_f32, 0_u32, 0_usize);
    for (class, score) in steps {
        if class != 0 && class != previous {
            match characters.get(class - 1) {
                Some(character) => text.push_str(character),
                None => text.push(' '),
            }
            total += score;
            kept += 1;
        }
        previous = class;
    }
    let confidence = if kept == 0 {
        0.0
    } else {
        (total / kept as f32).clamp(0.0, 1.0)
    };
    Read {
        text: text.split_whitespace().collect::<Vec<_>>().join(" "),
        confidence,
    }
}
