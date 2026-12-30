//! Life at home. Each home of the story has a script of its own: the partner lives there with the
//! player, watches TV, showers, sleeps. The title starts it only in the home's own chapter. While a
//! home of the first three chapters is open again, that one condition is given the present chapter's
//! number instead, and its own number back as soon as the home closes, the switch goes off or the
//! title ends.
//!
//! The way was found by BaysideSafehouse (sjackp), which does it for the Bayside Apartment.

use crate::headout::HeadOut;
use pengvin_mod::regions::MemoryRegion;
use pengvin_mod::{Host, LogLevel};
use std::sync::Arc;
use std::sync::Mutex;
use std::sync::atomic::{AtomicBool, AtomicU8, AtomicU32, Ordering};
use std::thread::JoinHandle;
use std::time::{Duration, Instant};

/// The conditions "it is Chapter 1" to "it is Chapter 5".
const CHAPTERS: [u32; 5] = [
    0x0161_2DBB,
    0x63F7_F2EB,
    0x35C1_167E,
    0x47B0_3A5C,
    0x9817_5B29,
];
const CONDITION_IS_ACTIVE: u64 = 0xD0D3_FDB7_0A5F_EE95;
const PLAYER_CHARACTER: u64 = 0x6BB6_83FC_651C_CE47;
const LUCIA: u64 = 0xD058_819F;
const HOME_IS_OPEN: u64 = 0x8E1A_2837_A380_68D9;
const INTERIOR_AT: u64 = 0xA3B9_6F8F_322C_9361;
const INTERIOR_IS_VALID: u64 = 0xA608_6093_FE83_E4CE;
const INTERIOR_IS_READY: u64 = 0x2BA2_4037_6BEA_9F2D;
const HAS_FURNITURE: u64 = 0xEDA0_A7BD_CD7E_F35D;
/// A place in the flat at Bayside, and what Boobie has standing there.
const FLAT: [f32; 3] = [-475.0, 1235.3, 8.1];
const BOOBIES_THINGS: u64 = 0xC309_302B;

struct Home {
    name: &'static str,
    estate: u64,
    /// Its place in `CHAPTERS`.
    chapter: usize,
    /// The title's record of its script begins with this number, one more, this number, `KIND`.
    script: u32,
    /// Its script holds on to the furniture it starts with, so Boobie's has to be out before.
    furnished: bool,
}
const HOMES: [Home; 3] = [
    Home {
        name: "Key Lento",
        estate: 0x4FDF_20E8,
        chapter: 0,
        script: 0x4579_90F4,
        furnished: false,
    },
    Home {
        name: "Starlet Motel",
        estate: 0x25DA_B739,
        chapter: 1,
        script: 0x4D93_9C16,
        furnished: false,
    },
    Home {
        name: "Bayside",
        estate: 0x33D5_374F,
        chapter: 2,
        script: 0x1BCF_77B3,
        furnished: true,
    },
];
const KIND: u32 = 0x81B1_B9D0;
/// FlowChapter3Complete, one of those Bayside's script does not start with.
const CHAPTER_3_DONE: u32 = 0xCC9B_51B9;
/// Long over once the epilogue runs: put in the place of what would keep a script from starting.
const OVER: u32 = CHAPTERS[0];
/// Where such records were seen so far, looked through first; then everywhere.
const NEAR: (usize, usize) = (0xD_0000_0000, 0xE_0000_0000);
const FAR: (usize, usize) = (0x1_0000_0000, 0x40_0000_0000);
const STEP: usize = 0x10_0000;

/// The title's own routine is at work, or it could not be had.
#[derive(Clone, Copy, PartialEq, Eq)]
#[repr(u8)]
enum State {
    Away,
    Working,
    Failed,
}

#[derive(Default)]
struct Shared {
    /// For each home the chapter's number its script should run in; 0: as the story has it.
    want: [AtomicU32; HOMES.len()],
    state: [AtomicU8; HOMES.len()],
    stop: AtomicBool,
}

