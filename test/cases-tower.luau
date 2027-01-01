-- SPOILERS. The tower with "True Canon Endings". luau-check [ALONE.luau] world.luau SCRIPT cases-tower.luau; ALONE = true: without the library
local W, bad = World, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local TOWER, MOTEL = 0xE8E19F36, 0x25DAB739
local LUCIA = 0xD058819F
local WHOLE = { "ext_pent_intact_balc_a", "ext_pent_intact_balc_b", "ext_pent_intact_balc_c", "ext_pent_intact_balc_d", "ext_pent_intact_helicrash", "ext_sky_intact" }
local GONE = { "ext_pent_des_balc_a", "ext_pent_des_balc_b", "ext_pent_des_balc_c", "ext_pent_des_balc_d", "ext_pent_des_helicrash", "ext_sky_wrecked", "ext_sky_fallenrubble_destroyed", "craneend" }
local function is(): string
    local a, b = 0, 0
    for _, n in WHOLE do if W.ipl["bk_04_" .. n] then a += 1 end end
    for _, n in GONE do if W.ipl["bk_04_" .. n] then b += 1 end end
    return if a == 6 and b == 0 then "whole" elseif a == 0 and b == 8 then "ours" else a .. "/" .. b
end
local function title() for _, n in WHOLE do W.ipl["bk_04_" .. n] = true end for _, n in GONE do W.ipl["bk_04_" .. n] = nil end end
local gen = 700
local NOTES = "v1;on=1;asked=1;over=1;rebuilt=1;back=stay;held.last=321;open.motel=1;shut.tower=1;home=motel;atx=94635;aty=103481" -- saved at the motel
local function put(x, y, z) W.x, W.y, W.z = x, y, z or 4 end
local function load(blob) -- the dark only
    gen += 1 W.gen, W.blob, W.ask, W.hints, W.homes, W.who = gen, blob, nil, {}, { [TOWER] = true }, LUCIA
    W.mission, W.switching, W.flow = false, false, nil W.faded = false W.seconds(0.5)
end
local function seen(n) W.faded = true for _ = 1, n do W.x += 2 W.seconds(1) W.ask = nil end end
local function canon(on) W.config({ canon = on }) end
if not ALONE then W.config({ saves = true }) end
W.config({ enabled = true, early = false, all = false, free = false, canon = false }) put(-5365, 3470, 66)

load(NOTES) seen(30) check("option off: the title's, not even asked about", is() == "whole" and W.iplcalls == 0)
canon(true) W.seconds(3) check("switched on: not in the same moment", is() == "whole") W.seconds(4) check("... then ours, no ending set", is() == "ours" and W.iplasked == 14)
put(-28, -939, 4) W.seconds(20) check("... walking up to it changes nothing", is() == "ours" and W.iplasked == 14)
canon(false) W.seconds(20) check("switched off at its foot: waits", is() == "ours")
put(-28, -939 + 245) W.seconds(5) check("... 245 m: waits", is() == "ours") put(-28, -939 + 262) W.seconds(1) check("... 260 m: the title's", is() == "whole")
W.seconds(5) W.iplcalls = 0 W.seconds(20) check("... and left alone from then on", W.iplcalls == 0)
put(4, -947, 189) canon(true) W.seconds(30) check("switched on up there: waits", is() == "whole") W.ask = nil put(-28, -939, 4) W.seconds(10) check("... at its foot: waits", is() == "whole") put(-28, 0) W.seconds(1) check("... away: ours", is() == "ours")

-- every letter
for _, letter in { "a", "b", "c", "d" } do title() put(-5365, 3470, 66) load(NOTES .. ";fate=" .. letter) check("loaded with " .. letter .. ": ours before the picture", is() == "ours") seen(3) end

