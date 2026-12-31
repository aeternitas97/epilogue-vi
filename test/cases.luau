local W, bad = World, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local VCIA, LAST = "0x614F35181DC93968" .. "0x44D18DD94E6196B4", "0x4D0E3FF1A1FCBC11" .. "0x468A8EEBA39C6198"
local rob, preci = vise.joaat("rob_death"), vise.joaat("bil_preci")
W.on[VCIA], W.flags[rob] = true, 0x141
W.seconds(8) check("the story goes on by itself", W.on[VCIA] and W.flags[rob] == 0x141 and W.ask == nil)
W.config({ early = true }) W.seconds(2) check("two seconds are not enough", W.on[VCIA])
W.seconds(4) check("held after VCIA", not W.on[VCIA] and W.flags[rob] == 0x1)
check("no question before the player has gone a few steps", W.ask == nil) W.seconds(6) check("a home is asked for", W.ask ~= nil and #W.ask.options == 6)
W.on[VCIA] = true W.flags[rob] = 0x145 W.seconds(1.2) check("offered again: held at once", not W.on[VCIA] and W.flags[rob] == 0x5)
W.ask.on_select(1) W.ask = nil W.home_action() for _ = 1, 50 do if W.ask == nil then W.seconds(0.1) end end W.ask.on_select(2) check("an answer at once counts as none", not W.homes[0x4FDF20E8] and #W.ask.options == 6)
W.seconds(2) W.ask.on_select(2) check("rebuilding is asked for once more", #W.ask.options == 2 and not W.homes[0x4FDF20E8] and W.bank ~= 5000)
W.seconds(2) W.bank = 80000 W.ask.on_select(1) W.seconds(1) check("not now: nothing paid", W.bank == 80000 and not W.homes[0x4FDF20E8])
local function key_lento() W.home_action() W.seconds(3) W.ask.on_select(2) W.seconds(2) W.ask.on_select(2) W.seconds(1) end
W.bank = 10 key_lento() check("no money, no house", not W.homes[0x4FDF20E8] and W.bank == 10)
W.bank = 80000 key_lento() check("Key Lento rebuilt and paid once", W.deeds[0x85E736E9] and W.homes[0x4FDF20E8] and W.bank == 5000)
W.x, W.y = -2350, -5500 W.seconds(2) check("the house stands while near", W.places[vise.joaat("jasonsafehouseroof")] == 0xE4DF46D5)
W.x = 0 W.seconds(2) check("and is left to the story away from it", next(W.places) == nil)
for i, id in { 0x25DAB739, 0x33D5374F, 0x23901020, 0xE8E19F36 } do W.home_action() W.seconds(3) W.ask.on_select(i + 2) check("home " .. i + 1, W.homes[id]) end
check("deeds of the Y Hotel and the Penthouse, once each", W.deeds[0x5C9C70E7] and W.deeds[0x01C675FB] and W.adds == 2)
W.home_action() W.seconds(3) W.ask.on_select(3) check("one home at a time", W.homes[0x25DAB739] and W.homes[0xE8E19F36] == false and W.homes[0x33D5374F] == false) W.x, W.y = -5385, 3492 W.seconds(3) check("the motel is open while near", W.ipl.lo_int1_01_intact_windows and not W.ipl.lo_int1_01_boarded_windows and W.asked["0xF2E266B20EA2A426"])
W.x = 0 W.seconds(2) check("and the story's own away from it", W.ipl.lo_int1_01_boarded_windows and not W.ipl.lo_int1_01_intact_windows)
check("nothing more paid", W.bank == 5000)
local blob = W.blob W.gen = 1 W.on[VCIA], W.flags[rob] = false, 0x1 W.seconds(2) check("the notes come with the save", W.blob == blob)
W.config({ enabled = false }) W.seconds(2) check("switched off: the mission is back", W.on[VCIA] and W.flags[rob] == 0x141)
check("and the homes are closed", not W.homes[0x4FDF20E8] and not W.homes[0x33D5374F])
W.gen, W.blob, W.ask = 2, nil, nil W.config({ enabled = true, early = false }) W.on = { [LAST] = true } W.flags = { [preci] = 0x141 } W.seconds(6)
check("before the ending nothing is held", W.on[LAST] and W.ask == nil)
W.tags[0x1438F539] = true W.on["0x4542E01A8B5493FC0x9A512F8C0DD73292"] = true W.seconds(6) check("nor while the ending runs", W.on[LAST])
W.tags[vise.joaat("FlowChapter5Complete")] = true W.seconds(6) check("nor with the chapter complete and a part to come", W.on[LAST] and W.ask == nil)
W.on["0x4542E01A8B5493FC0x9A512F8C0DD73292"] = false W.seconds(5) check("not in the gap between two last parts", W.on[LAST] and W.ask == nil)
W.seconds(12) check("after it, by itself", W.ask ~= nil and #W.ask.options == 2 and not W.on[LAST] and W.flags[preci] == 0x1)
W.seconds(2) W.ask.on_select(1) W.ask = nil W.seconds(2) check("staying: only the home is asked for", W.jumped == nil and W.ask ~= nil and #W.ask.options == 6)
W.mission = true W.config({ enabled = false }) W.seconds(5) check("in a mission nothing is touched", not W.on[LAST])
W.mission = false W.seconds(2) check("then given back", W.on[LAST])
W.gen, W.blob, W.ask = 3, nil, nil W.on = { [LAST] = true } W.config({ enabled = true }) W.cash = { [0x96F2DE61] = 700, [0x545AA73A] = 90000 }
W.seconds(16) W.busy = true W.ask.on_select(2) W.seconds(3) check("going back waits for a free moment", W.jumped == nil)
W.busy = false W.seconds(2) check("then the story goes back", W.jumped == 0x905FCFFC)
W.ask = nil W.on, W.flags, W.tags = {}, { [rob] = 0 }, {} W.cash = { [0x96F2DE61] = 5, [0x545AA73A] = 100 } W.seconds(5) check("nothing happens under way", W.ask == nil)
W.flow = "completed" W.seconds(3) check("nor before its step is open", W.ask == nil and W.cash[0x96F2DE61] == 5)
W.on[VCIA], W.flags[rob] = true, 0x141 W.seconds(6) check("the money is back", W.cash[0x96F2DE61] == 700 and W.cash[0x545AA73A] == 90000)
check("the next mission is held, a home asked for", not W.on[VCIA] and W.ask ~= nil and #W.ask.options == 6)
W.config({ enabled = false }) W.seconds(3) check("off: the last chapters can be played again", W.on[VCIA] and W.flags[rob] == 0x141)
check("the finale stays off the map: the story is not there", not W.on[LAST] and not W.flags[preci])
W.config({ enabled = true }) W.ask = nil W.seconds(14) check("on again: held again, and not asked again where to go on", not W.on[VCIA] and (W.ask == nil or #W.ask.options == 6))
-- The title's "Story complete": the signs are there, Continue loads a state from before the finale without them.
W.gen, W.blob, W.ask, W.jumped, W.flow = 4, nil, nil, nil, "idle" W.tags, W.on, W.flags = { [0x1438F539] = true }, {}, { [preci] = 0x80 } W.still = true W.config({ enabled = true })
W.seconds(16) check("no question on the page after the ending", W.ask == nil)
W.gen, W.blob = 5, nil W.seconds(4) check("back before the finale, nothing on offer yet: no question", W.ask == nil)
W.on[LAST], W.flags[preci] = true, 0x141 W.seconds(14) check("the final mission comes up again: held", not W.on[LAST] and W.ask == nil)
W.still = false W.seconds(4) check("and asked once the player walks", W.ask ~= nil and #W.ask.options == 2)
W.seconds(2) W.ask.on_select(1) W.ask = nil W.seconds(4) check("then for a home", W.ask ~= nil and #W.ask.options == 6)
local after = W.blob W.gen, W.blob, W.ask, W.tags = 6, nil, nil, {} W.on, W.flags = { [LAST] = true }, { [preci] = 0x141 } W.seconds(14) check("another game before its finale is left alone", W.on[LAST] and W.ask == nil)
W.gen, W.blob = 7, after W.seconds(6) check("the finished game stays finished after a load", not W.on[LAST])
W.config({ enabled = false }) W.seconds(3) check("off: the final mission can be played again", W.on[LAST])
-- A savegame from after the ending, older than the mod: its signs are still there (seen in the game).
W.gen, W.blob, W.ask, W.tags, W.still = 18, nil, nil, { [0x1438F539] = true }, false W.on, W.flags = { [LAST] = true }, { [preci] = 0x141 } W.config({ enabled = true }) W.seconds(18) check("a story that ended before the mod is known by itself", not W.on[LAST] and W.ask ~= nil and #W.ask.options == 2)
-- Without the signs: nothing by itself, only by hand.
W.gen, W.blob, W.ask, W.tags = 8, nil, nil, {} W.on, W.flags = { [VCIA] = true }, { [rob] = 0x141 } W.still = true W.config({ enabled = true })
W.start_action() W.seconds(3) check("by hand too early in the story: refused", W.ask == nil and W.on[VCIA])
W.gen, W.blob = 9, nil W.on, W.flags = { [LAST] = true }, { [preci] = 0x141 } W.seconds(14) check("before the finale, without signs of an ending: left alone", W.on[LAST] and W.ask == nil)
W.start_action() W.seconds(3) check("by hand: asked first", W.ask ~= nil and W.on[LAST]) W.ask.on_select(1) W.ask = nil W.seconds(3) check("not now: nothing", W.on[LAST] and W.ask == nil)
W.mission = true W.start_action() W.seconds(2) W.mission = false W.seconds(3) check("not during a mission, nor after it", W.on[LAST] and W.ask == nil)
W.config({ enabled = false }) W.start_action() W.seconds(3) W.ask.on_select(2) W.seconds(3) check("yes: held, and the questions come at once", not W.on[LAST] and #W.ask.options == 2)
W.seconds(2) W.ask.on_select(1) W.ask = nil W.seconds(3) check("the home as well", W.ask ~= nil and #W.ask.options == 6)
after = W.blob W.gen, W.blob = 10, nil W.seconds(2) W.gen, W.blob, W.on = 11, after, { [LAST] = true } W.seconds(4) check("and it stays so after a load", not W.on[LAST])
-- Loaded again while living elsewhere.
W.gen, W.blob, W.ask, W.tags, W.jumped, W.flow = 12, nil, nil, {}, nil, "idle" W.still = false W.homes, W.on, W.flags = {}, { [VCIA] = true }, { [rob] = 0x141 } W.config({ enabled = true, early = true }) W.seconds(8)
W.ask.on_select(3) W.ask = nil W.seconds(1) check("living at the motel", W.homes[0x25DAB739])
after = W.blob W.gen, W.blob, W.homes = 13, after, {} W.on, W.flags, W.hints = { [VCIA] = true }, { [rob] = 0x141 }, {} W.seconds(5)
check("after a load: still held, the motel open, nothing asked", not W.on[VCIA] and W.homes[0x25DAB739] and W.ask == nil)
W.config({ early = false }) W.new = true W.homes, W.on = {}, {} W.seconds(14) check("New Game: the old notes are gone", W.blob == nil and not W.homes[0x25DAB739] and W.ask == nil) W.new = false
-- A held stick: once let go, the lit row is VISE's row. Another mod's Key Lento: free, and left to it.
local roof = joaat and joaat("jasonsafehouseroof") or vise.joaat("jasonsafehouseroof")
W.gen, W.blob, W.ask, W.tags, W.places, W.bank, W.deeds = 14, nil, nil, {}, { [roof] = 0xE4DF46D5 }, 100000, {} W.x, W.y = 0, 0 W.homes, W.on, W.flags = {}, { [VCIA] = true }, { [rob] = 0x141 } W.config({ enabled = true, early = true }) W.seconds(16)
W.row = 2 W.stick = vise.joaat("INPUT_GAME_MENU_UP") W.seconds(2) check("the light is left alone while the stick is held", W.lit == nil) W.stick = nil W.seconds(1) check("and put right after it", W.lit == 1)
check("repaired by another mod: no price", not string.find(W.ask.options[2], "75,000")) W.ask.on_select(2) W.ask = nil W.seconds(1) check("moved in for free", W.homes[0x4FDF20E8] and W.bank == 100000)
W.x, W.y = -2350, -5500 W.seconds(3) W.x, W.y = 0, 0 W.seconds(3) check("its order is not touched", W.places[roof] == 0xE4DF46D5)
W.config({ enabled = false }) W.seconds(3) check("switched off: our home, its mark gone; the other mod's house stands", not W.homes[0x4FDF20E8] and not W.tags[vise.joaat("FlowSafehouseKeys")] and W.places[roof] == 0xE4DF46D5 and W.on[VCIA])
-- The free rebuild.
W.gen, W.blob, W.ask, W.places, W.deeds = 15, nil, nil, {}, {} W.homes, W.on, W.flags = {}, { [VCIA] = true }, { [rob] = 0x141 } W.config({ enabled = true, early = true, free = true }) W.seconds(16)
check("free: the row says so", string.find(W.ask.options[2], "free") ~= nil) W.ask.on_select(2) W.ask = nil W.seconds(1)
check("rebuilt without paying or a second question", W.homes[0x4FDF20E8] and W.bank == 100000 and W.ask == nil and W.store.free == true)
W.x, W.y = -2350, -5500 W.seconds(3) check("and it stands", W.places[roof] == 0xE4DF46D5) W.x, W.y = 0, 0 W.seconds(2)
W.gen, W.blob, W.homes, W.bank = 16, nil, {}, 1000 W.on, W.flags = { [VCIA] = true }, { [rob] = 0x141 } W.config({ free = false }) W.seconds(16) check("off again: the price is back", string.find(W.ask.options[2], "75,000") ~= nil)
W.ask.on_select(2) W.seconds(2) W.ask.on_select(2) W.ask = nil W.seconds(1) check("and too little money refuses", W.bank == 1000 and not W.homes[0x4FDF20E8])
-- A way back that never arrives.
W.gen, W.blob, W.ask, W.jumped = 17, "v1;on=1;asked=1;over=1;rebuilt=0;back=going;wallet=5;bank=5", nil, nil W.flow = "running" W.on, W.flags = { [LAST] = true }, { [preci] = 0x141 } W.config({ early = false })
W.cash = {} W.seconds(100) check("on the way back: nothing is touched", W.on[LAST]) W.seconds(200) check("five minutes at work: still nothing given up, the money noted", W.on[LAST] and string.find(W.blob, "back=going") ~= nil and string.find(W.blob, "bank=5") ~= nil and W.cash[0x545AA73A] == nil)
W.flow = "completed" W.seconds(220) check("done, but never there: it stays where it is, the finale held, the money back", not W.on[LAST] and string.find(W.blob, "back=stay") ~= nil and W.cash[0x545AA73A] == 5 and W.cash[0x96F2DE61] == 5) W.flow = "idle"
-- It fails each time: the money of the first time counts, and comes back at the end.
W.gen, W.blob, W.ask, W.cash = 170, "v1;on=1;asked=1;over=1;rebuilt=0;back=going;wallet=7;bank=9", nil, {} W.on, W.flags = { [LAST] = true }, { [preci] = 0x141 }
for _ = 1, 40 do W.flow = "faulted" W.seconds(1) end check("failing for good: it stays, the money back", string.find(W.blob, "back=stay") ~= nil and W.cash[0x545AA73A] == 9 and W.cash[0x96F2DE61] == 7) W.flow = "idle"
-- The early start switched off while the epilogue stays on.
W.gen, W.blob, W.ask, W.tags, W.homes, W.deeds = 171, nil, nil, {}, { [0x23901020] = true }, {} W.on, W.flags = { [VCIA] = true }, { [rob] = 0x141 } W.config({ enabled = true, early = true }) W.seconds(16)
check("early: held, the home asked for", not W.on[VCIA] and W.ask ~= nil) W.ask.on_select(3) W.ask = nil W.seconds(2)
check("one home at a time: the motel on, the story's hotel closed", W.homes[0x25DAB739] == true and W.homes[0x23901020] == false)
W.config({ early = false }) W.seconds(3) check("early off: the mission is back, the homes as before", W.on[VCIA] and W.flags[rob] == 0x141 and W.homes[0x25DAB739] == false and W.homes[0x23901020] == true and not string.find(W.blob, "held"))
W.seconds(30) check("and it stays so", W.on[VCIA] and W.ask == nil)
W.config({ early = true }) W.seconds(16) check("on again: held again", not W.on[VCIA])
-- A savegame from before the rule: the picked home and the story's one both open.
W.gen, W.blob, W.ask, W.tags, W.places = 172, "v1;on=1;asked=1;over=1;rebuilt=1;home=keylento;back=done;open.keylento=1", nil, {}, {} W.homes = { [0x4FDF20E8] = true, [0xE8E19F36] = true, [0x23901020] = true } W.on, W.flags = {}, {} W.seconds(4)
check("an older savegame: only the picked home is left", W.homes[0x4FDF20E8] and W.homes[0xE8E19F36] == false and W.homes[0x23901020] == false and string.find(W.blob, "shut.tower=1") ~= nil)
W.gen, W.homes = 173, { [0x4FDF20E8] = true, [0xE8E19F36] = true } W.seconds(3) check("after a load as well", W.homes[0xE8E19F36] == false)
W.x, W.y = -2350, -5536 W.seconds(3) W.home_action() W.seconds(3) W.ask.on_select(6) W.ask = nil W.seconds(2) check("moved to the Penthouse: Key Lento off the map, the house still stands", W.homes[0xE8E19F36] == true and W.homes[0x4FDF20E8] == false and W.places[vise.joaat("jasonsafehouseroof")] ~= nil)
W.config({ enabled = false }) W.seconds(3) check("switched off: the story's homes are open", W.homes[0xE8E19F36] == true and W.homes[0x23901020] == true and W.homes[0x4FDF20E8] == false and W.places[vise.joaat("jasonsafehouseroof")] == nil) W.config({ enabled = true })
-- A question open while it is switched off, the bank that does not answer, notes that can't be read or written.
W.gen, W.blob, W.ask, W.tags, W.homes = 174, nil, nil, {}, {} W.on, W.flags = { [VCIA] = true }, { [rob] = 0x141 } W.config({ early = true, free = false }) W.seconds(16) local open = W.ask
W.config({ enabled = false }) W.seconds(2) check("switched off with a question open: it closes", open ~= nil and W.ask == nil and W.on[VCIA]) W.config({ enabled = true }) W.seconds(16)
W.hints, W.busybank = {}, true W.home_action() W.seconds(3) W.ask.on_select(2) W.seconds(2) W.ask.on_select(2) W.ask = nil W.seconds(1) check("the bank does not answer: said so, nothing paid", not W.homes[0x4FDF20E8] and string.find(table.concat(W.hints), "does not answer") ~= nil) W.busybank = nil
W.gen, W.blob, W.ask, W.on, W.flags = 175, nil, nil, { [VCIA] = true }, { [rob] = 0x141 } W.nowrite = true W.seconds(20) check("what can't be noted is not held", W.on[VCIA] and W.flags[rob] == 0x141) W.nowrite = nil
W.gen, W.blob, W.notread = 176, "v1;on=1;asked=1;over=0;rebuilt=0;held.vcia=321", true W.seconds(10) check("notes that can't be read are left alone", string.find(W.blob, "held.vcia=321") ~= nil) W.notread = nil
W.config({ early = false }) W.on, W.flags = {}, {}
-- Switched off while still on the way.
W.gen, W.blob, W.ask, W.tags = 19, "v1;on=1;asked=1;over=1;rebuilt=0;back=going;wallet=5;bank=5;held.last=321", nil, { [0x1438F539] = true } W.on, W.flags = {}, { [rob] = 0 } W.flow = "running" W.seconds(3)
W.config({ enabled = false }) W.seconds(3) check("off on the way: waits for the arrival", not W.on[LAST])
W.flow = "completed" W.on[VCIA], W.flags[rob] = true, 0x141 W.seconds(4) check("then only the real next step is there", W.on[VCIA] and not W.on[LAST] and not W.flags[preci]) W.flow = "idle" W.config({ enabled = true })
W.flow = "idle" W.config({ page = true, enabled = true, early = false, free = false }) W.config({ enabled = true, early = true, free = true })
W.config({ page = true, enabled = true, early = false, free = false }) check("a launcher's page sent again leaves this menu alone", W.store.early == true and W.store.free == true)
W.config({ page = true, enabled = true, early = true, free = false }) W.config({ page = true, enabled = true, early = false, free = false }) check("changed there: it counts, that switch only", W.store.early == false and W.store.free == true)
-- Dolores' tank: over her on the table once the house stands and the player is there, gone with the house.
local function tanks() local n = 0 for _, c in W.props or {} do if c.frozen and math.abs(c.x + 2349.593) < 0.1 then n += 1 end end return n end
W.gen, W.blob, W.ask, W.tags, W.places, W.props, W.asked_for = 180, "v1;on=1;asked=1;over=1;rebuilt=1;home=keylento;back=done;open.keylento=1", nil, {}, {}, {}, 0 W.homes = { [0x4FDF20E8] = true } W.on, W.flags = {}, {}
W.x, W.y = 0, 0 W.seconds(5) check("away from Key Lento: no tank asked for", W.asked_for == 0)
W.x, W.y = -2350, -5536 W.seconds(8) check("at Key Lento: her tank stands, one", tanks() == 1 and W.asked_for == 1)
W.seconds(20) check("and only that one", tanks() == 1 and W.asked_for == 1)
W.props = {} W.seconds(6) check("taken away by a load: it is put back", tanks() == 1 and W.asked_for == 2)
-- Feeding her, once a day.
local function mice() local n = 0 for _, p in W.props or {} do if math.abs(p.y + 5529.892) < 0.01 then n += 1 end end return n end
W.x, W.y, W.z, W.still = -2350.4, -5530.4, 7, true W.seconds(3) check("Dolores: may be fed", W.prompt ~= nil and W.prompt.text == "FEED DOLORES")
W.prompt.press() W.seconds(6) check("Dolores: has her mouse, not offered again", mice() == 1 and W.prompt == nil and string.find(W.blob, "fed=505") ~= nil)
W.seconds(12) check("Dolores: one focus boost", W.focus == 1) check("Dolores: the mouse is gone", mice() == 0 and tanks() == 1 and W.prompt == nil)
W.day = 5 W.seconds(3) check("Dolores: hungry the next day", W.prompt ~= nil) W.x = -2354.5 W.seconds(2) check("Dolores: not from afar", W.prompt == nil) W.still = nil W.x, W.y, W.z = -2350, -5536, 0
W.config({ enabled = false }) W.seconds(4) check("switched off: the tank goes", tanks() == 0) W.config({ enabled = true })
W.noprops, W.asked_for = true, 0 W.seconds(30) check("it does not come: asked for five times at most", W.asked_for <= 5) W.noprops = nil W.x, W.y = 0, 0 W.seconds(3)
-- The homes on the map: the picked one only, whichever it is; as the story had them once the mod is off.
local KEYS, MOTEL, BAY, HOTEL, TOWER = 0x4FDF20E8, 0x25DAB739, 0x33D5374F, 0x23901020, 0xE8E19F36
local function map() local out = {} for name, id in { keys = KEYS, motel = MOTEL, bay = BAY, hotel = HOTEL, tower = TOWER } do if W.seen[id] then table.insert(out, name) end end table.sort(out) return table.concat(out, " ") end
W.gen, W.blob, W.ask, W.tags, W.places = 181, "v1;on=1;asked=1;over=1;rebuilt=1;home=keylento;back=done;open.keylento=1", nil, {}, {} W.homes = { [KEYS] = true, [TOWER] = true, [HOTEL] = true }
W.seen = { [KEYS] = true, [TOWER] = true, [HOTEL] = true } W.seconds(4) check("map: only the picked home", map() == "keys" and string.find(W.blob, "icon.tower=on") ~= nil and string.find(W.blob, "icon.hotel=on") ~= nil)
W.seen[TOWER] = true W.seconds(2) check("found again by walking past: off again", map() == "keys")
W.gen = 182 W.seconds(4) check("after a load: the same", map() == "keys")
for pick, name in { [3] = "motel", [4] = "bay", [5] = "hotel", [6] = "tower" } do W.home_action() W.seconds(3) W.ask.on_select(pick) W.ask = nil W.seconds(3) check("moved: the map shows the " .. name .. " only", map() == name) end
W.config({ enabled = false }) W.seconds(3) check("switched off: the map as the story had it", map() == "hotel keys tower" and not string.find(W.blob, "icon")) W.config({ enabled = true }) W.seen = {}
-- All safehouses at once.
local function open() local out = {} for name, id in { keys = KEYS, motel = MOTEL, bay = BAY, hotel = HOTEL, tower = TOWER } do if W.homes[id] then table.insert(out, name) end end table.sort(out) return table.concat(out, " ") end
W.gen, W.blob, W.ask, W.tags, W.places, W.deeds = 190, "v1;on=1;asked=1;over=1;rebuilt=0;home=motel;back=done;open.motel=1", nil, {}, {}, {} W.homes, W.seen, W.bank = { [MOTEL] = true, [TOWER] = true }, { [TOWER] = true }, 90000 W.hints = {}
W.config({ free = false, all = false }) W.seconds(4) check("one home: the motel only", open() == "motel" and map() == "motel")
W.config({ all = true }) W.seconds(14) check("all safehouses: open and on the map, not the ruin, nothing paid", open() == "bay hotel motel tower" and map() == open() and W.bank == 90000 and string.find(table.concat(W.hints), "all but Key Lento", 1, true) == nil and string.find(table.concat(W.hints), "but Key Lento", 1, true) ~= nil)
check("all safehouses: deeds for those opened by us", W.deeds[0x3BBF01DD] and W.deeds[0x5C9C70E7])
W.gen = 191 W.homes = { [TOWER] = true } W.seconds(4) check("all safehouses: after a load too", open() == "bay hotel motel tower")
W.config({ free = true }) W.seconds(3) check("all safehouses: Key Lento joins with the free rebuild", open() == "bay hotel keys motel tower" and map() == open() and W.bank == 90000)
W.home_action() W.seconds(3) W.ask.on_select(4) W.ask = nil W.seconds(3) check("all safehouses: another home picked, none closes", open() == "bay hotel keys motel tower")
W.config({ all = false }) W.seconds(3) check("back to one: only the picked home", open() == "bay" and map() == "bay")
W.config({ all = true }) W.seconds(3) W.config({ enabled = false }) W.seconds(3) check("switched off: as the story had it", open() == "tower" and map() == "tower" and not string.find(W.blob, "open")) W.config({ enabled = true, all = false })
W.gen, W.blob, W.ask, W.homes, W.seen = 192, "v1;on=1;asked=1;over=1;rebuilt=0;back=done", nil, { [TOWER] = true }, { [TOWER] = true } W.config({ free = false, all = true }) W.seconds(4) W.config({ all = false }) W.seconds(3) check("no home picked: off again leaves the story's own", open() == "tower" and map() == "tower")
W.gen, W.blob, W.homes, W.seen = 193, "v1;on=1;asked=1;over=1;rebuilt=1;home=keylento;back=done", {}, {} W.config({ free = true }) W.seconds(3)
W.home_action() W.seconds(3) W.ask.on_select(2) W.ask = nil W.seconds(2) W.still = true W.z = 6.9 W.x, W.y = -2353, -5534.3
check("lives at Key Lento again", W.homes[0x4FDF20E8]) W.who = 0x072B3FF4 W.seconds(5) check("bed: nothing of ours for Jason", W.prompt == nil)
W.who = 0xD058819F W.seconds(3) check("bed: Lucia may rest", W.prompt ~= nil and W.prompt.text == "REST")
W.wanted = 1 W.seconds(1) check("bed: not while wanted", W.prompt == nil) W.wanted = 0 W.seconds(3) W.taken = "jason" W.seconds(1) check("bed: Jason may lie on his side", W.prompt ~= nil) W.taken = nil W.seconds(3)
W.prompt.press() W.seconds(5) check("bed: she lies and is asked", W.view and not W.black and W.lies == 0xB83C2322 and #W.ask.options == 5 and W.ask.options[2] == "Sleep until evening" and W.prompt == nil and W.ask.body == nil)
W.seconds(1) local c = W.ask W.ask = nil c.on_cancel() W.seconds(6) check("bed: up again, nothing slept", W.view == false and not W.black and W.cam == nil and W.lies == nil and W.clock == 16 and W.boost == 0 and W.prompt ~= nil)
W.saves = 0 W.prompt.press() W.seconds(5) c = W.ask W.ask = nil c.on_select(4) W.seconds(2) check("bed: dark, the clock at morning", W.black and W.clock == 6 and W.boost == 1 and W.saves == 1)
W.seconds(8) check("bed: light again and up", not W.black and W.lies == nil and W.prompt ~= nil)
W.prompt.press() W.seconds(5) c = W.ask W.ask = nil c.on_select(2) W.who = 0x072B3FF4 W.seconds(1) check("bed: a switch in the dark brings the light back", not W.black and W.prompt == nil) W.who = 0xD058819F W.lies = nil W.seconds(4)
W.nolie = true W.prompt.press() W.seconds(12) check("bed: she cannot lie down: given up", W.ask == nil) W.nolie = nil W.x = -2340 W.seconds(1) check("bed: gone when away from it", W.prompt == nil) W.x = -2353
W.config({ enabled = false }) W.seconds(3) check("bed: gone when switched off", W.prompt == nil) W.config({ enabled = true }) W.who = 0x072B3FF4 W.seconds(3) W.still = nil
-- The partner at home: from the evening to the morning, taken only from where the title hides them.
local function home() return math.abs(W.them.x + 2350.6) < 1 end
local function away() W.them.x, W.them.y, W.them.z, W.them.seen, W.them.holder, W.them.tasks = 4000, 4000, 2500, false, 254, 0 end
W.gen, W.blob, W.ask, W.who, W.still = 200, "v1;on=1;asked=1;over=1;rebuilt=1;home=keylento;back=done;open.keylento=1", nil, 0xD058819F, true W.homes, W.places = { [KEYS] = true }, {} W.x, W.y, W.z = -2351, -5526.7, 7
away() W.clock = 13 W.seconds(8) check("partner: by day they are out", W.them.holder == 254 and not home())
W.clock, W.looking = 20, true W.seconds(8) check("partner: not while the player looks there", W.them.holder == 254) W.looking = false
W.seconds(8) check("partner: at home in the evening", W.them.holder == 0x12 and home() and W.them.tasks == 1)
W.looking = true W.seconds(125) check("partner: goes about the house", W.them.tasks >= 2 and home())
W.clock = 11 W.seconds(5) check("partner: nobody vanishes beside the player", W.them.holder == 0x12) W.x = -2451 W.seconds(3) check("partner: out for the day once the player is away", W.them.holder == 254)
away() W.x, W.clock, W.looking = -2351, 20, false W.seconds(8) W.mission = true W.seconds(2) check("partner: let go for a mission", W.them.holder == 254) W.mission = false
away() W.seconds(8) W.switching = true W.seconds(2) check("partner: let go for a switch", W.them.holder == 254) W.switching = nil
away() W.seconds(8) W.who = 0x072B3FF4 W.seconds(2) check("partner: let go once the player is them", W.them.holder == 254) W.who = 0xD058819F
away() W.seconds(8) W.them.holder = 5 W.seconds(3) check("partner: a mission took them: left alone", W.them.holder == 5)
away() W.them.seen = true W.seconds(8) check("partner: out in the open: left to the title", W.them.holder == 254 and not home())
away() W.together = true W.seconds(8) check("partner: with the player: left alone", W.them.holder == 254) W.together = nil
away() W.config({ partner = false }) W.seconds(8) check("partner: switched off", W.them.holder == 254) W.config({ partner = true }) W.seconds(8) check("partner: and on again", home()) W.config({ enabled = false }) W.seconds(3) check("partner: gone with the mod", W.them.holder == 254) W.config({ enabled = true }) W.x, W.y, W.z, W.still = 0, 0, 0, nil W.who = 0x072B3FF4 W.seconds(3)
-- 0.4.2: switched off and on again, the picked home is there again.
local KEYLENTO, STARLET, PEGASSI = 0x4FDF20E8, 0x25DAB739, 0xE8E19F36
W.still, W.x, W.y, W.z, W.who = nil, 0, 0, 0, 0x072B3FF4 W.config({ enabled = true, early = false, free = false })
W.gen, W.blob, W.ask, W.tags, W.places, W.deeds, W.bank = 300, "v1;on=1;asked=1;over=1;rebuilt=1;home=keylento;back=stay;open.keylento=1", nil, {}, {}, {}, 90000 W.homes, W.seen = { [KEYLENTO] = true }, { [KEYLENTO] = true } W.on, W.flags = {}, {} W.seconds(4)
W.config({ enabled = false }) W.seconds(4) check("off: the home closes", not W.homes[KEYLENTO])
W.config({ enabled = true }) W.seconds(16) check("on again: the picked home is open and on the map, nothing paid", W.homes[KEYLENTO] == true and W.seen[KEYLENTO] == true and W.bank == 90000 and W.ask == nil and string.find(W.blob, "home=keylento") ~= nil)
W.gen, W.blob, W.homes, W.seen = 301, "v1;on=1;asked=1;over=1;rebuilt=0;home=motel;back=stay;shut.tower=1;open.motel=1", { [STARLET] = true }, {} W.seconds(4)
W.config({ enabled = false }) W.seconds(4) check("off: the story's own home is back", W.homes[PEGASSI] == true and not W.homes[STARLET])
W.config({ enabled = true }) W.seconds(16) check("on again: the motel, and only it", W.homes[STARLET] == true and not W.homes[PEGASSI] and string.find(W.blob, "shut.tower=1") ~= nil)
-- 0.4.2: the money of the way back.
W.gen, W.blob, W.cash, W.nocredit, W.flow = 302, "v1;on=1;asked=1;over=1;rebuilt=0;back=wanted;wallet=700;bank=90000", {}, true, "idle" W.config({ enabled = false }) W.seconds(5)
check("a credit that fails: still noted, the wallet paid once", string.find(W.blob, "bank=90000") ~= nil and W.cash[0x96F2DE61] == 700)
W.nocredit = nil W.seconds(5) check("then it comes, once", W.cash[0x545AA73A] == 90000 and W.cash[0x96F2DE61] == 700 and string.find(W.blob, "bank=") == nil)
W.jumped = nil W.config({ enabled = true }) W.seconds(20) check("switched off while going back was wanted: no going back later", W.jumped == nil and string.find(W.blob, "back=stay") ~= nil)
W.gen, W.blob, W.cash, W.busy = 303, "v1;on=1;asked=1;over=1;rebuilt=0;back=wanted;wallet=70;bank=80", { [0x96F2DE61] = 0, [0x545AA73A] = 0 }, true W.seconds(80) check("refused for good: it stays, the money back", string.find(W.blob, "back=stay") ~= nil and W.cash[0x96F2DE61] == 70 and W.cash[0x545AA73A] == 80) W.busy = nil
-- 0.4.2: nobody is left lying in the bed.
W.gen, W.blob, W.homes = 304, "v1;on=1;asked=1;over=1;rebuilt=1;home=keylento;back=stay;open.keylento=1", { [KEYLENTO] = true } W.who, W.still, W.x, W.y, W.z = 0xD058819F, true, -2353, -5534.3, 6.9 W.seconds(8)
W.prompt.press() W.seconds(5) check("bed: she lies, the list is there", W.lies ~= nil and W.ask ~= nil)
W.config({ enabled = false }) W.seconds(1) check("bed: switched off with the list open: she is up, the list gone", W.lies == nil and W.ask == nil and W.prompt == nil) W.config({ enabled = true }) W.seconds(16)
W.prompt.press() W.seconds(1) W.unload() check("bed: the script goes while she lies down: she is up", W.lies == nil) W.seconds(5)
W.prompt.press() W.seconds(5) W.ask = nil W.config({ enabled = true }) W.seconds(1)
local rose = W.rose W.x = -2300 W.seconds(3) check("bed: away from it, nothing is done to her twice", W.rose - rose <= 1) W.lies = nil W.x, W.y, W.z, W.still, W.who = 0, 0, 0, nil, 0x072B3FF4 W.seconds(3)
local function flat() local t = {} for name, id in { his = 0xC309302B, bare = 0xAE090E6E, lived = 0x18C98709, bed = 0x3237D563, bed2 = 0x95E49CC3 } do if W.sets[id] then table.insert(t, name) end end table.sort(t) return table.concat(t, " ") end
W.gen, W.blob, W.ask, W.tags, W.places, W.deeds = 195, "v1;on=1;asked=1;over=1;rebuilt=0;home=bayside;back=done;open.bayside=1", nil, {}, {}, {} W.homes, W.seen = { [BAY] = true }, { [BAY] = true }
W.x, W.y, W.inside = 0, 0, 0 W.config({ enabled = true, free = false, all = false }) W.seconds(4) check("Bayside: furnished from afar, the doors left", flat() == "bed lived" and not W.asked["0xC9AA803793A5E682"])
W.x, W.y, W.inside = -475, 1200, 77 W.seconds(3) check("Bayside: the doors open once near", W.asked["0xC9AA803793A5E682"])
W.seconds(25) W.sets = { [0xC309302B] = true, [0xAE090E6E] = true } W.seconds(4) check("Bayside: with the player in there only a bed comes", flat() == "bare bed his")
W.inside = 0 W.seconds(4) check("Bayside: as the two lived in it, with a made bed", flat() == "bed lived")
W.sets[0x3237D563], W.sets[0x95E49CC3] = nil, true W.seconds(3) check("Bayside: a bed that is made already stays", flat() == "bed2 lived")
W.gen, W.inside, W.sets = 196, 77, { [0xC309302B] = true, [0xAE090E6E] = true } W.seconds(4) check("Bayside: a savegame made in there is furnished right after the load", flat() == "bed lived")
W.inside, W.held, W.sets = 0, 0xC309302B, { [0xC309302B] = true, [0xAE090E6E] = true } W.seconds(4) check("Bayside: held by the title: a bed at least, nothing doubled", flat() == "bed his" and string.find(W.hints[#W.hints] or "", "Boobie") ~= nil)
W.held = nil W.seconds(4) check("Bayside: let go again: as the two lived in it", flat() == "bed lived")
W.config({ enabled = false }) W.seconds(3) check("Bayside: switched off, Boobie has it back", flat() == "bare his") W.config({ enabled = true }) W.x, W.y = 0, 0 W.seconds(2)
-- The partner in the other two homes, at night, and with the library that has the title's own routine.
local function at_place(x, y) return math.abs(W.them.x - x) < 1 and math.abs(W.them.y - y) < 1 end
local function hidden() W.them.x, W.them.y, W.them.z, W.them.seen, W.them.holder, W.them.tasks, W.them.bed = 4000, 4000, 2500, false, 254, 0, nil end
W.gen, W.blob, W.ask, W.who, W.still, W.looking = 210, "v1;on=1;asked=1;over=1;rebuilt=0;home=motel;back=done;open.motel=1", nil, 0x072B3FF4, true, false W.homes, W.seen = { [MOTEL] = true }, { [MOTEL] = true } W.x, W.y, W.z = -5345, 3478, 66.8
hidden() W.clock = 13 W.seconds(8) check("motel: by day they are out", W.them.holder == 254) W.clock = 20 W.seconds(8) check("motel: at home in the evening", at_place(-5364, 3480.9) and W.them.tasks == 1)
W.looking, W.clock = true, 23 W.seconds(5) check("motel: nobody goes to bed in plain sight", W.them.bed == nil) W.looking = false W.seconds(3) check("motel: asleep at night", W.them.bed == 0xCFA764BC)
W.looking, W.clock = true, 8 W.seconds(5) check("motel: nor gets up in it", W.them.bed ~= nil) W.looking = false W.seconds(3) check("motel: up in the morning", W.them.bed == nil and W.them.tasks >= 2)
W.looking, W.black, W.clock = true, true, 23 W.seconds(3) W.black = false check("motel: to bed while the picture is dark", W.them.bed == 0xCFA764BC) W.looking, W.clock = false, 9 W.seconds(3) check("motel: and up again", W.them.bed == nil)
W.sent = {} W.config({ house = true }) W.seconds(3) check("library: it does Lucia, the script lets go and tells it so", W.them.holder == 254 and W.sent["epilogue_vi:partner"].on == true)
hidden() W.clock, W.who = 20, 0xD058819F W.seconds(8) check("library: Jason is the title's too while Lucia is played", W.sent["epilogue_vi:partner"].on == true and W.them.holder == 254 and W.them.tasks == 0)
W.them.holder, W.them.x, W.them.y, W.them.z, W.them.seen, W.them.tasks = 0x12, -5364, 3480.9, 66.8, true, 0 W.seconds(6) check("library: held at home by the title, he gets something to do, once", W.them.tasks == 1 and W.them.holder == 0x12)
W.seconds(130) check("library: and something else after a while", W.them.tasks >= 2 and W.them.tasks <= 4)
W.them.tasks = 0 local wx, wy = W.x, W.y W.x, W.y = -5363, 3480.9 W.seconds(130) check("library: not sent away while she is next to him", W.them.tasks == 0) W.x, W.y = wx, wy
W.them.holder, W.them.tasks = 0xF, 0 W.seconds(130) check("library: left alone while he is out with her", W.them.tasks == 0 and W.them.holder == 0xF)
W.config({ enabled = false }) W.seconds(2) check("library: told to rest with the mod", W.sent["epilogue_vi:partner"].on == false) W.config({ enabled = true, partner = false }) W.seconds(2) check("library: and without the partner", W.sent["epilogue_vi:partner"].on == false)
W.config({ partner = true, extended = false }) hidden() W.who = 0x072B3FF4 W.seconds(8) check("Extended Home Life off: the library rests, Lucia is the script's", W.sent["epilogue_vi:partner"].on == false and W.them.holder == 0x12)
W.config({ extended = true }) W.seconds(3) check("Extended Home Life on again: the library does her", W.sent["epilogue_vi:partner"].on == true and W.them.holder == 254) W.who = 0xD058819F W.seconds(2)
check("bed: the title's own is not asked for while Key Lento is shut", W.sent["epilogue_vi:partner"].bed == false)
W.config({ house = false, partner = true }) W.sent = {} W.seconds(2) check("library: can't do it, it is told to rest", W.sent["epilogue_vi:partner"].on == false)
W.gen, W.blob, W.ask, W.who = 211, "v1;on=1;asked=1;over=1;rebuilt=0;home=bayside;back=done;open.bayside=1", nil, 0x072B3FF4 W.homes, W.seen = { [BAY] = true }, { [BAY] = true } W.x, W.y, W.z, W.inside = -440, 1232, 4.4, 0
hidden() W.clock = 20 W.seconds(8) check("Bayside: at home in the evening", at_place(-471.5, 1241)) W.clock = 0 W.seconds(3) check("Bayside: asleep at night", W.them.bed == 0xCFA764BC)
W.gen, W.blob, W.homes = 212, "v1;on=1;asked=1;over=1;rebuilt=0;home=hotel;back=done;open.hotel=1", { [HOTEL] = true } hidden() W.x, W.y = 1960, 1571 W.seconds(8) check("Y Hotel: left to the title", W.them.holder == 254)
-- Switched off after the way back: the story may go on to its ending again, and the closed homes' deeds go.
W.x, W.y, W.z, W.still = 0, 0, 0, nil W.gen, W.blob, W.ask, W.jumped, W.flow = 230, "v1;on=1;asked=1;over=1;rebuilt=1;home=keylento;back=done;open.keylento=1", nil, nil, nil W.homes = { [KEYS] = true } W.on, W.flags = {}, {} W.seconds(4)
W.saves = 0 W.config({ enabled = false }) W.seconds(3) check("off after VCIA: asked where the story should stand", W.ask ~= nil and W.homes[KEYS] == false)
W.seconds(5) check("off after VCIA: the question stays", W.ask ~= nil) W.ask.on_select(2) W.ask = nil W.seconds(2) check("off after VCIA: on the way to the ending", W.jumped == 0xF729F426)
W.flow, W.on[LAST] = "completed", true W.seconds(4) check("off after VCIA: at the ending, nothing held", not string.find(W.blob, "back=") and not string.find(W.blob, "held") and W.on[LAST])
W.seconds(6) check("off after VCIA: saved once more at the ending", W.saves >= 1) local many = W.saves W.seconds(20) check("and not again and again", W.saves == many)
W.config({ enabled = true }) W.seconds(2)
-- Going back at once, before the finale was held: it is off offer there all the same, and switching off does not bring it.
W.gen, W.blob, W.ask, W.jumped, W.flow = 232, "v1;on=1;asked=1;over=1;rebuilt=1;home=motel;back=wanted", nil, nil, nil W.homes, W.on, W.flags = { [TOWER] = true }, { [LAST] = true, [VCIA] = true }, { [preci] = 0x141, [rob] = 0x1C1 } W.seconds(1)
W.flow = "completed" W.seconds(1) check("back at once: the finale is off", not W.on[LAST] and string.find(W.blob, "back=done") ~= nil) W.homes[HOTEL] = true
W.config({ enabled = false }) W.seconds(4) check("back at once, then off: only the story's next step", not W.on[LAST] and W.on[VCIA]) W.ask = nil W.config({ enabled = true }) W.seconds(2)
-- Its file taken away, or switched off in VISE's list, while the game runs.
W.gen, W.blob, W.ask = 231, "v1;on=1;asked=1;over=1;rebuilt=1;home=motel;back=stay;open.motel=1;shut.tower=1", nil W.homes, W.on, W.flags = { [MOTEL] = true, [TOWER] = false }, { [LAST] = true }, { [preci] = 0x141 } W.seconds(4)
check("before it goes: the finale held", not W.on[LAST] and W.homes[MOTEL]) W.saves = 0
W.unload("reload") check("a reload changes nothing", not W.on[LAST] and W.homes[MOTEL] and W.saves == 0)
W.unload("removed") check("taken away: the finale and the homes are the story's again, and saved", W.on[LAST] and not W.homes[MOTEL] and W.homes[TOWER] == true and W.saves == 1)
W.seconds(3)
W.x, W.y, W.z, W.still = 0, 0, 0, nil W.seconds(2)
check("no unknown calls", next(W.unknown) == nil) for k in W.unknown do print(k) end
-- The lifts of the Y Hotel.
W.gen, W.blob, W.ask, W.who = 290, "v1;on=1;asked=1;over=1;rebuilt=0;home=hotel;back=done;open.hotel=1", nil, 0x072B3FF4 W.homes = { [HOTEL] = true } W.x, W.y, W.z = 1960, 1571, 4 W.config({ enabled = true, all = false }) W.seconds(3)
W.tags[0x6438779E] = true W.seconds(2) check("Y Hotel: near it the lifts go to the suite", not W.tags[0x6438779E] and string.find(W.blob, "mark.lift=1", 1, true) ~= nil)
W.x = 0 W.seconds(2) check("Y Hotel: away from it the floor is shut as the story had it", W.tags[0x6438779E] == true and not string.find(W.blob, "mark.lift", 1, true))
W.x = 1960 W.seconds(2) check("Y Hotel: and open again", not W.tags[0x6438779E]) W.gen, W.x = 291, 0 W.blob = string.gsub(W.blob, "open%.hotel=1", "open.hotel=1") W.seconds(3) check("Y Hotel: saved near it, loaded elsewhere: shut", W.tags[0x6438779E] == true)
W.x = 1960 W.seconds(2) check("Y Hotel: open before the mod goes off", not W.tags[0x6438779E]) W.config({ enabled = false }) W.seconds(3) check("Y Hotel: switched off, the floor is the story's", W.tags[0x6438779E] == true and not string.find(W.blob, "mark.lift", 1, true)) W.ask = nil W.config({ enabled = true })
W.tags[0x6438779E] = nil W.x = 0 W.seconds(2) check("Y Hotel: a floor the story left open stays open", not W.tags[0x6438779E])
-- The Penthouse's own lifts, and nobody is shut in upstairs.
local TOWER, TL = 0xE8E19F36, 0x0A70CF08
W.gen, W.blob, W.ask = 292, "v1;on=1;asked=1;over=1;rebuilt=0;home=tower;back=done;open.tower=1", nil W.homes = { [TOWER] = true } W.x, W.y, W.z = 0, 0, 4 W.config({ enabled = true, all = false }) W.tags[TL] = true W.seconds(3) check("Penthouse: from afar the lifts are the story's", W.tags[TL] == true)
W.x, W.y, W.z = -24, -940, 10 W.seconds(2) check("Penthouse: near it the lifts go up", not W.tags[TL] and string.find(W.blob, "mark.towerlift=1", 1, true) ~= nil)
W.z = 189 W.config({ enabled = false }) W.seconds(3) check("Penthouse: switched off upstairs, the way down stays", not W.tags[TL])
W.z = 10 W.seconds(3) check("Penthouse: down again, the lifts are the story's", W.tags[TL] == true and not string.find(W.blob, "mark.towerlift", 1, true))
W.tags[TL] = nil W.x, W.y, W.z = 0, 0, 4 W.ask = nil W.config({ enabled = true })
-- The homes' doors: open near an open home, the story's again from afar, never shut on somebody inside.
local HD, BD, MD = "0x82B13E826C872C4B", "0xC9AA803793A5E682", "0xF2E266B20EA2A426"
W.gen, W.blob, W.ask = 293, "v1;on=1;asked=1;over=1;rebuilt=0;home=hotel;back=done;open.hotel=1", nil W.homes = { [HOTEL] = true } W.x, W.y = 1963, 1581 W.config({ enabled = true, all = false }) W.seconds(3) check("doors: the suite's opens", W.asked[HD])
W.config({ enabled = false }) W.seconds(3) check("doors: switched off with the player inside: not locked in", W.asked[HD]) W.ask = nil W.x = 2100 W.seconds(2) check("doors: locked again once away", not W.asked[HD])
W.config({ enabled = true, all = true }) W.seconds(4) for _, d in { { "hotel", HD, 1960, 1571 }, { "bayside", BD, -475, 1232 }, { "motel", MD, -5360, 3480 } } do W.x, W.y = d[3], d[4] W.seconds(3) check("doors: all safehouses, " .. d[1] .. " opens", W.asked[d[2]]) end
W.x, W.y = 0, 0 W.seconds(3) check("doors: all locked again from afar", next(W.asked) == nil) W.config({ all = false })
-- Lucia's bed is the title's own with the library, without anything to switch.
W.gen, W.blob, W.ask = 292, "v1;on=1;asked=1;over=1;rebuilt=1;home=keylento;back=done;open.keylento=1", nil W.homes = { [KEYS] = true } W.config({ house = true, extended = true, partner = true }) W.seconds(4) check("bed: the title's own with Key Lento open", W.sent["epilogue_vi:partner"].bed == true)
W.config({ extended = false }) W.seconds(2) check("bed: ours with Extended Home Life off", W.sent["epilogue_vi:partner"].bed == false) W.config({ extended = true })
print(if bad == 0 then "ALL OK" else bad .. " WRONG")
