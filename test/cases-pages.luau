-- Hints and questions open the same page of the title. Two in one moment leave the pause menu without its buttons (seen in the game with
-- two hints in one step), so there is never more than one in a step, whatever is pressed or answered.
local W = World
W.pages = {}
local seen, gen, most, pages, twice = {}, 900, 0, 0, 0
local function tick(name, n)
    for _ = 1, n do
        table.clear(W.pages) W.seconds(0.1) most = math.max(most, #W.pages) pages += #W.pages
        if #W.pages > 1 then local k = name .. " => " .. table.concat(W.pages, "  +  ") if not seen[k] then seen[k] = true print(string.sub(k, 1, 330)) end end
    end
end
local LAST, preci = "0x4D0E3FF1A1FCBC11" .. "0x468A8EEBA39C6198", vise.joaat("bil_preci")
local function start(blob, walk)
    W.on, W.flags = { [LAST] = true }, { [preci] = 0x141 }
    gen += 1 W.gen, W.blob, W.ask, W.hints, W.homes, W.sent = gen, blob, nil, {}, {}, {} W.mission = false
    W.faded = false W.seconds(0.3) W.faded = true if walk then for _ = 1, 5 do W.x += 2 tick("walking after a load", 15) end end
end
local function answer(name, n) if W.ask then local a = W.ask W.ask = nil table.clear(W.pages) a.on_select(n) most = math.max(most, #W.pages) if #W.pages > 1 then print(name .. " answered => " .. table.concat(W.pages, "  +  ")) end tick(name .. ", after answer " .. n, 80) end end
for _, all in { false, true } do for _, free in { false, true } do
    local tag = (if all then "all homes on, " else "") .. (if free then "free rebuild, " else "")
    W.config({ enabled = true, early = false, all = all, free = free })
    for _, blob in { "v1;on=0;asked=0;over=1;rebuilt=0", "v1;on=0;asked=0;over=1;rebuilt=1", "v1;on=0;asked=1;over=1;rebuilt=1;home=motel;back=stay", "v1;on=1;asked=1;over=1;rebuilt=1;home=motel;back=stay;held.last=321", "v1;on=1;asked=0;over=1;rebuilt=0;back=stay;held.last=321", "v1;on=0;asked=0;over=1;rebuilt=0;back=stay" } do
        start(string.gsub(blob, "over=1", "over=0"), true) if W.start_action then W.start_action() tick(tag .. "start by hand", 80) answer(tag .. "start by hand, first question", 2) answer(tag .. "start by hand, second question", 2) answer(tag .. "start by hand, third question", 2) end
        for a1 = 1, 2 do for a2 = 1, 3 do
            local n = tag .. "[" .. blob .. "] "
            start(blob, true) tick(n .. "loaded, walking", 60) answer(n .. "first question", a1) answer(n .. "second question", a2) answer(n .. "third question", 2) W.home_action() tick(n .. "pick a home pressed", 30) answer(n .. "a home picked", 3)
            W.config({ enabled = false }) tick(n .. "epilogue off", 40) W.config({ enabled = true }) tick(n .. "epilogue on again", 60) answer(n .. "on again, question", 2)
            W.config({ all = not all }) tick(n .. "all homes switched", 30) W.config({ all = all }) tick(n .. "all homes switched back", 30)
        end end
    end
    W.config({ early = true }) start("v1;on=0;asked=0;over=0;rebuilt=0", true) tick(tag .. "early start on", 60) answer(tag .. "early, question", 2) W.config({ early = false }) tick(tag .. "early start off", 60) W.config({ early = true, all = not all }) tick(tag .. "early and all homes in one go", 60)
end end

-- From the ending on, as it is played.
local function go(name, blob, ending, how)
    gen += 1 W.gen, W.blob, W.ask, W.hints, W.homes, W.sent, W.mission = gen, blob, nil, {}, {}, {}, false
    W.on, W.flags, W.tags = {}, {}, {}
    if not ending then W.on, W.flags, W.tags = { [LAST] = true }, { [preci] = 0x141 }, { [0x1438F539] = true } end
    W.config({ enabled = how ~= "installed off", early = false, all = how == "all", free = false }) W.faded = false W.seconds(0.3) W.faded = true
    local t, doubles, line = 0, 0, {}
    if ending then for _ = 1, 200 do W.seconds(0.1) W.x += 0.15 end W.on, W.flags, W.tags = { [LAST] = true }, { [preci] = 0x141 }, { [0x1438F539] = true } end
    if how == "stands still first" then W.seconds(30) end
    for i = 1, 900 do
        table.clear(W.pages) W.seconds(0.1) W.x += 0.15 t += 0.1
        if i == 20 and how == "by hand" then W.start_action() end
        if #W.pages > 0 then local s = {} for _, p in W.pages do table.insert(s, string.sub(p, 1, 34)) end table.insert(line, string.format("%.1f s: %s", t, table.concat(s, " + "))) if #W.pages > 1 then doubles += 1 end end
        if W.ask and i % 60 == 0 then local a = W.ask W.ask = nil a.on_select(if string.find(a.body or "", "Has your") then 2 elseif string.find(a.body or "", "Where do you") then 3 else 1) end
    end
    local rests = 0
    for _, h in W.hints do if string.find(h, "The story rests", 1, true) then rests += 1 end end
    twice = math.max(twice, rests) most = math.max(most, if doubles > 0 then 2 else 0) if doubles > 0 then print(name .. ": " .. table.concat(line, " ; ")) end
end
go("finishes the story with the mod in", "v1;on=0;asked=0;over=0;rebuilt=0", true)
go("... all homes on", "v1;on=0;asked=0;over=0;rebuilt=0", true, "all")
go("loads a finished save, walks at once", "v1;on=0;asked=0;over=0;rebuilt=0", false)
go("... stands still first", "v1;on=0;asked=0;over=0;rebuilt=0", false, "stands still first")
go("... all homes on", "v1;on=0;asked=0;over=0;rebuilt=0", false, "all")
go("... starts by hand", "v1;on=0;asked=0;over=0;rebuilt=0", false, "by hand")
go("epilogue was off, on again, home picked", "v1;on=0;asked=1;over=1;rebuilt=0;home=motel;back=stay", false)
go("running for long, loads", "v1;on=1;asked=1;over=1;rebuilt=0;home=motel;back=stay;held.last=321;open.motel=1", false)
go("running, all homes on, loads", "v1;on=1;asked=1;over=1;rebuilt=0;home=motel;back=stay;held.last=321;open.motel=1", false, "all")

print((if most == 1 then "ok    " else "WRONG ") .. pages .. " pages, at most " .. most .. " at once")
print((if twice == 1 then "ok    " else "WRONG ") .. "the story rests: said " .. twice .. " time(s) at most in a savegame")
print(if most == 1 and twice == 1 then "ALL OK" else "WRONG")
