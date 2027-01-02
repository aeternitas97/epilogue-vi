-- The second way to put words into a list: VISE's text keys, when no label is left to lend. luau-check world.luau SCRIPT cases-keys.luau
local W, bad = World, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local ID = { motel = 0x25DAB739, tower = 0xE8E19F36 }
local logged, vise_log = {}, vise.log
vise.log = function(m) table.insert(logged, m) vise_log(m) end
local function lines(words) local n = 0 for _, m in logged do if string.find(m, words, 1, true) then n += 1 end end return n end
local function note(key) return string.match(";" .. (W.blob or "") .. ";", ";" .. key .. "=(%w+);") end
local function questions() local n = 0 for _, p in W.pages do if string.find(p, "question: ", 1, true) then n += 1 end end return n end
local function walk(n) for _ = 1, n do W.x += 2 W.seconds(1) end end
-- VISE's text keys: the same words give the same key, held once more; a key that is not held can't be given back.
local words_of, held, made, api = {}, {}, 0, vise.gameui
local next_key = 0x4C41424D
local function text_key(words)
    if W.nokey and made >= W.nokey then return false, "out of memory" end
    made += 1
    for key, have in words_of do if have == words then held[key] += 1 return key end end
    words_of[next_key], held[next_key] = words, 1 next_key += 1 return next_key - 1
end
local function text_key_release(key) if (held[key] or 0) < 1 then return false, "not found" end held[key] -= 1 return true end
local function out() local n = 0 for _, k in held do n += k end return n end
local function offer(on) api.text_key, api.text_key_release = if on then text_key else nil, if on then text_key_release else nil end
local function row(i) local r = W.ask and W.ask.options[i] return if type(r) == "number" then words_of[r] else r end
local function clear() W.pages, W.hints, made = {}, {}, 0 table.clear(logged) end
local function answer(n) W.seconds(2) local a = W.ask W.ask = nil if a then if n then a.on_select(n) else a.on_cancel() end end end
local gen = 9500
local function start(blob)
    gen += 1 W.gen, W.blob, W.ask, W.homes, W.who = gen, blob, nil, { [ID.tower] = true }, 0xD058819F
    W.faded = false W.seconds(0.3) W.faded = true walk(5)
end
local HOME = "v1;on=1;asked=0;over=1;rebuilt=1;back=stay;held.last=321"
local SECOND = "a question's list opened the second way (text keys): no label left in ListMenu.LABEL_POOL for row 1"
W.config({ enabled = true, house = true, saves = true })

-- the first way works: the second is never touched
offer(true) clear() start(HOME) local plain = {} for i, r in (W.ask or { options = {} }).options do plain[i] = r end
check("labels to lend: the list is open with words", #plain > 2 and type(plain[1]) == "string") check("... no text key made", made == 0 and out() == 0) answer(1) check("... nor given back", lines("text keys") == 0)

-- none to lend: the same list with keys
W.noask = "words" clear() start(HOME) check("no label: the list opens with keys", W.ask ~= nil and type(W.ask.options[1]) == "number")
local same = W.ask ~= nil and #W.ask.options == #plain for i, r in plain do same = same and row(i) == r end
check("... the same rows", same) check("... one page, not two", questions() == 1 and W.ask ~= nil and W.ask.body == nil and W.ask.title == nil)
check("... said in the log, with the first way's reason", lines(SECOND) == 1 and lines("did not open") == 0) check("... a key for each row", out() == #plain)
local motel for i = 1, #plain do if string.find(plain[i], "Motel", 1, true) then motel = i end end
answer(motel) check("an answer: it is acted on", note("home") == "motel" and note("asked") == "1") check("... the keys are given back", out() == 0 and lines(`text keys given back: {#plain} of {#plain}`) == 1)
clear() start(HOME) answer(nil) check("cancelled: the first answer", note("asked") == "1" and note("home") == nil) check("... the keys are given back", out() == 0 and lines("text keys given back") == 1)
clear() W.home_action() for _ = 1, 30 do if W.ask == nil then W.seconds(0.1) end end do local a = W.ask W.ask = nil if a then a.on_select(2) end end W.seconds(1.5)
check("pressed in its first second: asked again with new keys", W.ask ~= nil and type(W.ask.options[1]) == "number" and out() == #plain and lines(SECOND) == 2) answer(1) check("... all given back", out() == 0)
clear() start(HOME) W.config({ enabled = false }) W.seconds(1.5) check("switched off: the list is closed, the keys given back", W.ask == nil and out() == 0 and lines("text keys given back") == 1) W.config({ enabled = true })
clear() start(HOME) local open = out() start(HOME) check("another savegame: given back, and asked there anew", open == #plain and lines("text keys given back") == 1 and out() == #plain) answer(1)

-- both fail
W.noask = true clear() start(HOME) walk(40) check("neither way: one failure each time, given up after three", questions() == 3 and lines("a question did not open: no label left in ListMenu.LABEL_POOL for row 1; the second way: no label left in ListMenu.LABEL_POOL for row 1") == 3 and lines("are given up") == 1) check("... no key is kept", out() == 0)
W.noask, W.nokey = "words", 2 clear() W.home_action() walk(3) check("the keys run out at the third row: did not open, and says so", W.ask == nil and lines("a question did not open: no label left in ListMenu.LABEL_POOL for row 1; the second way: no text key: out of memory") == 1) check("... those made are given back", out() == 0 and lines("text keys given back: 2 of 2") == 1)
W.nokey = nil clear() W.home_action() walk(2) check("... once there are some, a press opens it", W.ask ~= nil and out() == #plain) answer(1)
offer(false) clear() W.home_action() walk(2) check("a VISE without text keys: as before, and says so", W.ask == nil and lines("a question did not open: no label left in ListMenu.LABEL_POOL for row 1; the second way: this VISE has no text keys") == 1)

offer(true) clear() W.home_action() walk(2) check("the log says how many of the labels the game knows", lines("labels for lists: the game knows 12 of 12") == 1)
do local a = W.ask W.ask = nil if a then a.on_select(1) end end walk(2) W.nolabels = true clear() W.home_action() walk(2) check("... and when it has none of them", lines("labels for lists: the game knows 0 of 12") == 1) W.nolabels = nil answer(1) walk(2)

-- the script is loaded anew while a list is open
offer(true) clear() W.home_action() walk(2) local up = out() W.unload("reload") check("loaded anew: the keys are given back", up == #plain and out() == 0)
check("no unknown calls", next(W.unknown) == nil) print(if bad == 0 then "ALL OK" else bad .. " WRONG")