pub struct House {
    host: Host,
    head_out: Arc<HeadOut>,
    shared: Arc<Shared>,
    worker: Mutex<Option<JoinHandle<()>>>,
}

fn u32_at(b: &[u8], at: usize) -> u32 {
    b.get(at..at + 4)
        .map_or(0, |v| u32::from_le_bytes([v[0], v[1], v[2], v[3]]))
}

fn u64_at(b: &[u8], at: usize) -> usize {
    (u64::from(u32_at(b, at)) | u64::from(u32_at(b, at + 4)) << 32) as usize
}

fn get<const N: usize>(host: Host, at: usize) -> Option<[u8; N]> {
    let mut b = [0u8; N];
    (at > 0xFFFF && host.memory().read(at, &mut b)).then_some(b)
}

fn is_record(b: &[u8], script: u32) -> bool {
    u32_at(b, 0) == script && u32_at(b, 8) == script && u32_at(b, 12) == KIND
}

/// Where a record's conditions stand: the one it starts with, and those it does not start with.
struct Conditions {
    when: usize,
    not: usize,
    nots: Vec<u32>,
}

/// The conditions of a record, if it is as expected.
fn conditions(host: Host, record: usize, script: u32) -> Option<Conditions> {
    let r = get::<0x90>(host, record)?;
    if !is_record(&r, script) || u32_at(&r, 0x78) & 0xFFFF != 2 {
        return None;
    }
    let body = u64_at(&get::<8>(host, u64_at(&r, 0x70))?, 0);
    let b = get::<0x40>(host, body)?;
    let (when, not) = (u64_at(&b, 0x18), u64_at(&b, 0x38));
    let count = u32_at(&b, 0x30) as usize;
    let number = |at: usize| Some(u32_at(&get::<4>(host, at)?, 0));
    let ok = u32_at(&b, 8) == 3 && u32_at(&b, 0x10) == 1 && u32_at(&b, 0x20) == 0;
    if !ok || when & 3 != 0 || not & 3 != 0 || count > 8 || !CHAPTERS.contains(&number(when)?) {
        return None;
    }
    let nots = (0..count)
        .map(|i| number(not + i * 4))
        .collect::<Option<Vec<_>>>()?;
    let known = |n: &u32| CHAPTERS.contains(n) || *n == CHAPTER_3_DONE;
    nots.iter()
        .all(known)
        .then_some(Conditions { when, not, nots })
}

pub fn region(host: Host, at: usize) -> Option<MemoryRegion> {
    let api = host.raw().regions;
    let mut r = MemoryRegion {
        size: size_of::<MemoryRegion>() as u32,
        ..MemoryRegion::default()
    };
    // SAFETY: the host's own table; `r` is as long as it says.
    unsafe { (api.query)(api.ctx, at, &mut r) }.then_some(r)
}

fn find(host: Host, shared: &Shared, script: u32, (from, to): (usize, usize)) -> Option<usize> {
    let mut buf = vec![0u8; STEP];
    let mut at = from;
    while at < to {
        let r = region(host, at)?;
        let end = r.base + r.region_size as usize;
        if end <= at {
            return None;
        }
        // Committed, for reading and writing, and not a program's own.
        if r.state == 0x1000 && r.protect & 0xFF == 4 && r.kind != 0x100_0000 {
            let mut p = r.base.max(from);
            while p < end {
                if shared.stop.load(Ordering::Acquire) {
                    return None;
                }
                let len = (end - p).min(STEP);
                if host.memory().read(p, &mut buf[..len]) {
                    for i in (0..len.saturating_sub(15)).step_by(8) {
                        if u32_at(&buf, i) == script
                            && is_record(&buf[i..], script)
                            && conditions(host, p + i, script).is_some()
                        {
                            return Some(p + i);
                        }
                    }
                }
                p += len;
            }
        }
        at = end;
    }
    None
}

