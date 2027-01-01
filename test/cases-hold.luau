-- The house at Key Lento comes late: the title's loading picture, or our dark, stays until it is whole. HOLD: which case.
local W, bad = World, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local PARTS = { [vise.joaat("jasonsafehousekeys")] = 0xE453D511, [vise.joaat("jasonsafehousekeysambient")] = vise.joaat("luciamovedin"), [vise.joaat("jasonsafehouseroof")] = vise.joaat("fixed"),
    [vise.joaat("jasonsafehousekeysvehicles")] = vise.joaat("enabled"), [vise.joaat("jasonsafehouseflowers")] = vise.joaat("disabled") }
local function whole() for place, way in PARTS do if W.places[place] ~= way then return false end end return true end
W.config({ enabled = HOLD ~= "off", saves = true })
W.homes = { [0x4FDF20E8] = true }
W.blob = "v1;on=1;asked=1;over=1;home=keylento;open.keylento=1;back=stay;rebuilt=1"
-- The title wants to show its picture of the world 3 s after the start; from then on every frame is looked at.
W.loading, W.faded, W.still, W.gen = true, false, true, 1
W.partsfor = ({ ["in time"] = 1.5, late = 4, ["very late"] = 9, ["not waited for"] = 4, ["not waited for, very late"] = 9, ["no hold"] = 4, ["not taken"] = 0.8, elsewhere = 4, off = 4, unloaded = 1, ["second load"] = 4, ["left"] = 4 })[HOLD]
W.hasty = HOLD == "not waited for" or HOLD == "not waited for, very late" or HOLD == "not taken"
W.idle = HOLD == "not taken" -- the title takes no orders at all behind its picture
W.unloaded = HOLD == "unloaded"
W.x, W.y, W.z = -2350.6, -5530.2, 7
if HOLD == "elsewhere" then W.x, W.y, W.z = 500, 500, 4 end
local old, dark, picture, black, t = 0, 0, 0, false, 0
local function load()
    old, dark, picture, black, t = 0, 0, 0, false, 0
    while t < 24 do
        W.seconds(0.1) t += 0.1
        if math.abs(t - 3) < 0.01 then W.ending = true end
        if HOLD == "unloaded" and t > 4 then W.unloaded = false end
        if HOLD == "left" and math.abs(t - 3.5) < 0.01 then W.unload("removed") end
        if W.black then black = true end
        if W.loading then picture = t elseif W.black then dark += 0.1 elseif not whole() then old += 1 end
        W.faded = not W.loading and not W.black and t > picture + dark + 1
        if HOLD == "left" and t > 5 then break end
    end
end
load()
local wait = picture + dark
print(string.format("      %s: picture until %.1f s, then our dark for %.1f s; frames with the old look: %d", HOLD, picture, dark, old))
if HOLD == "in time" then check("in time: nothing is later for it", wait < 3.3 and dark == 0 and old == 0)
elseif HOLD == "late" then check("late by 1 s: the picture waits, no frame shows the old look", old == 0 and dark == 0 and wait < 4.8)
elseif HOLD == "very late" then check("late by 6 s: no longer than 8 s in all", old > 0 and wait < 8.5 and wait > 7.5)
elseif HOLD == "not waited for" then check("the picture goes anyway: our dark is there in the same frame", old == 0 and dark > 0.5 and dark < 2)
elseif HOLD == "not waited for, very late" then check("... and lifts after 4 s", old > 0 and dark > 3.7 and dark < 4.4)
elseif HOLD == "not taken" then check("orders not taken behind the picture: dark until it is whole", old == 0 and dark > 0.5 and dark < 2)
elseif HOLD == "unloaded" then check("the house loaded late itself: the picture waits", old == 0 and wait > 4.5 and wait < 6.5)
elseif HOLD == "no hold" then check("switched off: no dark of ours at all", not black and old > 0 and wait < 3.3)
elseif HOLD == "left" then check("the script is taken out: the dark goes with it", not W.black)
elseif HOLD == "second load" then
    check("first load", old == 0) W.targets, W.places, W.begun = {}, {}, {} W.faded, W.loading, W.gen = false, true, 2 load()
    print(string.format("      second: picture until %.1f s, dark %.1f s, old %d", picture, dark, old))
    check("a second load is held as well", old == 0 and picture + dark < 5.5)
else check(HOLD .. ": no dark of ours at all", not black and wait < 3.3) end
check("... no dark left behind, nobody held", not W.black and not W.frozen)
if HOLD == "very late" or HOLD == "not waited for, very late" then
    check("... the log says so", string.find(table.concat(W.logs or {}, "\n"), "not whole yet", 1, true) ~= nil)
end
check("no unknown calls", next(W.unknown) == nil) print(if bad == 0 then "ALL OK" else bad .. " WRONG")
