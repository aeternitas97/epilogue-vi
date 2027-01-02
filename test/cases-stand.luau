-- SPOILERS. The Penthouse is closed with "True Canon Endings" on: the motel at once, then the question (the owner's decision of 1 January 2027: "motel then ask").
-- And the row for going back to the days after VCIA Takedown. luau-check world.luau SCRIPT cases-stand.luau; ALONE = true: without the library
local W, bad = World, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local ID = { keylento = 0x4FDF20E8, motel = 0x25DAB739, bayside = 0x33D5374F, hotel = 0x23901020, tower = 0xE8E19F36 }
local LIFT = 0x0A70CF08
local function live() local s = {} for _, key in { "keylento", "motel", "bayside", "hotel", "tower" } do if W.homes[ID[key]] then table.insert(s, key) end end return table.concat(s, " ") end
local function sent() return W.sent["epilogue_vi:partner"] end
local function note(key) return string.match(";" .. (W.blob or "") .. ";", ";" .. key .. "=(%w+);") end
local function bar() return string.find(W.blob or "", "bar", 1, true) ~= nil end
local function hinted(words) local n = 0 for _, h in W.hints do if string.find(h, words, 1, true) then n += 1 end end return n end
local function asked() for _ = 1, 60 do if W.ask then return true end W.seconds(1) end return false end
local function pick(n) W.seconds(2) local a = W.ask W.ask = nil a.on_select(n) W.seconds(1.5) end
local function row_of(name) for i, o in W.ask.options do if string.find(o, name, 1, true) then return i end end return nil end
local gen, NOTES = 800, "v1;on=1;asked=1;over=1;rebuilt=1;back=stay;held.last=321"
local function off() if W.ask then pick(1) end W.config({ enabled = true, canon = false, all = false }) W.x, W.y, W.z, W.inside = 0, 0, 4, 0 W.seconds(40) end
local function start(blob, canon)
    off() gen += 1 W.gen, W.blob, W.ask, W.homes, W.seen, W.who = gen, blob, nil, { [ID.tower] = true }, { [ID.tower] = true }, 0xD058819F W.tags[LIFT] = true
    W.faded = false W.seconds(0.3) W.faded = true for _ = 1, 5 do W.x += 2 W.seconds(1) end W.hints = {} if canon then W.config({ canon = true }) W.seconds(3) end
end
-- Loaded just like that, nothing switched before.
local function load(blob) gen += 1 W.gen, W.blob, W.homes, W.faded = gen, blob, { [ID.tower] = true }, false W.tags[LIFT] = true W.seconds(0.3) W.faded = true W.seconds(4) end
W.still = true W.x, W.y, W.z = 0, 0, 4 if not ALONE then W.config({ saves = true }) end W.config({ enabled = true, early = false, all = false, free = false })
local TOWER, NONE = NOTES .. ";home=tower", NOTES
local EXTRA = if ALONE then " tower" else "" -- without the library the story's own stays on for the title, off the map, its lifts stopped

-- no home, and the Penthouse as home
for name, blob in { ["no home"] = NONE, ["the Penthouse as home"] = TOWER } do
    local before = if blob == NONE then nil else "tower"
    start(blob, true) check(name .. ": the motel at once", live() == "motel" .. EXTRA and note("home") == "motel" and W.seen[ID.tower] ~= true and W.ask == nil) check("... wakes there", sent().lives == "motel" or sent().starts == "motel")
    check("... asked once the word about it is read", asked() and hinted("The Starlet Motel is your home for now") == 1 and row_of("Penthouse") == nil) pick(1) W.seconds(60)
    check("... decide later: the motel, not asked again", W.ask == nil and note("home") == "motel" and live() == "motel" .. EXTRA)
    W.config({ canon = false }) W.seconds(2) check("... option off: as before", live() == "tower" and note("home") == before and not bar() and W.seen[ID.tower] == true) W.seconds(20) check("... said", hinted(if before then "Penthouse is your home again" else "Penthouse is open again") == 1)
    start(blob, true) asked() pick(row_of("Y Hotel")) check("... another picked: that", live() == "hotel" .. EXTRA and note("home") == "hotel") W.config({ canon = false }) W.seconds(2)
    check("... option off: " .. (if before then "the Penthouse again" else "their own choice stays"), note("home") == (before or "hotel") and not bar())
    start(blob, true) asked() pick(row_of("Motel")) W.config({ canon = false }) W.seconds(2) check("... the motel picked, option off", note("home") == (before or "motel") and not bar())
    -- the mod off, on, gone
    start(blob, true) W.config({ enabled = false }) W.seconds(3) check("... the mod off: the story's homes", live() == "tower" and W.seen[ID.tower] == true and W.tags[LIFT] == true) W.config({ enabled = true }) W.seconds(20) check("... on again: the motel", live() == "motel" .. EXTRA and note("barhome") == "motel")
    W.config({ enabled = false, canon = false }) W.seconds(3) W.config({ enabled = true }) W.seconds(20) check("... on again without the option: as before", live() == "tower" and note("home") == before and not bar())
    -- another savegame
    start(blob, true) local kept = W.blob start(NOTES .. ";home=bayside;open.bayside=1") check("... another savegame: nothing of it there", live() == "bayside" .. (if ALONE then " tower" else "") and not bar()) start(kept) check("... the first again, the option off by now: as before", live() == "tower" and note("home") == before and not bar())
end
-- the list does not open
start(TOWER, true) W.noask = true W.seconds(120) check("a list that does not open: the motel", W.ask == nil and live() == "motel" .. EXTRA and note("home") == "motel" and hinted("can't show its questions") == 1) W.noask = nil
W.home_action() check("... chosen from the menu later", asked()) pick(row_of("Bayside")) W.config({ canon = false }) W.seconds(2) check("... and the Penthouse back afterwards", note("home") == "tower")
-- it is refused
start(TOWER, true) asked() pick(1) W.seconds(15) W.hints = {} W.home_tower_action() W.seconds(2) check("the home's row refuses the Penthouse", hinted("The Penthouse is closed while") == 1 and note("home") == "motel") W.home_action() check("... and the list has none", asked() and row_of("Penthouse") == nil) pick(1)
-- every home open
start(TOWER) W.config({ all = true }) W.seconds(3) W.config({ canon = true }) W.seconds(3) check("every home open: all but the Penthouse", live() == "keylento motel bayside hotel" .. EXTRA) W.config({ canon = false }) W.seconds(3) check("... option off: all", live() == "keylento motel bayside hotel tower" and note("home") == "tower")

-- the lifts. On: the story's stop below the Penthouse
start(TOWER) W.x, W.y = -28, -930 W.seconds(3) check("open: no stop", W.tags[LIFT] == nil) W.config({ canon = true }) W.seconds(4) check("closed, the player in the lobby: the story's stop", W.tags[LIFT] == true and note("mark%.towerlift") == nil and note("mark%.towershut") == nil)
start(NOTES .. ";home=motel;open.motel=1;shut.tower=1", true) W.tags[LIFT] = nil W.seconds(3) check("a savegame without the stop, far away: not touched", W.tags[LIFT] == nil and note("mark%.towershut") == nil) W.x, W.y = -28, -930 W.seconds(3) check("... near: put there, and noted", W.tags[LIFT] == true and note("mark%.towershut") == "1")
local lost = W.blob W.config({ canon = false }) W.seconds(3) check("... option off: gone again", W.tags[LIFT] == nil and note("mark%.towershut") == nil and note("mark%.towerlift") == nil)
for _, way in { "mod off", "script gone", "another savegame", "going back" } do
    start(lost, true) W.x, W.y = -28, -930 W.seconds(3) local there = note("mark%.towershut") == "1" and W.tags[LIFT] == true
    if way == "mod off" then W.config({ enabled = false }) W.seconds(3) elseif way == "another savegame" then local blob = W.blob load(NOTES .. ";home=motel;open.motel=1;shut.tower=1") there = there and W.tags[LIFT] == true and note("mark%.towershut") == nil W.config({ canon = false }) load(blob) elseif way == "going back" then W.jumped = nil W.config({ home = "back" }) W.seconds(3) end
    if way ~= "script gone" then check("the stop we put there, " .. way .. ": gone again", there and W.tags[LIFT] == nil and note("mark%.towershut") == nil) end
    if way == "going back" then check("... before the title is asked", W.jumped ~= nil) W.flow = "idle" end
end
-- the player is in it
start(TOWER) W.x, W.y, W.z, W.inside = 4, -947, 189, 9 W.seconds(3) W.config({ canon = true }) W.seconds(5) check("in it as it shuts: home is the motel, lifts and estate stay", note("home") == "motel" and W.tags[LIFT] == nil and W.homes[ID.tower] == true)
W.z, W.inside = 130, 0 W.seconds(2) check("... in the lift: still", W.tags[LIFT] == nil) W.x, W.y, W.z = -28, -939, 4 W.seconds(3) check("... down: shut", W.tags[LIFT] == true and live() == "motel" .. EXTRA)
W.x, W.y, W.z, W.inside = 4, -947, 189, 9 W.seconds(3) check("found in the closed Penthouse: the lifts go", W.tags[LIFT] == nil) W.x, W.y, W.z, W.inside = -28, -939, 4, 0 W.seconds(3) check("... down: shut", W.tags[LIFT] == true)
W.x, W.y, W.z, W.inside = 4, -947, 195, 0 W.seconds(3) check("on its roof: they don't", W.tags[LIFT] == true)
off() start(lost, true) W.x, W.y = -28, -930 W.seconds(3) W.x, W.y, W.z, W.inside = 4, -947, 189, 9 W.seconds(3) local up = W.tags[LIFT] == nil W.x, W.y, W.z, W.inside = -28, -939, 4, 0 W.seconds(3) check("our own stop: opened for who is in it, then there again", up and W.tags[LIFT] == true and note("mark%.towershut") == "1") W.config({ canon = false }) W.seconds(3) check("... option off: gone", W.tags[LIFT] == nil)

-- the row for going back
local BACK, AGAIN = "Press the row again within 15 seconds to go back.", "your story was not changed"
local function jumped() local j = W.jumped ~= nil W.jumped = nil return j end
start(TOWER) jumped() W.back_action() W.seconds(3) check("going back, first press: the page, nothing else", hinted(BACK) == 1 and not jumped() and note("back") == "stay")
W.back_action() W.seconds(3) check("... second press: the same way as the list's answer", jumped() and note("back") == "going") W.flow = "idle"
start(TOWER) W.back_action() W.seconds(0.3) W.back_action() W.seconds(3) check("twice in one go: not yet", not jumped()) W.seconds(20) W.back_action() W.seconds(3) check("after 20 s: the page again", not jumped() and hinted(BACK) == 2)
start(NOTES .. ";home=motel;open.motel=1") W.bank = 100000 W.home_keylento_action() W.seconds(3) W.back_action() W.seconds(3) check("another row pressed before it does not count: the page first", not jumped() and note("back") == "stay")
start(TOWER) W.home_action() W.seconds(3) W.back_action() W.seconds(2) pick(1) W.seconds(12) check("a question is open: refused", hinted(AGAIN) == 1 and not jumped())
start(TOWER) W.mission = true W.back_action() W.seconds(3) W.mission = false check("in a mission: refused", hinted("Not during a mission") == 1) W.seconds(5) check("... nor later", not jumped() and hinted(BACK) == 0)
start(TOWER) W.back_action() gen += 1 W.gen, W.blob = gen, NOTES .. ";home=tower" W.seconds(3) check("another savegame: refused", hinted(AGAIN) == 1 and not jumped())
start(TOWER) W.config({ enabled = false }) W.seconds(12) W.hints = {} W.back_action() W.seconds(12) check("the mod is off: refused", hinted("when the mod is activated") == 1 and not jumped())
start(string.gsub(TOWER, "back=stay", "back=done")) W.back_action() W.seconds(12) check("there already: refused", hinted("already") == 1 and not jumped())

-- the script goes, last
start(lost, true) W.x, W.y = -28, -930 W.seconds(3) W.unload("removed") check("taken out: the stop is gone, the story's homes", W.tags[LIFT] == nil and live() == "tower" and note("mark%.towershut") == nil)
check("no unknown calls", next(W.unknown) == nil) print(if bad == 0 then "ALL OK" else bad .. " WRONG")
