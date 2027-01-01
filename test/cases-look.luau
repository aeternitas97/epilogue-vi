-- The house at Key Lento as a savegame loads: whole in the first frame that is seen. LOOK: which case.
local W, bad = World, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local PARTS = { [vise.joaat("jasonsafehousekeys")] = 0xE453D511, [vise.joaat("jasonsafehousekeysambient")] = vise.joaat("luciamovedin"), [vise.joaat("jasonsafehouseroof")] = vise.joaat("fixed"),
    [vise.joaat("jasonsafehousekeysvehicles")] = vise.joaat("enabled"), [vise.joaat("jasonsafehouseflowers")] = vise.joaat("disabled") }
local function whole() for place, way in PARTS do if W.places[place] ~= way then return false end end return true end
local function ordered() for place in PARTS do if W.targets[place] ~= nil then return true end end return false end
local function done() check("no unknown calls", next(W.unknown) == nil) print(if bad == 0 then "ALL OK" else bad .. " WRONG") end
local KEYS, STREET, MOTEL, FLAT = { -2350.6, -5530.2, 7 }, { 500, 500, 4 }, { -5365, 3481, 66.8 }, { -469.4, 1241.5, 8.1 }
local function at(to) W.x, W.y, W.z = to[1], to[2], to[3] end
W.config({ enabled = LOOK ~= "off", saves = true })
W.homes = { [0x4FDF20E8] = true, [0x25DAB739] = LOOK == "motel" or nil }
W.blob = "v1;on=" .. (if LOOK == "story" then "0" else "1") .. ";asked=1;over=" .. (if LOOK == "story" then "0" else "1") .. ";home=" .. (if LOOK == "motel" then "motel;open.motel=1" else "keylento;open.keylento=1") .. ";back=stay" .. (if LOOK == "ruin" then "" else ";rebuilt=1")
W.partsfor, W.loading, W.faded, W.still, W.gen = 1.5, true, false, true, 1
if LOOK == "never" or LOOK == "sent never" then W.never = vise.joaat("jasonsafehouseflowers") end
if LOOK == "another mod" then W.places[vise.joaat("jasonsafehouseroof")] = vise.joaat("fixed") end
if LOOK == "mission" then W.mission = true end
if LOOK == "sent" or LOOK == "sent never" then
    -- Taken to a closed home by the title, brought home in our own dark, the loading picture long gone. The house is loaded late.
    W.loading, W.unloaded, W.partsfor = false, true, 2 at(FLAT) W.seconds(1.5) check(LOOK .. ": brought home in the dark", W.x < -2300 and W.black == true)
    W.seconds(1) W.unloaded = false
    local dark = 2.5 while W.black and dark < 30 do W.seconds(0.1) dark += 0.1 end
    check("... the picture comes", not W.black)
    if LOOK == "sent" then check("... and the house is whole in its first frame", whole()) check("... not much later for it", dark < 6)
    else check("... also with a part that never comes, after 10 s at most", dark < 10) end
    W.faded = true W.seconds(16) check("... nobody is held", not W.black and not W.frozen)
    return done()
end
at(if LOOK == "motel" then MOTEL else KEYS)
if LOOK == "passing" then -- a second load: they stand where the game before had them, for a moment
    at(STREET) W.seconds(2) W.loading = false W.seconds(1) W.faded = true W.seconds(3)
    W.faded, W.loading, W.gen = false, true, 2 at(KEYS) W.seconds(0.3) at(STREET)
end
W.unloaded = LOOK == "late" W.seconds(1) W.unloaded = false W.seconds(2)
W.loading = false W.seconds(0.1) -- the first frame that is seen; the title says "faded in" a second later
if LOOK == "never" then check("never: dark for a part that never comes", W.black == true) W.faded = true W.seconds(2) check("... also if the title says the picture is there", W.black == true) W.seconds(2.2) check("... 4 s at most", not W.black) end
local forced = W.forced
if LOOK == "home" or LOOK == "late" then check(LOOK .. ": the house is whole in the first frame", whole())
elseif LOOK == "never" then check("never: the rest of the house is whole", W.places[vise.joaat("jasonsafehouseroof")] == vise.joaat("fixed") and not whole())
else check(LOOK .. ": nothing ordered there, nothing forced", not ordered() and forced == 0) end
W.seconds(1) W.faded = true W.seconds(16)
check("... nothing forced once the picture is there", W.forced == forced)
check("... no dark of ours, nobody held", not W.black and not W.frozen)
if LOOK == "home" then
    check("... still whole", whole()) at(MOTEL) W.seconds(3) check("walked away: left to the story", not ordered())
    at(KEYS) W.seconds(5) check("... back again: whole", whole()) check("... without force", W.forced == forced)
    W.faded, W.loading, W.gen = false, true, 2 W.targets, W.places, W.begun = {}, {}, {} W.seconds(3) W.loading = false W.seconds(0.1) check("a second load: whole in the first frame", whole())
    W.seconds(1) W.faded = true W.seconds(3) W.unload("removed") check("the script is taken out: left to the story", not ordered())
end
done()
