local W, bad = TW, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local her = W.ent[W.player]
local function he() for _, e in W.ent do if e.kind == "tomas" then return e end end return nil end
local function lies() local e = he() return e ~= nil and e.vis and e.on == nil and math.abs(e.z - 7.103) < 0.05 end
local function text() return if W.prompts[1] then W.prompts[1].text else "" end
local function press(t) if t == "FEED" then if not W.wait(function() return W.x and W.x.text == t end, 25) then return false end W.pressx = true W.run(0.1) return true end
  if not W.wait(function() return text() == t end, 25) then return false end W.press = true W.run(0.1) return true end
local function free() local c = W.clips[W.player] return c == nil and her.solid and W.limit == nil and W.x == nil end
local function on() her.x, her.y, her.z, her.h, W.room = -2352.6, -5526.4, 6.92, 1.25, 140545 if not press("PICK UP") then return false end return W.wait(function() local e = he() return e and e.on ~= nil end, 30) end
local function go(x, y, z) local a, b, c = her.x, her.y, her.z local n = math.ceil(math.sqrt((x - a) ^ 2 + (y - b) ^ 2) / 0.05) W.speedy = 1.4 for i = 1, n do her.x, her.y, her.z = a + (x - a) * i / n, b + (y - b) * i / n, c + (z - c) * i / n W.run(1 / 30) end W.speedy = 0 end
W.wait(lies, 15)
local got = on() W.run(0.3) check("she has him and can walk", got and her.solid and W.limit ~= nil)
go(-2351, -5531, 6.92) local e = he() check(string.format("he is with her, %.2f m", math.sqrt((e.x - her.x) ^ 2 + (e.y - her.y) ^ 2)), e.on ~= nil and math.sqrt((e.x - her.x) ^ 2 + (e.y - her.y) ^ 2) < 0.5) check("no LAY DOWN away from the crib", text() == "")
W.run(5) check("still, no running", W.nosprint ~= nil and W.t - W.nosprint < 0.2)
go(-2352.9, -5526.0, 6.92) check("laid down at the crib", press("LAY DOWN")) W.run(14) check("he lies, she is free", lies() and free())
W.menu.feeding(true) on() go(-2351, -5530, 6.92) check("fed away from the crib", press("FEED")) W.run(1) check("in the feeding clip", W.clips[W.player] and string.find(W.clips[W.player].name, "dialogue") ~= nil) W.run(28) check("and carried on", he().on ~= nil) go(-2352.9, -5526.0, 6.92) press("LAY DOWN") W.run(14) check("lies", lies() and free())
-- the limit
if LIMITWAY == "deck" then on() W.room = 0 go(-2351, -5522, 6.92) W.run(2) check("on the upper deck, interior 0: stays with her", he().on ~= nil) go(-2355.2, -5519.6, 5.89) W.run(2) check("on the lower deck: stays with her", he().on ~= nil) go(-2356.9, -5521.3, 5.40) else on() go(-2351, -5522, 6.92) W.room = 0 end
W.run(0.5) if LEAVEWAY == "back" then check("over the limit: he lies at once, she walks on", lies() and free() and her.y > -5523) else check("over the limit: she is at the crib", her.y < -5524) W.run(14) check("and has laid him down", lies() and free()) end
W.run(3)
for name, f in { mission = "mission", scene = "scene", dead = "dead", switching = "switching", dark = "dark", falls = "falls", car = "car", phone = "phone" } do on() go(-2351, -5530, 6.92) W[f] = true W.run(0.3) if f == "mission" or f == "scene" then check(name .. ": nothing left", he() == nil or lies()) else check(name .. ": he lies, she is free", lies() and free()) end W[f] = nil W.wait(lies, 20) W.run(1) end
on() go(-2351, -5530, 6.92) W.wanted = 1 W.run(0.3) check("wanted", lies() and free()) W.wanted = 0 W.run(1)
on() go(-2351, -5530, 6.92) her.x = -2340 W.run(0.3) check("put elsewhere", lies() and free()) W.run(1)
on() go(-2351, -5530, 6.92) local was = W.player W.ent.JASON___________.x = -2345 W.player, W.who = "JASON___________", 1 W.run(0.3) check("the other one is played: he lies, she has no clip", lies() and W.clips[was] == nil and her.solid) W.player, W.who = was, 0xD058819F W.run(1)
on() go(-2351, -5530, 6.92) W.paused = true W.run(60) W.paused = nil W.run(1) check("pause menu: still carried", he().on ~= nil)
W.menu.on(false) W.run(1) check("switched off: gone, she is free", he() == nil and free()) W.menu.on(true) W.wait(lies, 20)
on() go(-2351, -5530, 6.92) for _, f in W.unloads do f() end check("script end: gone, she is free", he() == nil and free())
for _, b in W.bad do check(b, false) end print("== wrong " .. bad)
