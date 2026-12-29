-- Epilogue VI: life after purgatory.
-- Once the story is over it stays over: the last main missions leave the map and the mission list,
-- and the player picks the home to live in from here on. Everything can be switched back.
-- Runs on VISE (game 1.0.2.1). Nothing of the story is skipped or passed: its waiting step stays
-- where it is, only not on offer, and what was held back is noted in the savegame itself.

local GameUI = require("game_ui")
local MenuBridge = require("menu_bridge")
local ListMenu = require("list_menu_helpers")

local VERSION = "0.3.0"
local SAVE_NAME = "Epilogue VI"

-- ---------------------------------------------------------------- the title's own calls
local N = {
    offered = "0x4EF42D5028285F5F", offer = "0x7467DC6EF5A16C74",          -- a mission's content by GUID
    flags = "0x9F423A432B425A7F", flag_on = "0xF7049FB4CE6EA969", flag_off = "0xC663AE0D5D968A80", -- its entry in the list
    faded_in = "0x0430B50DC8065BD9", has_tag = "0xD0D3FDB70A5FEE95",
    home_is = "0x8E1A2837A38068D9", home_on = "0x3A5FF20611E0852E", home_off = "0x95B2FC8B4221753B",
    mark_on = "0xDB9375109C264048", mark_off = "0x622C67FF3C2BDB16",
    place_is = "0xD27A19DCD53DA5DB", place_order = "0xEB259A73699446F5", place_leave = "0xE52EA7D1124F58AF",
}
local ON_OFFER, LISTED = 6, 8
local OURS = vise.joaat("epiloguevi")
local WEIGHT = 20000

local function call(id: string, sig: string, ...): any
    local ok, a = pcall(vise.native.call, id, sig, ...)
    if not ok then
        return nil, tostring(a)
    end
    return a
end
local function log(text: string)
    vise.log("epilogue_vi: " .. text)
end
local function tag(hash: number): boolean
    return call(N.has_tag, "u32->b", hash) == true
end

local told: { [string]: string } = {}
local function tell(what: string, state: string)
    if told[what] ~= state then
        told[what] = state
        log(what .. ": " .. state)
    end
end

-- ---------------------------------------------------------------- the story
-- The main missions the free play waits at: the one after VCIA Takedown, and the one the ending
-- puts the player back to.
local STEPS = {
    { key = "vcia", node = 0x905FCFFC, name = vise.joaat("rob_death"), lo = "0x614F35181DC93968", hi = "0x44D18DD94E6196B4" },
    { key = "last", node = 0xF729F426, name = vise.joaat("bil_preci"), lo = "0x4D0E3FF1A1FCBC11", hi = "0x468A8EEBA39C6198" },
}
-- "Once the finale is over" as The World Is Yours reads it: chapter 5 complete, or one of the two
-- endings begun and none of the finale's parts left.
local COMPLETE = vise.joaat("FlowChapter5Complete")
local ENDINGS = { 0x1438F539, 0x944EB491 }
local LAST_PARTS = {
    { "0x4542E01A8B5493FC", "0x9A512F8C0DD73292" },
    { "0x4CA7FF206DB448CF", "0x6BA5DB683A4C53A7" },
    { "0x4095E928392BC201", "0x0C08DD924C71A8B7" },
}

local function offered(step): boolean
    return call(N.offered, "u64,u64->b", step.lo, step.hi) == true
end
-- FlowChapter5Complete is given before the very last part is over (seen in the game), so none of
-- the signs counts while one of the last parts is still to come.
local function ended(): boolean
    if not (tag(COMPLETE) or tag(ENDINGS[1]) or tag(ENDINGS[2])) then
        return false
    end
    for _, part in LAST_PARTS do
        if call(N.offered, "u64,u64->b", part[1], part[2]) ~= false then
            return false
        end
    end
    return true
end

