-- A home's row in the menu against the same answer in the list. luau-check [LIB.luau] world.luau SCRIPT cases-rows.luau; LIB = true: with the library
local W, bad = World, 0
local function check(what, ok) if not ok then bad += 1 end print((if ok then "ok    " else "WRONG ") .. what) end
local KEYS = { "keylento", "motel", "bayside", "hotel", "tower" }
local ID = { keylento = 0x4FDF20E8, motel = 0x25DAB739, bayside = 0x33D5374F, hotel = 0x23901020, tower = 0xE8E19F36 }
local LABEL = { keylento = "Key Lento", motel = "Starlet Motel", bayside = "Bayside Apartment", hotel = "Y Hotel", tower = "Penthouse" }
local PRICE = "Rebuilding Key Lento costs $75,000 from your bank account. Press the row again within 15 seconds to pay and move in."
local AGAIN = "That was not possible just then, and your home was not changed. Press the row again."
local logged, vise_log = {}, vise.log
vise.log = function(m) table.insert(logged, m) vise_log(m) end
local function lines(words) local n = 0 for _, m in logged do if string.find(m, words, 1, true) then n += 1 end end return n end
local function said(words) local n = 0 for _, h in W.hints do if string.find(h, words, 1, true) then n += 1 end end return n end
local function note(key) return string.match(";" .. (W.blob or "") .. ";", ";" .. key .. "=(%w+);") end
local function flat(t) local s = {} for k, v in t do table.insert(s, tostring(k) .. "=" .. tostring(v)) end table.sort(s) return table.concat(s, ",") end
local function notes() local s = string.split((string.gsub(W.blob or "", ";at[xy]=%d+", "")), ";") table.sort(s) return table.concat(s, ";") end
-- notes(): without the place where the player happened to stand.
-- All that counts afterwards: the notes, the homes, the marks, the deeds, the money, what was said, and the log without the answers.
local function state()
    local log = {} for _, m in logged do if not string.find(m, "epilogue_vi: answer ", 1, true) then table.insert(log, (string.gsub(m, "savegame %d+", "savegame"))) end end
    return table.concat({ notes(), flat(W.homes), flat(W.seen), flat(W.tags), flat(W.deeds), W.bank, table.concat(W.hints, "|"), table.concat(log, "|") }, "\n")
end
local gen = 5000
local function start(blob, homes, canon)
    gen += 1 W.config({ enabled = true, canon = canon == true, free = false, all = false }) W.seconds(20)
    W.faded = false W.gen, W.blob, W.ask, W.bank = gen, blob, nil, 100000 W.homes, W.seen, W.tags, W.deeds, W.places = {}, {}, {}, {}, {}
    W.who, W.still = 0xD058819F, true for _, key in homes do W.homes[ID[key]] = true end
    W.x = 0 W.seconds(0.3) W.faded = true for _ = 1, 5 do W.x += 2 W.seconds(1) end W.seconds(20)
    W.hints, W.pages = {}, {} table.clear(logged)
end
local function pick(n) local a = W.ask W.ask = nil if a then a.on_select(n) end end
local function by_list(row) W.home_action() for _ = 1, 50 do if W.ask == nil then W.seconds(0.1) end end W.seconds(1.5) pick(row) W.seconds(10) end
local function by_row(key) W["home_" .. key .. "_action"]() W.seconds(12) end
if LIB then W.config({ house = true, saves = true }) end
local STAYS = "v1;on=1;asked=1;over=1;rebuilt=1;back=stay;held.last=321"
local RUIN = "v1;on=1;asked=1;over=1;rebuilt=0;back=stay;held.last=321"

check("the rows, after the ones there were", table.concat(W.actions, ", ") == "ending = Set your ending, start = Start the epilogue now, home = Choose your home, home_keylento = Home: Key Lento, home_motel = Home: Starlet Motel, home_bayside = Home: Bayside Apartment, home_hotel = Home: Y Hotel, home_tower = Home: Penthouse, back = Go back to the days after VCIA Takedown")

start(STAYS, { "tower" }) by_row("motel") -- what the log says only once is said

-- each row against its answer: from no home, from another home, and where the question itself is still to come
for i, key in KEYS do
    for name, blob in { ["no home yet"] = STAYS, ["from another home"] = STAYS .. ";home=" .. (if key == "motel" then "bayside;open.bayside=1" else "motel;open.motel=1"), ["the same home again"] = STAYS .. ";home=" .. key .. ";open." .. key .. "=1" } do
        start(blob, { "tower" }) local before = notes() by_list(i + 1) local list, changed = state(), notes() ~= before
        start(blob, { "tower" }) by_row(key) local row = state()
        check(key .. ", " .. name .. ": the same as the answer", list == row and note("home") == key and (changed or name == "the same home again") and W.ask == nil)
        if list ~= row then print("LIST " .. list .. "\nROW  " .. row) end
    end
    check("... and says so", said(LABEL[key] .. " is your home now.") == 1)
end

