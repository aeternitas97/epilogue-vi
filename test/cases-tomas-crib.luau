-- He keeps his height in the crib, and the crib is found when the title's list leaves it out. Run as cases-tomas-carry.luau.
local W, bad = TW, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local her = W.ent[W.player]
local function he() for _, e in W.ent do if e.kind == "tomas" then return e end end return nil end
local function lies() local e = he() return e ~= nil and e.vis and e.on == nil and math.abs(e.z - 7.103) < 0.05 end
local function press(t) if not W.wait(function() return W.prompts[1] ~= nil and W.prompts[1].text == t end, 25) then return false end W.press = true W.run(0.1) return true end
local function ours() local n = 0 for _, e in W.ent do if MODELED[e.kind] and not e.home then n += 1 end end return n end
MODELED = { crib = true, teddy = true, plant = true }
local function lines(words) local n = 0 for _, m in W.log do if string.find(m, words, 1, true) then n += 1 end end return n end
local function away() her.x, her.y = -2000, -5000 end
local function back() her.x, her.y, her.z, her.h, W.room = -2352.6, -5526.4, 6.92, 1.25, 140545 end

-- the title wakes him: his gravity is on again, he would sink out of his clip's height
local function woken() local e = he() e.light = false W.steadied = 0 W.run(0.1) return e.light == true and W.steadied > 0 end
W.wait(lies, 15) check("he lies, without gravity", lies() and he().light == true)
check("woken by the title: switched off again in the next frames", woken())
back() check("picked up", press("PICK UP")) W.steadied = 0
W.wait(function() local e = he() return e and e.on ~= nil end, 30) W.run(3) check("... from the press on it is left alone, also in her arms", he().on ~= nil and W.steadied == 0)
W.menu.feeding(true) W.wait(function() return W.x ~= nil and W.x.text == "FEED" end, 25) W.pressx = true W.run(10) check("... and while she feeds him", W.steadied == 0) W.run(25) W.menu.feeding(false)
back() check("laid down", press("LAY DOWN")) W.run(14) check("... he lies", lies()) check("... and keeps his height again", woken())

-- back from far away: the title's list leaves the crib out
for _, way in { { "listed as ever" }, { "not listed", "unlisted" }, { "not listed, no handle from the title", "unlisted", "nohandle" } } do
    away() W.run(12) check("far away: he is gone, the title's things are shown again", he() == nil and ours() == 0 and next(W.hides) == nil and W.ent["CRIB____________"].vis and W.ent["TEDDY___________"].vis and W.ent["PLANT___________"].vis)
    for i = 2, 3 do if way[i] then W[way[i]] = true end end
    back() check("back, " .. way[1] .. ": he lies there", W.wait(lies, 30)) check("... all three moved, the title's hidden", ours() == 3 and not W.ent["CRIB____________"].vis and not W.ent["TEDDY___________"].vis and not W.ent["PLANT___________"].vis)
end
check("the log tells the two apart", lines("the title's crib: stands, not in its list") >= 1 and lines("the title's crib: in its list") >= 1)
away() W.run(12) W.nopool = true W.log = {} back() W.run(40) check("it stands, but nobody hands it out: nobody, nothing hidden", he() == nil and ours() == 0 and next(W.hides) == nil)
check("... said once, not again and again: " .. #W.log .. " lines", lines("does not hand it out") == 1 and #W.log < 8)
W.unlisted, W.nohandle, W.nopool = nil, nil, nil check("... once it is handed out: he is there", W.wait(lies, 30))
away() W.run(12) W.unlisted, W.bare = true, true back() W.run(30) check("the house without its crib: nobody", he() == nil and ours() == 0) W.unlisted, W.bare = nil, nil check("... its things come later: he is there", W.wait(lies, 30))
W.menu.on(false) W.run(1) check("switched off: gone", he() == nil and ours() == 0) W.menu.on(true) W.wait(lies, 20)
for _, f in W.unloads do f() end check("script end: gone, all shown", he() == nil and ours() == 0 and next(W.hides) == nil)
for _, b in W.bad do check(b, false) end print("== wrong " .. bad)
