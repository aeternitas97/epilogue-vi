-- The third way to put words into a list: set texts under names of our own. luau-check world.luau SCRIPT cases-third.luau
-- SETS before world.luau: nil = free as the script starts; "full" = used up before it; "late" = not ready in the first 5 s; "none" = not in this VISE
local W, bad = World, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local ID = { motel = 0x25DAB739, tower = 0xE8E19F36 }
local logged, vise_log = {}, vise.log
vise.log = function(m) table.insert(logged, m) vise_log(m) end
local function lines(words) local n = 0 for _, m in logged do if string.find(m, words, 1, true) then n += 1 end end return n end
local function note(key) return string.match(";" .. (W.blob or "") .. ";", ";" .. key .. "=(%w+);") end
local function questions() local n = 0 for _, p in W.pages do if string.find(p, "question: ", 1, true) then n += 1 end end return n end
local function walk(n) for _ = 1, n do W.x += 2 W.seconds(1) end end
-- As VISE has them: 4096 names for all mods; a name once taken stays taken and can always be given other words; 1 to 255 bytes, no control characters.
local texts, taken, sets = {}, 0, 0
local late = SETS == "late"
local function set(name, words)
    assert(type(name) == "number" and name > 0 and name < 2 ^ 32 and (name < 0x4C41424D or name > 0x4C41524D), "no name")
    assert(#words >= 1 and #words <= 255 and not string.find(words, "%c"), "no words")
    if late then return false, "unavailable" end
    if texts[name] == nil then if taken >= 4096 then return false, "out of memory" end taken += 1 end
    texts[name] = words sets += 1 return true
end
local function fill() while taken < 4096 do taken += 1 texts["other " .. taken] = "x" end end
local nokey, held = true, 0
vise.gameui.text_key = function(words) if nokey then return false, "no key left" end held += 1 texts[0x4C41424D + held] = words return 0x4C41424D + held end
vise.gameui.text_key_release = function() held -= 1 return true end
if SETS ~= "none" then vise.gameui.text_set = set end
if SETS == "full" then fill() end
local function row(i) local r = W.ask and W.ask.options[i] return if type(r) == "number" then texts[r] else r end
local function clear() W.pages, W.hints = {}, {} table.clear(logged) end
local function answer(n) W.seconds(2) local a = W.ask W.ask = nil if a then if n then a.on_select(n) else a.on_cancel() end end end
local gen = 9700
local function start(blob)
    gen += 1 W.gen, W.blob, W.ask, W.homes, W.who = gen, blob, nil, { [ID.tower] = true }, 0xD058819F
    W.faded = false W.seconds(0.3) W.faded = true walk(5)
end
local HOME = "v1;on=1;asked=0;over=1;rebuilt=1;back=stay;held.last=321"
local THIRD = "a question's list opened the third way (set texts): no label left in ListMenu.LABEL_POOL for row 1; the second way: no text key: no key left"
W.config({ enabled = true, house = true, saves = true })

W.seconds(1)
if SETS == nil then
    check("the names are taken as the script starts", taken == 12 and sets == 12) walk(70) check("... once", sets == 12) fill()
    clear() start(HOME) local plain = table.clone((W.ask or { options = {} }).options)
    check("a label for each row: words, nothing set", #plain > 2 and type(plain[1]) == "string" and sets == 12) answer(1)
    W.noask, nokey = "words", false clear() start(HOME) check("no labels: text keys, nothing set", W.ask ~= nil and row(1) == plain[1] and sets == 12 and lines("opened the second way") == 1) answer(1) check("... given back", held == 0)
    nokey = true clear() start(HOME) local same = W.ask ~= nil and #W.ask.options == #plain and type(W.ask.options[1]) == "number" for i, r in plain do same = same and row(i) == r end
    check("neither, and all names used up by others: it opens with ours, the same rows", same) check("... said, with both reasons", lines(THIRD) == 1 and lines("did not open") == 0) check("... one page", questions() == 1 and W.ask ~= nil and W.ask.body == nil)
    local motel, key for i, r in plain do if string.find(r, "Motel", 1, true) then motel = i end if string.find(r, "Key Lento", 1, true) then key = i end end
    answer(motel) check("an answer counts", note("home") == "motel" and note("asked") == "1")
    clear() W.home_action() walk(2) check("the next list: its own rows", W.ask ~= nil and row(1) == plain[1]) answer(nil)
    clear() start((string.gsub(HOME, "rebuilt=1", "rebuilt=0"))) for i = 1, 12 do if row(i) and string.find(row(i), "75,000", 1, true) then key = i end end answer(key) walk(2)
    check("a list right behind another: new words in the same names", W.ask ~= nil and row(1) == "Not now" and row(2) == "Rebuild it") answer(1)
    clear() for _ = 1, 5 do start(HOME) answer(1) end check("five more: never given up", lines("did not open") == 0 and lines("given up") == 0 and lines(THIRD) >= 5)
    W.noask = true clear() start(HOME) walk(40) check("all three fail: three tries, then given up", questions() == 3 and lines("the third way: no label left in ListMenu.LABEL_POOL for row 1") == 4 and lines("are given up") == 1)
elseif SETS == "late" then
    check("not ready: said once", lines("set texts for lists: 0 of 12 held, no set text: unavailable") == 1) W.seconds(4) late = false W.seconds(2) check("... then all are held", taken == 12 and lines("all held now") == 1) fill()
    W.noask = "words" clear() start(HOME) check("the third way opens", W.ask ~= nil and lines(THIRD) == 1)
else
    local why = if SETS == "full" then "no set text: out of memory" else "this VISE has no set texts"
    check("none to be had: said once", lines("set texts for lists: 0 of 12 held, " .. why) == 1) walk(70) check("... and not again", lines("set texts for lists") == 1)
    clear() start(HOME) check("the first way opens all the same", W.ask ~= nil and type(W.ask.options[1]) == "string") answer(1)
    W.noask, nokey = "words", false clear() start(HOME) check("... and the second", W.ask ~= nil and lines("opened the second way") == 1) answer(1)
    nokey = true clear() start(HOME) walk(40) check("all three fail: three tries, then given up", questions() == 3 and lines("a question did not open: no label left in ListMenu.LABEL_POOL for row 1; the second way: no text key: no key left; the third way: " .. why) == 3 and lines("are given up") == 1)
end

-- the bed's own list is no question: it does not count
W.noask, nokey = nil, true clear() W.ask = nil W.home_action() walk(2) answer(1) -- the count begins anew
start("v1;on=1;asked=1;over=1;rebuilt=1;back=stay;held.last=321;home=keylento;open.keylento=1") W.homes[0x4FDF20E8] = true
W.still, W.x, W.y, W.z, W.clock = true, -2353, -5534.3, 6.9, 16 W.seconds(6)
W.noask = true vise.gameui.text_set = nil clear() local times = 0
for _ = 1, 5 do W.wait = nil for _ = 1, 20 do if W.prompt == nil then W.seconds(1) end end if W.prompt then times += 1 W.prompt.press() W.seconds(8) end end
check("the bed's list fails " .. times .. " times: she gets up each time", times == 5 and W.ask == nil and W.lies == nil and lines("a question did not open") == 5)
check("... not given up, nothing said", lines("given up") == 0 and #W.hints == 0)
W.noask = nil start(HOME) W.still = nil walk(5) check("... and a question asks by itself", W.ask ~= nil)
check("no unknown calls", next(W.unknown) == nil) print(if bad == 0 then "ALL OK" else bad .. " WRONG")
