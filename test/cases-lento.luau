-- Key Lento shown rebuilt: the Dolores of the ruin under the porch stairs is out of sight, and what waits is let through once it is chosen there.
local W, bad = World, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local function said(what) local n = 0 for _, l in W.logs do if string.find(l, what, 1, true) then n += 1 end end return n end
local SNAKE, EGGS, KEYS, MOTEL = "crr_snake_corn_m_00", "prop_am_ld_mission_dolores_eggs_01a", 0x4FDF20E8, 0x25DAB739
local HID, BACK, PUSH = "Dolores under the stairs: hidden", "Dolores under the stairs: given back", "Key Lento: chosen while there, the title's waiting changes are let through for 3 s"
local function zoo()
    W.zoo = {
        under = { kind = 1, model = SNAKE, x = -2352, y = -5525, z = 3.1 }, inside = { kind = 1, model = SNAKE, x = -2349.67, y = -5529.74, z = 6.72 },
        eggs = { kind = 3, model = EGGS, x = -2352.4, y = -5525.3, z = 2.9 }, chair = { kind = 3, model = "chair", x = -2352.4, y = -5525.3, z = 2.9 },
        far = { kind = 1, model = SNAKE, x = -2350, y = -5490, z = 3 }, dog = { kind = 1, model = "dog", x = -2351, y = -5526, z = 3 },
    }
end
local gen = 300
local function load(home, rebuilt)
    gen += 1 zoo()
    W.gen, W.ask, W.tags, W.places, W.on, W.flags, W.logs = gen, nil, {}, {}, {}, {}, {}
    W.homes = { [if home == "keylento" then KEYS else MOTEL] = true }
    W.tags[vise.joaat("FlowSafehouseKeys")] = home == "keylento" or nil
    W.blob = "v1;on=1;asked=1;over=1;back=done;rebuilt=" .. rebuilt .. ";home=" .. home .. ";open." .. home .. "=1"
end
local function here() W.x, W.y, W.z, W.still = -2350, -5536, 7, true end
local function away() W.x, W.y = 0, 0 end
local function shown() for h, a in W.zoo do if a.hid then return false end end return true end
W.config({ enabled = true, saves = true }) W.athome = true

away() load("keylento", 1) W.seconds(5) check("far from the house: nothing looked for, nothing hidden", shown() and W.searched[1] == nil)
here() W.seconds(4) local z = W.zoo
check("Dolores under the stairs: hidden", z.under.hid == true) check("... the one inside at 6.72 is not", z.inside.told == nil)
check("... her eggs are", z.eggs.hid == true) check("... nothing else", z.far.told == nil and z.dog.told == nil and z.chair.told == nil)
check("... said once each", said(HID) == 1 and said("her eggs hidden") == 1)
local one, three = W.searched[1] or 0, W.searched[3] or 0 W.seconds(10) check("... one search of each kind a second", (W.searched[1] or 99) - one <= 11 and (W.searched[3] or 99) - three <= 11)
z.under.hid = false W.seconds(2) check("shown again by her script: hidden again, not said again", z.under.hid == true and said(HID) == 1)
W.zoo.under = nil W.zoo.anew = { kind = 1, model = SNAKE, x = -2352, y = -5525, z = 3.1 } W.seconds(2) check("made anew: hidden too", W.zoo.anew.hid == true and said(HID) == 2)
away() W.seconds(3) check("way out 1, walked away: given back", shown() and said(BACK .. ", 2") == 1)
W.seconds(5) check("... once", said(BACK) == 1)
zoo() W.zoo.under.hid = true here() W.seconds(4) check("out of sight by the title's own doing: left to it", W.zoo.under.told == nil) away() W.seconds(3) check("... also afterwards", W.zoo.under.hid == true)

