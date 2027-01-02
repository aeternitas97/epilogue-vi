-- Where the title's program lies: BASE before world.luau (see there); BASE = false: VISE does not say. The script alone, as the list of saves is its own then.
-- luau-check PREFIX(BASE = 0x7FFE6F660000) world.luau SCRIPT cases-base.luau
local W, bad = World, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local ID = { motel = 0x25DAB739, hotel = 0x23901020, tower = 0xE8E19F36 }
local MOTEL, HOTEL = 0x2BFC1C7D, 0x5C9C70E7 -- deeds: the one comes as an award, the other is put on the list
local function logged(words) for _, m in W.logs or {} do if string.find(m, words, 1, true) then return true end end return false end
W.x, W.y, W.z, W.queue = 0, 0, 4, 0
W.config({ enabled = true, all = false, early = false }) W.seconds(6)
W.faded = false W.homes = { [ID.tower] = true } W.gen, W.blob = 400, "v1;on=1;asked=1;over=1;rebuilt=1;back=stay;held.last=321" W.seconds(0.3) W.faded = true W.seconds(3)
W.config({ home = "motel" }) W.seconds(3) W.config({ home = "hotel" }) W.seconds(3)
check("both homes were opened in turn", W.homes[ID.hotel] and not W.homes[ID.motel])
if BASE == false then
    check("no base: no deed, nothing asked for", next(W.deeds) == nil and W.adds == nil)
    check("... and the log says why", logged("no deed: the title's program could not be read"))
    check("... the list of saves is not watched", logged("the game's list is not where it was") and not W.reads.length)
    W.queue = 1 W.seconds(0.2) check("... a save waits: nothing is changed", W.homes[ID.hotel])
else
    check("the deed that is an award", W.deeds[MOTEL] == true)
    check("the deed that is put on the list", W.deeds[HOTEL] == true and W.adds == 1)
    check("no word of a missing deed", not logged("no deed"))
    check("the list of saves is watched", logged("the game's list is watched") and W.reads.length)
    W.queue = 1 W.seconds(0.2) check("... a save waits: the home of ours is closed", not W.homes[ID.hotel] and W.homes[ID.tower])
    W.queue = 0 W.seconds(0.2) check("... written: open again", W.homes[ID.hotel])
    W.elsewhere, W.deeds = true, {} W.config({ home = "motel" }) W.seconds(3)
    check("another program: no deed, and the log says so", next(W.deeds) == nil and logged("no deed: the title's program is another one"))
end
check("no unknown calls", next(W.unknown) == nil)
print(if bad == 0 then "ALL OK" else bad .. " WRONG")
