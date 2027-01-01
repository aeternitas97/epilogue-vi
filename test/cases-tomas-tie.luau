local W, bad = TW, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local her = W.ent[W.player]
local function he() for _, e in W.ent do if e.kind == "tomas" then return e end end return nil end
local function lies() local e = he() return e ~= nil and e.vis and math.abs(e.z - 7.103) < 0.05 end
local function stand(x, y, h) for _ = 1, 20 do her.x += (x - her.x) * 0.3 her.y += (y - her.y) * 0.3 W.run(0.05) end her.x, her.y, her.h = x, y, h W.run(0.6) end
-- his place and turn as her chest sees them
local function seen() local e, H = he(), W.frame(her) local b, B = W.bone(if NOSPINE5 then 41 else 43) local C = W.mul(H, B) local x, y, z = W.on(H, W.size * b[1], W.size * b[2], W.size * b[3]) local d = { e.x - her.x - x, e.y - her.y - y, e.z - her.z - z } local M, o = W.frame(e), {}
  for c = 1, 3 do o[c] = d[1] * C[1][c] + d[2] * C[2][c] + d[3] * C[3][c] for k = 1, 3 do o[3 * c + k] = C[1][c] * M[1][k] + C[2][c] * M[2][k] + C[3][c] * M[3][k] end end return o end
local function off(a, b) local p, t = 0, 0 for i = 1, 12 do if i < 4 then p += (a[i] - b[i]) ^ 2 else t = math.max(t, math.abs(a[i] - b[i])) end end return math.sqrt(p), t end
W.wait(lies, 15)
if NOSPINE5 then W.index[W.vise.joaat("SKEL_Spine5")] = nil end
if NOBONES then W.index = { [W.vise.joaat("PH_R_Hand")] = 7 } end
if TIELATE then W.tielate = true end
stand(-2352.6, -5526.4, 1.25) W.press = true
local before W.wait(function() local e = he() if e.on ~= nil then return true end before = seen() return false end, 25) -- steps of 0.1 s: the last look before the tie
check("she carries him", he().on ~= nil)
local p, t = off(before, seen()) check(string.format("the tie moves him %.1f mm and turns him %.3f", p * 1000, t), (TIELATE or p < 0.006) and t < 0.02)
if not (NOBONES or TIELATE) then
  local most, turned, from = 0, 0, seen()
  for i = 1, 90 do W.sway = math.sin(i * 0.35) her.x += 0.015 her.y -= 0.01 her.h += 0.02 W.run(0.04) local a, b = off(from, seen()) most, turned = math.max(most, a), math.max(turned, b) end
  check(string.format("walking: he leaves her chest by at most %.1f mm, turn %.3f", most * 1000, turned), most < 0.006 and turned < 0.02)
end
W.sway = 0.7 W.run(3) check("still carried while she stands", he().on ~= nil)
stand(-2352.5, -5526.5, 1.21) W.sway = 0.5 W.press = true W.run(16) check("LAY DOWN lays him down, upright again", lies() and he().m == nil)
for _, b in W.bad do check(b, false) end print("== wrong " .. bad)
