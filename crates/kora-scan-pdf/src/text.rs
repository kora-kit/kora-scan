use lopdf::Document;

const MAX_PAGE_TEXT_CHARS: usize = 200_000;

pub fn page_texts(bytes: &[u8]) -> Vec<String> {
    let Ok(document) = Document::load_mem(bytes) else {
        return Vec::new();
    };
    if document.is_encrypted() {
        return Vec::new();
    }
    document
        .get_pages()
        .into_keys()
        .map(|number| {
            document
                .extract_text(&[number])
                .map(|text| text.chars().take(MAX_PAGE_TEXT_CHARS).collect())
                .unwrap_or_default()
        })
        .collect()
}
