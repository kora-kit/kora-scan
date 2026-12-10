use unicode_normalization::UnicodeNormalization;
use unicode_normalization::char::is_combining_mark;

pub fn normalised(text: &str) -> String {
    text.nfkd()
        .filter(|character| !is_combining_mark(*character))
        .flat_map(char::to_lowercase)
        .map(|character| if character.is_alphanumeric() { character } else { ' ' })
        .collect::<String>()
        .split_whitespace()
        .collect::<Vec<_>>()
        .join(" ")
}

pub fn words(text: &str) -> Vec<String> {
    normalised(text)
        .split(' ')
        .filter(|word| !word.is_empty())
        .map(str::to_owned)
        .collect()
}

pub fn searchable(lines: &[&str]) -> String {
    let mut out = Vec::new();
    for (index, line) in lines.iter().enumerate() {
        out.push(normalised(line));
        let Some(stem) = line.trim_end().strip_suffix(['-', '\u{2010}', '\u{ad}']) else {
            continue;
        };
        let head = stem.split_whitespace().next_back().unwrap_or("");
        let tail = lines
            .get(index + 1)
            .and_then(|next| next.split_whitespace().next())
            .unwrap_or("");
        if !head.is_empty() && !tail.is_empty() {
            out.push(normalised(&format!("{head}{tail}")));
        }
    }
    out.retain(|part| !part.is_empty());
    out.join(" ")
}
