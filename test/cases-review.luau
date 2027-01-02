-- SPOILERS. What the review before 0.5.4 found, each as it went wrong. luau-check [PREFIX(LIB = true)] world.luau SCRIPT cases-review.luau
local W, bad = World, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local ID = { keylento = 0x4FDF20E8, motel = 0x25DAB739, bayside = 0x33D5374F, hotel = 0x23901020, tower = 0xE8E19F36 }
local LUCIA, JASON = 0xD058819F, 0x072B3FF4
local LAST, preci = "0x4D0E3FF1A1FCBC11" .. "0x468A8EEBA39C6198", vise.joaat("bil_preci")
local roof = vise.joaat("jasonsafehouseroof")
local function live() local s = {} for _, key in { "keylento", "motel", "bayside", "hotel", "tower" } do if W.homes[ID[key]] then table.insert(s, key) end end return table.concat(s, " ") end
local function sent() return W.sent["epilogue_vi:partner"] end
local function note(key) return string.match(";" .. (W.blob or "") .. ";", ";" .. key .. "=(%w+);") end
local function hinted(words) local n = 0 for _, h in W.hints do if string.find(h, words, 1, true) then n += 1 end end return n end
local gen, NOTES = 7000, "v1;on=1;asked=1;over=1;rebuilt=1;back=stay;held.last=321"
local function start(blob, homes, who)
    gen += 1 W.gen, W.blob, W.ask, W.sent, W.off, W.hints, W.homes, W.who = gen, blob, nil, {}, {}, {}, {}, who or LUCIA
    for _, key in homes do W.homes[ID[key]] = true end W.mission, W.switching = false, false
    W.faded = false W.seconds(0.3) W.faded = true for i = 1, 5 do W.x += 2 W.seconds(1) end
end
local function pick(n) W.seconds(2) local a = W.ask W.ask = nil if a then a.on_select(n) end W.seconds(0.2) end
local function all_off() W.config({ enabled = true, early = false, all = false, free = false, canon = false }) W.seconds(1.2) end
local function questions() local n = 0 for _, p in W.pages do if string.find(p, "question", 1, true) then n += 1 end end return n end

-- Partner B3: a script loaded anew finds the tower as the one before left it, and the option is off by now.
local DES = { "bk_04_ext_pent_des_balc_a", "bk_04_ext_pent_des_balc_b", "bk_04_ext_pent_des_balc_c", "bk_04_ext_pent_des_balc_d", "bk_04_ext_pent_des_helicrash", "bk_04_ext_sky_wrecked", "bk_04_ext_sky_fallenrubble_destroyed", "bk_04_craneend" }
for n in table.clone(W.ipl) do if string.find(n, "_intact") and string.sub(n, 1, 5) == "bk_04" then W.ipl[n] = nil end end for _, n in DES do W.ipl[n] = true end
local function wrecked() local n = 0 for _, name in DES do if W.ipl[name] then n += 1 end end return n end
W.store.tower_ours = true W.still = true W.x, W.y, W.z = -28.6, -900, 4 if LIB then W.config({ saves = true }) else W.queue = 0 end W.config({ enabled = true, early = false, all = false, free = false, canon = false })
W.gen, W.blob, W.homes = 6999, NOTES .. ";home=motel;open.motel=1", { [ID.motel] = true } W.seconds(5)
check("B3p: near the tower it is left as it is", wrecked() == 8)
W.x, W.y = 3000, 0 W.seconds(60) check("B3p: away from it the pieces are the title's again", wrecked() == 0 and W.ipl.bk_04_ext_sky_intact == true)
W.still = nil W.x, W.y, W.z = 0, 0, 4

