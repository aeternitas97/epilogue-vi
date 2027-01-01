-- What a savegame is to hold: the homes as the story has them. LIB = true: with the library; nil: the script alone, SAVELIST = true: where the list of saves is found.
-- luau-check PREFIX(LIB = true) world.luau SCRIPT cases-saves.luau
local W, bad = World, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local ID = { keylento = 0x4FDF20E8, motel = 0x25DAB739, bayside = 0x33D5374F, hotel = 0x23901020, tower = 0xE8E19F36 }
local function live() local s = {} for _, key in { "keylento", "motel", "bayside", "hotel", "tower" } do if W.homes[ID[key]] then table.insert(s, key) end end return table.concat(s, " ") end
local function sorted(words) local s = string.split(words, " ") table.sort(s) return table.concat(s, " ") end
local function told() local m = W.sent["epilogue_vi:saves"] return if m then sorted(m.on) .. " / " .. sorted(m.off) else "nothing" end
-- What would be written now: what is open, put right by what the library was told.
local function written()
    if not LIB then return live() end
    local m, s = W.sent["epilogue_vi:saves"], {}
    for _, key in { "keylento", "motel", "bayside", "hotel", "tower" } do
        if string.find(m.on, key, 1, true) or W.homes[ID[key]] and not string.find(m.off, key, 1, true) then table.insert(s, key) end
    end
    return table.concat(s, " ")
end
local gen = 100
local function load(blob, homes, dark) -- a savegame is read: first the dark, then the picture
    gen += 1 W.faded, W.ask, W.sent = false, nil, {} W.homes = {} for _, key in homes do W.homes[ID[key]] = true end
    W.gen, W.blob = gen, blob W.seconds(dark or 0.3)
end
local function picture(n) W.faded = true W.seconds(n or 3) end
local NOTES = "v1;on=1;asked=1;over=1;rebuilt=1;back=stay;held.last=321"
W.x, W.y, W.z = 0, 0, 4
W.config({ enabled = true, all = false, early = false })
W.seconds(1)

if LIB then
    W.config({ saves = true })
    -- 1. picked by hand, from the story's homes
    load(NOTES, { "tower" }) picture() W.config({ home = "keylento" }) W.seconds(3)
    check("Key Lento picked: only it is open", live() == "keylento")
    check("... a savegame has the story's: the Penthouse", told() == "tower / keylento" and written() == "tower")
    local blob = W.blob
    check("... and the notes to go on with", string.find(blob, "open.keylento=1", 1, true) and string.find(blob, "shut.tower=1", 1, true))
    -- 2. that savegame, read again
    load(blob, { "tower" }, 0.2)
    check("read again: the picked home before the picture", live() == "keylento")
    check("... told at once what to write", told() == "tower / keylento")
    check("... nothing noted anew", W.blob == blob)
    check("... the title's question near the Penthouse is turned down", W.sent["epilogue_vi:wake"] and string.find(W.sent["epilogue_vi:wake"].shut, "tower") and not string.find(W.sent["epilogue_vi:wake"].shut, "keylento"))
    W.homes[ID.tower], W.homes[ID.keylento] = true, false W.seconds(0.2) check("... the title reads its own list only now: put right again", live() == "keylento")
    picture() check("... and after the picture", live() == "keylento" and written() == "tower")
    -- the library was asked before the homes were put right
    load(blob, { "tower" }, 0) W.config({ saves = true }) W.seconds(0.1) check("the first tenth of a second: the Penthouse counts as shut", string.find(W.sent["epilogue_vi:wake"].shut, "tower") ~= nil) picture()
    -- 3. a savegame of 0.5.3, with the homes as they were played
    load(NOTES .. ";home=keylento;shut.tower=1;shut.hotel=1;open.keylento=1", { "keylento" }) picture()
    check("a savegame of 0.5.3: the next one is right", told() == "hotel tower / keylento" and written() == "hotel tower" and live() == "keylento")
    -- 7. a new story
    W.new = true W.seconds(1) check("a new story: nothing to put right", told() == " / ") W.new = false W.seconds(1) check("... and back", told() == "hotel tower / keylento")
    W.faded, W.new = false, true W.homes = { [ID.keylento] = true, [ID.tower] = true } W.seconds(0.5) check("a new story in the dark: its homes are left alone", live() == "keylento tower" and told() == " / ") W.new = false
    -- notes that can't be read are not those of the savegame before
    load(blob, { "tower" }) picture() W.gen += 1 W.notread = true W.homes = { [ID.motel] = true } W.seconds(2)
    check("notes not readable: nothing of the savegame before is told", told() == " / " and live() == "motel") W.notread = nil
    -- going back: the title sets its homes itself
    load(NOTES .. ";home=keylento;shut.tower=1;open.keylento=1", { "tower" }) picture() W.flow = "running"
    load(string.gsub(NOTES, "stay", "going") .. ";home=keylento;shut.tower=1;open.keylento=1", { "motel" }, 1) check("on the way back: the title's own homes, and nothing told", live() == "motel" and told() == " / ") W.flow = nil
    -- 6. switched off
    load(blob, { "tower" }) picture() W.config({ enabled = false }) W.seconds(2) check("switched off: the story's homes, nothing to put right", live() == "tower" and told() == " / ")
    W.config({ enabled = true }) W.seconds(16)
    -- 8. every home open
    W.config({ all = true }) load(NOTES .. ";home=motel", { "tower" }) picture(4)
    check("every home open: all but the story's are taken out again in a savegame", live() == "keylento motel bayside hotel tower" and told() == " / bayside hotel keylento motel" and written() == "tower")
    blob = W.blob load(blob, { "tower" }, 0.2) check("... read again: all open before the picture", live() == "keylento motel bayside hotel tower") picture()
    load(string.gsub(NOTES, "rebuilt=1", "rebuilt=0") .. ";home=motel", { "tower", "keylento" }) picture(14) check("... the ruin of an edited savegame: closed, and open in the savegame", not W.homes[ID.keylento] and string.find(told(), "keylento /") ~= nil)
    blob = W.blob load(blob, { "tower", "keylento" }, 0.2) check("... and closed in the dark", not W.homes[ID.keylento] and W.homes[ID.motel]) picture()
    W.config({ all = false }) W.seconds(3)
    -- 9. the script goes
    load(NOTES .. ";home=keylento;shut.tower=1;open.keylento=1", { "tower" }) picture() W.sent = {} W.unload("reload") check("loaded anew: the library keeps what it knows", told() == "nothing")
    load(NOTES .. ";home=keylento;shut.tower=1;open.keylento=1", { "tower" }) picture() W.unload("removed") check("taken out while the game runs: all given back", live() == "tower" and told() == " / ")