-- ---------------------------------------------------------------- the homes
type Home = { key: string, label: string, estate: number, deed: number, award: number?, direct: boolean?, mark: number?, price: number }
local HOMES: { Home } = {
    { key = "keylento", label = "Key Lento", estate = 0x4FDF20E8, deed = 0x85E736E9, award = 0xF4A0B45A, mark = vise.joaat("FlowSafehouseKeys"), price = 75000 },
    { key = "motel", label = "Starlet Motel", estate = 0x25DAB739, deed = 0x2BFC1C7D, award = 0x199D5C74, mark = vise.joaat("FlowSafehouseMotel"), price = 0 },
    { key = "bayside", label = "Bayside Apartment", estate = 0x33D5374F, deed = 0x3BBF01DD, award = 0xBB891B76, price = 0 },
    { key = "hotel", label = "Y Hotel", estate = 0x23901020, deed = 0x5C9C70E7, direct = true, mark = vise.joaat("FlowSafehouseHotel"), price = 0 },
    { key = "tower", label = "Penthouse", estate = 0xE8E19F36, deed = 0x01C675FB, direct = true, mark = vise.joaat("FlowSafehousePenthouse"), price = 0 },
}
-- Key Lento burns down in the story; these places of the title bring back how it was
-- (as The World Is Yours has them). Ordered only while the player is near.
local LENTO = {
    { vise.joaat("jasonsafehousekeys"), 0xE453D511 }, { vise.joaat("jasonsafehousekeysambient"), 0x44E21C90 },
    { vise.joaat("jasonsafehouseroof"), 0xE4DF46D5 }, { vise.joaat("jasonsafehousekeysvehicles"), 0x5B12990F },
    { vise.joaat("jasonsafehouseflowers"), 0x994EDFE1 },
}

local function estate_on(id: number): boolean
    return call(N.home_is, "u32,b->b", id, true) == true
end
local function estate_set(id: number, on: boolean)
    local list = buffer.create(16)
    buffer.writeu32(list, 0, id)
    call(if on then N.home_on else N.home_off, "buf,i32,b->", list, 1, true)
end

-- A deed goes with each home. The story hands it out with an award and takes it away again;
-- the same award is asked for here. The call wants an object of the title's own kind, told by a
-- number 16 bytes into its class: the title's program has that number in the check itself, so a
-- pointer to there will do. Looked at first; where it isn't so, no deed is asked for.
local AWARD_KIND = { at = 0x43EABFE1, lo = 0x9322BA5B, hi = 0xC2C57075 }
local ADD_KIND = { at = 0x43EAE9DD, lo = 0xDF027728, hi = 0xD21B3990 }
local AWARDS = 0x43B7248B -- why a thing is given: "awards"
-- The things both of them share lie under this number (0xC0000002) in every savegame looked at,
-- the deeds among them, whoever is played.
local THINGS = -1073741822
local function owns(home: Home): boolean?
    local count = call("INVENTORY::_INVENTORY_GET_ITEM_QUANTITY_WITH_ITEMID", "i32,u32,b->i64", THINGS, home.deed, false)
    return if type(count) == "number" then count > 0 else nil
end
-- A new request of that kind, or nil where the title's program lies elsewhere.
local function request_of(kind): buffer?
    local there = vise.memory.read(0x100000000 + kind.at + 0x10, 8)
    if there == nil or buffer.readu32(there, 0) ~= kind.lo or buffer.readu32(there, 4) ~= kind.hi then
        log("no deed: the title's program lies elsewhere")
        return nil
    end
    local ask = buffer.create(128)
    buffer.writeu32(ask, 0, kind.at)
    buffer.writeu32(ask, 4, 0x1)
    buffer.writeu32(ask, 8, AWARDS)
    return ask
end
-- One of the shared things, looked up below another: its 16 byte number.
local function thing_in(parent: buffer, item: number, slot: number): buffer?
    local out = buffer.create(256)
    local found = call("INVENTORY::INVENTORY_GET_GUID_FROM_ITEMID", "i32,buf,u32,u32,buf->b", THINGS, parent, item, slot, out)
    return if found == true and buffer.readu32(out, 0) == 0x80000000 then out else nil
end
local function hand_deed(home: Home): boolean
    if (home.award == nil and not home.direct) or owns(home) ~= false then
        return false
    end
    local request
    if home.direct then
        -- The awards of these two wait for something the story never sets. The deed is put beside
        -- the others instead: in the slot for property of the list of homes.
        local top = thing_in(buffer.create(64), 0x48C58E62, 0xA1212100)
        local list = top and thing_in(top, 0xBAD2E902, 0x7802A00F)
        if list == nil then
            log("no deed: the list of homes was not found")
            return false
        end
        local ask = request_of(ADD_KIND)
        if ask == nil then
            return false
        end
        buffer.writeu32(ask, 0x24, home.deed)
        buffer.writei32(ask, 0x28, 1)
        buffer.copy(ask, 0x2C, list, 0, 16)
        buffer.writeu32(ask, 0x3C, vise.joaat("slotid_property"))
        request = call("INVENTORY::_INVENTORY_ADD_ITEM_BY_GUID", "i32,buf->i32", THINGS, ask)
    else
        local ask = request_of(AWARD_KIND)
        if ask == nil then
            return false
        end
        buffer.writeu32(ask, 0x14, home.award :: number)
        request = call("INVENTORY::_INVENTORY_CONSUME_ITEM_REQUEST", "i32,buf->i32", THINGS, ask)
    end
    log(string.format("the deed of %s asked for: %s", home.key, tostring(request)))
    return true