-- Partner B1: the other one's body goes while we hold the claim.
W.parks, W.still = true, true
for _, holder in { 0xF, 0x12 } do
    all_off() start(NOTES .. ";home=motel;open.motel=1;shut.tower=1;fate=b", { "tower" }) W.looking = true
    W.took, W.together, W.group, W.slow = 0, holder == 0xF, holder == 0xF, 1e9 W.them = { x = W.x + 3, y = W.y, z = W.z, seen = true, holder = holder }
    W.config({ canon = true }) W.seconds(3) W.looking = false for i = 1, 50 do if W.took == 1 then break end W.seconds(0.1) end
    local how = W.them.holder check("B1p: claimed at " .. how, how == (if holder == 0xF then 1 else 9))
    W.alone = true W.seconds(10) check("B1p: the body is gone: let go of (held " .. W.them.holder .. ")", W.them.holder ~= 1 and W.them.holder ~= 9) W.alone = nil
end
W.group, W.together, W.slow, W.looking = nil, nil, nil, nil W.them = { x = 4000, y = 4000, z = 2500, seen = false, holder = 254 } W.parks, W.still = nil, nil

-- Partner B2: after going back the whole option rests.
all_off() W.config({ canon = true }) W.seconds(1)
start(string.gsub(NOTES, "back=stay", "back=done") .. ";home=tower;fate=b", { "tower" }) W.off = {} W.seconds(3)
check("B2p: gone back: nobody is left alone", sent().canon == nil and sent().on == true and sent().starts == "tower")
check("B2p: ... the wheel is the title's", W.off[0xF72F6DE8] == nil and W.off[0x970EED9E] == nil)
check("B2p: ... the home stays", live() == "tower" and note("home") == "tower" and note("washome") == nil)
start(string.gsub(NOTES, "back=stay", "back=done") .. ";home=motel;open.motel=1;washome=tower;fate=b", { "motel" }) W.seconds(3)
check("B2p: ... the home before is theirs again", note("home") == "tower" and note("washome") == nil and W.homes[ID.tower] == true)
start(string.gsub(NOTES, "back=stay", "back=done") .. ";home=motel;open.motel=1", { "motel" }) W.seconds(20) check("B2p: ... no word about setting an ending", hinted("Set your ending") == 0)
W.ending_action() W.seconds(3) check("B2p: ... nor the list for it", W.ask == nil) W.ask = nil

-- Partner B4: a list that does not open. Twice: what the third one in a row does is in cases-giveup.luau.
all_off() start(NOTES .. ";home=tower", { "tower" }) W.noask = true W.config({ canon = true }) W.pages = {} for _ = 1, 60 do if questions() == 0 then W.seconds(1) end end W.seconds(12) -- asked once the hints have been read
check("B4p: the Penthouse question does not open: tried again now and then (" .. questions() .. " times in 12 s)", questions() >= 2 and questions() <= 4)
W.noask = nil W.seconds(12) check("B4p: ... and asked once it does", W.ask ~= nil) pick(1) W.seconds(20) check("B4p: ... once", W.ask == nil)
all_off() W.bank = 100000 start(string.gsub(NOTES, "rebuilt=1", "rebuilt=0") .. ";home=motel;open.motel=1;fate=c", { "motel" }, JASON) W.noask = true W.config({ canon = true }) W.pages = {} W.seconds(15)
check("B4p: the question about the money: " .. questions() .. " pages in 15 s", questions() >= 2 and questions() <= 4) W.noask = nil W.seconds(12) check("B4p: ... and asked once it does", W.ask ~= nil) all_off() W.ask = nil
start(string.gsub(NOTES, "back=stay", "back=done") .. ";home=motel;open.motel=1", { "motel" }) W.noask = true W.config({ enabled = false }) for i = 1, 6 do W.x += 2 W.seconds(1) end W.noask = nil W.seconds(12)
check("B4p: where the story is to stand: asked once the list opens", W.ask ~= nil and string.find(W.ask.body, "Where should it stand", 1, true) ~= nil) pick(1) W.seconds(15) check("B4p: ... once", W.ask == nil) all_off()

