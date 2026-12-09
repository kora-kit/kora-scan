use std::collections::HashSet;

use brick_engine::sql::{Connection, OptionalExtension, params};
use brick_engine::{Command, CommandError, StorageError};

use super::context::ScanContext;
use super::library::MAX_BATCH_DOCUMENTS;
use super::now;
use super::refusal::{Outcome, Refusal};

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct PinState {
    pub id: String,
    pub pinned_at: Option<i64>,
}

pub struct PinDocuments {
    pub ids: Vec<String>,
    pub pinned: bool,
}

impl Command for PinDocuments {
    const NAME: &'static str = "scan.document.pin";
    type Output = Outcome<Vec<PinState>>;
}

pub struct RestorePins {
    pub states: Vec<PinState>,
}

impl Command for RestorePins {
    const NAME: &'static str = "scan.document.pin_restore";
    type Output = Outcome<Vec<PinState>>;
}

fn pinned_at(connection: &Connection, id: &str) -> Result<Option<Option<i64>>, StorageError> {
    Ok(connection
        .query_row(
            "SELECT pinned_at FROM scan_documents WHERE id = ?1 AND deleted_at IS NULL;",
            params![id],
            |row| row.get(0),
        )
        .optional()?)
}

fn apply<C: Command>(
    context: &ScanContext,
    wanted: Vec<PinState>,
    keep_pin_time: bool,
) -> Result<Outcome<Vec<PinState>>, CommandError> {
    if wanted.is_empty() || wanted.len() > MAX_BATCH_DOCUMENTS {
        return Err(CommandError::invalid::<C>("document count out of range"));
    }
    let mut seen = HashSet::new();
    let wanted: Vec<PinState> = wanted
        .into_iter()
        .filter(|state| seen.insert(state.id.clone()))
        .collect();
    context.store.command::<C, _>(|store| {
        store.transaction(|tx| {
            let mut previous = Vec::with_capacity(wanted.len());
            for state in &wanted {
                let Some(at) = pinned_at(tx, &state.id)? else {
                    return Ok(Err(Refusal::DocumentNotFound));
                };
                previous.push(PinState {
                    id: state.id.clone(),
                    pinned_at: at,
                });
            }
            for (state, before) in wanted.iter().zip(&previous) {
                let kept = keep_pin_time && before.pinned_at.is_some() && state.pinned_at.is_some();
                if !kept && state.pinned_at != before.pinned_at {
                    tx.execute(
                        "UPDATE scan_documents SET pinned_at = ?2 WHERE id = ?1;",
                        params![state.id, state.pinned_at],
                    )?;
                }
            }
            Ok(Ok(previous))
        })
    })
}

pub(super) fn pin_documents(
    context: &ScanContext,
    command: PinDocuments,
) -> Result<Outcome<Vec<PinState>>, CommandError> {
    let time = now();
    let wanted = command
        .ids
        .into_iter()
        .map(|id| PinState {
            id,
            pinned_at: command.pinned.then_some(time),
        })
        .collect::<Vec<_>>();
    apply::<PinDocuments>(context, wanted, true)
}

pub(super) fn restore_pins(
    context: &ScanContext,
    command: RestorePins,
) -> Result<Outcome<Vec<PinState>>, CommandError> {
    apply::<RestorePins>(context, command.states, false)
}
