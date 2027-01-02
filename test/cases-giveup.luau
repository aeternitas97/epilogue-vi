-- Lists that never open: three in a row, then nothing is asked by itself any more. luau-check world.luau SCRIPT cases-giveup.luau
local W, bad = World, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local ID = { motel = 0x25DAB739, tower = 0xE8E19F36 }
local TEXT = "Epilogue VI can't show its questions here: VISE could not set the answers' texts (see vise.log). No choice was made. The last missions stay held; switch Epilogue off in the menu to get them back. You can try again from the VISE menu."
local GIVEN_UP = "the questions are given up for this game start: 3 lists did not open (no label left in ListMenu.LABEL_POOL for row 1; the second way: this VISE has no text keys; the third way: this VISE has no set texts)"
local logged, vise_log = {}, vise.log
vise.log = function(m) table.insert(logged, m) vise_log(m) end
local function lines(words) local n = 0 for _, m in logged do if string.find(m, words, 1, true) then n += 1 end end return n end
local function note(key) return string.match(";" .. (W.blob or "") .. ";", ";" .. key .. "=(%w+);") end
local function said() local n = 0 for _, h in W.hints do if h == TEXT then n += 1 end end return n end
local function questions() local n = 0 for _, p in W.pages do if string.find(p, "question: ", 1, true) then n += 1 end end return n end
local function asked(words) return W.ask ~= nil and W.ask.body ~= nil and string.find(W.ask.body, words, 1, true) ~= nil end
local function walk(n) for _ = 1, n do W.x += 2 W.seconds(1) end end
local function clear() W.pages, W.hints = {}, {} table.clear(logged) end
local gen = 9000
local function start(blob)
    gen += 1 W.gen, W.blob, W.ask, W.homes, W.who = gen, blob, nil, { [ID.tower] = true }, 0xD058819F
    W.faded = false W.seconds(0.3) W.faded = true walk(5)
end
local OVER = "v1;on=0;asked=0;over=1;rebuilt=1"
local STAYS, HOME, WARNING = "v1;on=1;asked=0;over=1;rebuilt=1;back=stay;held.last=321", "Where do you want to live", "SPOILERS"
W.config({ enabled = true, house = true, saves = true })

-- the first start: two different questions could take turns
W.noask = true clear() start(OVER) walk(40)
check("three lists that do not open: " .. questions() .. " pages", questions() == 3)
local CURE = "in vise.ini under [vise] set text_label_max_overrides = 4096 and text_label_store_kib = 2048"
local function cured() local n = 0 for _, h in W.hints do if string.find(h, CURE, 1, true) then assert(#h <= 255) n += 1 end end return n end
check("... then the cure, on a page behind it, once", cured() == 1 and string.find(W.hints[#W.hints], CURE, 1, true) ~= nil and said() == 1) check("... and in the log", lines(CURE) == 1)
check("... said once", said() == 1) check("... logged once, with the reason", lines(GIVEN_UP) == 1 and lines("a question did not open: no label left in ListMenu.LABEL_POOL for row 1") == 3)
clear() walk(60) check("... then nothing for 60 s: " .. #W.pages .. " pages", #W.pages == 0)
check("... nothing is noted as chosen", note("back") == nil and note("asked") ~= "1" and note("home") == nil and note("fate") == nil and note("washome") == nil)
check("... the missions are held all the same", note("on") == "1")
clear() start(W.blob) walk(40) check("... nor after a load", questions() == 0 and said() == 0)

-- asked for by hand
clear() W.home_action() walk(40) check("Choose your home: one try", questions() == 1) check("... the text once more", said() == 1) check("... the usual line, given up only once", lines("a question did not open") == 1 and lines(GIVEN_UP) == 0)
clear() W.home_action() walk(40) check("... the next press: the same", questions() == 1 and said() == 1)
clear() W.ending_action() walk(40) check("Set your ending: one try", questions() == 1 and said() == 1) check("... nothing noted", note("fate") == nil and note("asked") ~= "1" and W.store.canon ~= true)

-- a list opens again
W.noask = nil clear() walk(30) check("they could open again: still nothing by itself", questions() == 0 and W.ask == nil)
W.ending_action() walk(2) check("... a press opens one", asked(WARNING)) check("... without the text", said() == 0)
do local a = W.ask W.ask = nil if a then a.on_select(1) end end walk(3) check("... once, not again behind its answer", not asked(WARNING)) walk(20) check("... and the questions go on by themselves", asked("The story is told"))
-- and the count begins anew
W.noask = true clear() start(STAYS) walk(50) check("three more in a row: the same again", questions() == 3 and said() == 1 and lines(GIVEN_UP) == 1)
W.noask = nil W.home_action() walk(2) check("... Choose your home opens", asked(HOME)) do local a = W.ask W.ask = nil if a then a.on_select(1) end end walk(2) check("... and its answer counts", note("asked") == "1")
-- two, then one that opens: not given up
W.noask = true clear() start(STAYS) walk(9) local two = questions() W.noask = nil walk(15) check("two that do not open (" .. two .. "), then one that does", two == 2 and asked(HOME)) check("... nothing said", said() == 0 and lines(GIVEN_UP) == 0)
W.noask = true start(STAYS) walk(9) check("... the count began anew", said() == 0 and lines(GIVEN_UP) == 0)
W.noask = nil W.home_action() walk(3) do local a = W.ask W.ask = nil if a then a.on_select(1) end end walk(30)
W.noask, W.nolabels = true, true clear() start(STAYS) walk(50) check("the game has no such labels: given up without the cure", said() == 1 and cured() == 0 and lines(CURE) == 0) W.nolabels = nil
check("no unknown calls", next(W.unknown) == nil) print(if bad == 0 then "ALL OK" else bad .. " WRONG")
