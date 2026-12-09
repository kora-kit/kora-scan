use std::fs;

use brick_scan_domain::api::types::ScanContact;

use crate::documents::failure_code;
use crate::open;
use crate::text::{recognised, text_page};

fn values<'a>(card: &'a str, key: &str) -> Vec<&'a str> {
    card.split("\r\n")
        .filter_map(|line| line.strip_prefix(key).and_then(|rest| rest.strip_prefix(':')))
        .collect()
}

#[test]
fn a_scanned_card_becomes_a_contact_file_with_its_name_phone_and_email() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 3).unwrap();
    let (document, _) = recognised(
        &engine,
        dir.path(),
        "Card",
        &[&[
            "Amelia Hartwell",
            "Head of Research",
            "Northwind Traders Ltd",
            "+44 20 7946 0958",
            "amelia.hartwell@northwind.example",
            "www.northwind.example",
            "12 Harbour Street, Bristol",
        ]],
    );
    let proposal = engine.propose_contact(document).unwrap();
    assert_eq!(proposal.name, "Amelia Hartwell");
    assert_eq!(proposal.job_title, "Head of Research");
    assert_eq!(proposal.organisation, "Northwind Traders Ltd");
    assert_eq!(proposal.phones, ["+44 20 7946 0958"]);
    assert_eq!(proposal.emails, ["amelia.hartwell@northwind.example"]);
    assert_eq!(proposal.web, "www.northwind.example");
    assert_eq!(proposal.address, "12 Harbour Street, Bristol");

    let out = dir.path().join("amelia.vcf");
    engine
        .write_contact(proposal, out.to_string_lossy().into_owned())
        .unwrap();
    let card = fs::read_to_string(&out).unwrap();
    assert!(card.starts_with("BEGIN:VCARD\r\nVERSION:4.0\r\n") && card.ends_with("END:VCARD\r\n"));
    assert_eq!(values(&card, "FN"), ["Amelia Hartwell"]);
    assert_eq!(values(&card, "N"), ["Hartwell;Amelia;;;"]);
    assert_eq!(values(&card, "TEL"), ["+44 20 7946 0958"]);
    assert_eq!(values(&card, "EMAIL"), ["amelia.hartwell@northwind.example"]);
    assert_eq!(values(&card, "ADR"), [";;12 Harbour Street\\, Bristol;;;;"]);
}

#[test]
fn edited_fields_are_written_escaped_and_folded_and_an_empty_contact_is_refused() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 3).unwrap();
    let blank = ScanContact {
        name: "  ".into(),
        organisation: String::new(),
        job_title: String::new(),
        phones: vec![" ".into()],
        emails: vec![],
        web: String::new(),
        address: String::new(),
    };
    let out = dir.path().join("card.vcf");
    assert_eq!(
        failure_code(engine.write_contact(blank.clone(), out.to_string_lossy().into_owned())),
        "scan.contact.empty"
    );
    assert!(!out.exists());
    let edited = ScanContact {
        organisation: "Hartwell; Søn & Co, Ltd".into(),
        address: format!("{} Quay\nBergen", "Lange ".repeat(20)),
        ..blank
    };
    engine
        .write_contact(edited, out.to_string_lossy().into_owned())
        .unwrap();
    let card = fs::read_to_string(&out).unwrap();
    assert!(card.split("\r\n").all(|line| line.len() <= 75));
    let unfolded = card.replace("\r\n ", "");
    assert_eq!(values(&unfolded, "FN"), ["Hartwell\\; Søn & Co\\, Ltd"]);
    assert_eq!(values(&unfolded, "ORG"), ["Hartwell\\; Søn & Co\\, Ltd"]);
    assert!(values(&unfolded, "N").is_empty());
    assert!(values(&unfolded, "ADR")[0].ends_with("Quay Bergen;;;;"));
}

#[test]
fn only_a_recognised_one_page_document_can_become_a_contact() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 3).unwrap();
    let (two, _) = recognised(&engine, dir.path(), "Two", &[&["Amelia Hartwell"], &["Other side"]]);
    assert_eq!(
        failure_code(engine.propose_contact(two)),
        "scan.contact.more_than_one_page"
    );
    let unread = text_page(&engine, dir.path(), "u", &["Amelia Hartwell"]);
    let unread = engine
        .create_document_with_default_title(None, "Unread".into(), vec![unread])
        .unwrap()
        .id;
    assert_eq!(
        failure_code(engine.propose_contact(unread.clone())),
        "scan.text.not_recognised"
    );
    assert_eq!(failure_code(engine.suggest_titles(unread)), "scan.text.not_recognised");
    assert_eq!(
        failure_code(engine.propose_contact("missing".into())),
        "scan.document.not_found"
    );
}

#[test]
fn titles_are_suggested_from_the_first_page_and_never_applied() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 3).unwrap();
    let (document, _) = recognised(
        &engine,
        dir.path(),
        "Scan 2026-12-09",
        &[
            &[
                "Electricity statement",
                "Account 4471 for 31/12/2026",
                "Issued 12 mars 2025",
            ],
            &["Second page heading", "1 January 2020"],
        ],
    );
    let found = engine.suggest_titles(document.clone()).unwrap();
    assert_eq!(
        found.headings.first().map(String::as_str),
        Some("Electricity statement")
    );
    assert!(found.headings.len() <= 2 && !found.headings.contains(&"Second page heading".to_owned()));
    let date = found.date.unwrap();
    assert_eq!((date.year, date.month, date.day), (2026, 12, 31));
    assert_eq!(engine.get_document(document).unwrap().document.title, "Scan 2026-12-09");
}
