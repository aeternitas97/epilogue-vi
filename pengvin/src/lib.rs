//! Epilogue VI for PengVIn: hands `scripts/epilogue_vi.luau`, where all of the mod is, to VISE and
//! passes the settings page's switches on to it. `library/epilogue_vi_home.cpp`, the same optional library
//! that other launchers load as a file of its own, is built in and handed to VISE as a plugin.


use std::panic::{AssertUnwindSafe, catch_unwind};
use std::sync::Mutex;
use std::sync::atomic::{AtomicU64, Ordering};

use pengvin_mod::config::ConfigId;
use pengvin_mod::events::EVENT_EXCLUDE_SELF;
use pengvin_mod::{Host, NativeMod, Utf8, declare_mod};

/// VISE sends this once it can take scripts, and again after it starts anew.
const TOPIC_READY: &str = "vise:ready";
const TOPIC_REGISTER_SCRIPTS: &str = "vise:register_scripts";
const TOPIC_REGISTER_PLUGIN: &str = "vise:register_plugin";
const TOPIC_VISE_EMIT_EVENT: &str = "vise:emit_event";

// The library's two entries, as VISE knows them. Only their addresses are used here.
unsafe extern "C" {
    fn vise_plugin_init();
    fn vise_plugin_shutdown();
}

/// Seconds after which the settings are sent again, for a script that was loaded anew.
const AGAIN: f64 = 2.0;

#[derive(Default)]
struct Settings {
    /// Goes up with every change: the script takes each only once, so its own menu counts too.
    rev: u64,
    enabled: bool,
    early: bool,
    free: bool,
    all: bool,
    partner: bool,
    extended: bool,
    cars: bool,
    since: f64,
}

/// `text` as it goes between the quotes of a JSON string.
fn escaped(text: &str) -> String {
    let mut out = String::with_capacity(text.len());
    for c in text.chars() {
        match c {
            '"' | '\\' => out.extend(['\\', c]),
            c if u32::from(c) < 0x20 => out.push_str(&format!("\\u{:04x}", u32::from(c))),
            c => out.push(c),
        }
    }
    out
}

struct Epilogue {
    host: Host,
    settings: Mutex<Settings>,
    ready: AtomicU64,
}

impl Epilogue {
    fn change(&self, how: impl FnOnce(&mut Settings)) {
        let mut settings = self.settings.lock().unwrap_or_else(|e| e.into_inner());
        how(&mut settings);
        settings.rev += 1;
        settings.since = AGAIN;
    }

    /// Tells VISE where the script and the library are. It takes each only once, however often it is told.
    fn offer(&self) {
        let dir = std::path::Path::new(self.host.mod_dir()).join("scripts");
        let payload = format!(
            r#"{{"name":"epilogue-vi","dir":"{}"}}"#,
            escaped(&dir.to_string_lossy())
        );
        let _ = self
            .host
            .events()
            .emit(TOPIC_REGISTER_SCRIPTS, &payload, EVENT_EXCLUDE_SELF);
        let payload = format!(
            r#"{{"name":"epilogue-vi-home","dir":"{}","init":"{:#x}","shutdown":"{:#x}"}}"#,
            escaped(self.host.mod_dir()),
            vise_plugin_init as *const () as usize,
            vise_plugin_shutdown as *const () as usize
        );
        let _ = self
            .host
            .events()
            .emit(TOPIC_REGISTER_PLUGIN, &payload, EVENT_EXCLUDE_SELF);
    }

    fn send(&self, settings: &Settings) {
        let payload = format!(
            r#"{{"name":"epilogue_vi:config","payload":{{"rev":{},"page":true,"enabled":{},"early":{},"free":{},"all":{},"partner":{},"extended":{},"cars":{}}}}}"#,
            settings.rev,
            settings.enabled,
            settings.early,
            settings.free,
            settings.all,
            settings.partner,
            settings.extended,
            settings.cars
        );
        let _ = self
            .host
            .events()
            .emit(TOPIC_VISE_EMIT_EVENT, &payload, EVENT_EXCLUDE_SELF);
    }
}

unsafe extern "C" fn on_enabled(user: usize, _id: ConfigId, value: bool) {
    let _ = catch_unwind(AssertUnwindSafe(|| {
        // SAFETY: `user` is the mod, which outlives its settings.
        unsafe { &*(user as *const Epilogue) }.change(|s| s.enabled = value);
    }));
}

unsafe extern "C" fn on_early(user: usize, _id: ConfigId, value: bool) {
    let _ = catch_unwind(AssertUnwindSafe(|| {
        // SAFETY: as in `on_enabled`.
        unsafe { &*(user as *const Epilogue) }.change(|s| s.early = value);
    }));
}

unsafe extern "C" fn on_free(user: usize, _id: ConfigId, value: bool) {
    let _ = catch_unwind(AssertUnwindSafe(|| {
        // SAFETY: as in `on_enabled`.
        unsafe { &*(user as *const Epilogue) }.change(|s| s.free = value);
    }));
}

