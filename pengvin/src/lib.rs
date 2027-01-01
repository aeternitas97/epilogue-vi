//! Epilogue VI for PengVIn: hands the `scripts` folder, where all of the mod is, to VISE and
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

/// One switch of the settings page: its name for the script, too.
struct Switch {
    key: &'static str,
    label: &'static str,
    text: &'static str,
    on: bool,
}

/// In the order of the mod's own menu.
const SWITCHES: [Switch; 10] = [
    Switch {
        key: "enabled",
        label: "Epilogue",
        text: "Once the story is over, the last main missions leave the map and you choose where to live. Switch it off to get them back.",
        on: true,
    },
    Switch {
        key: "early",
        label: "Start after VCIA Takedown",
        text: "Free play already from there on. The story waits until you switch this off.",
        on: false,
    },
    Switch {
        key: "free",
        label: "Free Key Lento rebuild",
        text: "On: the house is rebuilt for nothing. Off: it costs $75,000 from your bank account.",
        on: false,
    },
    Switch {
        key: "all",
        label: "All safehouses",
        text: "On: every safehouse of the story is open and on the map while the epilogue runs. Off: only the home you picked.",
        on: false,
    },
    Switch {
        key: "partner",
        label: "Partner at home",
        text: "On: your partner lives with you at Key Lento, the motel and Bayside. Off: they stay away. The newer homes are the game's own.",
        on: true,
    },
    Switch {
        key: "extended",
        label: "Extended Home Life",
        text: "On: at Key Lento, the motel and Bayside your partner has the game's own routine, with Head out and more, whichever of the two you play. Off: the script's simpler version.",
        on: true,
    },
    Switch {
        key: "cars",
        label: "Cars at home",
        text: "On: a car you leave at your home stands there again after loading. Off: the game does as it likes with them.",
        on: true,
    },
    Switch {
        key: "tomas",
        label: "Tomas at Key Lento (experimental)",
        text: "Experimental: only at Key Lento and only with Lucia, who can pick him up. Expect glitchy animations until further patches. Off: he isn't there.",
        on: false,
    },
    Switch {
        key: "feeding",
        label: "Feeding",
        text: "For Tomas at Key Lento. On: with him in her arms, Lucia can give him the bottle. Off: she only holds him.",
        on: false,
    },
    Switch {
        key: "canon",
        label: "True Canon Endings",
        text: "Free play follows the way your own story ended. For finished stories only: set your ending in the mod's own menu. The Penthouse stays closed and damaged while this is on. Off: nothing changes.",
        on: false,
    },
];

struct Settings {
    /// Goes up with every change: the script takes each only once, so its own menu counts too.
    rev: u64,
    on: [bool; SWITCHES.len()],
    ids: [Option<ConfigId>; SWITCHES.len()],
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
        let mut switches = String::new();
        for (switch, on) in SWITCHES.iter().zip(settings.on) {
            switches.push_str(&format!(r#","{}":{on}"#, switch.key));
        }
        let payload = format!(
            r#"{{"name":"epilogue_vi:config","payload":{{"rev":{},"page":true{switches}}}}}"#,
            settings.rev
        );
        let _ = self
            .host
            .events()
            .emit(TOPIC_VISE_EMIT_EVENT, &payload, EVENT_EXCLUDE_SELF);
    }
}

unsafe extern "C" fn on_switch(user: usize, id: ConfigId, value: bool) {
    let _ = catch_unwind(AssertUnwindSafe(|| {
        // SAFETY: `user` is the mod, which outlives its settings.
        unsafe { &*(user as *const Epilogue) }.change(|s| {
            if let Some(at) = s.ids.iter().position(|known| *known == Some(id)) {
                s.on[at] = value;
            }
        });
    }));
}

unsafe extern "C" fn on_vise_ready(user: usize, _name: Utf8, _payload: Utf8) {
    let _ = catch_unwind(AssertUnwindSafe(|| {
        // SAFETY: as in `on_switch`; it is unsubscribed before the mod goes.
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
                on: SWITCHES.map(|switch| switch.on),
                ids: [None; SWITCHES.len()],
                since: 0.0,
            }),
            ready: AtomicU64::new(0),
        })
    }

    fn register(&self, host: Host) -> Result<(), String> {
        let user = std::ptr::from_ref(self) as usize;
        let config = host.config();
        // Not under the lock: a change may be told of at once.
        let ids = SWITCHES.map(|switch| {
            config.register_bool(
                switch.key,
                switch.label,
                switch.text,
                switch.on,
                Some(on_switch),
                user,
            )
        });
        self.change(|s| {
            s.ids = ids;
            for (on, id) in s.on.iter_mut().zip(ids) {
                *on = id.map_or(*on, |id| config.get_bool(id));
            }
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
        assert_eq!(escaped("/srv/a b/mods"), "/srv/a b/mods");
        assert_eq!(escaped("/é\"\\\n"), "/é\\\"\\\\\\u000a");
    }
}