end

-- ---------------------------------------------------------------- what is remembered
local settings = {
    enabled = vise.storage.get("enabled") ~= false,
    early = vise.storage.get("early") == true, -- already after VCIA Takedown
    free = vise.storage.get("free") == true, -- Key Lento is rebuilt for nothing
}
-- In the savegame: on (the epilogue runs), held (steps held back, with their old flags), homes
-- (opened by us), rebuilt (Key Lento paid for), home (the one picked), back (the way back after the
-- ending: "stay", "going", "done"), wallet and bank (the money from before going back).
type Saved = { on: boolean, asked: boolean, over: boolean, home: string?, rebuilt: boolean, back: string?, wallet: number, bank: number, held: { [string]: number }, homes: { [string]: boolean }, marks: { [string]: boolean } }
local function fresh(): Saved
    return { on = false, asked = false, over = false, home = nil, rebuilt = false, back = nil, wallet = 0, bank = 0, held = {}, homes = {}, marks = {} }
end
local generation = -1
local saved = fresh()
local asking, tries = false, 0
local seen: { [string]: number } = {}

local function encode(s: Saved): string
    local out = { "v1", "on=" .. (if s.on then "1" else "0"), "asked=" .. (if s.asked then "1" else "0"),
        "over=" .. (if s.over then "1" else "0"),
        "rebuilt=" .. (if s.rebuilt then "1" else "0") }
    if s.home then
        table.insert(out, "home=" .. s.home)
    end
    if s.back then
        table.insert(out, "back=" .. s.back)
    end
    if s.wallet > 0 or s.bank > 0 then
        table.insert(out, string.format("wallet=%d;bank=%d", s.wallet, s.bank))
    end
    for key, flags in s.held do
        table.insert(out, "held." .. key .. "=" .. flags)
    end
    for key in s.homes do
        table.insert(out, "open." .. key .. "=1")
    end
    for key in s.marks do
        table.insert(out, "mark." .. key .. "=1")
    end
    return table.concat(out, ";")
end
local function decode(text: string): Saved
    local s = fresh()
    for key, value in string.gmatch(text, "([%w%.]+)=([%w]+)") do
        local held, open = string.match(key, "^held%.(%w+)$"), string.match(key, "^open%.(%w+)$")
        if held then
            s.held[held] = tonumber(value) or 0
        elseif open then
            s.homes[open] = true
        elseif string.match(key, "^mark%.(%w+)$") then
            s.marks[string.match(key, "^mark%.(%w+)$") :: string] = true
        elseif key == "home" or key == "back" then
            (s :: any)[key] = value
        elseif key == "wallet" or key == "bank" then
            (s :: any)[key] = tonumber(value) or 0
        elseif key == "on" or key == "asked" or key == "over" or key == "rebuilt" then
            (s :: any)[key] = value == "1"
        end
    end
    return s
end
local function remember()
    local ok, why = vise.gameui.save_set(SAVE_NAME, generation, encode(saved))
    if ok == false then
        log("not noted in the savegame: " .. tostring(why))
    end
end
-- False until the savegame's own notes are read.
local function recall(): boolean
    local gen, text = vise.gameui.save_get(SAVE_NAME)
    if type(gen) ~= "number" then
        return false
    end
    if gen ~= generation then
        generation = gen
        -- Another savegame: a question still open belongs to the one before.
        if asking then
            GameUI.close_menu()
        end
        asking, tries, seen = false, 0, {}
        saved = if type(text) == "string" then decode(text) else fresh()
        log("savegame " .. gen .. ": " .. encode(saved))
    end
    return true
end

-- ---------------------------------------------------------------- holding and giving back
local function hold(step): boolean
    if not offered(step) then
        seen[step.key] = 0
        return false
    end
    -- On offer for three seconds: neither a loading save nor a mission that is just starting.
    seen[step.key] = (seen[step.key] or 0) + 1
    if saved.held[step.key] == nil and seen[step.key] < 3 then
        return false
    end
    local flags = call(N.flags, "u32->u32", step.name) or 0
    call(N.offer, "u64,u64,b->", step.lo, step.hi, false)
    for _, flag in { ON_OFFER, LISTED } do
        if bit32.btest(flags, bit32.lshift(1, flag)) then
            call(N.flag_off, "u32,i32->", step.name, flag)
        end
    end
    seen[step.key] = 0
    local new = saved.held[step.key] == nil
    if new then
        saved.held[step.key] = flags
        remember()
    end
    log(string.format("%s held, its entry was 0x%X", step.key, flags))
    return new
