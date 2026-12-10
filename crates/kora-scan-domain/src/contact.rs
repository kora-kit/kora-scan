use std::fmt::Write as _;

pub const MAX_CONTACT_FIELD_CHARS: usize = 400;
pub const MAX_CONTACT_ENTRIES: usize = 8;
const NEARLY_AS_TALL: f64 = 0.85;
const ORGANISATION_MARKS: [&str; 14] = [
    "ltd", "limited", "inc", "llc", "gmbh", "sarl", "sas", "sa", "ag", "bv", "plc", "corp", "company", "co",
];

#[derive(Debug, Clone, PartialEq, Eq, Default)]
pub struct Contact {
    pub name: String,
    pub organisation: String,
    pub job_title: String,
    pub phones: Vec<String>,
    pub emails: Vec<String>,
    pub web: String,
    pub address: String,
}

pub struct CardLine<'a> {
    pub text: &'a str,
    pub height: f64,
}

pub fn proposed(lines: &[CardLine<'_>]) -> Contact {
    let mut contact = Contact::default();
    let mut plain: Vec<(usize, &CardLine<'_>)> = Vec::new();
    let mut address = Vec::new();
    for (index, line) in lines.iter().enumerate() {
        let mut claimed = false;
        for token in line.text.split_whitespace() {
            let token = token.trim_matches(|c: char| matches!(c, ',' | ';' | '<' | '>' | '(' | ')'));
            if is_email(token) {
                contact.emails.push(token.to_owned());
                claimed = true;
            } else if is_web(token) && contact.web.is_empty() {
                contact.web = token.to_owned();
                claimed = true;
            }
        }
        if let Some(phone) = phone_in(line.text) {
            contact.phones.push(phone);
            claimed = true;
        }
        if claimed {
            continue;
        }
        if line.text.chars().any(|c| c.is_ascii_digit()) {
            address.push(line.text.trim());
        } else if line.text.chars().any(char::is_alphabetic) {
            plain.push((index, line));
        }
    }
    contact.address = address.join(", ");
    let organisation = plain.iter().position(|(_, line)| {
        line.text
            .split(|c: char| !c.is_alphanumeric())
            .any(|word| ORGANISATION_MARKS.contains(&word.to_lowercase().as_str()))
    });
    if let Some(at) = organisation {
        contact.organisation = plain.remove(at).1.text.trim().to_owned();
    }
    let named = |line: &CardLine<'_>| (2..=4).contains(&line.text.split_whitespace().count());
    let tallest = plain
        .iter()
        .filter(|(_, line)| named(line))
        .map(|(_, line)| line.height)
        .fold(0.0, f64::max);
    let name = plain
        .iter()
        .position(|(_, line)| named(line) && line.height >= tallest * NEARLY_AS_TALL);
    if let Some(at) = name {
        let (index, line) = plain.remove(at);
        contact.name = line.text.trim().to_owned();
        if let Some(next) = plain.iter().position(|(other, _)| *other == index + 1) {
            contact.job_title = plain.remove(next).1.text.trim().to_owned();
        }
    }
    if contact.organisation.is_empty()
        && let Some((_, line)) = plain.first()
    {
        contact.organisation = line.text.trim().to_owned();
    }
    contact.phones.truncate(MAX_CONTACT_ENTRIES);
    contact.emails.truncate(MAX_CONTACT_ENTRIES);
    contact
}

fn is_email(token: &str) -> bool {
    let Some((user, host)) = token.split_once('@') else {
        return false;
    };
    !user.is_empty()
        && host.contains('.')
        && !host.starts_with('.')
        && !host.ends_with('.')
        && host.chars().all(|c| c.is_alphanumeric() || matches!(c, '.' | '-'))
}

fn is_web(token: &str) -> bool {
    let lower = token.to_lowercase();
    if lower.contains('@') {
        return false;
    }
    lower.starts_with("www.") || lower.starts_with("http://") || lower.starts_with("https://")
}

fn phone_in(text: &str) -> Option<String> {
    let mut best = String::new();
    let mut run = String::new();
    for character in text.chars().chain(std::iter::once('\n')) {
        let fits = character.is_ascii_digit() || matches!(character, '+' | ' ' | '-' | '.' | '(' | ')' | '/');
        if fits && !(run.is_empty() && !(character.is_ascii_digit() || matches!(character, '+' | '('))) {
            run.push(character);
            continue;
        }
        if digits(&run) > digits(&best) {
            best = run.trim_end_matches([' ', '-', '.', '(', '/']).to_owned();
        }
        run.clear();
    }
    (7..=15).contains(&digits(&best)).then_some(best)
}

fn digits(text: &str) -> usize {
    text.chars().filter(char::is_ascii_digit).count()
}

pub fn cleaned(contact: &Contact) -> Contact {
    let field = |text: &str| -> String {
        text.chars()
            .map(|c| if c.is_control() { ' ' } else { c })
            .take(MAX_CONTACT_FIELD_CHARS)
            .collect::<String>()
            .trim()
            .to_owned()
    };
    let list = |entries: &[String]| -> Vec<String> {
        entries
            .iter()
            .map(|entry| field(entry))
            .filter(|entry| !entry.is_empty())
            .take(MAX_CONTACT_ENTRIES)
            .collect()
    };
    Contact {
        name: field(&contact.name),
        organisation: field(&contact.organisation),
        job_title: field(&contact.job_title),
        phones: list(&contact.phones),
        emails: list(&contact.emails),
        web: field(&contact.web),
        address: field(&contact.address),
    }
}

pub fn vcard(contact: &Contact) -> Option<String> {
    let contact = cleaned(contact);
    let shown = [&contact.name, &contact.organisation]
        .into_iter()
        .chain(contact.emails.first())
        .chain(contact.phones.first())
        .find(|text| !text.is_empty())?;
    let mut card = String::new();
    let mut put = |line: String| {
        let mut width = 0;
        for character in line.chars() {
            if width + character.len_utf8() > 75 {
                card.push_str("\r\n ");
                width = 1;
            }
            card.push(character);
            width += character.len_utf8();
        }
        card.push_str("\r\n");
    };
    put("BEGIN:VCARD".into());
    put("VERSION:4.0".into());
    put(format!("FN:{}", escaped(shown)));
    if !contact.name.is_empty() {
        let (given, family) = contact.name.rsplit_once(' ').unwrap_or((&contact.name, ""));
        put(format!("N:{};{};;;", escaped(family), escaped(given)));
    }
    let mut optional = |key: &str, value: &str| {
        if !value.is_empty() {
            put(format!("{key}:{}", escaped(value)));
        }
    };
    optional("ORG", &contact.organisation);
    optional("TITLE", &contact.job_title);
    for phone in &contact.phones {
        optional("TEL", phone);
    }
    for email in &contact.emails {
        optional("EMAIL", email);
    }
    optional("URL", &contact.web);
    if !contact.address.is_empty() {
        let mut line = String::from("ADR:;;");
        let _ = write!(line, "{};;;;", escaped(&contact.address));
        put(line);
    }
    put("END:VCARD".into());
    Some(card)
}

fn escaped(text: &str) -> String {
    let mut out = String::with_capacity(text.len());
    for character in text.chars() {
        match character {
            '\\' => out.push_str("\\\\"),
            ',' => out.push_str("\\,"),
            ';' => out.push_str("\\;"),
            other => out.push(other),
        }
    }
    out
}
