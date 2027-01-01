-- scripts/epilogue_vi_tomas.luau: he is there when Epilogue VI says so, and only then. luau-check world-tomas.luau SCRIPT cases-tomas.luau
local W, bad = TW, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local function he() for _, e in W.ent do if e.kind == "tomas" then return e end end return nil end
local function lies() local e = he() return e ~= nil and e.vis and math.abs(e.z - 7.103) < 0.05 end
local hear = W.heard["epilogue_vi:tomas"]
local now = { on = false, feeding = false }
local function wait(s) for _ = 1, s do if hear and now then hear(now) end W.run(1) end end
check("it listens to Epilogue VI, not to its own switch", hear ~= nil and W.page == nil and next(W.menu) == nil and W.heard["epilogue_vi:partner"] == nil)
now = nil W.run(20) check("nothing heard: nobody there, also in a savegame with the epilogue on", he() == nil)
now = { on = false, feeding = false } wait(15) check("switched off: nobody there", he() == nil)
now.on = true wait(15) check("on: he lies in the crib", lies())
-- "Feeding", the second switch
local function feed() return W.x ~= nil and W.x.text == "FEED" end
local function heard(what, most) return W.wait(function() hear(now) return what() end, most) end
local her = W.ent[W.player] her.x, her.y = -2352.7, -5526.7 her.h = math.atan2(her.x + 2353.876, -5525.978 - her.y)
check("at the crib: PICK UP", heard(function() return W.prompts[1] ~= nil and W.prompts[1].text == "PICK UP" end, 25)) W.press = true
check("picked up", heard(function() return W.prompts[1] ~= nil and W.prompts[1].text == "LAY DOWN" end, 40)) wait(15) check("... feeding is off: not offered", not feed())
now.feeding = true wait(15) check("... switched on: offered", feed()) now.feeding = false wait(5) check("... off again: gone", not feed())
now.on = false wait(4) check("off again: gone", he() == nil)
now.on = true wait(15) check("on again: back", lies())
hear({ on = false, feeding = false, leaving = true }) W.run(4) check("Epilogue VI goes: he goes", he() == nil)
check("nothing of it is kept in VISE's storage", next(W.store) == nil)
for _, b in W.bad do check(b, false) end
print(if bad == 0 then "ALL OK" else bad .. " WRONG")