-- Partner B6: a hint that waits and is no longer true.
all_off() start(NOTES .. ";home=motel;open.motel=1;shut.tower=1;fate=b", { "tower" }, JASON) W.seconds(20) W.hints = {}
W.start_action() W.seconds(1.1) W.config({ canon = true }) W.seconds(1.1) check("B6p: another hint is up", hinted("runs already") == 1 and hinted("Switch to") == 0) W.config({ canon = false }) W.seconds(20) check("B6p: switched off meanwhile: not said any more", hinted("Switch to") == 0)
W.seconds(120) W.hints = {} W.start_action() W.seconds(1.1) W.config({ canon = true }) W.seconds(20) check("B6p: still true: said after it", hinted("Switch to") == 1)

-- Rest B1: a home is chosen before the epilogue runs.
all_off() W.tags = {} W.bank = 100000 start(nil, { "tower" }) W.on, W.flags = {}, {} W.seconds(3) W.hints = {} W.home_action() W.seconds(3)
check("B1r: the story is not over: no list, a hint", W.ask == nil and #W.hints == 1 and W.bank == 100000 and live() == "tower") W.ask = nil
start("v1;on=0;asked=1;over=0;rebuilt=1;home=keylento;open.keylento=1;shut.tower=1;mark.keylento=1", { "tower" }) W.seconds(3)
check("B1r: a savegame with that in it: the story's homes again", live() == "tower" and note("open%.keylento") == nil and note("rebuilt") == "1" and not string.find(W.blob, "shut", 1, true) and hinted("missions") == 0)
start("v1;on=0;asked=1;over=0;rebuilt=1;home=keylento;open.keylento=1;shut.tower=1", { "tower" }) W.config({ enabled = false }) W.seconds(3) check("B1r: ... also with the mod switched off", live() == "tower" and note("open%.keylento") == nil)

-- Rest B2: Key Lento stood by another mod when it was picked.
all_off() W.bank, W.places = 100000, { [roof] = vise.joaat("fixed") } start(string.gsub(NOTES, "rebuilt=1", "rebuilt=0") .. ";home=keylento;open.keylento=1", { "keylento" }) W.seconds(2)
W.config({ enabled = false }) W.seconds(3) W.places = {} W.config({ enabled = true }) W.seconds(20)
check("B2r: switched on again, the other mod is gone: nothing is paid unasked", W.bank == 100000) check("B2r: ... a home is asked for", W.ask ~= nil and W.homes[ID.keylento] ~= true) pick(1) W.places = {}

-- A page's wish: the same guards as the menu.
all_off() W.bank = 100000 start(string.gsub(NOTES, "rebuilt=1", "rebuilt=0") .. ";home=motel;open.motel=1", { "motel" }) W.config({ home = "keylento" }) W.seconds(3)
check("Q1r: a page asks for Key Lento: the money is asked for first", W.bank == 100000 and W.homes[ID.keylento] ~= true and W.ask ~= nil and string.find(W.ask.body, "$75,000", 1, true) ~= nil)
pick(1) W.seconds(2) check("Q1r: ... no: nothing", W.bank == 100000 and note("home") == "motel") W.config({ home = "keylento" }) W.seconds(3) pick(2) W.seconds(2) check("Q1r: ... yes: paid once", W.bank == 25000 and note("home") == "keylento")
W.jumped, W.flow = nil, nil W.tags = {} start("v1;on=0;asked=0;over=0", { "tower" }) W.config({ home = "back" }) W.seconds(5) check("Q1r: a page asks for the way back, the story is not over: no", W.jumped == nil) W.flow = nil
start(NOTES .. ";home=motel;open.motel=1", { "motel" }) W.config({ home = "back" }) W.seconds(3) check("Q1r: ... over: yes", W.jumped ~= nil) W.flow = nil

-- Rest B5: refusals of the way back do not count as failures of it.
W.busy, W.flow = true, "idle" start(string.gsub(NOTES, "back=stay", "back=wanted") .. ";home=motel;open.motel=1", { "motel" }) W.seconds(10) W.busy, W.jumped = false, nil W.seconds(2) W.flow = "blocked" W.seconds(1.1)
check("B5r: ten refusals, then blocked once: tried again", note("back") == "wanted" or note("back") == "going") for i = 1, 40 do W.flow = "blocked" W.seconds(1) end check("B5r: ... blocked each time: given up", note("back") == "stay") W.flow = nil

-- Rest B6: a deed that did not come in one savegame is asked for in the next.
W.nolist = true W.deeds, W.adds = {}, 0 all_off() start(NOTES .. ";home=hotel;open.hotel=1", { "hotel" }) W.seconds(60) W.nolist = nil
start(NOTES .. ";home=hotel;open.hotel=1", { "hotel" }) W.seconds(3) check("B6r: the deed is asked for in the next savegame", W.adds == 1)

-- Rest B3: a load while a save is being written (script alone).
if not LIB then
    W.queue = 0 all_off() W.seconds(7) start(NOTES .. ";home=keylento;open.keylento=1", { "tower", "keylento" }) W.seconds(6) W.queue = 1 W.seconds(0.2) check("B3r: a save waits: ours is closed for it", live() == "tower")
    gen += 1 W.gen, W.blob, W.homes, W.faded = gen, nil, { [ID.tower] = true }, false W.seconds(0.5) W.queue = 0 W.faded = true W.seconds(3) check("B3r: another savegame meanwhile: ours is not opened in it", live() == "tower")
end

-- Saved in the home before the pick: the title's opening scene runs there and takes its camera back each time (seen with a real savegame).
for _, film in { 6, 60 } do
    all_off() gen += 1 W.gen, W.blob, W.homes, W.faded = gen, NOTES .. ";home=keylento;open.keylento=1;washome=bayside;atx=99530;aty=101241", { [ID.keylento] = true }, false
    W.x, W.y, W.z = -473, 1231, 8 W.film = { -470, 1240 } W.seconds(1) W.faded = true
    local seen, dark = false, 0 for i = 1, film * 10 do W.seconds(0.1) if W.black then dark += 1 elseif i < 150 then seen = true end end
    check("load-in: the scene in the home before is not seen", W.x < -2000 and not seen)
    if film > 20 then check("load-in: a camera that never goes: the picture comes all the same", not W.black and dark < 200) end
    W.film = nil W.seconds(4) check("load-in: then the picture, in the home that was picked, free to walk", W.x < -2000 and not W.black and not W.frozen) W.seconds(20)
end
W.x, W.y, W.z = 0, 0, 4

-- The same as it went in three starts of the game. Seconds from our dark going up: the title's load scene on and off, its
-- cutscene on and off, where its camera is meanwhile. At the end the title puts them back at the old home once. Its loading picture goes when our dark does.
local OLD = { bayside = { -473, 1231, 8 }, tower = { 5, -955, 189 } }
for _, run in {
    { name = "A", home = "keylento", old = "bayside", loads = { 0.2, 9.1 }, scene = { 3.1, 9.2 }, eye = { -470, 1240 }, most = 12.3 },
    { name = "B", home = "motel", old = "tower", loads = { 0, 7.8 }, scene = { 1.7, 7.8 }, eye = { 900, 900 }, most = 11 },
    { name = "C", home = "keylento", old = "bayside", loads = { 0, 8.6 }, scene = { 2.5, 8.6 }, eye = { -470, 1240 }, most = 11.8 },
    { name = "no scene at all", home = "keylento", old = "bayside", most = 3.3 },
    { name = "a load scene that never ends", home = "keylento", old = "bayside", loads = { 0.1, 1e9 }, most = 18.3 },
    { name = "the camera comes 0.7 s after the 3 seconds", home = "keylento", old = "bayside", loads = { 0.1, 9 }, scene = { 3.7, 9 }, eye = { -470, 1240 }, most = 12.3 },
} do
    all_off() gen += 1 W.gen, W.homes, W.faded = gen, { [ID[run.home]] = true }, false
    W.blob = NOTES .. ";shut.tower=1;home=" .. run.home .. ";open." .. run.home .. "=1;washome=" .. run.old
    W.x, W.y, W.z = table.unpack(OLD[run.old]) W.film, W.loads, W.scene = nil, false, false
    for i = 1, 30 do if W.black then break end W.seconds(0.1) end
    local t, seen, dark, back, lifted = 0, 0, 0, false, nil
    check("load-in, " .. run.name .. ": dark, and on the way home", W.black and W.x ~= OLD[run.old][1])
    for i = 1, 250 do
        W.loads = run.loads ~= nil and t >= run.loads[1] and t < run.loads[2]
        W.scene = run.scene ~= nil and t >= run.scene[1] and t < run.scene[2]
        W.film = if W.scene then run.eye else nil
        if run.scene and t >= run.scene[2] and not back then back = true W.x, W.y, W.z = table.unpack(OLD[run.old]) end
        W.seconds(0.1) t += 0.1
        if W.black then dark, lifted = t, nil else W.faded = true lifted = lifted or t
            if (run.scene and W.scene) or W.x == OLD[run.old][1] then seen += 0.1 end
        end
    end
    check("load-in, " .. run.name .. ": the old home is not seen", seen == 0)
    check(string.format("load-in, %s: dark for %.1f s, not longer than %.1f", run.name, dark, run.most), dark <= run.most + 0.01)
    check("load-in, " .. run.name .. ": then at home, free to walk", not W.black and not W.frozen and W.x ~= OLD[run.old][1])
    W.film, W.loads, W.scene = nil, false, false W.seconds(20)
end
W.x, W.y, W.z = 0, 0, 4

-- What was decided.
all_off() W.hints = {} W.config({ canon = false }) start(NOTES .. ";fate=b", { "tower" }) W.seconds(10) check("T2: option off: no word about it", hinted("takes a moment") == 0)
W.config({ canon = true }) W.seconds(20) check("T2: switched on: said once", hinted("True Canon Endings is on. Some of it takes a moment.") == 1)
W.seconds(60) start(NOTES .. ";fate=b", { "tower" }) W.seconds(20) check("T2: ... not again after a load", hinted("takes a moment") == 0)
W.config({ canon = false }) W.seconds(3) W.config({ canon = true }) W.seconds(20) check("T2: ... once more when switched on again", hinted("takes a moment") == 1)

-- Rest B4 and partner B5: taken out while the game runs.
for _, key in { "motel", "inside", "keylento" } do
    all_off() W.asked, W.places = {}, {} W.ipl.lo_int1_01_intact_windows, W.ipl.lo_int1_01_boarded_windows = nil, true
    local home = if key == "inside" then "motel" else key
    start(NOTES .. ";home=" .. home .. ";open." .. home .. "=1", { home }) W.still = true
    if key == "motel" then W.x, W.y, W.z = -5330, 3481, 66 elseif key == "inside" then W.x, W.y, W.z = -5365, 3481, 66.8 else W.x, W.y, W.z = -2350, -5500, 7 end W.seconds(25)
    if home == "motel" then check("B4r: near the motel: open", W.asked["0xF2E266B20EA2A426"] == true and W.ipl.lo_int1_01_intact_windows == true) else check("B4r: near Key Lento: it stands", W.places[roof] ~= nil and string.find(W.blob, "mark.standing=1", 1, true) ~= nil) end
    if key == "motel" then W.hints = {} W.start_action() for i = 1, 200 do W.seconds(0.1) if #W.hints > 0 then break end end W.seconds(2) end
    W.unload("removed")
    if home == "motel" then check("B4r: taken out: the motel is boarded up again", not W.ipl.lo_int1_01_intact_windows and W.ipl.lo_int1_01_boarded_windows == true)
        check(if key == "motel" then "B4r: ... its door is the story's" else "B4r: ... the player is in the room: not locked in", (W.asked["0xF2E266B20EA2A426"] == true) == (key == "inside"))
    else check("B4r: taken out: no order of ours stays at Key Lento, nor in the notes", next(W.places) == nil and not string.find(W.blob, "standing", 1, true)) end
    if key == "motel" then check("B5p: ... and it is said, though another hint was up", hinted("Epilogue VI is gone") == 1) end
    W.still = nil W.x, W.y, W.z = 0, 0, 4 W.seconds(3)
end
check("no unknown calls", next(W.unknown) == nil)
print(if bad == 0 then "ALL OK" else bad .. " WRONG")
