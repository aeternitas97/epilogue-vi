-- SPOILERS. "True Canon Endings" in scripts/epilogue_vi.luau. luau-check world.luau SCRIPT cases-canon.luau
local W, bad = World, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local ID = { keylento = 0x4FDF20E8, motel = 0x25DAB739, bayside = 0x33D5374F, hotel = 0x23901020, tower = 0xE8E19F36 }
local LUCIA, JASON = 0xD058819F, 0x072B3FF4
local function live() local s = {} for _, key in { "keylento", "motel", "bayside", "hotel", "tower" } do if W.homes[ID[key]] then table.insert(s, key) end end return table.concat(s, " ") end
local function sent() return W.sent["epilogue_vi:partner"] end
local function note(key) return string.match(";" .. (W.blob or "") .. ";", ";" .. key .. "=(%w+);") end
local gen, NOTES = 500, "v1;on=1;asked=1;over=1;rebuilt=1;back=stay;held.last=321"
local function start(blob, homes, who)
    gen += 1 W.gen, W.blob, W.ask, W.sent, W.off, W.hints, W.homes, W.who = gen, blob, nil, {}, {}, {}, {}, who
    for _, key in homes do W.homes[ID[key]] = true end W.mission, W.switching = false, false
    W.faded = false W.seconds(0.3) W.faded = true for i = 1, 5 do W.x += 2 W.seconds(1) end