end

local function give_back(step)
    local was = saved.held[step.key]
    if was == nil then
        return
    end
    local now = call(N.flags, "u32->u32", step.name) or 0
    for _, flag in { LISTED, ON_OFFER } do
        local bit = bit32.lshift(1, flag)
        if bit32.btest(was, bit) and not bit32.btest(now, bit) then
            call(N.flag_on, "u32,i32->", step.name, flag)
        end
    end
    call(N.offer, "u64,u64,b->", step.lo, step.hi, true)
    saved.held[step.key] = nil
    remember()
    log(string.format("%s given back: entry 0x%X, on offer %s", step.key, call(N.flags, "u32->u32", step.name) or 0, tostring(offered(step))))
end

-- ---------------------------------------------------------------- moving in
-- Repaired without us: another mod has the house in hand (Homestead sells it, for one). Then there is
-- nothing to pay here and nothing to put back; two mods never order the same house. The place's state
-- may be saved with the game, so our own order is noted too.
local function lento_by_other(): boolean
    return not saved.marks.standing and call(N.place_is, "u32->u32", LENTO[3][1]) == LENTO[3][2]
end

local function pay(price: number): boolean
    if price == 0 then
        return true
    end
    local paid = call("VISE::_BANK_DEBIT", "i64->i64", price)
    return paid == price
end

local function move_in(home: Home): boolean
    if home.key == "keylento" and not saved.rebuilt and lento_by_other() then
        log("Key Lento stands already, by another mod: nothing to pay")
    elseif home.key == "keylento" and not saved.rebuilt then
        if not pay(if settings.free then 0 else home.price) then
            GameUI.hint("EPILOGUE VI", "Rebuilding Key Lento costs $75,000, and your bank account does not hold that much. Pick again from the mod menu, or switch on the free rebuild there.", 10)
            return false
        end
        saved.rebuilt = true
        log("Key Lento rebuilt, paid " .. (if settings.free then "nothing" else tostring(home.price)))
    end
    if not estate_on(home.estate) then
        estate_set(home.estate, true)
        saved.homes[home.key] = true
    end
    hand_deed(home)
    if home.mark and not tag(home.mark) then
        local block = buffer.create(64)
        buffer.writeu32(block, 0, home.mark)
        call(N.mark_on, "buf->", block)
        saved.marks[home.key] = true
    end
    saved.home = home.key
    remember()
    log(string.format("home %s: on %s, mark %s, deed %s", home.key, tostring(estate_on(home.estate)), tostring(home.mark ~= nil and tag(home.mark)), tostring(owns(home))))
    return true
end

local function move_out()
    for _, home in HOMES do
        if saved.homes[home.key] then
            estate_set(home.estate, false)
            saved.homes[home.key] = nil
            if home.mark and saved.marks[home.key] then
                local block = buffer.create(64)
                buffer.writeu32(block, 0, home.mark)
                call(N.mark_off, "buf->", block)
                saved.marks[home.key] = nil
            end
            log(string.format("home %s closed again: on %s", home.key, tostring(estate_on(home.estate))))
        end
    end
    remember()
end

-- A question of ours. An answer within its first second is no answer: a button still held down as
-- the list opens can count as a press. It is asked again then, three times at most. The first
-- answer is always the one that changes nothing.
local clock = 0
type Answer = { label: string, act: (() -> ())? }
local function question(body: string, answers: { Answer }, later: () -> (), early: number?)
    local opened, labels = clock, {}
    for i, answer in answers do
        labels[i] = answer.label
    end
    local function given(index: number?)
        local after = clock - opened
        log(string.format("answer %s after %.1f s: %s", tostring(index), after, body))
        if after < 1 then
            local count = (early or 0) + 1
            if count < 3 then
                return question(body, answers, later, count)
            end
            index = nil
        end
        asking = false
        local answer = if index then answers[index] else nil
        if answer and answer.act then
            answer.act()
        else
            later()
        end
    end
    asking = true
    local ok, why = GameUI.ask({
        title = "EPILOGUE VI", body = body, options = labels,
        on_select = function(index: number) given(index) end,
        on_cancel = function() given(nil) end,
    })
    if not ok then
        asking = false
        log("a question did not open: " .. tostring(why))
    end
end

