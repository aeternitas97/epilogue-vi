-- The game just started: the first savegame loads. With every home open only the jump tells that the title chose another place.
local W, bad = World, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local ALL = { 0x4FDF20E8, 0x33D5374F, 0x25DAB739, 0x23901020, 0xE8E19F36 }
W.config({ enabled = true, all = true })
W.faded, W.still = false, true W.x, W.y, W.z = START == "near" and -470 or 500, START == "near" and 1300 or 500, 4
for _, id in ALL do W.homes[id] = true end
W.gen, W.blob = 1, "v1;on=1;asked=1;over=1;rebuilt=1;home=keylento;back=done;open.keylento=1;open.bayside=1;open.motel=1;open.hotel=1;open.tower=1"
W.seconds(0.2) W.x, W.y, W.z = -468, 1246, 8 W.seconds(2)
if START == "near" then check("start, all open, saved near Bayside: stays there", W.x == -468 and not W.black)
else check("start, all open, saved elsewhere: brought home", W.x < -2300 and W.y < -5500 and W.black == true) end
W.nofloor = true W.faded = true W.seconds(6) if START ~= "near" then check("no floor yet: the picture waits", W.black == true) W.nofloor = false W.seconds(2) check("a floor: the picture", not W.black and not W.frozen) end
W.gen += 1 W.faded = false W.x, W.y = 500, 500 W.seconds(0.3) W.x, W.y, W.z = -468, 1246, 8 W.seconds(2) check("a second load, all open: left where the title puts them", W.x == -468)
check("no unknown calls", next(W.unknown) == nil)
print(if bad == 0 then "ALL OK" else bad .. " WRONG")
