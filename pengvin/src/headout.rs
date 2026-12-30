//! "Head out" at home. The script all homes share crashes the title when the partner is asked to
//! head out from a home of the first chapters: one step in it relies on something only the later
//! homes have. Seven of its bytes lead past that step.
//!
//! The way was found by Keys to the Keys (fb6cujo). Without it no home of the first chapters gets
//! its routine.

use crate::house::region;
use pengvin_mod::{Host, LogLevel};
use std::sync::atomic::{AtomicBool, AtomicU32, AtomicUsize, Ordering};
use std::time::Instant;

/// Where the step is in the script, which itself begins at a multiple of `GRID`.
const AT: usize = 0x2_EC1C;
const GRID: usize = 0x1_0000;
const LONG: usize = 0x1A_0000;
/// Where the title keeps its scripts, whatever starts it.
const FROM: usize = 0x1_0000_0000;
const TO: usize = 0x100_0000_0000;
const TITLES: [u8; 7] = [0x37, 0xAB, 0xD5, 0xDD, 0x0B, 0x8D, 0xE6];
const OURS: [u8; 7] = [0x37, 0xAB, 0xD5, 0x1A, 0x90, 0x8D, 0xE6];
/// What follows, to be sure of the place.
const AFTER: [u8; 32] = [
    0x37, 0xAB, 0xD5, 0x1A, 0x90, 0x8D, 0xE6, 0x37, 0xAB, 0x75, 0xF6, 0xC2, 0xF6, 0xD3, 0x69, 0xBA,
    0xB0, 0x17, 0xE0, 0x5E, 0xF5, 0xE9, 0xA0, 0x87, 0x85, 0x56, 0x3B, 0x67, 0x67, 0x85, 0x1A, 0x90,
];

#[derive(Clone, Copy, PartialEq, Eq)]
enum Step {
    Titles,
    Ours,
    Unknown,
}

pub struct HeadOut {
    host: Host,
    wanted: AtomicBool,
    /// Where the step was found, or 0.
    place: AtomicUsize,
    /// How often all was looked through without finding it since it was last there.
    passes: AtomicU32,
}

impl HeadOut {
    pub fn new(host: Host) -> Self {
        Self {
            host,
            wanted: AtomicBool::new(false),
            place: AtomicUsize::new(0),
            passes: AtomicU32::new(0),
        }
    }

    fn bytes<const N: usize>(&self, at: usize) -> Option<[u8; N]> {
        let mut b = [0u8; N];
        (at > 0xFFFF && self.host.memory().read(at, &mut b)).then_some(b)
    }

    /// Off the script thread, now and then: looks for the script while it is wanted and not known.
    pub fn search(&self, stop: &AtomicBool) {
        if !self.wanted.load(Ordering::Acquire) || self.place.load(Ordering::Acquire) != 0 {
            return;
        }
        let begin = Instant::now();
        let mut at = FROM;
        while at < TO {
            let Some(r) = region(self.host, at) else {
                break;
            };
            let end = r.base + r.region_size as usize;
            if end <= at {
                break;
            }
            if r.state == 0x1000 && r.protect & 0xFF == 4 && r.kind != 0x100_0000 {
                let mut p = r.base.next_multiple_of(GRID);
                while p + LONG <= end {
                    if stop.load(Ordering::Acquire) {
                        return;
                    }
                    if self.is(p + AT) != Step::Unknown {
                        self.place.store(p + AT, Ordering::Release);
                        self.host.log(
                            LogLevel::Info,
                            &format!(
                                "\"head out\": script at {p:X}, {} ms",
                                begin.elapsed().as_millis()
                            ),
                        );
                        return;
                    }
                    p += GRID;
                }
            }
            at = end;
        }
        if self.passes.fetch_add(1, Ordering::AcqRel) == 0 {
            self.host.log(
                LogLevel::Info,
                &format!(
                    "\"head out\": script not there yet, {} ms",
                    begin.elapsed().as_millis()
                ),
            );
        }
    }

    fn is(&self, at: usize) -> Step {
        match self.bytes::<39>(at) {
            Some(b) if b[7..] == AFTER && b[..7] == TITLES => Step::Titles,
            Some(b) if b[7..] == AFTER && b[..7] == OURS => Step::Ours,
            _ => Step::Unknown,
        }
    }

    /// On the title's script thread: leads past the step, or back to it. Whether a home's routine
    /// may run: the step is out of the way, or the script is not even there.
    pub fn set(&self, on: bool) -> bool {
        self.wanted.store(on, Ordering::Release);
        let at = self.place.load(Ordering::Acquire);
        if at == 0 {
            return self.passes.load(Ordering::Acquire) > 0;
        }
        let (from, to, there) = if on {
            (TITLES, OURS, Step::Titles)
        } else {
            (OURS, TITLES, Step::Ours)
        };
        let now = self.is(at);
        if now == Step::Unknown {
            // Gone, or loaded elsewhere by now.
            self.place.store(0, Ordering::Release);
            self.passes.store(0, Ordering::Release);
            return false;
        }
        if now != there {
            return true;
        }
        // SAFETY: on the script thread, so the script is not running; the seven bytes are one step
        // of it, checked with what follows, and are replaced by the same step to another place.
        let done = unsafe { self.host.memory_ext().patch_live(at, Some(&from), &to) };
        self.host.log(
            LogLevel::Info,
            &format!(
                "\"head out\": {}, {done}",
                if on {
                    "leads past the crash"
                } else {
                    "as the title has it"
                }
            ),
        );
        done
    }
}