-- Key Lento that has to be paid
start(RUIN, { "tower" }) by_list(2) pick(2) W.seconds(10) local list = state() check("the list: paid", W.bank == 25000 and note("home") == "keylento")
start(RUIN, { "tower" }) local before = notes() by_row("keylento")
check("first press: the price, nothing else", said(PRICE) == 1 and W.bank == 100000 and notes() == before and not W.homes[ID.keylento])
W.home_keylento_action() W.seconds(10) check("second press within 15 s: paid and moved in", W.bank == 25000 and note("home") == "keylento" and note("rebuilt") == "1" and W.homes[ID.keylento])
table.remove(W.hints, 1) check("... the same as the two answers", state() == list)
start(RUIN, { "tower" }) before = notes() by_row("keylento") W.seconds(5) W.home_keylento_action() W.seconds(3)
check("second press after 17 s: the price again, nothing paid", said(PRICE) == 2 and W.bank == 100000 and notes() == before)
W.seconds(60) check("no second press: nothing", W.bank == 100000 and notes() == before)
start(RUIN, { "tower" }) before = notes() W.home_keylento_action() W.home_keylento_action() W.seconds(3) check("twice in one go: the price only", said(PRICE) == 1 and W.bank == 100000)
start(RUIN, { "tower" }) W.home_keylento_action() for _ = 1, 20 do if said(PRICE) == 0 then W.seconds(0.1) end end W.seconds(0.3) W.home_keylento_action() W.seconds(2)
check("again 0.3 s after the page: too soon, nothing paid", W.bank == 100000 and said(PRICE) == 1) W.home_keylento_action() W.seconds(2) check("... and once more: paid", W.bank == 25000)
start(RUIN, { "tower" }) by_row("keylento") by_row("motel") W.home_keylento_action() W.seconds(2) check("another home in between: the price is told anew", W.bank == 100000 and note("home") == "motel")
start(RUIN, { "tower" }) W.home_keylento_action() W.seconds(3) start(RUIN, { "tower" }) W.home_keylento_action() W.seconds(2) check("another savegame in between: not paid", W.bank == 100000)
start(RUIN, { "tower" }) W.bank = 100 by_row("keylento") W.home_keylento_action() W.seconds(12) check("not enough money: says so, no home", W.bank == 100 and note("home") == nil and said("does not hold that much") == 1)
start(RUIN, { "tower" }) W.config({ free = true }) W.seconds(3) by_row("keylento") check("free rebuild: at the first press, nothing paid", W.bank == 100000 and note("home") == "keylento" and said(PRICE) == 0)

-- where the list would not offer it
start(STAYS .. ";home=motel;open.motel=1", { "tower" }, true) before = notes() W.hints = {} by_row("tower")
check("the Penthouse with True Canon Endings: not, and says why", notes() == before and note("home") == "motel" and said("The Penthouse is closed while True Canon Endings is on.") == 1)
by_row("hotel") check("... another home is", note("home") == "hotel")
start(STAYS .. ";home=motel;open.motel=1", { "tower" }) before = notes() W.mission = true by_row("hotel") W.mission = false W.seconds(12)
check("during a mission: not, nor after it, and says so", note("home") == "motel" and said("Not during a mission") == 1)
W.config({ enabled = false }) W.seconds(20) W.hints = {} by_row("hotel") check("switched off: says so", said("This is set when the mod is activated on your save.") == 1 and note("home") ~= "hotel") W.config({ enabled = true }) W.seconds(20)
check("... nor once it is on again", note("home") ~= "hotel")
start("v1;on=0;asked=0;over=0;rebuilt=0", { "motel" }) by_row("hotel") check("the story is not over: says so", said("This is set when the mod is activated on your save.") == 1 and not W.homes[ID.hotel])
start(STAYS .. ";home=motel;open.motel=1", { "tower" }) W.home_action() W.seconds(2) by_row("hotel") check("a list is open: nothing changes behind it", note("home") == "motel" and W.ask ~= nil)
pick(1) W.seconds(5) check("... and it is said afterwards", said(AGAIN) == 1 and note("home") == "motel")
start(STAYS .. ";home=motel;open.motel=1", { "tower" }) W.faded = false W.home_hotel_action() W.seconds(15) W.faded = true W.seconds(5) check("pressed long before the picture: not any more", note("home") == "motel" and said(AGAIN) == 1)

-- no list opens in this title, neither way
W.noask = true start("v1;on=1;asked=0;over=1;rebuilt=1;back=stay;held.last=321", { "tower" }) for _ = 1, 30 do W.x += 2 W.seconds(1) end
check("given up, no home yet", note("home") == nil and note("asked") ~= "1") by_row("bayside")
check("no list at all: the row gives the home", note("home") == "bayside" and note("asked") == "1" and W.homes[ID.bayside] and said("Bayside Apartment is your home now.") == 1)
start(RUIN, { "tower" }) by_row("keylento") W.home_keylento_action() W.seconds(3) check("... Key Lento too, paid at the second press", note("home") == "keylento" and W.bank == 25000)
W.noask = nil
check("no unknown calls", next(W.unknown) == nil)
print(if bad == 0 then "ALL OK" else bad .. " WRONG")
