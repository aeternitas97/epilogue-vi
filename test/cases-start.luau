-- The game just started: the first savegame loads. With every home open only the jump tells that the title chose another place.
local W, bad = World, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local ALL = { 0x4FDF20E8, 0x33D5374F, 0x25DAB739, 0x23901020, 0xE8E19F36 }
W.config({ enabled = true, all = true })
-- Before the savegame is read the player stands anywhere, then where it was saved: in the street in front of a home, or in
-- one that is open too. Neither is the title's choice. (Seen with Load Where Saved beside us, 31 December.)
if START == "street" or START == "inside" or START == "lobby" then
    local x, y, z = -28.6, -935.8, 9.6 if START == "inside" then x, y, z = 4, -947, 189 end
    for _, id in ALL do W.homes[id] = true end
    W.blob = "v1;on=1;asked=1;over=1;rebuilt=1;home=keylento;back=done;open.keylento=1;open.bayside=1;open.motel=1;open.hotel=1;open.tower=1"
    W.faded, W.still, W.gen = false, true, nil W.x, W.y, W.z = 0, 0, 0 W.seconds(1)
    -- lobby: saved downstairs in the Penthouse's house, and the title takes them up from somewhere else.
    if START == "lobby" then W.blob ..= ";atx=99971;aty=99064" W.x, W.y, W.gen = 500, 500, 1 W.seconds(0.2) x, y, z = 3, -928, 184 end
    W.x, W.y, W.z = x, y, z W.gen = 1 W.seconds(3)
    check("start, all open, saved " .. START .. ": stays there", W.x == x and W.y == y and not W.black and not W.frozen)
    W.faded = true W.seconds(16) check("... also after the picture", W.x == x and W.y == y and not W.frozen)
    W.x, W.y, W.z = -1500, -2500, 5 W.seconds(5) check("... and where they are is noted", string.find(W.blob, "atx=98500;aty=97500", 1, true) ~= nil)
    print(if bad == 0 then "ALL OK" else bad .. " WRONG")
    return
end
-- A savegame of 0.5.4 has the story's homes (here the Penthouse) and the notes for the picked one. HOW: where it was saved
-- ("home", "street" in front of the closed Penthouse, "other": in the Penthouse with every home open); ALONE: no library, so
-- the Penthouse is open as well. Load Where Saved may put them at the very place; else the title picks one.
if START == "story" then
    local AT = { home = { -2350, -5532, 7 }, street = { -28, -936, 10 }, other = { 4, -947, 189 }, far = { 500, 500, 4 } }
    local s, at = AT[HOW], AT[HOW]
    W.config({ all = HOW == "other" })
    if not ALONE then W.config({ saves = true }) end
    W.blob = "v1;on=1;asked=1;over=1;rebuilt=1;home=keylento;back=done;open.keylento=1;" .. (if HOW == "other" then "open.bayside=1;open.motel=1;open.hotel=1" elseif ALONE then "asked=1" else "shut.tower=1") .. string.format(";atx=%d;aty=%d", s[1] + 100000, s[2] + 100000)
    W.homes, W.still = { [0xE8E19F36] = true }, true W.faded, W.gen = false, nil W.x, W.y, W.z = s[1], s[2], s[3] W.seconds(1)
    W.gen = 1 W.seconds(0.2)
    check("story's homes, saved " .. HOW .. ": the picked home is open before the picture", W.homes[0x4FDF20E8] == true)
    check("... the Penthouse " .. (if ALONE or HOW == "other" then "too" else "is not"), W.homes[0xE8E19F36] == (ALONE == true or HOW == "other"))
    if HOW == "other" then check("... and the others", W.homes[0x25DAB739] and W.homes[0x33D5374F] and W.homes[0x23901020]) end
    if SENT then at = AT.other W.x, W.y, W.z = at[1], at[2], at[3] end -- the title found no place near the save
    -- Alone and saved right in front of it: an open home so near is the title's own choice, and the notes hold no height.
    if SENT and ALONE and HOW == "street" then SENT, s = false, AT.other end
    W.seconds(2)
    if SENT then check("... sent to the Penthouse: brought home", W.x < -2300 and W.y < -5500 and W.black == true)
    else check("... stays where they are", W.x == s[1] and W.y == s[2] and not W.black and not W.frozen) end
    W.faded = true W.seconds(16)
    check("... also after the picture", (if SENT then W.x < -2300 else W.x == s[1] and W.y == s[2]) and not W.black and not W.frozen)
    check("... where they are is noted, the story's home as before", string.find(W.blob, "atx=", 1, true) ~= nil and (string.find(W.blob, "shut.tower=1", 1, true) ~= nil) == (not ALONE and HOW ~= "other"))
    check("no unknown calls", next(W.unknown) == nil)
    print(if bad == 0 then "ALL OK" else bad .. " WRONG")
    return
end
-- "True Canon Endings": saved in the Penthouse, which is no home any more. EVERY: every home open.
if START == "canon" then
    W.config({ all = EVERY == true, canon = true }) if not ALONE then W.config({ saves = true }) end
    W.blob = "v1;on=1;asked=1;over=1;rebuilt=1;home=keylento;back=stay;open.keylento=1;atx=100004;aty=99053"
    W.homes, W.still = { [0xE8E19F36] = true }, true W.faded, W.gen = false, nil W.x, W.y, W.z = 4, -947, 189 W.seconds(1)
    W.gen = 1 W.seconds(3) check("saved in the closed Penthouse: brought home", W.x < -2300 and W.y < -5500)
    check("... the library is asked not to wake them there", string.find(W.sent["epilogue_vi:wake"].shut, "tower") ~= nil)
    W.faded = true W.seconds(16) check("... stays home, the Penthouse " .. (if ALONE then "is open for the title, off the map" else "is shut"), W.x < -2300 and not W.black and not W.frozen and W.homes[0xE8E19F36] == (ALONE == true) and W.seen[0xE8E19F36] ~= true)
    check("no unknown calls", next(W.unknown) == nil)
    print(if bad == 0 then "ALL OK" else bad .. " WRONG")
    return
end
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