load("keylento", 1) here() W.seconds(4) check("hidden", W.zoo.under.hid == true)
W.config({ enabled = false }) W.seconds(3) check("way out 2, switched off: given back", shown() and said(BACK .. ", 2") == 1)
W.seconds(5) check("the mod is off: nothing hidden", shown()) W.config({ enabled = true })
load("motel", 0) here() W.seconds(6) check("the house is not rebuilt: nothing hidden", shown() and said(HID) == 0)
load("motel", 1) here() W.seconds(4) check("rebuilt, another home picked: hidden", W.zoo.under.hid == true)
W.zoo.under = nil W.zoo.eggs = nil away() W.seconds(3) check("gone meanwhile: nothing to give back, no harm", said(BACK .. ", 0") == 1 or said(BACK) == 0)

for _, name in { "ITEMSETS::CREATE_ITEMSET", "ITEMSETS::GET_ITEMSET_SIZE", "ITEMSETS::GET_INDEXED_ITEM_IN_ITEMSET", "ENTITY::_GET_ENTITIES_NEAR_POINT", "MISC::_GET_PED_FROM_INDEXED_ITEM", "ENTITY::GET_ENTITY_MODEL" } do
    away() load("keylento", 1) local again = W.without(name) here() local fine = pcall(W.seconds, 4)
    check("without " .. name .. ": nothing hidden, no error", fine and shown()) again()
end
away() load("keylento", 1) local again = W.without("ENTITY::SET_ENTITY_VISIBLE") here() check("without SET_ENTITY_VISIBLE: no error", (pcall(W.seconds, 4)) and shown()) again() away() W.seconds(3)
check("no list of the title's is left open", W.open_sets() == 0)

-- Chosen while there: the title's waiting changes, every frame for 3 s.
load("motel", 1) here() W.seconds(4) W.forced = 0 W.config({ home = "motel" }) W.seconds(4) check("another home chosen there: nothing let through", W.forced == 0)
W.config({ home = "keylento" }) W.seconds(1) local before = W.forced W.seconds(1) check("Key Lento chosen while there: let through every frame", W.forced - before == 10)
W.seconds(4) check("... for 3 s, then no more", W.forced >= 29 and W.forced <= 31 and said(PUSH) == 1)
W.forced = 0 W.config({ home = "keylento" }) W.seconds(5) check("the home already: nothing let through", W.forced == 0)
load("motel", 1) away() W.seconds(4) W.forced = 0 W.config({ home = "keylento" }) W.seconds(5) check("chosen far away: nothing let through", W.forced == 0 and W.homes[KEYS] == true)
here() W.seconds(5) check("... nor on coming there later", W.forced == 0 and said(PUSH) == 0)
local function chosen() load("motel", 1) here() W.seconds(4) W.forced = 0 W.config({ home = "keylento" }) for _ = 1, 20 do if W.forced > 0 then break end W.seconds(0.1) end return W.forced > 0 end
local ok = chosen() away() W.seconds(1.1) local n = W.forced W.seconds(4) check("left meanwhile: it stops", ok and n < 15 and W.forced == n)
ok = chosen() W.config({ home = "motel" }) W.seconds(1.1) n = W.forced W.seconds(4) check("another home meanwhile: it stops", ok and n < 15 and W.forced == n)
ok = chosen() load("keylento", 1) W.seconds(1.1) n = W.forced W.seconds(4) check("another savegame meanwhile: it stops", ok and n < 15 and W.forced == n)
ok = chosen() W.config({ enabled = false }) n = W.forced W.seconds(4) check("switched off meanwhile: it stops", ok and W.forced == n) W.config({ enabled = true })
load("motel", 0) W.config({ free = true }) here() W.seconds(4) W.forced = 0 W.config({ home = "keylento" }) W.seconds(6) check("rebuilt while standing at the ruin: let through too", W.forced > 15 and W.forced <= 31) W.config({ free = false })

load("keylento", 1) here() W.seconds(4) check("hidden", W.zoo.under.hid == true)
W.unload("reload") check("way out 3, the script is loaded anew: given back", shown() and said(BACK .. ", 2") == 1)
W.seconds(3) check("hidden", W.zoo.under.hid == true) W.logs = {}
W.unload("removed") check("way out 4, the script is taken out: given back", shown() and said(BACK .. ", 2") == 1)

