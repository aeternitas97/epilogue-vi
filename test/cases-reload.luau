-- The script is loaded anew while the game runs, and a save comes before its first tick: the library must still know the homes.
-- luau-check world.luau SCRIPT cases-reload.luau SCRIPT cases-reload.luau: the first time this file plays, the second time it looks.
local W = World
local ID = { keylento = 0x4FDF20E8, tower = 0xE8E19F36 }
local function check(what, ok) if not ok then W.wrong = true end print((if ok then "ok    " else "WRONG ") .. what) end
-- The library's side, as on_saves has it: what is not in the message stays as it was.
local function hear() local m = W.sent["epilogue_vi:saves"] if m and m.on ~= nil and m.off ~= nil then W.notes = m.on .. " / " .. m.off end return m end
if not W.second_time then
    W.second_time = true
    W.x, W.y, W.z = 0, 0, 4
    W.config({ enabled = true, all = false, early = false, saves = true }) W.seconds(1)
    W.faded, W.gen, W.blob, W.homes = false, 101, "v1;on=1;asked=1;over=1;rebuilt=1;back=stay;held.last=321;home=keylento;shut.tower=1;open.keylento=1", { [ID.tower] = true }
    W.seconds(0.3) W.faded = true W.seconds(3) hear()
    check("Key Lento picked: the library puts the Penthouse right", W.notes == "tower / keylento")
    W.unload("reload") hear()
    check("... also once the script has gone", W.notes == "tower / keylento")
    W.handlers, W.sent = {}, {}
else
    local m = hear()
    check("loaded anew: it says its switch at once", m ~= nil and m.enabled == true)
    check("... a save before its first tick: put right as before", W.notes == "tower / keylento")
    W.seconds(0.05) hear() check("... and in its first ticks", W.notes == "tower / keylento")
    W.config({ saves = true }) W.seconds(2) m = hear()
    check("... then it has read the savegame, and says the homes itself", m.on == "tower" and m.off == "keylento")
    W.new = true W.seconds(1) hear() check("... a new story: nothing to put right, said in so many words", W.notes == " / ")
    print(if W.wrong then "WRONG" else "ALL OK")
end