struct Work {
    host: Host,
    shared: Arc<Shared>,
    /// Which of `HOMES`.
    home: usize,
    record: Option<usize>,
    /// The number it had, while ours is there.
    was: Option<u32>,
    /// What it does not start with, as the title has it.
    nots: Vec<u32>,
    tries: u32,
    next: Instant,
}

impl Work {
    fn new(host: Host, shared: Arc<Shared>, home: usize) -> Self {
        Self {
            host,
            shared,
            home,
            record: None,
            was: None,
            nots: Vec::new(),
            tries: 0,
            next: Instant::now(),
        }
    }

    fn place(&self) -> Option<Conditions> {
        self.record
            .and_then(|r| conditions(self.host, r, HOMES[self.home].script))
    }

    fn state(&self, state: State) {
        self.shared.state[self.home].store(state as u8, Ordering::Release);
    }

    fn log(&self, text: &str) {
        self.host.log(LogLevel::Info, text);
    }

    fn put(&self, at: usize, value: u32) -> bool {
        // SAFETY: `conditions` has just read these four bytes and found a known number there.
        unsafe { self.host.memory().write(at, &value.to_le_bytes()) }
    }

    fn back(&mut self) {
        let Some(was) = self.was.take() else { return };
        let nots = std::mem::take(&mut self.nots);
        let done = self.place().is_some_and(|c| {
            let ours = c.nots.len() == nots.len() && c.nots.iter().all(|n| *n == OVER);
            self.put(c.when, was)
                && (!ours || (0..nots.len()).all(|i| self.put(c.not + i * 4, nots[i])))
        });
        self.log(&format!(
            "home life at {}: left to the story again, {done}",
            HOMES[self.home].name
        ));
    }

    fn step(&mut self) {
        let want = self.shared.want[self.home].load(Ordering::Acquire);
        if want == 0 {
            self.back();
            self.tries = 0;
            self.state(State::Away);
            return;
        }
        // A load may put the record elsewhere.
        let home = &HOMES[self.home];
        let mut at = self.place();
        if at.is_none() && Instant::now() >= self.next {
            let start = Instant::now();
            self.record = find(self.host, &self.shared, home.script, NEAR);
            if self.record.is_none() && self.tries >= 3 {
                self.record = find(self.host, &self.shared, home.script, FAR);
            }
            at = self.place();
            self.next = Instant::now() + Duration::from_secs(5);
            self.tries = if at.is_some() { 0 } else { self.tries + 1 };
            if at.is_some() || self.tries == 1 || self.tries == 5 {
                self.log(&format!(
                    "home life at {}: record {:X?}, {} ms, try {}",
                    home.name,
                    self.record,
                    start.elapsed().as_millis(),
                    self.tries
                ));
            }
        }
        if let Some(c) = at {
            let is = get::<4>(self.host, c.when).map_or(0, |b| u32_at(&b, 0));
            let kept = c.nots.iter().any(|n| *n != OVER);
            if (is != want && is != 0) || kept {
                // Only its own chapter is the home's; anything else is from before a load.
                self.was = Some(CHAPTERS[home.chapter]);
                if kept {
                    self.nots.clone_from(&c.nots);
                }
                let done = (0..c.nots.len()).all(|i| self.put(c.not + i * 4, OVER))
                    && self.put(c.when, want);
                if !done {
                    self.state(State::Failed);
                    return;
                }
                self.log(&format!(
                    "home life at {}: on ({is:08X} -> {want:08X}, {} in the way)",
                    home.name,
                    if kept { c.nots.len() } else { 0 }
                ));
            }
            self.state(State::Working);
        } else if self.tries >= 5 {
            self.state(State::Failed);
        }
    }
}

impl House {
    pub fn new(host: Host) -> Self {
        Self {
            host,
            head_out: Arc::new(HeadOut::new(host)),
            shared: Arc::default(),
            worker: Mutex::new(None),
        }
    }