-- The title's look-at mark at her place: one row of its prompts, inhibited as long as she is hidden.
local OFF, GIVEN, ALONE_ = "Dolores under the stairs: the title's look-at mark is off (id ", "Dolores under the stairs: look-at mark given back (id ", "Dolores under the stairs: the title's look-at mark is left alone from here on"
local NAME = 0x5D040C4D
local hers
local function prompts()
    W.inhibits, W.includes, W.prompts = {}, {}, {}
    for i = 1, 44 do W.prompts[i] = { name = if i % 2 == 0 then NAME else i, x = i * 10, y = 5, z = 3, flags = 0x10000002, id = i } end
    hers = { name = NAME, x = -2356.77, y = -5523.59, z = 1.9, flags = 0x10000002, id = 0x93602F17 }
    W.prompts[41] = hers
    W.prompts[42] = { name = NAME, x = -2356.77, y = -5523.59, z = 1.9, h = 0x00400012, flags = 0x10000002, id = 901 } -- on an entity
    W.prompts[43] = { name = NAME, x = -2356.77, y = -5522.9, z = 1.9, flags = 0x10000002, id = 902 } -- 0.7 m off
    W.prompts[44] = { name = NAME + 1, x = -2356.77, y = -5523.59, z = 1.9, flags = 0x10000002, id = 903 }