else
    -- 4. the script alone
    W.queue = if SAVELIST then 0 else nil W.seconds(6)
    load(NOTES, { "tower" }) picture() W.config({ home = "keylento" }) W.seconds(3)
    check("alone, Key Lento picked: the story's home stays open", live() == "keylento tower" and not string.find(W.blob, "shut.", 1, true))
    check("... and is off the map", W.map == nil or W.map[ID.tower] ~= true)
    load(NOTES .. ";home=keylento;shut.tower=1;open.keylento=1", { "keylento" }) picture()
    check("an old savegame: the story's home is open again", live() == "keylento tower" and not string.find(W.blob, "shut.", 1, true))
    W.seconds(5) check("... and stays so", live() == "keylento tower")
    -- 5. the length of the list of saves
    load(NOTES .. ";home=keylento;open.keylento=1", { "tower" }) check("alone: the picked home open before the picture", live() == "keylento tower") picture()
end
if not LIB and SAVELIST then
    W.queue = 1 W.seconds(0.1) check("a save waits: the home of ours is closed", live() == "tower") local blob = W.blob
    W.seconds(3) check("... as long as it waits, and nothing is noted or taken off the map", live() == "tower" and W.blob == blob)
    W.queue = 0 W.seconds(0.1) check("it is written: open again", live() == "keylento tower")
    W.queue = 2 W.seconds(35) check("a list that never gets shorter: open again after 30 s", live() == "keylento tower") W.queue = 0 W.seconds(0.2)
    W.queue = 1 W.seconds(0.1) check("the next save is seen again", live() == "tower") W.unload("reload") check("the script goes meanwhile: open again", live() == "keylento tower")
    W.queue = 1000000 W.seconds(0.2) check("a number that can't be: left alone", live() == "keylento tower")
elseif not LIB then
    W.seconds(2) check("alone, another build of the game: nothing is read, the home stays open", live() == "keylento tower")
end
check("no unknown calls", next(W.unknown) == nil)
print(if bad == 0 then "ALL OK" else bad .. " WRONG")
