-- SPOILERS. The mod, VISE or another mod misbehaves: what is ours stops by itself and says so. luau-check CASE.luau world.luau SCRIPT cases-guard.luau; CASE = one of those below
local W, bad = World, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local ID = { keylento = 0x4FDF20E8, motel = 0x25DAB739, tower = 0xE8E19F36 }
local LUCIA, JASON = 0xD058819F, 0x072B3FF4
local LAST = "0x4D0E3FF1A1FCBC11" .. "0x468A8EEBA39C6198"
local PAGE, STORY = "a part of the mod stopped after an error", "the main part of the mod stopped after an error"
local function note(key) return string.match(";" .. (W.blob or "") .. ";", ";" .. key .. "=(%w+);") end
local function hinted(words) local n = 0 for _, h in W.hints do if string.find(h, words, 1, true) then n += 1 end end return n end
local function logged(words) local n = 0 for _, l in W.logs or {} do if string.find(l, words, 1, true) then n += 1 end end return n end
local function walk(n) for _ = 1, n do W.x += 2 W.seconds(1) end end
local function asked(words) return W.ask ~= nil and W.ask.body ~= nil and string.find(W.ask.body, words, 1, true) ~= nil end
local function pick(n) W.seconds(2) local a = W.ask W.ask = nil if a then a.on_select(n) end W.seconds(0.2) end
local gen = 100
local NOTES = "v1;on=1;asked=1;over=1;rebuilt=1;back=stay;held.last=321"
local ASKS = string.gsub(NOTES, "asked=1", "asked=0")
local AT_HOME = NOTES .. ";home=motel;open.motel=1;shut.tower=1;atx=94635;aty=103481"
local function start(blob, who, homes)
    gen += 1 W.gen, W.blob, W.ask, W.hints, W.logs, W.homes, W.who = gen, blob, nil, {}, {}, homes or { [ID.tower] = true }, who or LUCIA
    W.faded = false W.seconds(0.3) W.faded = true walk(5)
end
-- Loaded, and the title puts them into the Penthouse: our dark, on the way home.
local function on_the_way()
    gen += 1 W.still, W.faded, W.gen, W.blob, W.homes, W.hints, W.logs, W.who = true, false, nil, AT_HOME, { [ID.tower] = true }, {}, {}, LUCIA
    W.x, W.y, W.z = -5365, 3481, 66 W.seconds(1) W.gen = gen W.seconds(0.2) W.x, W.y, W.z = 4, -947, 189 W.seconds(1.5)
    check("(on the way home, in our dark)", W.black == true and W.frozen == true and W.x < -5000)
end
local mission, native, emit = vise.story.is_mission_active, vise.native.call, vise.events.emit
local function raises(on) vise.story.is_mission_active = if on then function() error("no story") end else mission end
local function without_end(name) vise.native.call = if name then function(id, ...) if id == name then W.endless() end return native(id, ...) end else native end
W.config({ enabled = true, saves = true })

if CASE == "dark" then -- A1, while our dark is up
    on_the_way() W.faulty = true raises(true) W.seconds(1) raises(false) W.seconds(1)
    check("errors on the way home: not black, not frozen", not W.black and not W.frozen)
    W.faded = true W.seconds(20) check("... one page", hinted(PAGE) == 1 and hinted(STORY) == 0)
    check("... the log names the part that failed on the way home", logged("part the way home: error 1: ") == 1) check("... one failed three times: off, in the log once", logged("is off for this game start: 3 errors, last: ") == 1)
    check("... the tick goes on", W.ended == nil)
    W.seconds(30) check("... no more of it", hinted(PAGE) == 1 and not W.black)
    W.hints = {} W.config({ home = "keylento" }) W.seconds(3) check("... the other parts work: another home", note("home") == "keylento" and W.homes[ID.keylento] == true)
    W.config({ enabled = false }) W.seconds(3) check("... switched off: the missions are back", W.on[LAST] == true and note("held.last") == nil)