end
local function others() for _, r in W.prompts do if r ~= hers and r.flags ~= 0x10000002 then return false end end return true end
away() W.seconds(3) prompts() load("motel", 0) here() W.listreads, W.rowreads = 0, 0 W.seconds(6) check("the mark, the house not rebuilt: nothing is read", W.listreads == 0 and W.rowreads == 0 and #W.inhibits == 0)
load("keylento", 1) W.x = -2350 W.y = -5636 W.seconds(5) check("... hidden, but 112 m away: nothing is read", W.zoo.under.hid == true and W.listreads == 0)
here() W.seconds(3) check("... near: inhibited once, its id as a signed number", #W.inhibits == 1 and W.inhibits[1] == 0x93602F17 - 0x100000000 and hers.flags == 0x10000022)
check("... said once", said(OFF .. "93602F17)") == 1) check("... no other prompt of that name is touched", others())
W.seconds(10) check("... not again while it is off", #W.inhibits == 1)
local lists, rows = W.listreads, W.rowreads W.seconds(0.1) check("... 8 rows a tick at most", W.listreads - lists <= 1 and W.rowreads - rows <= 10)
hers.id, hers.flags = 77, 0x10000002 W.seconds(1.5) check("the title makes it anew: off again", #W.inhibits == 2 and W.inhibits[2] == 77 and said(OFF .. "4D)") == 1)
W.prompts[3], W.prompts[41] = hers, W.prompts[3] hers.flags = 0x10000002 W.seconds(1.5) check("... the same id cleared, elsewhere in the list: off again, not said again", #W.inhibits == 3 and said(OFF) == 2)
away() W.seconds(3) check("walked away: given back with its id of now", #W.includes == 1 and W.includes[1] == 77 and hers.flags == 0x10000002 and said(GIVEN .. "4D)") == 1)
W.seconds(5) check("... once", #W.includes == 1) lists = W.listreads W.seconds(3) check("... and nothing is read any more", W.listreads == lists)
here() W.seconds(3) W.config({ enabled = false }) W.seconds(3) check("switched off: given back", #W.includes == 2 and hers.flags == 0x10000002) W.config({ enabled = true })
W.seconds(4) W.unload("reload") check("loaded anew: given back", #W.includes == 3) W.seconds(4) W.unload("removed") check("taken out: given back, once", #W.includes == 4 and hers.flags == 0x10000002)
away() W.seconds(3) prompts() hers.flags = 0x10000022 load("keylento", 1) here() W.seconds(4) away() W.seconds(3)
check("off by the title's own doing: not touched, not given back", #W.inhibits == 0 and #W.includes == 0 and hers.flags == 0x10000022)
hers.id, hers.flags = 0, 0x10000002 here() W.seconds(3) check("without an id: left alone", #W.inhibits == 0 and said(ALONE_) == 0) away() W.seconds(3)
W.prompts = {} here() W.seconds(3) check("an empty list: no harm", said(ALONE_) == 0) away() W.seconds(3)
-- A read is slow on Windows: few of them while nothing changes, never many in one frame.
local MOST = 10
local function until_off(most) local n = 0 while bit32.band(hers.flags, 0x20) == 0 and n < most do W.seconds(0.1) n += 0.1 end return n end
prompts() load("keylento", 1) W.mostreads = 0 here() W.seconds(4) check("arriving: at most " .. MOST .. " reads in a frame", #W.inhibits == 1 and W.mostreads <= MOST)
local before_ = W.memreads W.seconds(10) print("   reads in 10 s, standing: " .. W.memreads - before_ .. ", most in a frame: " .. W.mostreads) check("standing 10 s: at most 150 reads", W.memreads - before_ <= 150)
W.mostreads = 0
hers.name = 1 hers = { name = NAME, x = -2356.77, y = -5523.59, z = 1.9, flags = 0x10000002, id = 5001, at = 200 } W.prompts[45] = hers check("a new row of hers, elsewhere: off within 0.3 s", until_off(9) < 0.35)
hers.id, hers.flags = 5002, 0x10000002 check("... made anew at the same address, the list as it was: within 0.3 s", until_off(9) < 0.35)
hers.name = 1 hers = W.prompts[40] hers.name, hers.x, hers.y, hers.z, hers.id = NAME, -2356.77, -5523.59, 1.9, 5003 check("... made anew where another was: within 1 s", until_off(9) < 1.05)
table.remove(W.prompts, 40) W.seconds(3) W.prompts[20].at = 300 hers = W.prompts[21] W.seconds(1) hers.name, hers.x, hers.y, hers.z, hers.id = NAME, -2356.77, -5523.59, 1.9, 5004
local took = until_off(20) print("   none of hers before, an address seen before: " .. string.format("%.1f s", took)) check("... none there for a while, then where another was: within 6 s", took < 6)
for i = 45, 90 do W.prompts[i] = { name = i, x = i, y = 5, z = 3, flags = 2, id = i, at = 400 + i } end W.seconds(3) check("... 46 new rows at once: never more than " .. MOST .. " reads in a frame", W.mostreads <= MOST)
W.seconds(1) local quiet = W.memreads W.seconds(10) check("... and quiet again", W.memreads - quiet <= 150) away() W.seconds(3)
for _, what in { "list", "row", "nil" } do
    prompts() load("keylento", 1) here() W.seconds(4) local was = #W.logs W.noprompts = what
    local fine = pcall(W.unload, "reload") check("given back while nothing can be read (" .. what .. "): no line of the mark, no error", fine and #W.inhibits == 1 and #W.includes == 0 and said(ALONE_) == 0 and said(GIVEN) == 0 and #W.logs > was)
    W.config({ enabled = false }) W.seconds(5) check("... nor while the session goes on", said(ALONE_) == 0 and said(GIVEN) == 0 and hers.flags == 0x10000022)
    W.noprompts = nil W.seconds(2) check("... it can be read again: given back, once", #W.includes == 1 and hers.flags == 0x10000002 and said(GIVEN) == 1)
    W.config({ enabled = true }) W.seconds(4) check("... and the part still works", #W.inhibits == 2 and said(ALONE_) == 0) away() W.seconds(3)
end
prompts() load("keylento", 1) here()
-- FAULT before this file: what fails. The part stays off for the session, so one a run.
local fault, back = FAULT or "list", nil
if fault == "native" then back = W.without("PLAYER::_INHIBIT_INTERACTION") elseif fault == "many" then W.noprompts = 257 else W.noprompts = fault end
W.seconds(6) check("fault " .. fault .. ": one line", said(ALONE_) == 1) check("... she is hidden all the same", W.zoo.under.hid == true)
if back then back() end W.noprompts = nil lists = W.listreads W.seconds(5) check("... off for good", W.listreads == lists and #W.inhibits == 0 and said(ALONE_) == 1)
away() W.seconds(3) check("... she is given back", shown() and #W.includes == 0 and said(BACK .. ", 2") == 1)
check("no unknown calls", next(W.unknown) == nil)
print(if bad == 0 then "ALL OK" else bad .. " WRONG")