local function ask_home()
    local function settle(home: Home?)
        saved.asked = true
        remember()
        if home and move_in(home) then
            GameUI.hint("EPILOGUE VI", home.label .. " is your home now.", 8)
        end
    end
    local answers: { Answer } = { { label = "Decide later" } }
    for _, home in HOMES do
        local rebuild = home.key == "keylento" and not saved.rebuilt and not lento_by_other()
        table.insert(answers, {
            label = home.label .. (if not rebuild then "" elseif settings.free then " (rebuild: free)" else " (rebuild: $75,000)"),
            act = function()
                if not rebuild or settings.free then -- nothing to pay, nothing to ask twice
                    return settle(home)
                end
                question("Rebuild Key Lento for $75,000 from your bank account?", {
                    { label = "Not now" }, { label = "Rebuild it", act = function() settle(home) end },
                }, function() settle(nil) end)
            end,
        })
    end
    question("Where do you want to live from here on?", answers, function() settle(nil) end)
end

-- ---------------------------------------------------------------- going back
-- After the ending the title leaves the player in the last chapter. The story can instead go back
-- to its step right after VCIA Takedown, the title's own way: nobody calls about the finale there,
-- and everything is open. The money stays.
local WALLET, BANK = 0x96F2DE61, 0x545AA73A
local function money(bucket: number, add: number): number
    return call("VISE::_ADD_CASH", "u32,i64->i64", bucket, add) or -1
end
local function go_back()
    local wallet, bank = money(WALLET, 0), money(BANK, 0)
    if wallet < 0 or bank < 0 then
        return tell("going back", "the money can't be read yet")
    end
    saved.back, saved.wallet, saved.bank = "going", wallet, bank
    remember()
    local ok, why = vise.story.run_flow(STEPS[1].node)
    if not ok then
        saved.back = "wanted"
        tries += 1
        tell("going back", "not yet: " .. tostring(why))
        if tries > 60 then
            saved.back = "stay"
            GameUI.hint("EPILOGUE VI", "The game would not go back just now. You stay where the story ended.", 10)
        end
        return remember()
    end
    tell("going back", "asked for")
end

-- Whether it is still under way.
local going_for = 0
local function going(): boolean
    going_for += 1
    if going_for > 180 then -- three minutes: it will not come any more
        going_for = 0
        saved.back, saved.wallet, saved.bank = "stay", 0, 0
        remember()
        log("the way back did not finish; staying")
        GameUI.hint("EPILOGUE VI", "The game would not go back. Load your last save; you stay where the story ended.", 10)
        return false
    end
    local state = vise.story.flow_status()
    tell("going back", tostring(state))
    if state == "queued" or state == "running" then
        return true
    end
    if state == "blocked" or state == "faulted" or state == "unavailable" then
        saved.back = "wanted"
        tries += 1
        if tries > 5 then
            saved.back = "stay"
        end
        remember()
        return true
    end
    if not offered(STEPS[1]) then
        return true -- arrived, but the step is not open yet
    end
    local wallet, bank = money(WALLET, 0), money(BANK, 0)
    if wallet < 0 or bank < 0 then
        return true
    end
    if wallet < saved.wallet then
        money(WALLET, saved.wallet - wallet)
    end
    if bank < saved.bank then
        call("VISE::_BANK_CREDIT", "i64->i64", saved.bank - bank)
    end
    going_for = 0
    -- The story no longer waits at its finale, so there is nothing of it to give back: switching off
    -- would put it on the map together with the story's real next step.
    saved.held.last = nil
    log(string.format("back after VCIA Takedown; wallet %d of %d, bank %d of %d", wallet, saved.wallet, bank, saved.bank))
    saved.back, saved.wallet, saved.bank = "done", 0, 0
    remember()
    return false
end

local function ask_back()
    local function choose(what: string)
        saved.back = what
        remember()
    end
    question("The story is told. Where should life go on? Your money stays yours.", {
        { label = "Here, where the story ended" },
        { label = "Back in the days after VCIA Takedown", act = function() choose("wanted") end },
    }, function() choose("stay") end)
end

-- ---------------------------------------------------------------- how a home looks
-- Changed only while the player is near, and left to the story again away from it.
-- A part that never takes (the distant shape of a part may not exist) is left alone after five tries.
local tries_of: { [string]: number } = {}
local function pieces(names: { string }, on: boolean): number
    local changed = 0
    for _, name in names do
        local id, tried = vise.mm3_64(name), tries_of[name] or 0
        if tried < 5 and call("STREAMING::IS_IPL_ACTIVE_HASH", "u64->b", id) == not on then
            call(if on then "STREAMING::REQUEST_IPL_HASH" else "STREAMING::REMOVE_IPL_HASH", "u64->", id)
            tries_of[name] = tried + 1
            changed += 1
            if tried == 0 or tried == 4 then
                log(string.format("%s: %s%s", name, if on then "in" else "out", if tried == 4 then ", never took: left alone" else ""))
            end
        end
    end
    return changed