    /// On the title's script thread, about once a second.
    pub fn look(&self, on: bool) {
        let natives = self.host.natives();
        if !natives.on_script_thread() {
            return;
        }
        let yes = |hash: u64, args: &[u64]| {
            // SAFETY: on the script thread; both take plain numbers and answer yes or no.
            unsafe { natives.call::<1>(hash, args) }.is_some_and(|r| r[0] as u8 != 0)
        };
        let ask = |hash: u64, args: &[u64]| {
            // SAFETY: as above; the answer is a plain number.
            unsafe { natives.call::<1>(hash, args) }.map_or(0, |r| r[0] & 0xFFFF_FFFF)
        };
        // With Lucia as the player the title holds on to Jason but gives him nothing to do; the script does.
        let on = on && ask(PLAYER_CHARACTER, &[0]) != LUCIA;
        // Whether Boobie's things are out of the flat; none while the flat is not there to be asked.
        let cleared = || {
            let [x, y, z] = FLAT.map(|v| u64::from(v.to_bits()));
            let flat = ask(INTERIOR_AT, &[x | y << 32, z]);
            (flat != 0 && yes(INTERIOR_IS_VALID, &[flat]) && yes(INTERIOR_IS_READY, &[flat]))
                .then(|| !yes(HAS_FURNITURE, &[flat, BOOBIES_THINGS]))
        };
        // The latest, should more than one count as the present one.
        let now = CHAPTERS
            .iter()
            .rposition(|c| yes(CONDITION_IS_ACTIVE, &[u64::from(*c)]));
        let open = |home: &Home| yes(HOME_IS_OPEN, &[home.estate, 1]);
        let wanted = on
            && HOMES
                .iter()
                .any(|h| now.is_some_and(|c| c > h.chapter) && open(h));
        let safe = self.head_out.set(wanted);
        let mut any = false;
        for (home, want) in HOMES.iter().zip(&self.shared.want) {
            let chapter = now
                .filter(|c| on && safe && *c > home.chapter && open(home))
                .filter(|_| {
                    !home.furnished || cleared().unwrap_or(want.load(Ordering::Acquire) != 0)
                });
            want.store(chapter.map_or(0, |c| CHAPTERS[c]), Ordering::Release);
            any |= chapter.is_some();
        }
        if any || wanted {
            self.start();
        }
    }

    fn start(&self) {
        let Ok(mut worker) = self.worker.try_lock() else {
            return;
        };
        if worker.is_some() || self.shared.stop.load(Ordering::Acquire) {
            return;
        }
        let (shared, head_out) = (self.shared.clone(), self.head_out.clone());
        let mut work: [Work; HOMES.len()] =
            std::array::from_fn(|i| Work::new(self.host, shared.clone(), i));
        *worker = std::thread::Builder::new()
            .name("epilogue-vi-house".into())
            .spawn(move || {
                while !shared.stop.load(Ordering::Acquire) {
                    head_out.search(&shared.stop);
                    work.iter_mut().for_each(Work::step);
                    std::thread::sleep(Duration::from_millis(500));
                }
                work.iter_mut().for_each(Work::back);
            })
            .ok();
        if worker.is_none() {
            for state in &self.shared.state {
                state.store(State::Failed as u8, Ordering::Release);
            }
        }
    }

    /// Whether the title's own routine could not be had for one of the open homes.
    pub fn failed(&self) -> bool {
        self.shared
            .state
            .iter()
            .any(|s| s.load(Ordering::Acquire) == State::Failed as u8)
    }

    /// Puts the title's own number back and waits for it.
    pub fn stop(&self) {
        if self.host.natives().on_script_thread() {
            self.head_out.set(false);
        }
        self.shared.stop.store(true, Ordering::Release);
        let worker = self.worker.lock().unwrap_or_else(|e| e.into_inner()).take();
        if let Some(worker) = worker {
            let _ = worker.join();
        }
    }
}
