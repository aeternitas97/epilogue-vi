local W, bad = TW, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local her = W.ent[W.player]
local function he() for _, e in W.ent do if e.kind == "tomas" then return e end end return nil end
local function lies() local e = he() return e ~= nil and e.vis and math.abs(e.z - 7.103) < 0.05 end
local function stand(x, y, h) for _ = 1, 20 do her.x += (x - her.x) * 0.3 her.y += (y - her.y) * 0.3 W.run(0.05) end her.x, her.y, her.h = x, y, h W.run(0.6) end
local function offers(what) for _, p in W.prompts do if string.find(p.text, what, 1, true) then return true end end return W.x ~= nil and string.find(tostring(W.x.text), what, 1, true) ~= nil end
W.wait(lies, 15)
stand(-2352.6, -5526.4, 1.25) check("PICK UP is there while she stands", offers("PICK UP"))
W.tap() check("free: the button crouches her", W.crouched == true) W.run(0.6) check("crouched: no PICK UP", not offers("PICK UP"))
W.press = true W.run(1) W.press = nil check("crouched: a press takes nobody", he().on == nil and lies())
W.tap() W.run(0.6) check("she stands again: PICK UP is back", not W.crouched and offers("PICK UP"))
W.press = true local blocked, tries = 0, 0
W.wait(function() tries += 1 W.tap() if W.crouched then W.crouched = false else blocked += 1 end return he().on ~= nil end, 25)
check(string.format("from the press to her arms: blocked %d of %d", blocked, tries), he().on ~= nil and blocked >= tries - 1)
blocked = 0 for i = 1, 60 do her.x += 0.01 W.run(0.05) W.tap() if W.crouched then W.crouched = false else blocked += 1 end end
check("while she carries and walks: blocked " .. blocked .. " of 60", blocked == 60)
stand(-2352.5, -5526.5, 1.21) W.press = true W.run(16) check("LAY DOWN lays him down", lies() and he().on == nil)
W.tap() check("after it the button crouches her again", W.crouched == true)
for _, b in W.bad do check(b, false) end print("== wrong " .. bad)
