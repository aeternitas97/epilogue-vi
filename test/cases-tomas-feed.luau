-- FEED's words: a lent label, else a text key, else a set text. Run as cases-tomas-carry.luau.
local W, bad = TW, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local her = W.ent[W.player]
local function he() for _, e in W.ent do if e.kind == "tomas" then return e end end return nil end
local function lines(words) local n = 0 for _, m in W.log do if string.find(m, words, 1, true) then n += 1 end end return n end
local OWN, held, keys, texts = W.vise.joaat("epilogue_vi_feed"), 0, 0, {}
W.texts = texts
W.xhidden = true -- the prompt at the place is not shown: the corner is used
local nokey, noset = false, false
W.vise.gameui.text_key = function(words) if nokey then return false, "out of memory" end held += 1 keys += 1 texts[0x4C41424D] = words return 0x4C41424D end
W.vise.gameui.text_key_release = function(k) assert(k == 0x4C41424D) held -= 1 texts[k] = nil return true end
W.vise.gameui.text_set = function(n, words) assert(n == OWN) if noset then return false, "out of memory" end texts[n] = words return true end
W.wait(function() local e = he() return e ~= nil and e.vis end, 15) check("the place is taken as the script starts", texts[OWN] == "-")
her.x, her.y, her.z, her.h, W.room = -2352.6, -5526.4, 6.92, 1.25, 140545
W.wait(function() return W.prompts[1] ~= nil and W.prompts[1].text == "PICK UP" end, 25) W.press = true W.run(0.1) W.wait(function() local e = he() return e and e.on ~= nil end, 30)
local function feed() W.menu.feeding(false) W.run(3) W.log = {} W.menu.feeding(true) return W.wait(function() return W.x ~= nil and W.x.corner and W.x.text == "FEED" end, 25) end
check("a label: as ever, no key, nothing set", feed() and keys == 0 and texts[OWN] == "-" and W.label == nil and lines("its words") == 0)
W.nolabel = true check("none to lend: a text key", feed() and keys == 1) check("... given back at once, and said", held == 0 and lines("by a text key") == 1)
nokey = true check("no key either: the set text", feed() and texts[OWN] == "FEED") check("... said", lines("by a set text: no label could be lent, no text key (out of memory)") == 1)
W.pressx = true W.run(0.2) check("... a press feeds him", W.x == nil) W.run(35)
noset = true check("none of the three: no prompt, no fault", not feed() and W.x == nil and lines("none could be made") == 1 and lines("none: no label") == 1)
W.vise.gameui.text_key, W.vise.gameui.text_set = nil, nil check("a VISE without both: the same", not feed() and W.x == nil)
W.nolabel = nil check("labels again: the first way", feed()) check("no key kept", held == 0)
for _, b in W.bad do check(b, false) end print("== wrong " .. bad)