unsafe extern "C" fn on_all(user: usize, _id: ConfigId, value: bool) {
    let _ = catch_unwind(AssertUnwindSafe(|| {
        // SAFETY: as in `on_enabled`.
        unsafe { &*(user as *const Epilogue) }.change(|s| s.all = value);
    }));
}

unsafe extern "C" fn on_partner(user: usize, _id: ConfigId, value: bool) {
    let _ = catch_unwind(AssertUnwindSafe(|| {
        // SAFETY: as in `on_enabled`.
        unsafe { &*(user as *const Epilogue) }.change(|s| s.partner = value);
    }));
}

unsafe extern "C" fn on_extended(user: usize, _id: ConfigId, value: bool) {
    let _ = catch_unwind(AssertUnwindSafe(|| {
        // SAFETY: as in `on_enabled`.
        unsafe { &*(user as *const Epilogue) }.change(|s| s.extended = value);
    }));
}

unsafe extern "C" fn on_cars(user: usize, _id: ConfigId, value: bool) {
    let _ = catch_unwind(AssertUnwindSafe(|| {
        // SAFETY: as in `on_enabled`.
        unsafe { &*(user as *const Epilogue) }.change(|s| s.cars = value);
    }));
}

unsafe extern "C" fn on_vise_ready(user: usize, _name: Utf8, _payload: Utf8) {
    let _ = catch_unwind(AssertUnwindSafe(|| {
        // SAFETY: as in `on_enabled`; it is unsubscribed before the mod goes.
        let this = unsafe { &*(user as *const Epilogue) };
        this.offer();
        if let Ok(settings) = this.settings.try_lock() {
            this.send(&settings);
        }
    }));
}

impl NativeMod for Epilogue {
    fn init(host: Host) -> Result<Self, String> {
        Ok(Self {
            host,
            settings: Mutex::new(Settings {
                rev: 1,
                enabled: true,
                partner: true,
                extended: true,
                cars: true,
                ..Settings::default()
            }),
            ready: AtomicU64::new(0),
        })
    }

    fn register(&self, host: Host) -> Result<(), String> {
        let user = std::ptr::from_ref(self) as usize;
        let config = host.config();
        let enabled = config.register_bool(
            "enabled",
            "Epilogue",
            "Once the story is over, the last main missions leave the map and you choose where to live. Switch it off to get them back.",
            true,
            Some(on_enabled),
            user,
        );
        let early = config.register_bool(
            "early",
            "Start after VCIA Takedown",
            "Free play already from there on. The story waits until you switch this off.",
            false,
            Some(on_early),
            user,
        );
        let free = config.register_bool(
            "free",
            "Free Key Lento rebuild",
            "On: the house is rebuilt for nothing. Off: it costs $75,000 from the bank account.",
            false,
            Some(on_free),
            user,
        );
        let all = config.register_bool(
            "all",
            "All safehouses",
            "On: every safehouse of the story is open and on the map while the epilogue runs. Off: only the home you picked.",
            false,
            Some(on_all),
            user,
        );
        let partner = config.register_bool(
            "partner",
            "Partner at home",
            "On: your partner lives with you at Key Lento, the motel and Bayside. Off: they stay away. The newer homes are the title's own.",
            true,
            Some(on_partner),
            user,
        );
        let extended = config.register_bool(
            "extended",
            "Extended Home Life",
            "On: at Key Lento, the motel and Bayside your partner has the title's own routine, with Head out and more, whichever of the two you play. Off: a simpler version.",
            true,
            Some(on_extended),
            user,
        );
        let cars = config.register_bool(
            "cars",
            "Cars at home",
            "On: a car you leave at your home stands there again after loading. Off: the game does as it likes with them.",
            true,
            Some(on_cars),
            user,
        );
        self.change(|s| {
            s.enabled = enabled.is_none_or(|id| config.get_bool(id));
            s.early = early.is_some_and(|id| config.get_bool(id));
            s.free = free.is_some_and(|id| config.get_bool(id));
            s.all = all.is_some_and(|id| config.get_bool(id));
            s.partner = partner.is_none_or(|id| config.get_bool(id));
            s.extended = extended.is_none_or(|id| config.get_bool(id));
            s.cars = cars.is_none_or(|id| config.get_bool(id));
        });
        self.offer();
        if let Some(sub) = host.events().subscribe(TOPIC_READY, on_vise_ready, user) {
            self.ready.store(sub, Ordering::Release);
        }
        Ok(())
    }

    fn tick(&self, _frame: u32, dt: f64, _player_ready: bool) {
        let Ok(mut settings) = self.settings.try_lock() else {
            return;
        };
        settings.since += dt;
        if settings.since >= AGAIN {
            settings.since = 0.0;
            self.send(&settings);
        }
    }

    fn shutdown(&self) {
        let sub = self.ready.swap(0, Ordering::AcqRel);
        if sub != 0 {
            self.host.events().unsubscribe(sub);
        }
    }
}

declare_mod!(Epilogue);

#[cfg(test)]
mod tests {
    use super::escaped;

    #[test]
    fn a_path_stays_one_json_string() {
        assert_eq!(escaped("/home/a b/mods"), "/home/a b/mods");
        assert_eq!(escaped("/é\"\\\n"), "/é\\\"\\\\\\u000a");
    }
}
