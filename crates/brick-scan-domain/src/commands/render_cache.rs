use std::hash::{DefaultHasher, Hash, Hasher};

use brick_engine::files::FileKey;
use brick_engine::sql::{Connection, OptionalExtension, params};
use brick_engine::{Command, CommandError, StorageError};
use brick_scan_imaging::{decode, encode_jpeg, fit_within};
use uuid::Uuid;

use super::context::ScanContext;
use super::files::{insert_file, remove_files};
use super::now;

const RENDER_VERSION: u32 = 1;
const THUMBNAIL_SIDE: u32 = 512;
const RENDERED_SIDE: u32 = 2048;
const HEADER: usize = 12;
const QUALITY: u8 = 85;
const SKIPPED_COLUMNS: [&str; 3] = ["rendered_file_id", "thumbnail_file_id", "position"];
const PAGE_TABLES: [(&str, &str); 4] = [
    ("scan_page_retouch", "page_id"),
    ("scan_card_sheets", "page_id"),
    ("scan_page_trims", "page_id"),
    ("scan_markings", "page_id"),
];

#[derive(Clone, Copy)]
enum Slot {
    Thumbnail,
    Rendered,
}

impl Slot {
    fn for_side(side: u32) -> Self {
        if side <= THUMBNAIL_SIDE {
            Self::Thumbnail
        } else {
            Self::Rendered
        }
    }

    fn column(self) -> &'static str {
        match self {
            Self::Thumbnail => "thumbnail_file_id",
            Self::Rendered => "rendered_file_id",
        }
    }

    fn kind(self) -> &'static str {
        match self {
            Self::Thumbnail => "thumbnail",
            Self::Rendered => "rendered_image",
        }
    }
}

pub(super) enum Lookup {
    Hit(Vec<u8>),
    Miss(u64),
}

struct Kept {
    side: u32,
    jpeg: Vec<u8>,
}

pub(super) fn kept_side(side: u32) -> Option<u32> {
    match side {
        0..=THUMBNAIL_SIDE => Some(THUMBNAIL_SIDE),
        _ if side <= RENDERED_SIDE => Some(RENDERED_SIDE),
        _ => None,
    }
}

pub(super) fn shrink(jpeg: Vec<u8>, side: u32) -> Vec<u8> {
    let Ok(image) = decode(&jpeg) else {
        return jpeg;
    };
    if image.width().max(image.height()) <= side {
        return jpeg;
    }
    encode_jpeg(&fit_within(&image, side), QUALITY).unwrap_or(jpeg)
}

pub(super) fn lookup<C: Command>(context: &ScanContext, page_id: &str, side: u32) -> Result<Lookup, CommandError> {
    let slot = Slot::for_side(side);
    let (stamp, own, larger) = context.store.command::<C, _>(|store| {
        let connection = store.connection();
        let stamp = page_stamp(connection, page_id)?;
        let own = slot_file(connection, page_id, slot)?;
        let larger = match slot {
            Slot::Thumbnail => slot_file(connection, page_id, Slot::Rendered)?,
            Slot::Rendered => None,
        };
        Ok((stamp, own, larger))
    })?;
    if let Some(kept) = own.and_then(|file| read_kept(context, &file, stamp))
        && kept.side == side
    {
        return Ok(Lookup::Hit(kept.jpeg));
    }
    let smaller = larger
        .and_then(|file| read_kept(context, &file, stamp))
        .filter(|kept| kept.side > side)
        .map(|kept| shrink(kept.jpeg, side));
    if let Some(jpeg) = smaller {
        remember::<C>(context, page_id, side, stamp, &jpeg);
        return Ok(Lookup::Hit(jpeg));
    }
    Ok(Lookup::Miss(stamp))
}

pub(super) fn remember<C: Command>(context: &ScanContext, page_id: &str, side: u32, stamp: u64, jpeg: &[u8]) {
    let _ = keep::<C>(context, page_id, side, stamp, jpeg);
}