elseif CASE == "play" then -- A1, in free play
    start(AT_HOME) W.seconds(5) W.hints = {} W.faulty = true raises(true) W.seconds(10)
    check("the story's part fails: off, in the log once", logged("part story is off for this game start: 3 errors, last: ") == 1) check("... three lines before it", logged("part story: error ") == 3)
    W.seconds(40) check("... its page, once", hinted(STORY) == 1) check("... the other page once at most", hinted(PAGE) <= 1) check("... the tick goes on", W.ended == nil)
    check("... the missions are still held", note("held.last") ~= nil and W.on[LAST] ~= true)
    W.hints = {} W.enabled_toggle(false) W.seconds(3) check("Epilogue off: the missions are back, though it still fails", W.on[LAST] == true and note("held.last") == nil and note("on") ~= "1")
    check("... the homes too", W.homes[ID.tower] == true and W.homes[ID.motel] ~= true) check("... said, and saved", hinted("Switched off: the last main missions are back") == 1 and W.saves == 1)
    W.seconds(30) check("... once", hinted("Switched off") == 1 and W.saves == 1) raises(false)
elseif CASE == "twice" then -- two errors, and then none
    start(AT_HOME) W.hints = {} W.faulty = true raises(true) W.seconds(0.1) for _ = 1, 20 do if logged("part story: error 1") > 0 then break end W.seconds(0.1) end raises(false) W.seconds(20)
    check("one error of the story's part: it goes on", logged("part story: error ") == 1 and logged("part story is off") == 0 and hinted(STORY) == 0)
    W.config({ enabled = false }) W.seconds(6) check("... switched off as ever", W.on[LAST] == true and hinted("Switched off") == 1 and W.saves == 1)
elseif CASE == "library" then -- what is told to the library fails
    start(AT_HOME) W.hints = {} W.faulty = true vise.events.emit = function() error("no events") end W.seconds(20)
    check("its news fail: three lines, tried again, one page", logged("part the library's news: error ") == 3 and logged("is off") == 0 and hinted(PAGE) == 1)
    W.config({ home = "keylento" }) W.seconds(3) check("... the story's part goes on", note("home") == "keylento")
    W.sent = {} vise.events.emit = emit W.seconds(2) check("... and the news too, once they can", W.sent["epilogue_vi:partner"] ~= nil)
    W.config({ enabled = false }) W.seconds(3) check("... switched off: the missions are back", W.on[LAST] == true)