end
-- The Starlet Motel is boarded up after Chapter 2 (names from the Starlet Motel safehouse mod).
local BOARDED, OPEN = {}, {}
for _, detail in { "", "_lod", "_slod" } do
    for _, name in { "lo_int1_01_boarded_windows", "lo_int1_01_const_closed" } do
        table.insert(BOARDED, name .. detail)
    end
    for _, name in { "lo_int1_01_intact_windows", "lo_int1_01_const_open" } do
        table.insert(OPEN, name .. detail)
    end
end
local MOTEL_DOORS = { "room 06", "reception adjacent door" }

local LOOKS = {
    keylento = {
        x = -2350.01, y = -5536.57,
        wanted = function() return saved.rebuilt and (saved.homes.keylento or saved.home == "keylento") and not lento_by_other() end,
        come = function()
            saved.marks.standing = true
            remember()
            for _, part in LENTO do
                call(N.place_order, "u32,u32,u32,u32,b,i32,i32,i32->", OURS, part[1], part[2], WEIGHT, true, 0, 0, 0)
            end
        end,
        stay = function() end,
        go = function()
            saved.marks.standing = nil
            remember()
            for _, part in LENTO do
                call(N.place_leave, "u32,u32,b->", OURS, part[1], true)
            end
        end,
    },
    motel = {
        x = -5350.0, y = 3478.0,
        wanted = function() return saved.homes.motel == true end,
        come = function() table.clear(tries_of) end,
        -- Every second: the story's streaming may board it up again.
        stay = function()
            pieces(BOARDED, false)
            pieces(OPEN, true)
            for _, name in MOTEL_DOORS do
                local door = call("OBJECT::_GET_DOOR_FROM_HASH", "u64->h", vise.mm3_64(name))
                if door ~= nil and vise.native.handle_valid(door) and call("OBJECT::_IS_LOCKED_DOOR", "h->b", door) == true then
                    call("OBJECT::_SET_DOOR_LOCK_STATE", "h,b->", door, false)
                    log("motel: unlocked " .. name)
                end
            end
        end,
        go = function()
            table.clear(tries_of)
            pieces(OPEN, false)
            pieces(BOARDED, true)
        end,
    },
}
local NEAR, FAR = 250, 290
local near: { [string]: boolean } = {}
local function looks()
    local ped = call("PLAYER::PLAYER_PED_ID", "->h")
    if ped == nil then
        return
    end
    local ok, x, y = pcall(vise.native.call, "ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
    if not ok or type(x) ~= "number" or type(y) ~= "number" then
        return
    end
    for key, look in LOOKS do
        local away = math.sqrt((x - look.x) ^ 2 + (y - look.y) ^ 2)
        local now = settings.enabled and saved.on and look.wanted() and away < (if near[key] then FAR else NEAR)
        if now and not near[key] then
            log(key .. ": the player is near, it looks as it did")
            look.come()
        elseif not now and (near[key] or (key == "keylento" and saved.marks.standing)) then
            log(key .. ": left to the story")
            look.go()
        end
        near[key] = now
        if now then
            look.stay()
        end
    end
end

-- ---------------------------------------------------------------- once a second
local want_home: Home? = nil
local want_ask = false
local want_back = false
-- Started by hand, should the ending of a savegame not be noticed.
local want_start: "ask" | "yes" | nil = nil
local by_hand = -1 -- the savegame it was started in
local ABE_DONE = 0x887AFA04 -- all but the finale is played

-- After the ending the title shows "Story complete" and, on Continue, puts the player back before
-- the finale. The signs of the ending stay in that savegame, so one that ended before the mod was
-- there is known too.
local ended_for = 0
local function story_over(): boolean
    if saved.over then
        return true
    end
    -- Between two of the last parts neither is on for a moment: ten calm seconds in a row count.
    ended_for = if ended() then ended_for + 1 else 0
    if ended_for == 10 then
        log("the ending is seen")
    end
    return ended_for >= 10
end

-- No question before the player has gone a few steps: on the title's full pages a press meant for
-- them would answer ours too.
local from_x: number?, from_y: number? = nil, nil
local from_save, gone = -1, 0
local function walked(): boolean
    if from_save ~= generation then
        from_save, from_x, from_y, gone = generation, nil, nil, 0
    end
    local ped = call("PLAYER::PLAYER_PED_ID", "->h")
    local ok, x, y = pcall(vise.native.call, "ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
    if ped == nil or not ok or type(x) ~= "number" or type(y) ~= "number" then
        return false
    end
    if from_x ~= nil and from_y ~= nil then
        local step = math.sqrt((x - from_x) ^ 2 + (y - from_y) ^ 2)
        if step > 0.3 and step < 60 then -- not swaying on the spot, not put somewhere else
            gone += step
        end
    end
    from_x, from_y = x, y
    return gone >= 3
end

-- New Game from the pause menu loads no savegame, so the notes of the old one would go into the
-- new story. Nobody gets here without the first chapter; ten seconds without it: a new story.
local FIRST = vise.joaat("FlowChapter1Complete")
local new_for = 0
local function new_story(): boolean
    if not (saved.on or saved.over or saved.asked) or saved.back == "going" or tag(FIRST) then
        new_for = 0
        return false
    end
    new_for += 1
    if new_for >= 10 then
        new_for = 0
        log("a new story: the notes of the old one are dropped")
        vise.gameui.save_reset()
    end
    return true
end

-- What was opened stays open, also after a load.
local deed_wait: { [string]: number } = {}
local function keep_homes()
    for _, home in HOMES do
        if saved.homes[home.key] and not estate_on(home.estate) then
            estate_set(home.estate, true)
            log("home " .. home.key .. " opened again")
        end
        -- Going back empties the deeds; without this the home would be on, but not the player's.
        -- The request takes a moment: every ten seconds, five times at most.
        if (saved.homes[home.key] or saved.back == "done") and estate_on(home.estate) and owns(home) == false then
            local waited = deed_wait[home.key] or 0
            if waited % 10 == 0 and waited < 50 then
                hand_deed(home)
            end
            deed_wait[home.key] = waited + 1
        else
            deed_wait[home.key] = nil
        end
    end
end

local function second()
    if not recall() then
        return tell("waiting for", "the savegame's notes")
    end
    if call(N.faded_in, "->b") ~= true then
        return tell("waiting for", "the picture")
    end
    if vise.story.is_mission_active() then
        if want_start then
            want_start = nil
            GameUI.hint("EPILOGUE VI", "Not during a mission. Try again once you are free to roam.", 8)
        end
        return tell("waiting for", "the end of a mission")
    end
    tell("waiting for", "nothing")
    local state = {}
    for _, home in HOMES do
        table.insert(state, string.format("%s %s/%s", home.key, if estate_on(home.estate) then "on" else "off", tostring(owns(home))))
    end
    tell("homes, on or off / deed", table.concat(state, ", "))
    -- Also when just switched off: what is to be given back depends on where the story arrives.
    if saved.back == "going" and going() then
        return
    end
    if not settings.enabled then
        if saved.on or next(saved.held) ~= nil then
            for _, step in STEPS do
                give_back(step)
            end
            move_out()
            saved.on = false
            remember()
            GameUI.hint("EPILOGUE VI", "Switched off: the last main missions are back on the map.", 8)
        end
        return looks()
    end
    if new_story() then
        return
    end
    if saved.on then
        keep_homes()
    end
    if want_start and not asking then
        local how = want_start
        want_start = nil
        local last = STEPS[2]
        if saved.over then
            GameUI.hint("EPILOGUE VI", "The epilogue runs already.", 6)
        elseif not (tag(ABE_DONE) or ended() or call(N.offered, "u64,u64->b", last.lo, last.hi) == true) then
            GameUI.hint("EPILOGUE VI", "This savegame has not reached the finale yet. For free play before it, use Start after VCIA Takedown.", 10)
        else
            local function start()
                log("started by hand")
                saved.over, by_hand = true, generation
                remember()
            end
            if how == "yes" then
                start()
            else
                question("Has your story already ended? The epilogue takes the final missions off the map. You can switch it off again.", {
                    { label = "Not now" }, { label = "Yes, start the epilogue", act = start },
                }, function() end)
            end
        end
    end
    if saved.back == "done" and saved.held.vcia == nil and offered(STEPS[2]) then
        saved.back = nil -- played on from there up to the finale: the story may end again
        remember()
    end
    local over = story_over()
    tell("the story is over", tostring(over))
    local free = asking or not (saved.on or over) or by_hand == generation or walked()
    tell("the questions wait for the player to walk", tostring(not free))
    if over and free and not saved.over then
        saved.over = true -- played on from here: this savegame is the one after the ending
        remember()
    end
    if over and saved.back == nil and not asking and free then
        ask_back()
    end
    if want_back and not asking and saved.back ~= "done" then
        saved.back = "wanted"
    end
    want_back = false
    if saved.back == "wanted" then
        return go_back()
    end
    local new = false
    if settings.early or saved.back == "done" then
        new = hold(STEPS[1])
    end
    if settings.early or over or saved.back == "done" then
        new = hold(STEPS[2]) or new
    end
    if new or (over and not saved.on) then
        saved.on = true
        remember()
        GameUI.hint("EPILOGUE VI", "The story rests. The last main missions are off the map; the mod menu brings them back.", 10)
    end
    if saved.on and not saved.asked and not asking and free and not new then
        ask_home()
    end
    if want_home and saved.on then
        move_in(want_home)
    end
    want_home = nil
    if want_ask and not asking then
        ask_home()
    end
    want_ask = false
    looks()
end

-- ---------------------------------------------------------------- the menu
local bridge = MenuBridge.new()
local page = bridge:add_menu("epilogue_vi", "Epilogue VI", "Life after purgatory " .. VERSION)
local function set(what: "enabled" | "early" | "free", on: boolean)
    if settings[what] ~= on then
        settings[what] = on
        vise.storage.set(what, on)
        page:set_toggle(what, on)
        log(what .. " " .. tostring(on))
    end
end
page:add_toggle("enabled", "Epilogue", "Holds the last main missions back once the story is over. Off: they are all back.", settings.enabled, function(on)
    set("enabled", on)
end)
page:add_toggle("early", "Start after VCIA Takedown", "Free play already from there on; the story waits until you switch this off.", settings.early, function(on)
    set("early", on)
end)
page:add_toggle("free", "Free Key Lento rebuild", "On: the house is rebuilt for nothing. Off: it costs $75,000 from your bank account.", settings.free, function(on)
    set("free", on)
end)
page:add_action("start", "Start the epilogue now", "Only if your story has ended and the epilogue did not start by itself.", function()
    set("enabled", true)
    want_start = "ask"
end)
page:add_action("home", "Choose your home", "Pick the home you live in.", function()
    want_ask = true
end)
bridge:sync(true)

-- For launchers with a settings page of their own. Such a page is sent whole at every start (page =
-- true): only what was changed there since the last time counts, or it would undo this menu's.
local revision = nil
local PAGE = { enabled = true, early = false, free = false }
local function from_page(config, what: "enabled" | "early" | "free")
    local on = config[what]
    if type(on) ~= "boolean" then
        return
    end
    if config.page == true then
        local last = vise.storage.get("page_" .. what)
        if last == nil then
            last = PAGE[what]
        end
        if on == last then
            return
        end
        vise.storage.set("page_" .. what, on)
    end
    set(what, on)
end
vise.events.on("epilogue_vi:config", function(config)
    if type(config) == "table" and (config.rev == nil or config.rev ~= revision) then
        revision = config.rev
        from_page(config, "enabled")
        from_page(config, "early")
        from_page(config, "free")
        for _, home in HOMES do
            if config.home == home.key then
                want_home = home
            end
        end
        want_back = want_back or config.home == "back"
        if config.home == "start" then
            want_start = "yes"
        end
    end
end)

-- A stick held down runs the title's list on row after row, while VISE counts one: the row lit up
-- would not be the one picked. Once up and down have been let go, the light is put on VISE's row.
local UP, DOWN = vise.joaat("INPUT_GAME_MENU_UP"), vise.joaat("INPUT_GAME_MENU_DOWN")
local quiet: number? = nil
local function in_step(step: number)
    if not asking or not ListMenu.is_open() then
        quiet = nil
        return
    end
    local held = call("PAD::IS_CONTROL_PRESSED", "i32,u32->b", 0, UP) == true or call("PAD::IS_CONTROL_PRESSED", "i32,u32->b", 0, DOWN) == true
    if held then
        quiet = 0
    elseif quiet ~= nil then
        quiet += step
        if quiet >= 0.1 then
            quiet = nil
            call("HUD::_SET_ENTITY_LIST_MENU_HIGHLIGHT", "i32->", ListMenu.highlighted() - 1)
        end
    end
end

local since, synced = 0, 0
vise.on_tick(function(dt: number)
    local step = if dt > 0 and dt < 0.25 then dt else 1 / 60
    clock += step
    GameUI.update()
    in_step(step)
    bridge:poll()
    since += step
    synced += step
    if bridge:is_dirty() and synced >= 0.25 then
        synced = 0
        bridge:sync(false)
    end
    if since >= 1 and vise.native.available() then
        since = 0
        second()
    end
end)
log("ready, " .. VERSION)