end
local function pick(n) W.seconds(2) local a = W.ask W.ask = nil a.on_select(n) W.seconds(0.2) end
local function choose(n) W.ending_action() W.seconds(1.2) pick(2) pick(n) W.seconds(3) end
local function hinted(words) local n = 0 for _, h in W.hints do if string.find(h, words, 1, true) then n += 1 end end return n end
-- Since 1 January 2027 (the owner's decision: "motel then ask") whoever has no other home than the Penthouse is at the motel at once and is asked then, once the
-- hints have been read. Before, the Penthouse stayed open until another home was picked: the lines below expect the motel where they had "tower".
local function asked() for _ = 1, 60 do if W.ask then return true end W.x += 2 W.seconds(1) end return false end
W.x, W.y, W.z = 0, 0, 4 W.config({ saves = true }) W.config({ enabled = true, early = false, all = false, free = false })

-- 1. nothing without the switch, and nothing before the story is over
start(NOTES .. ";home=tower;fate=b", { "tower" }, LUCIA) check("off: noted, but nothing is done", live() == "tower" and sent().canon == nil and sent().on == true and note("fate") == "b" and note("washome") == nil and next(W.off) == nil)
W.config({ early = true }) start("v1;on=1;asked=1;over=0;rebuilt=1;home=tower;held.last=321;held.vcia=321", { "tower" }, LUCIA)
W.config({ canon = true }) W.seconds(3) check("story not over: no word of it", #W.hints == 0)
W.ending_action() W.seconds(1.5) check("... pressed: no list, only a hint", W.ask == nil and hinted("once your story is over") == 1)
W.config({ canon = false, early = false })

-- 2. the warning
start(NOTES .. ";home=tower", { "tower" }, LUCIA) W.config({ canon = true }) asked() pick(1) W.seconds(130) check("switched on: one hint, the list does not open by itself", hinted("Set your ending") == 1 and W.ask == nil and live() == "motel")
W.config({ canon = false }) W.ending_action() W.seconds(1.2)
check("the warning first, and first in it: back", W.ask ~= nil and string.find(W.ask.body, "SPOILERS", 1, true) ~= nil and W.ask.options[1] == "Back" and #W.ask.options == 2)
W.ask.on_select(2) W.seconds(0.2) check("an answer in the first second counts as none", string.find(W.ask.body, "SPOILERS", 1, true) ~= nil)
pick(1) check("back: nothing changed", W.ask == nil and note("fate") == nil) W.ending_action() W.seconds(1.2) W.seconds(2) local a = W.ask W.ask = nil a.on_cancel() W.seconds(1) check("closed: nothing changed", W.ask == nil and note("fate") == nil)
W.ending_action() W.seconds(1.2) pick(2) check("the list: not now first", W.ask.options[1] == "Not now" and #W.ask.options == 5) pick(1) check("not now: nothing changed", note("fate") == nil and live() == "tower")

-- 3. each answer
for n, letter in { [2] = "a", [5] = "d" } do
    start(NOTES .. ";home=tower", { "tower" }, JASON) choose(n) check("answer " .. letter .. ": both are there, and the motel for the Penthouse", note("fate") == letter and live() == "motel" and sent().canon == nil and sent().on == true and sent().starts == "motel" and note("washome") == nil and note("barhome") == "motel") W.config({ canon = false }) W.seconds(2) check("... off: as before", live() == "tower" and note("home") == "tower" and sent().starts == "tower")
end
start(NOTES .. ";home=tower", { "tower" }, LUCIA) W.x, W.y, W.z = 4, -950, 189 W.seconds(2) check("at the Penthouse: the talk there is left as it is", sent().talks == "" and sent().place == "") W.x, W.y, W.z = 0, 0, 4 choose(3)
check("answer b: the motel", live() == "motel" and note("home") == "motel" and note("washome") == "tower")
check("... who is told", sent().canon == "lucia" and sent().on == false and sent().talks == "" and sent().place == "" and sent().starts == "")
check("... the savegame keeps the story's home", W.sent["epilogue_vi:saves"].on == "tower" and W.sent["epilogue_vi:saves"].off == "motel")
check("... the button of the wheel is off", (W.off[0xF72F6DE8] or 0) > 5 and (W.off[0x970EED9E] or 0) > 5)
-- 6. missions and switches
W.mission = true W.seconds(1.2) check("a mission: rests", sent().canon == nil) W.off = {} W.seconds(1) check("... the wheel, too", W.off[0xF72F6DE8] == nil and W.off[0x970EED9E] == nil) W.mission = false W.seconds(2) check("... and back", sent().canon == "lucia")
W.switching = true W.seconds(1.2) check("a switch: rests", sent().canon == nil) W.switching = false W.seconds(1.2)
-- 5. the other one is played
W.who = JASON W.hints = {} W.seconds(1.2) check("the other one is played: rests, and the switch starts at home", sent().canon == nil and sent().starts == "motel" and sent().on == true) W.off = {} W.seconds(100) check("... one hint in two minutes", hinted("Switch to") == 1 and next(W.off) == nil) W.seconds(40) check("... then the next", hinted("Switch to") == 2)
W.who = LUCIA W.seconds(1.2) check("... switched: it counts", sent().canon == "lucia")
-- 7. off, on, changed
W.config({ canon = false }) W.seconds(0.2) W.seconds(1.2) check("switched off: the home before, all as before", live() == "tower" and note("washome") == nil and note("fate") == "b" and sent().canon == nil and sent().on == true and sent().starts == "tower")
W.config({ canon = true }) W.seconds(2.2) check("on again: not asked again", live() == "motel" and sent().canon == "lucia" and W.ask == nil)
choose(4) check("changed: Key Lento, and the first home is still noted", live() == "keylento" and note("fate") == "c" and note("washome") == "motel" and note("barhome") == "motel" and sent().canon == nil) W.who = JASON W.seconds(2) check("... for him", sent().canon == "jason" and sent().on == false)
choose(2) check("changed to a: the home before, not the Penthouse", live() == "motel" and note("washome") == nil and sent().canon == nil and W.ask == nil) W.config({ canon = false }) W.seconds(2) check("... off: the first home of all", live() == "tower" and note("barhome") == nil)
choose(3) W.config({ home = "bayside" }) W.seconds(3) check("the player picks another home: it stays", live() == "bayside" and note("washome") == "kept") W.config({ canon = false }) W.seconds(2) check("... also when it is switched off", live() == "bayside" and note("washome") == nil) W.config({ canon = true }) W.seconds(2)
start(NOTES .. ";fate=b", { "tower" }, LUCIA) W.seconds(2) check("no home before", live() == "motel" and note("washome") == "none") W.config({ canon = false }) W.seconds(2) check("... none after", live() == "tower" and note("home") == nil and note("washome") == nil) W.config({ canon = true })
start(NOTES .. ";home=motel;open.motel=1;fate=b", { "tower" }, LUCIA) W.seconds(2) check("there already", live() == "motel" and note("washome") == "motel") W.config({ canon = false }) W.seconds(2) check("... and still", live() == "motel" and note("washome") == nil) W.config({ canon = true })
W.config({ canon = false }) start(NOTES .. ";home=tower", { "tower" }, LUCIA) choose(3) W.config({ enabled = false }) W.seconds(2) check("the epilogue off: the story's homes, the home before is noted", live() == "tower" and note("home") == "tower" and note("washome") == nil and note("fate") == "b" and sent().canon == nil)
W.seconds(40) W.hints = {} W.ending_action() W.seconds(1.2) check("... pressed meanwhile: no list", W.ask == nil and #W.hints == 1) W.config({ enabled = true }) W.seconds(20) check("... on again: it counts again", live() == "motel" and note("washome") == "tower" and sent().canon == "lucia")
-- a load, another savegame, a new story
local blob = W.blob start(blob, { "tower" }, LUCIA) check("loaded: at once", sent().canon == "lucia" and live() == "motel" and W.ask == nil) start(NOTES .. ";home=tower", { "tower" }, LUCIA) check("another savegame: nothing but the motel", sent().canon == nil and live() == "motel" and note("washome") == nil)
start(blob, { "tower" }, LUCIA) W.config({ canon = false }) start(blob, { "tower" }, LUCIA) W.seconds(1) check("loaded with the switch off: the home before", live() == "tower" and note("washome") == nil) W.config({ canon = true })
start(blob, { "tower" }, LUCIA) W.new = true W.seconds(1.2) check("a new story: nothing", sent().canon == nil) W.new = nil
start(string.gsub(blob, "back=stay", "back=going"), { "tower" }, LUCIA) check("on the way back: rests", sent().canon == nil)
-- 9. Key Lento not rebuilt
local RUIN = string.gsub(NOTES, "rebuilt=1", "rebuilt=0") W.bank = 100000
W.config({ canon = false }) start(RUIN .. ";home=tower", { "tower" }, JASON) choose(4) check("a ruin: asked, nothing paid yet", W.ask ~= nil and string.find(W.ask.body, "$75,000", 1, true) ~= nil and W.bank == 100000 and live() == "motel" and sent().canon == "jason")
pick(1) check("... no: asked for another home instead", asked() and string.find(W.ask.body, "Penthouse", 1, true) ~= nil) pick(1) W.seconds(5) check("... later: the motel stays, not asked again", live() == "motel" and W.ask == nil and W.bank == 100000 and note("washome") == "kept") W.config({ canon = false }) W.seconds(2) check("... and off", live() == "tower") W.config({ canon = true }) W.seconds(2)
check("... on again: asked again", W.ask ~= nil) pick(2) W.seconds(2) check("... yes: paid once", W.bank == 25000 and live() == "keylento" and note("washome") == "motel") W.seconds(30) W.hints = {} W.config({ canon = false }) W.seconds(2) check("... off: past the motel to the Penthouse, said once", live() == "tower" and note("home") == "tower" and note("barhome") == nil and note("washome") == nil) W.seconds(20) check("... said once", hinted("Motel is") == 0 and hinted("is your home again") == 1) W.config({ canon = true }) W.seconds(2) check("... never twice", W.bank == 25000 and live() == "keylento")
W.config({ canon = false }) start(RUIN .. ";home=tower", { "tower" }, JASON) W.config({ free = true }) choose(4) check("a free rebuild: not asked", W.ask == nil and live() == "keylento" and W.bank == 25000) W.config({ free = false })
W.config({ canon = false }) start(RUIN .. ";home=tower", { "tower" }, JASON) choose(4) pick(2) check("too little money: the motel stays, and another is asked for", asked() and live() == "motel" and W.bank == 25000 and note("washome") == "kept")
-- every home open
W.config({ canon = false }) W.config({ all = true }) start(NOTES .. ";home=tower", { "tower" }, LUCIA) choose(3) check("every home open: all but the Penthouse", live() == "keylento motel bayside hotel" and note("home") == "motel") W.config({ canon = false }) W.seconds(2) check("... and back", note("home") == "tower" and live() == "keylento motel bayside hotel tower") W.config({ all = false }) W.seconds(2)
-- the script goes
start(NOTES .. ";home=tower", { "tower" }, LUCIA) choose(3) W.unload("reload") check("loaded anew: nothing is taken back, the library rests", live() == "motel" and sent().canon == nil and note("washome") == "tower")
start(NOTES .. ";home=tower;fate=b", { "tower" }, LUCIA) W.unload("removed") check("taken out: the story's homes", live() == "tower" and note("washome") == nil and sent().canon == nil)
-- 10. the Penthouse
local SHUT = "The Penthouse is closed while True Canon Endings is on."
local STAND = " The Starlet Motel is your home for now, and you can pick another one."
local function listed(name) for _, o in (W.ask or { options = {} }).options do if string.find(o, name, 1, true) then return true end end return false end
W.x, W.y, W.z = 0, 0, 4 W.config({ canon = false, all = false, free = false })
for _, letter in { "", ";fate=a", ";fate=d" } do
    W.config({ canon = false }) start(NOTES .. ";home=tower" .. letter, { "tower" }, LUCIA) W.config({ canon = true }) W.seconds(3)
    check("living there" .. letter .. ": the motel at once", live() == "motel" and note("home") == "motel" and W.seen[ID.tower] ~= true and W.ask == nil and W.sent["epilogue_vi:saves"].on == "tower" and sent().starts == "motel")
    check("... then asked, without the Penthouse", asked() and hinted(SHUT .. STAND) == 1 and string.find(W.ask.body, SHUT, 1, true) ~= nil and #W.ask.options == 5 and not listed("Penthouse"))
    local open = W.blob pick(1) W.seconds(30) check("... decide later: asked once, the motel stays", W.ask == nil and live() == "motel" and note("home") == "motel" and note("barhome") == "motel") local blob = W.blob
    start(blob, { "tower" }, LUCIA) W.seconds(20) check("... nor after a load", W.ask == nil and live() == "motel")
    start(open, { "tower" }, LUCIA) check("... loaded before the answer: asked there", asked() and live() == "motel") W.hints = {} pick(3) W.seconds(1)
    check("... the motel picked: closed", live() == "motel" and note("home") == "motel" and note("barhome") == "motel" and W.sent["epilogue_vi:saves"].on == "tower") W.seconds(20) check("... not said again", hinted(SHUT) == 0)
    blob = W.blob start(blob, { "tower" }, LUCIA) W.seconds(20) check("... loaded: closed, not asked, not said again", live() == "motel" and W.ask == nil and hinted(SHUT) == 0)
    W.ask = nil W.home_action() W.seconds(1.2) check("... the list of homes: without it", W.ask ~= nil and not listed("Penthouse")) pick(1)
    W.hints = {} W.config({ home = "tower" }) W.seconds(2) check("... wished by a page: a hint, no home", live() == "motel" and hinted(SHUT) == 1 and note("home") == "motel")
    W.config({ canon = false }) W.seconds(2) check("... off: theirs again", live() == "tower" and note("home") == "tower" and note("barhome") == nil and W.sent["epilogue_vi:saves"].on == "")
end
W.config({ canon = false }) start(NOTES .. ";home=tower", { "tower" }, LUCIA) W.config({ canon = true }) asked() pick(3) W.config({ home = "bayside" }) W.seconds(2) W.config({ canon = false }) W.seconds(2) check("another home picked since: it stays", live() == "bayside" and note("barhome") == nil)
start(NOTES .. ";home=motel;open.motel=1;shut.tower=1", { "tower" }, LUCIA) W.config({ canon = true }) W.seconds(20) check("living elsewhere: not asked", W.ask == nil and live() == "motel") W.config({ canon = false }) W.seconds(2) check("... off: as before", live() == "motel")
-- the player is up there
start(NOTES .. ";home=tower", { "tower" }, LUCIA) W.x, W.y, W.z = 4, -950, 189 W.config({ canon = true }) W.seconds(10) check("in it: not closed yet", live() == "motel tower" and note("home") == "motel")
W.x, W.y, W.z = -28.6, -939.3, 4 W.seconds(2) check("... down in the lobby: closed", live() == "motel")
W.config({ canon = false }) W.seconds(2)
-- every home open
W.config({ all = true }) start(NOTES .. ";home=motel;open.motel=1;shut.tower=1", { "tower" }, LUCIA) W.seconds(3) check("every home open, off: with it", live() == "keylento motel bayside hotel tower") W.seconds(30) W.hints = {} W.config({ canon = true }) W.seconds(30) check("... on: without it, said once", live() == "keylento motel bayside hotel" and hinted(SHUT) == 1)
local all = W.blob start(all, { "tower" }, LUCIA) check("... after a load too", live() == "keylento motel bayside hotel") W.config({ canon = false }) W.seconds(2) check("... off: open again", live() == "keylento motel bayside hotel tower") W.config({ all = false }) W.seconds(2)
-- lifts, doors and the map
local TAG = 0x0A70CF08
W.config({ all = false, canon = false }) start(NOTES .. ";home=tower", { "tower" }, LUCIA) W.tags[TAG] = true W.x, W.y, W.z = 0, -930, 4 W.seconds(3) check("open: the lifts go up, on the map", W.tags[TAG] == nil and W.seen[ID.tower] == true)
W.x, W.y, W.z = 4, -950, 189 W.config({ canon = true }) W.seconds(8) check("closed while the player is up there: the lifts stay", W.tags[TAG] == nil) W.x, W.y, W.z = -28, -939, 4 W.seconds(3) check("... down again: the story's, off the map", W.tags[TAG] == true and W.seen[ID.tower] ~= true)
W.config({ canon = false }) W.seconds(3) check("... off: they go up again", W.tags[TAG] == nil and live() == "tower") W.x, W.y, W.z = 0, 0, 4 W.tags[TAG] = nil W.seconds(2)
-- the epilogue off, the mod gone
start(NOTES .. ";home=tower;fate=a", { "tower" }, LUCIA) W.config({ canon = true }) asked() pick(3) W.config({ enabled = false }) W.seconds(2) check("the epilogue off: open", live() == "tower") W.config({ enabled = true }) W.seconds(20) check("... on again: closed, not asked", live() == "motel" and W.ask == nil and note("barhome") == "motel")
W.config({ canon = false }) W.seconds(2) check("... and theirs in the end", live() == "tower")
start(NOTES .. ";home=tower;fate=a", { "tower" }, LUCIA) W.config({ canon = true }) asked() pick(3) W.unload("removed") check("taken out: open", live() == "tower")
-- before the end of the story, and back before it
W.config({ canon = true, early = true }) start("v1;on=1;asked=1;over=0;rebuilt=1;home=tower;held.last=321;held.vcia=321", { "tower" }, LUCIA) W.seconds(20) check("story not over: nothing, no word", live() == "tower" and W.ask == nil and #W.hints == 0) W.config({ early = false })
start(string.gsub(NOTES, "back=stay", "back=done") .. ";home=tower", { "tower" }, LUCIA) W.seconds(20) check("gone back before the ending: open", live() == "tower" and hinted("Penthouse") == 0)
-- One hint at a time: two at once open the title's page twice, and the pause menu is dead then.
do
    local most, said = 0, 0
    local function watch(n)
        for _ = 1, n do
            local before = #W.hints W.seconds(0.5) most = math.max(most, #W.hints - before) said += #W.hints - before
            if W.ask then pick(2) end
        end
    end
    for _, who in { LUCIA, JASON } do
        for _, fate in { "a", "b", "c", "d" } do
            for _, home in { "tower", "motel" } do
                W.config({ canon = false }) start(NOTES .. ";home=" .. home .. ";fate=" .. fate, { home }, who) watch(4)
                W.config({ canon = true }) watch(60) W.config({ canon = false }) watch(60)
            end
        end
    end
    check("hints: " .. said .. " said, at most " .. most .. " at once", most == 1)
end
-- 8. the wheel is shut only while somebody is gone
local function wheel() W.seconds(1.2) W.off = {} W.seconds(2) local a, b = W.off[0xF72F6DE8] or 0, W.off[0x970EED9E] or 0 return if a >= 20 and b >= 20 then "shut" elseif a == 0 and b == 0 then "title" else "half" end
do
    local function is(what, wanted) local w = wheel() check("the wheel, " .. what .. ": " .. w, w == wanted) end
    W.config({ enabled = true, early = false, all = false, free = false, canon = true })
    start(NOTES .. ";home=motel;open.motel=1;shut.tower=1;fate=b", { "tower" }, LUCIA) is("she is played", "shut")
    W.mission = true is("a mission", "title") W.mission = false is("the mission over", "shut")
    W.switching = true is("a switch under way", "title") W.switching = false is("over", "shut")
    W.who = JASON is("the one who is gone is played", "title") W.who = LUCIA is("switched", "shut")
    W.config({ canon = false }) is("option off", "title") W.config({ canon = true }) is("on again", "shut")
    W.config({ enabled = false }) is("epilogue off", "title") W.config({ enabled = true }) W.seconds(20) is("on again, too", "shut")
    start(NOTES .. ";home=motel;open.motel=1;shut.tower=1", { "tower" }, LUCIA) is("another savegame, no answer in it", "title")
    start(NOTES .. ";home=motel;open.motel=1;shut.tower=1;fate=a", { "tower" }, LUCIA) is("another, both there", "title")
    start(NOTES .. ";home=keylento;open.keylento=1;shut.tower=1;fate=c", { "tower" }, LUCIA) is("another, she is gone and played", "title")
    start(NOTES .. ";home=keylento;open.keylento=1;shut.tower=1;fate=c", { "tower" }, JASON) is("another, he is left", "shut")
    start("v1;on=0;asked=0;over=0", { "tower" }, JASON) is("another, the story not over", "title")
end
-- 9. the other one is here when it begins to count
do
    W.parks = true
    local function both(holder, x) W.took, W.parked, W.together, W.scene, W.car, W.black, W.group, W.returned, W.froze = 0, 0, holder == 0xF, false, false, false, nil, 0, 0 W.looking = true W.them = { x = W.x + (x or 3), y = W.y, z = W.z, seen = true, holder = holder } end
    local function gone() return W.them.x == 4000 and not W.visible() and not W.them.hid and W.them.holder == 254 end
    local function begin(holder, x, wait) W.config({ canon = false }) start(NOTES .. ";home=motel;open.motel=1;shut.tower=1;fate=b", { "tower" }, LUCIA) W.still = true W.seconds(1.2) both(holder, x) W.config({ canon = true }) W.seconds(wait or 5) end
    local function taken() for i = 1, 50 do if W.took == 1 then break end W.seconds(0.1) end end
    local function claimed() return W.them.holder == 1 or W.them.holder == 9 end -- at either of the two the script asks at
    begin(0xF) check("together, in sight: stays", W.them.seen and W.took == 0) W.looking = false W.seconds(1.1) check("... one look away: stays", W.them.seen) W.seconds(3) check("... out of sight: gone at once", W.them.x == 4000) W.seconds(5) check("... let go of, and put away by the title", gone() and W.took == 1 and W.parked == 2 and W.together == false) W.seconds(60) check("... and nothing more", W.parked == 2)
    W.config({ canon = false }) W.seconds(3) check("... off: no claim of ours, no second move", W.them.holder == 254 and W.parked == 2 and W.froze == 0)
    W.seconds(4) check("... then the title brings them back, as a companion", W.returned == 1 and W.visible() and W.group == true and W.them.holder == 0xF and W.parked == 2)
    W.looking = false W.config({ canon = true }) W.seconds(25) check("... on again: split up and gone once more", gone() and W.took == 2 and W.together == false)
    begin(0x12, 40) W.seconds(5) check("held by the home, over 30 m: goes in sight, too", gone() and W.took == 1)
    begin(254) W.looking = false W.seconds(4) W.seconds(5) check("held by nobody: goes, nobody is taken", gone() and W.took == 0 and W.parked == 1)
    for _, how in { 0, 3, 9 } do begin(how) W.looking = false W.inside = 5 W.seconds(20) W.inside = nil check("a mission has them (" .. how .. "): left alone", W.them.seen and W.took == 0 and W.parked == 0 and W.them.holder == how) W.them.holder = 254 W.seconds(3) W.seconds(5) check("... let go of: goes", gone()) end
    begin(0xF) W.mission = true W.looking = false W.seconds(20) check("a mission runs: nothing", W.them.seen and W.parked == 0) W.mission = false W.seconds(5) W.seconds(5) check("... over: goes", gone())
    begin(0xF) W.inside = 5 W.seconds(3) W.seconds(5) check("into a house: goes, in sight", gone()) W.inside = nil
    begin(0xF) W.black = true W.seconds(2.2) W.seconds(5) check("asleep, all black: goes", gone()) W.black = false
    begin(0xF) W.car, W.them.car, W.looking = true, true, false W.seconds(60) check("beside the player in the car: stays", W.them.seen and W.parked == 0) W.car = false W.looking = true W.seconds(3) W.seconds(5) check("... got out: goes, out of the car", gone() and not W.them.car)
    begin(0xF) W.scene = true W.looking = false W.seconds(20) check("a scene plays: stays", W.them.seen and W.parked == 0) W.scene = false W.seconds(3) W.seconds(5) check("... over: goes", gone())
    begin(0xF) W.looking = false W.seconds(1) for i = 1, 20 do W.seconds(12) if not W.them.seen then W.them = { x = W.x + 3, y = W.y, z = W.z, seen = true, holder = 0x12 } end end check("brought back each time: five times, then left (" .. W.took .. ")", W.took == 5 and W.them.seen)
    W.config({ canon = false }) W.seconds(2) W.config({ canon = true }) W.seconds(5) W.seconds(5) check("... switched on anew: goes again", gone())
    begin(0xF) W.looking = false W.seconds(3) W.them.z = 2300 W.seconds(1.2) check("falls up there: put back up, not frozen by us", W.froze == 0 and W.them.z == 2500) W.config({ canon = false }) W.seconds(1.2) check("... off: not frozen by us", W.froze == 0)
    begin(0xF) W.looking = false for i = 1, 50 do W.seconds(0.1) if W.took == 1 then break end end W.config({ canon = false }) W.seconds(1.2) check("off in the same second: let go of", W.them.holder == 254)
    begin(0xF) W.looking = false for i = 1, 50 do W.seconds(0.1) if W.took == 1 then break end end W.unload("reload") check("the script ends in the same second: let go of", W.them.holder == 254)
    W.config({ canon = false }) both(0xF) W.looking = false W.seconds(60) check("option off: never touched", W.them.seen and W.took == 0 and W.parked == 0)
    W.config({ canon = false }) start(NOTES .. ";home=motel;open.motel=1;fate=a", { "tower" }, LUCIA) both(0xF) W.config({ canon = true }) W.looking = false W.seconds(30) check("both there: never touched", W.them.seen and W.parked == 0)
    -- Every way out, at three moments: put away; taken this very second; held up there. Then the title brings them back.
    local ways = {
        { "option off", function() W.config({ canon = false }) end },
        { "epilogue off", function() W.config({ enabled = false }) end, function() W.config({ enabled = true }) end },
        { "a mission", function() W.mission = true end, function() W.mission = false end },
        { "a switch", function() W.switching = true end, function() W.switching = false end },
        { "the player is them", function() W.who = JASON end, function() W.who = LUCIA end },
        { "another savegame", function() start(NOTES .. ";home=motel;open.motel=1;shut.tower=1;fate=a", { "tower" }, LUCIA) end },
        { "the epilogue not begun there", function() start("v1;on=0;asked=0;over=0", { "tower" }, LUCIA) end },
        { "going back to the story", function() W.config({ home = "back" }) end, function() W.config({ home = "none" }) end },
        { "the script ends", function() W.unload("reload") end, function() W.config({ canon = false }) W.seconds(2) end },
        { "the script is taken away", function() W.unload("removed") end },
    }
    for _, from in { 0xF, 0x12 } do for _, way in ways do for _, moment in { "put away", "just taken", "falling" } do
        local name = (if from == 0xF then "together, " else "held by the home, ") .. way[1] .. ", " .. moment .. ": "
        if from == 0xF then begin(0xF) else begin(0x12, 40, 0) end W.looking = false
        if moment == "just taken" then taken() check(name .. "claimed at " .. W.them.holder, W.them.holder == (if from == 0xF then 1 else 9))
        elseif moment == "put away" then W.seconds(12)
        else W.seconds(3) W.them.z = 2300 W.them.seen = true W.seconds(1.2) end
        way[2]() if string.find(way[1], "script") == nil then W.seconds(1.2) end
        check(name .. "nothing of ours is left on them", not claimed() and not W.them.hid and W.froze == 0)
        W.looking = true if way[3] then way[3]() end W.mission, W.switching = false, false W.config({ canon = false, enabled = true }) W.seconds(1.2)
    end end end
    -- Fetched back: where they are counts, not whether they can be seen.
    begin(0xF) W.car, W.them.car, W.looking = true, true, false W.seconds(20) W.car = false W.looking = true W.seconds(3) check("out of the car: gone", W.them.x == 4000 and W.took == 1)
    W.them = { x = W.x + 3, y = W.y, z = W.z, seen = false, hid = W.them.hid, holder = 0xF } W.seconds(16) check("... fetched back, still hidden: goes again", gone() and W.took == 2)
    W.them = { x = W.x + 3, y = W.y, z = W.z, seen = true, hid = W.them.hid, holder = 0xF } W.looking = false W.seconds(20) check("... fetched back and shown: goes again", gone() and W.took == 3)
    W.looking = true W.seconds(3) W.them.x, W.them.y, W.them.z, W.them.holder, W.them.seen, W.them.frozen = W.x + 3, W.y, W.z, 0xF, true, nil W.seconds(1.2) check("... beside the player: not frozen", W.froze == 0)
    -- A companion: on foot, in the same car, after getting out; with the library (the title's own claim is refused) and without.
    local function pair(refused, slow) begin(0xF) W.group, W.together, W.slow, W.refused, W.fetched, W.pulled, W.splits, W.byhand = true, true, slow, refused, 0, 0, 0, 0 end
    for _, refused in { true, false } do for _, slow in { 0, 0.5, 2.5, 4 } do
        local name = "a companion" .. (if refused then ", library" else "") .. ", split after " .. slow .. " s: "
        pair(refused, slow) W.looking = false W.seconds(25)
        check(name .. "on foot: goes once", gone() and W.took == 1 and W.splits == 1) check(name .. "... never moved while a companion, not fetched", W.pulled == 0 and W.fetched == 0) check(name .. "... together ended by the title, not by us", W.together == false and W.byhand == 0)
        pair(refused, slow) W.car, W.them.car, W.looking = true, true, false W.them.x, W.them.y = W.x + 1, W.y W.seconds(20) check(name .. "in the same car: left alone", W.took == 0 and W.group == true)
        W.car, W.them.car = false, false W.looking = true W.seconds(20) check(name .. "after getting out: goes once", gone() and W.took == 1 and W.pulled == 0)
        W.seconds(420) check(name .. "... and stays away for 7 minutes, nobody holds them", gone() and W.took == 1 and W.them.holder == 254)
        W.config({ canon = false }) W.seconds(1.2) check(name .. "... option off: no claim of ours, no second move", W.them.holder == 254 and not W.them.hid and W.froze == 0 and W.parked == 2)
        W.seconds(5) check(name .. "... back as a companion, by the title", W.returned == 1 and W.group == true and W.visible()) W.looking = false W.config({ canon = true }) W.seconds(25) check(name .. "... option on again: split up once more", gone() and W.took == 2 and W.splits == 2 and W.byhand == 0)
    end end
    -- Already stuck: in the group, held by nobody (what Part 13 left behind).
    pair(true, 0) W.them.holder, W.looking = 254, false W.seconds(25) check("a companion held by nobody: split up as well", gone() and W.took == 1 and W.pulled == 0)
    -- Every way out while the title has not split them yet, and just after.
    for _, way in ways do for _, slow in { 1e9, 0 } do
        pair(true, slow) W.looking = false for i = 1, 50 do W.seconds(0.1) if W.took == 1 then break end end
        check(way[1] .. ", companion: asked for at 1", W.them.holder == 1)
        way[2]() if string.find(way[1], "script") == nil then W.seconds(1.2) end
        check(way[1] .. ", companion" .. (if slow == 0 then " split" else "") .. ": nothing of ours is left", not claimed() and not W.them.hid and W.froze == 0 and W.byhand == 0)
        W.group, W.together = nil, nil W.looking = true if way[3] then way[3]() end W.mission, W.switching = false, false W.config({ canon = false, enabled = true }) W.seconds(1.2)
    end end
    -- A mission takes them while we have them: not moved any more, not let go of for it.
    for _, slow in { 1e9, 0 } do pair(true, slow) W.looking = false for i = 1, 50 do W.seconds(0.1) if W.took == 1 then break end end if slow == 0 then W.seconds(1) end
        local before = W.parked W.them.holder = 0 W.group, W.together = nil, nil W.them.x, W.them.y = W.x + 2, W.y W.seconds(20) check("taken by a mission meanwhile: left alone", W.them.holder == 0 and W.parked == before and W.them.x == W.x + 2) end
    -- The title's script does not answer: not moved, five times, then left.
    pair(true, 0) W.deaf, W.looking = true, false W.seconds(4) check("no answer: held, not moved", W.them.holder == 1 and W.parked == 0) W.seconds(5) check("... let go of after 5 s", W.them.holder == 254)
    W.seconds(120) check("... five times, then left with the player, never moved", W.took == 5 and W.parked == 0 and W.them.holder == 254 and W.visible())
    W.deaf, W.refused, W.together = nil, nil, nil
    W.group, W.slow = nil, nil
    W.config({ canon = false })
    W.parks = nil W.still, W.looking, W.together = nil, nil, nil W.them = { x = 4000, y = 4000, z = 2500, seen = false, holder = 254 }
end
W.config({ canon = false }) W.seconds(2)
check("no unknown calls", next(W.unknown) == nil)
print(if bad == 0 then "ALL OK" else bad .. " WRONG")

