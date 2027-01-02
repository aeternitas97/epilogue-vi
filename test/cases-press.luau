-- How long a question's page is up, and that the press that answers does not reach the game. luau-check world.luau SCRIPT cases-press.luau
local W, bad = World, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local JUMP, ACCEPT, UP = 0xD9D0E1C0, 0x43DBF61F, vise.joaat("INPUT_GAME_MENU_UP")
local function walk(n) for _ = 1, n do W.x += 2 W.seconds(1) end end
local function off(s) W.off = {} W.seconds(s) return W.off[JUMP] or 0 end
local gen = 9900
local function start(blob)
    gen += 1 W.gen, W.blob, W.ask, W.homes, W.who = gen, blob, nil, { [0xE8E19F36] = true }, 0xD058819F
    W.faded = false W.seconds(0.3) W.faded = true walk(5)
end
local function pick(n) local a = W.ask W.ask = nil a.on_select(n) end
local HOME = "v1;on=1;asked=0;over=1;rebuilt=1;back=stay;held.last=321"
W.config({ enabled = true, house = true, saves = true })
start(HOME) check("the home question's page: about 4 s", W.ask and W.ask.seconds and W.ask.seconds >= 4 and W.ask.seconds < 4.2)
check("the list is open: no jump", off(1) == 10) local ten = 0 for _, n in W.off do if n == 10 then ten += 1 end end check("... all ten actions", ten >= 10)
for _, a in { "UP", "DOWN", "ACCEPT", "CANCEL" } do if W.off[vise.joaat("INPUT_GAME_MENU_" .. a)] then check("never one of the list's own", false) end end
W.seconds(1) W.stick = ACCEPT pick(1) check("answered, the button still down: no jump", off(0.5) == 5) W.stick = nil local n = off(1) check("... let go: back after 0.2 s (" .. n .. ")", n >= 1 and n <= 3) check("... and stays so", off(5) == 0)
W.home_action() walk(3) W.stick = 0x308588E6 local a = W.ask W.ask = nil a.on_cancel() n = off(3) check("cancelled, a button that is never let go: a second at most (" .. n .. ")", n >= 8 and n <= 11) W.stick = nil
W.home_action() walk(3) pick(1) n = off(2) check("the button is up already: 0.2 s (" .. n .. ")", n <= 3)
W.input_down = true vise.input = { pad_is_down = function(b) return b == "A" and W.input_down end, is_down = function() return false end }
W.home_action() walk(3) pick(1) check("a pad read by VISE only", off(0.5) == 5) W.input_down = false off(0.5)
vise.input = { pad_is_down = function() error("no pad") end } W.home_action() walk(3) pick(1) n = off(2) check("its reading fails: as with none", n <= 3) vise.input = nil
W.home_action() walk(3) W.stick = ACCEPT W.config({ enabled = false }) W.seconds(1.5) check("switched off: over, button or not", W.ask == nil and off(2) == 0) W.config({ enabled = true }) W.stick = nil
start(HOME) W.seconds(2) W.stick = ACCEPT pick(1) gen += 1 W.gen, W.blob = gen, "v1;on=1;asked=1;over=1;rebuilt=1;back=stay;held.last=321;home=motel" W.faded = false W.seconds(0.2) check("a load right behind the answer: over", off(1) == 0) W.faded = true W.stick = nil walk(3)
start(HOME) gen += 1 W.gen, W.blob = gen, W.blob W.stick = ACCEPT W.faded = false W.seconds(0.2) check("a load with the list open: over", off(1) == 0) W.stick, W.faded = nil, true walk(8)
if W.ask then W.seconds(2) pick(1) walk(2) end
W.noask = true start(HOME) walk(40) check("given up: nothing is held off", off(3) == 0) W.noask = nil
W.home_action() walk(3) check("once more a list", off(1) == 10) W.unload("reload") W.ask = nil W.off = {} check("unloaded: no tick, nothing held", next(W.off) == nil)
check("no unknown calls", next(W.unknown) == nil) print(if bad == 0 then "ALL OK" else bad .. " WRONG")
