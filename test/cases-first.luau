-- SPOILERS. The first start with True Canon Endings, and Tomas: what is offered, asked and said. luau-check world.luau SCRIPT cases-first.luau
local W, bad = World, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local ID = { keylento = 0x4FDF20E8, motel = 0x25DAB739, bayside = 0x33D5374F, hotel = 0x23901020, tower = 0xE8E19F36 }
local LUCIA, JASON = 0xD058819F, 0x072B3FF4
local function note(key) return string.match(";" .. (W.blob or "") .. ";", ";" .. key .. "=(%w+);") end
local function tomas() return W.sent["epilogue_vi:tomas"] or {} end
local function asked(words) return W.ask ~= nil and W.ask.body ~= nil and string.find(W.ask.body, words, 1, true) ~= nil end
local function hinted(words) local n = 0 for _, h in W.hints do if string.find(h, words, 1, true) then n += 1 end end return n end
local function walk(n) for _ = 1, n do W.x += 2 W.seconds(1) end end
local gen = 700
local function start(blob, homes, who)
    gen += 1 W.gen, W.blob, W.ask, W.sent, W.off, W.hints, W.homes, W.who = gen, blob, nil, {}, {}, {}, {}, who
    for _, key in homes do W.homes[ID[key]] = true end W.mission, W.switching = false, false W.x, W.y, W.z = 0, 0, 4
    W.faded = false W.seconds(0.3) W.faded = true walk(6)
end
local function pick(n) W.seconds(2) local a = W.ask W.ask = nil if a then a.on_select(n) end W.seconds(0.2) end
local function till(words, most) local t = 0 while not asked(words) and t < (most or 40) do walk(1) t += 1 end return asked(words) end
local OVER, FREE = "v1;on=0;asked=0;over=1;rebuilt=1", "v1;on=1;asked=1;over=1;rebuilt=1;back=stay;held.last=321"
local HERE, CANON, BACK = "Here, where the story ended (Recommended)", "Here, the way my own ending left it (True Canon Endings)", "Back in the days after VCIA Takedown (experimental)"
local SPOIL, TOLD, HOME, TOMAS = "The story is told", "SPOILERS", "Where do you want to live", "Tomas can be at home at Key Lento. This is experimental: only Lucia can pick him up, and glitchy animations are to be expected for now. Should he be there?"
local function off() W.config({ enabled = true, early = false, all = false, free = false, canon = false, tomas = false, feeding = false }) end

