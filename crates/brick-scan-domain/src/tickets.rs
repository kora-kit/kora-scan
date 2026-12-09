use std::collections::HashMap;
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::{Arc, Mutex, PoisonError};

use brick_engine::{CancelToken, JobGuard, Progress, ProgressSink};

#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub struct TicketProgress {
    pub done: u64,
    pub total: u64,
}

#[derive(Default)]
struct Ticket {
    token: Option<CancelToken>,
    cancelled: bool,
    progress: TicketProgress,
}

#[derive(Clone, Default)]
pub struct Tickets {
    next: Arc<AtomicU64>,
    open: Arc<Mutex<HashMap<u64, Ticket>>>,
}

impl Tickets {
    pub fn issue(&self) -> u64 {
        let id = self.next.fetch_add(1, Ordering::Relaxed).wrapping_add(1);
        self.lock().insert(id, Ticket::default());
        id
    }

    pub fn sink(&self, ticket: u64) -> Arc<dyn ProgressSink> {
        let tickets = self.clone();
        Arc::new(move |step: Progress| {
            if let Some(entry) = tickets.lock().get_mut(&ticket) {
                entry.progress = TicketProgress {
                    done: step.done,
                    total: step.total.unwrap_or(0),
                };
            }
        })
    }

    pub fn attach(&self, ticket: u64, guard: &JobGuard) -> bool {
        let token = guard.context().token().clone();
        let mut open = self.lock();
        let Some(entry) = open.get_mut(&ticket) else {
            return false;
        };
        if entry.cancelled {
            token.cancel();
        }
        entry.token = Some(token);
        true
    }

    pub fn cancel(&self, ticket: u64) -> bool {
        let mut open = self.lock();
        let Some(entry) = open.get_mut(&ticket) else {
            return false;
        };
        entry.cancelled = true;
        if let Some(token) = &entry.token {
            token.cancel();
        }
        true
    }

    pub fn progress(&self, ticket: u64) -> Option<TicketProgress> {
        self.lock().get(&ticket).map(|entry| entry.progress)
    }

    pub fn close(&self, ticket: u64) {
        self.lock().remove(&ticket);
    }

    fn lock(&self) -> std::sync::MutexGuard<'_, HashMap<u64, Ticket>> {
        self.open.lock().unwrap_or_else(PoisonError::into_inner)
    }
}