-- loading
load(NOTES) check("loaded in the same session: stays", is() == "ours") seen(5)
title() load(NOTES) W.seconds(3) check("... the load made it whole: asked again in the dark", is() == "ours") seen(3)
for _ = 1, 8 do title() load(NOTES) W.seconds(3) seen(2) end check("... after ten loads still", is() == "ours")
local LIVES = "v1;on=1;asked=1;over=1;rebuilt=1;back=stay;held.last=321;home=tower;atx=100004;aty=99053"
put(4, -947, 189) load((string.gsub(NOTES, "atx=94635;aty=103481", "atx=100004;aty=99053"))) W.seconds(5) check("closed, loaded up there: brought home, whole until they are", (W.x < -5000 or is() == "whole")) seen(10) check("... then ours", W.x < -5000 and is() == "ours")
put(4, -947, 189) load(LIVES) W.seconds(5) check("living up there: not in the dark", is() == "whole") seen(20) check("... nor behind it", is() == "whole") put(0, 500) W.seconds(1) check("... away: ours", is() == "ours")
load(LIVES) check("they live up there, the player still stands elsewhere: whole", is() == "whole") put(4, -947, 189) seen(10) check("... and stays so", is() == "whole")
put(0, 500) W.seconds(6) load((string.gsub(NOTES, "atx=94635;aty=103481", "atx=99900;aty=99053"))) check("saved at its foot, still standing elsewhere: whole", is() == "whole") put(-100, -947, 4) seen(10) check("... and stays so", is() == "whole")
put(0, 500) W.seconds(6) load((string.gsub(NOTES, ";atx=94635;aty=103481", ""))) check("no place noted: not in the dark", is() == "whole") seen(6) check("... a few seconds later", is() == "ours")
load((string.gsub(NOTES, "over=1", "over=0"))) W.seconds(1) check("another savegame, story not over: the title's in the dark", is() == "whole") seen(20) check("... and stays", is() == "whole")
load(NOTES) seen(5) put(-28, -939, 4) W.seconds(5) check("(ours, at its foot)", is() == "ours") load("v1;on=0;asked=0;over=0;rebuilt=0") check("a savegame without the epilogue: the title's, also from there", is() == "whole") seen(10) check("... stays", is() == "whole")

-- missions
put(-5365, 3470, 66) load(NOTES) seen(5) W.mission = true W.seconds(0.1) check("a mission starts: the title's in the next frame", is() == "whole")
W.ipl.bk_04_ext_sky_wrecked = true W.iplcalls = 0 W.seconds(60) check("... what it changes itself is left alone", W.ipl.bk_04_ext_sky_wrecked == true and W.iplcalls == 0)
W.mission = false W.seconds(4) check("... over: not at once", is() ~= "ours") W.seconds(2) check("... then ours", is() == "ours")
put(-28, -939, 4) W.seconds(5) W.mission = true W.seconds(0.1) check("a mission starts at its foot: the title's all the same", is() == "whole") W.mission = false W.seconds(20) check("... over, still there: waits", is() == "whole")
put(0, 500) W.seconds(6) check("... away: ours", is() == "ours") canon(false) put(-150, -916, 153) W.seconds(5) W.mission = true W.seconds(0.1) check("switched off near it, then the mission: the title's", is() == "whole") W.mission = false W.seconds(5) W.iplcalls = 0 W.seconds(10) check("... not touched again", W.iplcalls == 0)
canon(true) put(0, 500) W.seconds(6) W.flow = "queued" W.seconds(0.1) check("the title is sent to another mission: whole while it still waits", is() == "whole") W.flow = nil W.seconds(6) check("... it did not go: ours", is() == "ours")
W.mission = nil W.seconds(5) check("no answer about the mission: nothing changes", is() == "ours") W.mission = false

-- going back, by the player's wish
local order = nil
local run = vise.story.run_flow vise.story.run_flow = function(node) order = order or is() return run(node) end
put(-28, -939, 4) W.seconds(1) W.config({ home = "back" }) W.seconds(2)
check("going back: whole before the title is asked", order == "whole" and is() == "whole")
order = nil put(0, 500) load((string.gsub(NOTES, "back=stay;", ""))) W.seconds(0.5) check("where should life go on, not answered yet: ours", is() == "ours") W.faded = true for _ = 1, 20 do W.x += 2 W.seconds(1) if W.ask then break end end W.seconds(2) local a = W.ask W.ask = nil a.on_select(2) W.seconds(3) check("... back: whole before the title is asked", order == "whole" and is() == "whole") vise.story.run_flow = run

-- the epilogue off, the mod gone, the script anew
put(0, 500) load(NOTES) seen(6) W.config({ enabled = false }) W.seconds(1) check("the epilogue off: the title's", is() == "whole") W.config({ enabled = true }) seen(25) check("... on: ours", is() == "ours")
put(-28, -939, 4) W.seconds(1) W.unload("reload") check("the script loaded anew: as it is", is() == "ours") W.unload("removed") check("taken out: the title's, also from there", is() == "whole")
-- a piece that does not take, and one that is changed by somebody
put(0, 500) title() W.stuck = "bk_04_craneend" W.iplasked = 0 load(NOTES) seen(60) check("one never takes: asked five times", is() == "0/7" and W.iplasked == 18) W.stuck = nil
load(NOTES) seen(10) check("... asked again after a load", is() == "ours") W.ipl.bk_04_ext_sky_intact = true W.seconds(4) check("one is changed by somebody: put right", is() == "ours")
W.switching = true W.ipl.bk_04_craneend = nil W.seconds(8) check("not while the player is being switched", is() == "0/7") W.switching = false W.seconds(4) check("... behind it", is() == "ours")
check("no unknown calls", next(W.unknown) == nil) for k in W.unknown do print(k) end
print(if bad == 0 then "ALL OK" else bad .. " WRONG")
