-- The script ends while something it asked the title for is still on its way: no request stays held in VISE, whose 64 places are for all scripts together.
-- PENDING: "crib", "teddy", "plant", "tomas", "bottle"; "late": no longer wanted, still on its way; "arrived": all there in that moment; "refused": VISE's release fails.
local W, bad = TW, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local function count(t) local n = 0 for _ in t do n += 1 end return n end
local function ours() local n = 0 for _, e in W.ent do if not e.home then n += 1 end end return n end
local function waiting(kind) for _, q in W.req do if q.kind == kind and W.t < q.at then return true end end return false end
local function lies() for _, e in W.ent do if e.kind == "tomas" and e.vis and math.abs(e.z - 7.103) < 0.05 then return true end end return false end

local several = PENDING == "late" or PENDING == "arrived" or PENDING == "refused"
W.slowkind = if several then { crib = 60, teddy = 60, plant = 60 } else { [PENDING] = 60 }
local kind = if several then "crib" else PENDING
if PENDING == "bottle" then
    W.menu.feeding(true) check("he lies", W.wait(lies, 20))
    local her = W.ent[W.player] her.x, her.y, her.h = -2352.6, -5526.4, 1.25
    check("PICK UP", W.wait(function() return W.prompts[1] ~= nil and W.prompts[1].text == "PICK UP" end, 25)) W.press = true
end
check(kind .. " is asked for and on its way", W.wait(function() return waiting(kind) end, 30))
W.run(1) check("... still", waiting(kind))
if PENDING == "late" then W.menu.on(false) W.run(2) check("switched off: still held, no longer wanted", waiting(kind)) end
if PENDING == "arrived" then W.t += 100 end -- no tick of the script in between
if PENDING == "refused" then W.norelease = true end
local held, lines = count(W.req), #W.log
local asked = {} for r in W.req do asked[r] = true end
check("the script ends without a fault", (pcall(function() for _, f in W.unloads do f() end end))) W.ticks = {}
local once = true for r in asked do once = once and W.releases[r] == 1 end
check(held .. " held before, each released once", held > 0 and once)
if PENDING ~= "refused" then check("none held after: " .. count(W.req), count(W.req) == 0) end
check("the rest of the end is done: nothing of ours there, nothing hidden", ours() == 0 and next(W.hides) == nil and W.ent["CRIB____________"].vis and W.volumes == 0 and W.sets == 0)
local said = 0 for i = lines + 1, #W.log do if string.find(W.log[i], "on its way", 1, true) then said += 1 end end
check("one line about it at most: " .. said, said == (if PENDING == "arrived" then 0 else 1))
if PENDING == "arrived" then check("nothing was let go of unseen", #W.loose == 0) end
-- What no script can prevent: VISE's release does not stop the title, so what was on its way is still made, under the floor. Not counted as right, only said.
if #W.loose > 0 then print("note   the title still makes " .. #W.loose .. " after the end, 4 m under the floor") end
for _, b in W.bad do check(b, false) end
print(if bad == 0 then "ALL OK" else bad .. " WRONG")