local function switch() return (W.sent["epilogue_vi:saves"] or {}).enabled end
check("the library hears the switch as the script starts, before a savegame", switch() == true)
-- C1. the third answer
off() start(OVER, { "tower" }, LUCIA) check("without the library: two answers", till(SPOIL) and #W.ask.options == 2 and W.ask.options[1] == HERE and W.ask.options[2] == BACK) pick(1) check("... here", note("back") == "stay")
W.config({ house = true, saves = true }) off()
start(OVER, { "tower" }, LUCIA) check("with it: three, in this order", till(SPOIL) and #W.ask.options == 3 and W.ask.options[1] == HERE and W.ask.options[2] == CANON and W.ask.options[3] == BACK)
pick(3) check("the third is the way back", note("back") == "wanted" or note("back") == "going")
start(OVER, { "tower" }, LUCIA) till(SPOIL) pick(2) W.seconds(1.2) check("True Canon: the warning comes", asked(TOLD) and note("back") == "stay")
-- C2
check("... and says what it can change", asked("Your choice can change who you can play and where you live."))
local before = "" for _, h in W.hints do before ..= h end for _, o in (W.ask or { options = {} }).options do before ..= o end
check("... nothing about anybody before it", not string.find(before, "Jason", 1, true) and not string.find(before, "Lucia", 1, true) and not string.find(before, "made it", 1, true))
pick(1) W.seconds(3) check("... back: as the first answer, the option is off", W.store.canon ~= true and note("fate") == nil and note("back") == "stay" and not asked(SPOIL)) check("... and the home is asked for", till(HOME))
start(OVER, { "tower" }, LUCIA) till(SPOIL) pick(2) W.seconds(1.2) pick(2) check("the endings: not now first", W.ask ~= nil and W.ask.options[1] == "Not now" and #W.ask.options == 5)
pick(1) W.seconds(2)
-- a page that does not open
start(OVER, { "tower" }, LUCIA) till(SPOIL) W.noask = true pick(2) W.seconds(3) W.noask = nil check("the warning did not open: asked again, before the home", till(TOLD, 40)) check("... nothing else meanwhile", note("asked") ~= "1")
pick(2) W.ask = nil start(OVER, { "tower" }, LUCIA) till(SPOIL) pick(2) W.seconds(1.2) W.noask = true pick(2) W.seconds(3) W.noask = nil check("the list behind it did not open: the warning again", till(TOLD, 40)) pick(1) walk(20) check("... back: not again", not asked(TOLD))
-- a home picked by hand in the same second as the ending is set
off() start(FREE .. ";home=tower", { "tower" }, LUCIA) W.ending_action() W.seconds(1.2) pick(2) W.seconds(2) do local a = W.ask W.ask = nil if a then a.on_select(3) end W.config({ home = "hotel" }) end walk(6) check("picked by hand meanwhile: that home stays", note("home") == "hotel" and note("washome") == "kept")
-- the switch, for the library
W.sent = {} W.enabled_toggle(false) check("switched off: the library hears it at once", switch() == false) W.sent = {} W.seconds(2) check("... and each second", switch() == false) W.sent = {} W.enabled_toggle(true) check("... on again: at once", switch() == true)
off() start(OVER, { "tower" }, LUCIA) till(SPOIL) pick(2) W.seconds(1.2) pick(2) W.seconds(1)
-- C4. behind the warning: where the two start
local list = if W.ask then W.ask.options else {}
check("... two of them say where", string.find(list[3] or "", "(starts at Starlet Motel)", 1, true) ~= nil and string.find(list[4] or "", "(starts at Key Lento)", 1, true) ~= nil and not string.find((list[2] or "") .. (list[5] or ""), "starts at", 1, true))
pick(1) W.seconds(2) check("... not now: option off", W.store.canon ~= true and note("fate") == nil and note("back") == "stay")
-- C3, C4. what is said then; the home is not asked for first
start(OVER, { "tower" }, LUCIA) till(SPOIL) pick(2) W.seconds(1.2) pick(2) pick(3) walk(3)
check("answer b: the option is on", W.store.canon == true and note("fate") == "b" and note("home") == "motel") check("... the home is not asked for as well", not asked(HOME)) walk(40)
check("... said once: who, the wheel, the home", hinted("Only Lucia can be played now. The character wheel stays closed while True Canon Endings is on. Starlet Motel is her home at first; you can pick another one in the mod menu.") == 1)
check("... after the one about the home", string.find(W.hints[#W.hints] or "", "Only Lucia", 1, true) ~= nil)
check("... and Tomas is not asked about", not asked(TOMAS)) local blob = W.blob start(blob, { "tower" }, LUCIA) walk(30) check("... not said again after a load", hinted("Only Lucia") == 0)
off() walk(5) check("... the option off: a home is asked for, as none was picked", till(HOME, 20))
off() start(FREE .. ";home=tower", { "tower" }, LUCIA) W.ending_action() W.seconds(1.2) pick(2) pick(4) walk(30)
check("answer c while she is played: to switch first", hinted("Switch to Jason") == 1 and hinted("Only Jason") == 0) W.who = JASON walk(20)
check("... then it is said", hinted("Only Jason can be played now. The character wheel stays closed while True Canon Endings is on. Key Lento is his home at first; you can pick another one in the mod menu.") == 1 and hinted("Only Jason") == 1)
off() start("v1;on=1;asked=1;over=1;rebuilt=0;back=stay;held.last=321;home=motel;open.motel=1", { "tower" }, JASON) W.ending_action() W.seconds(1.2) pick(2) pick(4) walk(2) pick(1) walk(20)
check("... not rebuilt: nothing said about a home he does not have", hinted("Only Jason can be played now.") == 1 and hinted("is his home") == 0)
off() start(FREE .. ";home=tower", { "tower" }, LUCIA) W.ending_action() W.seconds(1.2) pick(2) pick(2) walk(20) check("answer a: nobody is missing, nothing said", hinted("Only ") == 0)
-- B. where he is
local function there(what, want) W.seconds(1.2) check("Tomas, " .. what .. ": " .. tostring(tomas().on == true), (tomas().on == true) == want) end
check("two rows of his", (W.rows or {}).tomas == "Tomas at Key Lento (experimental)" and (W.rows or {}).feeding == "Feeding")
local KEYS = FREE .. ";home=keylento;open.keylento=1;tomas=asked"
off() start(KEYS, { "keylento" }, LUCIA) there("switch off, as it comes", false) W.config({ tomas = true }) there("switch on", true) check("... without feeding", tomas().feeding == false) W.config({ feeding = true }) W.seconds(1.2) check("... with it", tomas().feeding == true)
W.config({ enabled = false }) there("epilogue off", false) W.config({ enabled = true })
for _, c in { { "", true }, { ";fate=a", true }, { ";fate=d", true }, { ";fate=b", false }, { ";fate=c", false } } do
    for _, who in { LUCIA, JASON } do
        W.config({ canon = false, tomas = true }) start(KEYS .. c[1], { "keylento" }, who) there("option off" .. c[1], true)
        W.config({ canon = true }) there("option on" .. c[1] .. (if who == LUCIA then ", her" else ", him"), c[2])
    end
end
off() W.config({ tomas = true }) start("v1;on=0;asked=0;over=0;tomas=asked", { "keylento" }, LUCIA) there("story not over", false)
W.config({ canon = true }) start(string.gsub(KEYS, "back=stay", "back=done") .. ";fate=c", { "keylento" }, LUCIA) there("gone back to the days before the ending: the option rests", true)
start(KEYS, { "keylento" }, LUCIA) W.unload("removed") check("the script goes: he goes", tomas().on == false)
-- C5. the question
off() start(FREE .. ";home=motel;open.motel=1", { "tower" }, LUCIA) W.config({ home = "keylento" }) walk(30) check("his script is not there: not asked", not asked(TOMAS))
W.hints = {} if W.tomas_toggle then W.tomas_toggle(true) end W.seconds(8) check("... switched on all the same: said", hinted("epilogue_vi_tomas.luau") == 1) off()
start(FREE .. ";home=motel;open.motel=1", { "tower" }, LUCIA) W.config({ tomas = true }) walk(10) check("... from PengVIn's page: said as well", hinted("epilogue_vi_tomas.luau") == 1) off()
W.tomas_script = true
start(FREE .. ";home=motel;open.motel=1", { "tower" }, LUCIA) W.config({ tomas = true }) walk(10) check("his script is there: nothing said", hinted("epilogue_vi_tomas.luau") == 0) off()
W.tomas_script = false start(FREE .. ";home=motel;open.motel=1", { "tower" }, LUCIA) walk(8) W.config({ home = "keylento" }) walk(30) check("his script was there and is gone: not asked", not asked("Tomas can be")) W.tomas_script = true
start(FREE .. ";home=motel;open.motel=1", { "tower" }, LUCIA) walk(20) check("living elsewhere: not asked", not asked("Tomas")) W.config({ home = "keylento" }) W.mission = true walk(20) check("... in a mission: not asked", not asked(TOMAS)) W.mission = false
check("Key Lento becomes the home: asked", till(TOMAS)) check("... not now first", W.ask ~= nil and #W.ask.options == 2 and W.ask.options[1] == "Not now" and W.ask.options[2] == "Yes, Tomas is home") check("... behind the word about the home", hinted("Tomas") == 0)
pick(1) walk(30) check("... not now: off, and noted", not asked("Tomas") and W.store.tomas ~= true and note("tomas") == "asked")
W.config({ home = "motel" }) walk(3) W.config({ home = "keylento" }) walk(30) check("... never again on this savegame", not asked("Tomas")) blob = W.blob start(blob, { "tower" }, LUCIA) walk(30) check("... nor after a load", not asked("Tomas"))
start(FREE .. ";home=motel;open.motel=1", { "tower" }, LUCIA) W.home_action() W.seconds(1.2) pick(2) check("Choose your home: asked, too", till(TOMAS)) pick(2) W.seconds(1.5) check("... yes: on", W.store.tomas == true and tomas().on == true and note("tomas") == "asked")
W.config({ tomas = false }) walk(20) check("... switched off later: not asked", not asked("Tomas"))
off() start(OVER, { "tower" }, LUCIA) till(SPOIL) pick(1) till(HOME) pick(2) check("the first start: asked", till(TOMAS)) local first = W.blob W.ask = nil start(first, { "tower" }, LUCIA) check("... not answered, loaded: asked again", till(TOMAS)) pick(1)
off() W.config({ tomas = true }) start(FREE .. ";home=motel;open.motel=1", { "tower" }, LUCIA) W.config({ home = "keylento" }) walk(20) check("switched on already: not asked", not asked("Tomas")) W.config({ tomas = false }) walk(20) check("... nor when it is switched off", not asked("Tomas"))
off() start(FREE .. ";home=keylento;open.keylento=1", { "tower" }, LUCIA) walk(30) check("living there from before: not asked", not asked("Tomas"))
off() start(FREE .. ";home=tower", { "tower" }, JASON) W.ending_action() W.seconds(1.2) pick(2) pick(4) walk(40) check("answer c: not asked", note("home") == "keylento" and not asked("Tomas")) W.config({ canon = false }) walk(30) check("... option off, home elsewhere: not asked", not asked("Tomas"))
off() start(FREE .. ";home=motel;open.motel=1;fate=a", { "tower" }, LUCIA) W.config({ canon = true }) walk(3) W.config({ home = "keylento" }) check("option on, both there: asked", till(TOMAS)) pick(1)
off() start(FREE .. ";home=motel;open.motel=1;fate=b", { "tower" }, LUCIA) W.config({ canon = true }) walk(3) W.config({ home = "keylento" }) walk(30) check("option on, she alone at Key Lento: not asked", note("home") == "keylento" and not asked("Tomas"))
check("no unknown calls", next(W.unknown) == nil) print(if bad == 0 then "ALL OK" else bad .. " WRONG")