elseif CASE == "questions" then -- an error in the part with the lists
    start(ASKS) walk(20) check("(a question is there)", asked("Where do you want to live")) W.hints, W.pages = {}, {}
    W.faulty = true W.row = "no number" W.stick = vise.joaat("INPUT_GAME_MENU_UP") W.seconds(0.3) W.stick = nil W.seconds(0.5)
    check("an error there: off at the first, the list is closed", logged("part questions is off for this game start: 1 errors, last: ") == 1 and W.ask == nil)
    W.row = nil walk(60) check("... its page once", hinted("its questions and prompts stopped after an error") == 1) check("... no question by itself", #W.pages == hinted("") and W.ask == nil and note("asked") ~= "1")
    W.hints = {} W.home_action() walk(15) check("... by hand: no list, the page", W.ask == nil and hinted("its questions and prompts stopped") == 1)
    W.home_motel_action() walk(3) check("... a home's row works", note("home") == "motel") walk(12)
    W.hints = {} W.enabled_toggle(false) W.seconds(5) check("... Epilogue off works, and says so", W.on[LAST] == true and hinted("Switched off") == 1)
elseif CASE == "endless" then -- VISE's limit of steps: it ends the handler, and no pcall helps
    on_the_way() W.faulty = true without_end("ENTITY::HAS_COLLISION_LOADED_AROUND_ENTITY") W.seconds(3)
    check("VISE ended the tick on the way home: the next handler goes on", W.ended == 1 and logged("part the way home: error 1: VISE ended the tick in it") == 1)
    check("... not black, not frozen", not W.black and not W.frozen) without_end() W.faded = true W.seconds(20) check("... once is no reason to stop it", hinted(PAGE) == 0)
    without_end("PLAYER::_GET_PARTNER_PED") W.seconds(20) check("the same in another part, three times: off", W.ended == 4 and logged("part the ankle monitor is off for this game start: 3 errors") == 1 and hinted(PAGE) == 1)
    W.config({ enabled = false }) W.seconds(3) check("... switched off: the missions are back", W.on[LAST] == true) W.seconds(20) check("... no handler more is lost", W.ended == 4)
elseif CASE == "unload" then -- an error while giving back at the end
    on_the_way() W.faulty = true vise.events.emit = function() error("no events") end pcall(W.unload, "removed")
    check("taken out while the library can't be told: not black, not frozen", not W.black and not W.frozen)
    check("... the missions are back", W.on[LAST] == true and note("held.last") == nil) check("... the homes too", W.homes[ID.tower] == true and W.homes[ID.motel] ~= true)
    check("... the log says what failed", logged("part the library's news: error while giving back") == 1)
elseif CASE == "list" then -- A2
    for _, why in { "a mission", "the dark", "death" } do
        local function on(yes) if why == "a mission" then W.mission = yes elseif why == "the dark" then W.faded = not yes else W.dead = yes end end
        start(ASKS) walk(20) check("(" .. why .. ": a question is there)", asked("Where do you want to live"))
        on(true) W.seconds(1.5) check(why .. ": the question is gone, nothing answered", W.ask == nil and note("asked") ~= "1" and note("home") == nil and logged("a question was closed: " .. why) == 1)
        W.off = {} W.seconds(2) check("... the game's buttons are free", next(W.off) == nil)
        on(false) walk(5) check("... over: not at once", W.ask == nil) walk(12) check("... then asked again", asked("Where do you want to live")) pick(1)
    end
    local bank = W.bank start((string.gsub(ASKS, "rebuilt=1", "rebuilt=0")), nil, { [ID.tower] = true }) walk(20) W.seconds(2)
    for i, label in W.ask.options do if string.find(label, "Key Lento", 1, true) then pick(i) break end end W.seconds(2) check("(the rebuild: a question)", asked("Rebuild Key Lento"))
    W.mission = true W.seconds(2) check("... a mission: gone, nothing paid", W.ask == nil and W.bank == bank and note("rebuilt") ~= "1" and note("home") == nil) W.mission = false
    W.seconds(1) check("... the player can go on", W.ask == nil or not asked("Rebuild"))
elseif CASE == "wheel" then -- A3
    W.still = true start(AT_HOME .. ";fate=b;washome=kept", JASON) W.config({ canon = true }) W.seconds(900)
    check("the word about the wheel: three times in 15 minutes (" .. hinted("with the character wheel") .. ")", hinted("with the character wheel") == 3)
    check("... the third names the switch", hinted("with the character wheel. You can also switch True Canon Endings off in the mod menu.") == 1 and logged("came three times") == 1)
    start(AT_HOME .. ";fate=b;washome=kept", JASON) W.seconds(900) check("... after a load again", hinted("with the character wheel") == 3)
elseif CASE == "tower" then -- A4
    W.config({ all = true, canon = true }) start(NOTES .. ";home=motel;open.motel=1") W.seconds(20) W.hints = {} start(NOTES .. ";home=motel;open.motel=1")
    for _ = 1, 12 do W.homes[ID.tower] = true W.seconds(15) end
    check("another mod opens the Penthouse again and again: the page once (" .. hinted("The Penthouse is closed while") .. ")", hinted("The Penthouse is closed while") == 1)
    check("... it is closed each time", W.homes[ID.tower] ~= true)
elseif CASE == "sent" then -- A5
    on_the_way() local spent = 1.5
    for i = 1, 600 do if W.x > -5000 and not W.black and not W.frozen then break end W.x, W.y, W.z = 4, -947, 189 W.seconds(0.1) spent += 0.1 end
    check(string.format("sent back in every frame: given up after %.0f s", spent), spent < 20 and not W.black and not W.frozen)
    check("... in the log", logged("something else keeps moving them, put there 40 times: given up") == 1) check("... nothing said in the dark", #W.hints == 0)
    W.faded = true W.seconds(30) check("... then the page, once", hinted("could not bring you home: something else keeps moving you") == 1) check("... and left alone", W.x == 4 and not W.black and not W.frozen)
elseif CASE == "give-up" then -- three lists that do not open, with nothing held
    local LONG = "The last missions stay held; switch Epilogue off"
    local function press() for _ = 1, 3 do W.start_action() walk(12) end end
    W.noask = true start("v1;on=0;asked=0;over=0;rebuilt=0") W.tags = { [0x887AFA04] = true } W.on[LAST] = true W.hints = {} press() walk(20)
    check("Start the epilogue now, nothing held: the short text", hinted("No choice was made. You can try again from the VISE menu.") == 1 and hinted(LONG) == 0) check("... nothing is held", note("on") ~= "1" and W.on[LAST] == true)
    check("... the cure behind it", hinted("text_label_max_overrides = 4096") == 1)
    start(NOTES) walk(5) W.hints = {} W.home_action() walk(20) check("with missions held: the long one", hinted(LONG) == 1)
end
check("no unknown calls", next(W.unknown) == nil)
for _, h in W.hints do if #h > 255 then check("a page too long for the game: " .. h, false) end end
print(if bad == 0 then "ALL OK" else bad .. " WRONG")