fn keep<C: Command>(
    context: &ScanContext,
    page_id: &str,
    side: u32,
    stamp: u64,
    jpeg: &[u8],
) -> Result<(), CommandError> {
    let slot = Slot::for_side(side);
    let mut bytes = Vec::with_capacity(HEADER + jpeg.len());
    bytes.extend_from_slice(&stamp.to_le_bytes());
    bytes.extend_from_slice(&side.to_le_bytes());
    bytes.extend_from_slice(jpeg);
    let file_id = Uuid::now_v7().to_string();
    let seal = context
        .cache
        .write_bytes(&file_id, &bytes)
        .map_err(|error| CommandError::failed::<C>(error.to_string()))?;
    let replaced = context.store.command::<C, _>(|store| {
        store.transaction(|tx| {
            let previous = tx
                .query_row(
                    &format!(
                        "SELECT {} FROM scan_pages WHERE id = ?1 AND state = 'live';",
                        slot.column()
                    ),
                    params![page_id],
                    |row| row.get::<_, Option<String>>(0),
                )
                .optional()?;
            let Some(previous) = previous else {
                return Ok(None);
            };
            insert_file(tx, &file_id, slot.kind(), &seal, "complete", now())?;
            tx.execute(
                &format!("UPDATE scan_pages SET {} = ?2 WHERE id = ?1;", slot.column()),
                params![page_id, file_id],
            )?;
            if let Some(old) = &previous {
                tx.execute("UPDATE scan_files SET state = 'orphaned' WHERE id = ?1;", params![old])?;
            }
            Ok(Some(previous))
        })
    });
    match replaced {
        Ok(Some(previous)) => {
            remove_files(context, &previous.into_iter().collect::<Vec<_>>())?;
            Ok(())
        }
        Ok(None) => {
            let _ = context.cache.remove(&file_id);
            Ok(())
        }
        Err(error) => {
            let _ = context.cache.remove(&file_id);
            Err(error)
        }
    }
}

fn slot_file(connection: &Connection, page_id: &str, slot: Slot) -> Result<Option<(String, Vec<u8>)>, StorageError> {
    Ok(connection
        .query_row(
            &format!(
                "SELECT f.id, f.file_key FROM scan_pages p JOIN scan_files f ON f.id = p.{} \
                 WHERE p.id = ?1 AND p.state = 'live' AND f.state = 'complete';",
                slot.column()
            ),
            params![page_id],
            |row| Ok((row.get(0)?, row.get(1)?)),
        )
        .optional()?)
}

fn read_kept(context: &ScanContext, file: &(String, Vec<u8>), stamp: u64) -> Option<Kept> {
    let key = FileKey::from_bytes(&file.1).ok()?;
    let bytes = context.cache.read_to_vec(&file.0, &key).ok()?;
    let kept_stamp = u64::from_le_bytes(bytes.get(..8)?.try_into().ok()?);
    let side = u32::from_le_bytes(bytes.get(8..HEADER)?.try_into().ok()?);
    (kept_stamp == stamp).then(|| Kept {
        side,
        jpeg: bytes.get(HEADER..).map(<[u8]>::to_vec).unwrap_or_default(),
    })
}

pub(super) fn page_stamp(connection: &Connection, page_id: &str) -> Result<u64, StorageError> {
    let mut hasher = DefaultHasher::new();
    RENDER_VERSION.hash(&mut hasher);
    hash_rows(connection, &mut hasher, "scan_pages", "id", page_id)?;
    for (table, column) in PAGE_TABLES {
        if table_exists(connection, table)? {
            hash_rows(connection, &mut hasher, table, column, page_id)?;
        }
    }
    Ok(hasher.finish())
}

fn table_exists(connection: &Connection, table: &str) -> Result<bool, StorageError> {
    Ok(connection.query_row(
        "SELECT EXISTS (SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?1);",
        params![table],
        |row| row.get(0),
    )?)
}

fn hash_rows(
    connection: &Connection,
    hasher: &mut DefaultHasher,
    table: &str,
    column: &str,
    page_id: &str,
) -> Result<(), StorageError> {
    let mut statement = connection.prepare(&format!("SELECT * FROM {table} WHERE {column} = ?1 ORDER BY rowid;"))?;
    let names: Vec<String> = statement.column_names().map(str::to_owned).collect();
    let mut rows = statement.query(params![page_id])?;
    table.hash(hasher);
    while let Some(row) = rows.next()? {
        for (index, name) in names.iter().enumerate() {
            if SKIPPED_COLUMNS.contains(&name.as_str()) {
                continue;
            }
            name.hash(hasher);
            format!("{:?}", row.get_ref(index)?).hash(hasher);
        }
    }
    Ok(())
}
