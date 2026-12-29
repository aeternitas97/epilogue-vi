-- Epilogue VI: life after purgatory.
-- Once the story is over it stays over: the last main missions leave the map and the mission list,
-- and the player picks the home to live in from here on. Everything can be switched back.
-- Runs on VISE (game 1.0.2.1). Nothing of the story is skipped or passed: its waiting step stays
-- where it is, only not on offer, and what was held back is noted in the savegame itself.

local GameUI = require("game_ui")
local MenuBridge = require("menu_bridge")
local ListMenu = require("list_menu_helpers")

local VERSION = "0.5.0"
local SAVE_NAME = "Epilogue VI"

-- ---------------------------------------------------------------- the title's own calls
local N = {
    offered = "0x4EF42D5028285F5F", offer = "0x7467DC6EF5A16C74",          -- a mission's content by GUID
    flags = "0x9F423A432B425A7F", flag_on = "0xF7049FB4CE6EA969", flag_off = "0xC663AE0D5D968A80", -- its entry in the list
    faded_in = "0x0430B50DC8065BD9", has_tag = "0xD0D3FDB70A5FEE95",
    home_is = "0x8E1A2837A38068D9", home_on = "0x3A5FF20611E0852E", home_off = "0x95B2FC8B4221753B",
    mark_on = "0xDB9375109C264048", mark_off = "0x622C67FF3C2BDB16",
    on_map = "0xABB2FEE2751F2952", map_set = "0x480014E54CD33903",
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
    { vise.joaat("jasonsafehousekeys"), 0xE453D511 }, { vise.joaat("jasonsafehousekeysambient"), vise.joaat("luciamovedin") }, -- with her things, not the "base" of the first days
    { vise.joaat("jasonsafehouseroof"), 0xE4DF46D5 }, { vise.joaat("jasonsafehousekeysvehicles"), 0x5B12990F },
    { vise.joaat("jasonsafehouseflowers"), 0x994EDFE1 },
}

-- Parts of the house that may be left broken: stairs, boards and the punching bag below. Only asked
-- for when they are (as Keys to the Keys does).
local MENDED, WHOLE = { 0x8E4FEEEE, 0x9080E5E3, 0x0620E0A4 }, 0xB8F96923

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
    all = vise.storage.get("all") == true, -- every home is open, not only the picked one
    partner = vise.storage.get("partner") ~= false, -- the other one lives at Key Lento too
}
-- In the savegame: on (the epilogue runs), held (steps held back, with their old flags), homes
-- (opened by us), closed (the story's, closed by us), rebuilt (Key Lento paid for), home (the one picked), icons
-- (homes put on or off the map by us, as they were), back (the way back after the ending: "stay",
-- "going", "done"), wallet and bank (the money from before going back).
type Saved = { on: boolean, asked: boolean, over: boolean, home: string?, rebuilt: boolean, back: string?, wallet: number, bank: number, held: { [string]: number }, homes: { [string]: boolean }, closed: { [string]: boolean }, marks: { [string]: boolean }, icons: { [string]: string }, fed: number? }
local function fresh(): Saved
    return { on = false, asked = false, over = false, home = nil, rebuilt = false, back = nil, wallet = 0, bank = 0, held = {}, homes = {}, closed = {}, marks = {}, icons = {} }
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
    if s.fed then
        table.insert(out, "fed=" .. s.fed)
    end
    for key, flags in s.held do
        table.insert(out, "held." .. key .. "=" .. flags)
    end
    for key in s.homes do
        table.insert(out, "open." .. key .. "=1")
    end
    for key in s.closed do
        table.insert(out, "shut." .. key .. "=1")
    end
    for key in s.marks do
        table.insert(out, "mark." .. key .. "=1")
    end
    for key, was in s.icons do
        table.insert(out, "icon." .. key .. "=" .. was)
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
        elseif string.match(key, "^shut%.(%w+)$") then
            s.closed[string.match(key, "^shut%.(%w+)$") :: string] = true
        elseif string.match(key, "^mark%.(%w+)$") then
            s.marks[string.match(key, "^mark%.(%w+)$") :: string] = true
        elseif string.match(key, "^icon%.(%w+)$") then
            s.icons[string.match(key, "^icon%.(%w+)$") :: string] = value
        elseif key == "home" or key == "back" then
            (s :: any)[key] = value
        elseif key == "wallet" or key == "bank" or key == "fed" then
            (s :: any)[key] = tonumber(value) or 0
        elseif key == "on" or key == "asked" or key == "over" or key == "rebuilt" then
            (s :: any)[key] = value == "1"
        end
    end
    return s
end
local function remember(): boolean
    local ok, why = vise.gameui.save_set(SAVE_NAME, generation, encode(saved))
    if ok == false then
        log("not noted in the savegame: " .. tostring(why))
    end
    return ok ~= false
end
local near: { [string]: boolean } = {} -- the homes the player is close to, whose look is ours
-- False until the savegame's own notes are read.
local function recall(): boolean
    local gen, text, why = vise.gameui.save_get(SAVE_NAME)
    if type(gen) ~= "number" then
        return false
    end
    if why == "not_read" then -- not the same as a savegame without notes
        tell("the savegame's notes", "could not be read")
        return false
    end
    if gen ~= generation then
        generation = gen
        -- Another savegame: a question still open belongs to the one before.
        if asking then
            GameUI.close_menu()
        end
        asking, tries, seen = false, 0, {}
        table.clear(near) -- the world is new: what is wanted there is asked for again, nothing taken back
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
    local new = saved.held[step.key] == nil
    if new then -- noted first: what isn't noted could not be given back after a load
        saved.held[step.key] = flags
        if not remember() then
            saved.held[step.key] = nil
            return false
        end
    end
    call(N.offer, "u64,u64,b->", step.lo, step.hi, false)
    for _, flag in { ON_OFFER, LISTED } do
        if bit32.btest(flags, bit32.lshift(1, flag)) then
            call(N.flag_off, "u32,i32->", step.name, flag)
        end
    end
    seen[step.key] = 0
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

local function pay(price: number): "paid" | "short" | "busy"
    if price == 0 then
        return "paid"
    end
    local paid = call("VISE::_BANK_DEBIT", "i64->i64", price)
    return if paid == price then "paid" elseif type(paid) == "number" and paid >= 0 then "short" else "busy"
end

local function unmark(home: Home)
    if home.mark and saved.marks[home.key] then
        call(N.mark_off, "u32->", home.mark)
        saved.marks[home.key] = nil
    end
end

-- A home is on the map while the title has it as "discovered"; closing one does not change that. So the
-- picked home is, whichever it is, and the others are not (with "all safehouses": all that are open). What
-- was changed is noted: it is the story's again once the mod is off.
local function icons()
    local picked = settings.enabled and saved.on and (saved.home ~= nil or settings.all)
    for _, home in HOMES do
        local is = call(N.on_map, "u32->b", home.estate)
        if type(is) ~= "boolean" then
            continue
        end
        local was = saved.icons[home.key] -- as the story had it, "on" or "off"; nil: not changed
        local want = is
        if picked then
            want = saved.home == home.key or (settings.all and estate_on(home.estate))
        elseif was ~= nil then
            want = was == "on"
        end
        local before = was
        if not picked or (was ~= nil and (was == "on") == want) then
            was = nil
        elseif was == nil and want ~= is then
            was = if is then "on" else "off"
        end
        if was ~= before then -- noted first
            saved.icons[home.key] = was
            if not remember() then
                saved.icons[home.key] = before
                continue
            end
        end
        if want ~= is then
            call(N.map_set, "u32,b->", home.estate, want)
            log(string.format("home %s: %s the map", home.key, if want then "on" else "off"))
        end
    end
end

-- Opens a home; false if it was open already.
local function open(home: Home): boolean
    local new = not estate_on(home.estate)
    if new then
        estate_set(home.estate, true)
        if saved.closed[home.key] then
            saved.closed[home.key] = nil -- the story's own, only closed by us
        else
            saved.homes[home.key] = true
        end
    end
    if home.mark and not tag(home.mark) then
        local block = buffer.create(64)
        buffer.writeu32(block, 0, home.mark)
        call(N.mark_on, "buf->", block)
        saved.marks[home.key] = true
        new = true
    end
    return new
end

-- With "all safehouses" every home is open. Key Lento is a ruin until it is rebuilt: it joins them
-- then, and nothing is paid here.
local function open_all()
    local before = encode(saved)
    if settings.free and not saved.rebuilt and not lento_by_other() then
        saved.rebuilt = true
        log("Key Lento rebuilt, paid nothing")
    end
    for _, home in HOMES do
        if (home.key ~= "keylento" or saved.rebuilt or lento_by_other()) and open(home) then
            log(string.format("home %s opened with the others: on %s", home.key, tostring(estate_on(home.estate))))
        end
    end
    if encode(saved) ~= before then
        remember()
    end
end

-- One home at a time, as in the story: the others leave the map. Those the story had open are
-- noted, and open again when the mod is switched off; their deeds and the marks of the story stay.
-- Without a home picked yet, only those opened by us are closed.
local function close_others(home: Home?)
    if settings.all then
        return
    end
    local before = encode(saved)
    for _, other in HOMES do
        if (if home then other.key ~= home.key else saved.homes[other.key] == true) and estate_on(other.estate) then
            estate_set(other.estate, false)
            if saved.homes[other.key] then
                saved.homes[other.key] = nil
                unmark(other)
            else
                saved.closed[other.key] = true
            end
            log(string.format("home %s closed: on %s", other.key, tostring(estate_on(other.estate))))
        end
    end
    if encode(saved) ~= before then
        remember()
    end
end

local function move_in(home: Home): boolean
    if home.key == "keylento" and not saved.rebuilt and lento_by_other() then
        log("Key Lento stands already, by another mod: nothing to pay")
    elseif home.key == "keylento" and not saved.rebuilt then
        local paid = pay(if settings.free then 0 else home.price)
        if paid == "busy" then
            GameUI.hint("EPILOGUE VI", "The bank does not answer just now, and nothing was paid. Pick again from the mod menu in a moment.", 10)
            return false
        elseif paid == "short" then
            GameUI.hint("EPILOGUE VI", "Rebuilding Key Lento costs $75,000, and your bank account does not hold that much. Pick again from the mod menu, or switch on the free rebuild there.", 10)
            return false
        end
        saved.rebuilt = true
        log("Key Lento rebuilt, paid " .. (if settings.free then "nothing" else tostring(home.price)))
    end
    open(home)
    close_others(home)
    hand_deed(home)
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
            unmark(home)
            log(string.format("home %s closed again: on %s", home.key, tostring(estate_on(home.estate))))
        end
        if saved.closed[home.key] then
            estate_set(home.estate, true)
            saved.closed[home.key] = nil
            log(string.format("home %s open again: on %s", home.key, tostring(estate_on(home.estate))))
        end
    end
    remember()
end

-- A question of ours. An answer within its first second is no answer: a button still held down as
-- the list opens can count as a press. It is asked again then, three times at most. The first
-- answer is always the one that changes nothing.
local clock = 0
type Answer = { label: string, act: (() -> ())? }
local function question(body: string, answers: { Answer }, later: () -> (), early: number?, bare: boolean?)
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
                return question(body, answers, later, count, bare)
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
        title = if bare then nil else "EPILOGUE VI", body = if bare then nil else body, options = labels,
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
-- What the way back took is put back. False while the money can't be read: then it stays noted.
local function money_back(): boolean
    local wallet, bank = money(WALLET, 0), money(BANK, 0)
    if wallet < 0 or bank < 0 then
        return false
    end
    if saved.wallet == 0 and saved.bank == 0 then
        return true
    end
    log(string.format("wallet %d of %d, bank %d of %d", wallet, saved.wallet, bank, saved.bank))
    -- Each is struck off only once the title has taken it, so nothing is lost and nothing paid twice.
    if wallet >= saved.wallet or money(WALLET, saved.wallet - wallet) >= 0 then
        saved.wallet = 0
    end
    if bank >= saved.bank or (call("VISE::_BANK_CREDIT", "i64->i64", saved.bank - bank) or -1) >= 0 then
        saved.bank = 0
    end
    remember()
    return saved.wallet == 0 and saved.bank == 0
end

local function go_back()
    local wallet, bank = money(WALLET, 0), money(BANK, 0)
    if wallet < 0 or bank < 0 then
        return tell("going back", "the money can't be read yet")
    end
    -- Asked for again after it failed: what was there the first time still counts.
    saved.back, saved.wallet, saved.bank = "going", math.max(wallet, saved.wallet), math.max(bank, saved.bank)
    remember()
    local ok, why = vise.story.run_flow(STEPS[1].node)
    if not ok then
        saved.back = "wanted"
        tries += 1
        tell("going back", "not yet: " .. tostring(why))
        if tries > 60 and money_back() then
            saved.back = "stay"
            GameUI.hint("EPILOGUE VI", "The game would not go back just now. You stay where the story ended.", 10)
        end
        return remember()
    end
    tell("going back", "asked for")
end

-- Whether it is still under way. The title may take minutes over it: while it is at work nothing is
-- given up, and the money stays noted until it is back.
local going_for = 0
local function going(): boolean
    local state = vise.story.flow_status()
    tell("going back", tostring(state))
    if state == "queued" or state == "running" then
        going_for = 0
        return true
    end
    if state == "blocked" or state == "faulted" or state == "unavailable" then
        tries += 1
        if tries <= 5 then
            saved.back = "wanted"
            remember()
        elseif money_back() then
            saved.back = "stay"
            remember()
            GameUI.hint("EPILOGUE VI", "The game would not go back just now. You stay where the story ended.", 10)
        end
        return true
    end
    if not offered(STEPS[1]) then
        going_for += 1
        if going_for > 180 and money_back() then -- three minutes after the title was done: it will not come
            going_for = 0
            saved.back = "stay"
            remember()
            log("the way back did not finish; staying")
            GameUI.hint("EPILOGUE VI", "The game would not go back. Load your last save; you stay where the story ended.", 10)
            return false
        end
        return true -- arrived, but the step is not open yet
    end
    if not money_back() then
        return true
    end
    going_for = 0
    -- The story no longer waits at its finale, so there is nothing of it to give back: switching off
    -- would put it on the map together with the story's real next step.
    saved.held.last = nil
    log("back after VCIA Takedown")
    saved.back = "done"
    remember()
    return false
end

local function ask_back()
    local function choose(what: string)
        saved.back = what
        remember()
    end
    question("The story is told. Where should life go on? Going back is experimental: save the game first. Your money stays yours.", {
        { label = "Here, where the story ended" },
        { label = "Back in the days after VCIA Takedown (experimental)", act = function() choose("wanted") end },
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
        wanted = function() return saved.rebuilt and not lento_by_other() end,
        come = function()
            saved.marks.standing = true
            remember()
            for _, part in LENTO do
                call(N.place_order, "u32,u32,u32,u32,b,i32,i32,i32->", OURS, part[1], part[2], WEIGHT, true, 0, 0, 0)
            end
            for _, part in MENDED do
                local is = call(N.place_is, "u32->u32", part)
                if type(is) == "number" and is ~= 0 and is ~= WHOLE then
                    call(N.place_order, "u32,u32,u32,u32,b,i32,i32,i32->", OURS, part, WHOLE, WEIGHT, true, 0, 0, 0)
                    log(string.format("keylento: %08X mended", part))
                end
            end
        end,
        stay = function() end,
        go = function()
            saved.marks.standing = nil
            remember()
            for _, part in LENTO do
                call(N.place_leave, "u32,u32,b->", OURS, part[1], true)
            end
            for _, part in MENDED do
                call(N.place_leave, "u32,u32,b->", OURS, part, true)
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
-- ---------------------------------------------------------------- Dolores' tank at Key Lento
-- She is back on her table with the house, her glass tank with the blue lid is not: it is put over her.
-- She is fed once a day of the title's calendar, a mouse as in Chapter 1.
type Thing = { there: () -> boolean, put: () -> (), take: () -> () }
local function thing(model: any, x: number, y: number, z: number, news: string): Thing
    local request: number? = nil
    local handle: any = nil
    local tries = 0

    local function there(): boolean
        return handle ~= nil and vise.native.handle_valid(handle) and call("ENTITY::DOES_ENTITY_EXIST", "h->b", handle) == true
    end
    -- What became of the one asked for. False while it is still on its way.
    local function arrived(): boolean
        if request == nil then
            return true
        end
        local ok, state, entity = pcall(vise.native.call, "VISE::_CREATE_RESULT", "u32->i32,h", request)
        if ok and state == 1 then
            return false
        end
        call("VISE::_CREATE_RELEASE", "u32->", request)
        request = nil
        if ok and state == 2 then
            handle, tries = entity, 0
        end
        return true
    end
    -- Asked for once, then waited for.
    local function put()
        if there() then
            return
        end
        handle = nil
        if not arrived() then
            return
        end
        if there() then
            call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", handle, true)
            log(news)
            return
        end
        tries += 1
        if tries <= 5 then
            local got = call("VISE::_CREATE_OBJECT_TRACKED", "u64,v3,b->u32", model, x, y, z, false)
            request = if type(got) == "number" and got ~= 0 then got else nil
        end
    end
    local function take()
        if not arrived() then
            return -- still on its way: taken once it is there, or it would be left standing
        end
        if there() then
            call("OBJECT::DELETE_OBJECT", "buf->", buffer.fromstring(handle))
        end
        handle, tries = nil, 0
    end
    return { there = there, put = put, take = take }
end
local Tank = {}
do
    local X, Y, Z = -2349.62, -5529.63, 6.72
    local tank = thing(vise.mm3_64("prop_am_tank_reptile_01b"), X, Y, Z, "Dolores has her tank")
    local mouse = thing(vise.mm3_64("prop_am_cs_snake_terrarium_mouse_01a"), X, Y - 0.32, Z + 0.08, "Dolores is fed")
    local prompt: any = nil
    local eats: number? = nil -- since when the mouse is there

    local function drop()
        if prompt then
            pcall(function() prompt:remove() end)
            prompt = nil
        end
    end
    local function today(): number
        return (call("CLOCK::GET_CLOCK_MONTH", "->i32") or 0) * 100 + (call("CLOCK::GET_CLOCK_DAY_OF_MONTH", "->i32") or 0) + 1
    end
    local function feed()
        drop()
        eats, saved.fed = clock, today()
        remember()
        mouse.put()
        call("PLAYER::_SET_PLAYER_SPECIAL_ABILITY_BOOST_ACTIVE", "h,b,b->", call("PLAYER::PLAYER_PED_ID", "->h"), true, false) -- focus, as in Chapter 1
        GameUI.hint("DOLORES", "Dolores has her mouse. You get a small focus boost. She is hungry again tomorrow.", 5)
    end

    -- Once a second: at = whether the house stands by our doing and the player is near it.
    function Tank.second(at: boolean)
        if not at then
            drop()
            tank.take()
            mouse.take()
            eats = nil
            return
        end
        local ped = call("PLAYER::PLAYER_PED_ID", "->h")
        local ok, x, y, z = pcall(vise.native.call, "ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
        if not ok or type(x) ~= "number" or type(z) ~= "number" then
            return drop()
        end
        local far = math.sqrt((x - X) ^ 2 + (y - Y) ^ 2)
        if far < 40 then
            tank.put()
        end
        if eats and clock - eats < 12 then
            mouse.put()
        else
            mouse.take()
            eats = nil
        end
        local may = far < 2.2 and math.abs(z - 7) < 1.5 and tank.there() and saved.fed ~= today() and not asking
            and not vise.story.is_mission_active() and call("PED::IS_PED_ON_FOOT", "h->b", ped) == true
            and call("PLAYER::GET_PLAYER_WANTED_LEVEL", "h->i32", ped) == 0
        if not may then
            drop()
        elseif prompt == nil then
            prompt = GameUI.prompt_at(X, Y - 0.3, Z + 0.35, "FEED DOLORES", feed)
        end
    end
end

local NEAR, FAR = 250, 290
local function looks()
    icons()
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
    Tank.second(near.keylento == true)
end

-- ---------------------------------------------------------------- Lucia's bed at Key Lento
-- The title offers REST at this bed to Jason alone. For Lucia the same is done with the title's own
-- functions, on her own side by the wall: the place beside it is Jason's. She lies down and gets up
-- while the picture is dark, so she never climbs over him. The clock moves on, and she wakes rested.
-- The motel and the others have a bed for her, so this one is all there is to do.
local Bed = {}
do
    local LUCIA = 0xD058819F
    local REST, SLEEP = 0xB83C2322, 0xA5EF17D5 -- how one lies in this bed, awake and asleep
    -- Her side: where the title itself lays her at night in Chapter 1, 0.7 m from Jason's place.
    local HERS = { [REST] = { -2353.22, -5535.79, 6.58, 0.006 }, [SLEEP] = { -2353.08, -5535.77, 6.59, -1.665 } }
    local BESIDE = { -2351.9, -5534.3, 6.98, 1.57 }
    local X, Y, Z = -2352.46, -5534.38, 6.92
    local REACH = 1.9
    local FADE = vise.joaat("epiloguevi_bed")
    local TIMES = { { 6, "morning" }, { 12, "noon" }, { 18, "evening" }, { 0, "night" } }

    local stage: "away" | "offer" | "down" | "lying" | "choosing" | "dark" | "asleep" | "rising" | "waking" = "away"
    local spent, since, hour = 0, 0, 0
    local prompt: any = nil
    local dark = false
    local lying: string? = nil -- who was sent to lie down by us
    local camera: number? = nil -- the usual one has no room between her and the wall

    local function drop()
        if prompt then
            pcall(function() prompt:remove() end)
            prompt = nil
        end
    end
    local function to(next_stage)
        stage, spent = next_stage, 0
    end
    local function player(): string?
        local ped = call("PLAYER::PLAYER_PED_ID", "->h")
        return if ped ~= nil and vise.native.handle_valid(ped) then ped else nil
    end
    local function light()
        if dark then
            dark = false
            call("CAMERA::_REVOKE_SCREEN_FADE_OUT", "u32,i32,i32->", FADE, 800, 0)
        end
    end
    local function darken()
        dark = true
        call("CAMERA::_INITIATE_SCREEN_FADE_OUT", "u32,i32,i32,i32,i32,b,i32,i32->", FADE, 600, 0, 0, 0, false, 0, 0)
    end
    local function is_dark(): boolean
        return spent > 0.8 and (call("CAMERA::IS_SCREEN_FADED_OUT", "->b") == true or spent > 4)
    end
    local function look_away()
        if camera then
            call("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", false, false, 0, true, false, 0)
            call("CAMERA::DESTROY_CAM", "i32,b->", camera, false)
            camera = nil
        end
    end
    local function look_at_bed()
        if camera then
            return
        end
        local made = call("CAMERA::CREATE_CAMERA", "u32,b->i32", vise.joaat("DEFAULT_SCRIPTED_CAMERA"), true)
        if type(made) ~= "number" or made == 0 or made == -1 then
            return -- then the usual one
        end
        camera = made
        call("CAMERA::SET_CAM_COORD", "i32,v3,b->", made, -2351.6, -5533.6, 8.1, false)
        call("CAMERA::POINT_CAM_AT_COORD", "i32,v3,b->", made, -2353.6, -5535.6, 7.0, false)
        call("CAMERA::SET_CAM_FOV", "i32,f32->", made, 50.0)
        call("CAMERA::SET_CAM_ACTIVE", "i32,b->", made, true)
        call("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", true, false, 0, true, false, 0)
    end
    -- Whether the bed stands: its own place for lying is there.
    local function stands(): boolean
        local out = buffer.create(512)
        call("TASK::GET_SCENARIO_POINTS_IN_AREA", "v3,f32,buf->i32", X, Y, Z, 2.0, out)
        local list = buffer.readu32(out, 0) + buffer.readu32(out, 4) * 0x100000000
        local head = if list > 0x10000 then vise.memory.read(list, 0x28) else nil
        if head == nil or buffer.readu32(head, 16) ~= 16 then
            return false
        end
        for i = 0, math.min(buffer.readu32(head, 8), 16) - 1 do
            local one = vise.memory.read(list + 0x28 + i * 16, 16)
            local point = one and buffer.readstring(one, 0, 16)
            if point and call("TASK::DOES_SCENARIO_POINT_EXIST", "h->b", point) == true
                and call("TASK::_GET_SCENARIO_TYPE_OF_POINT", "h->u32", point) == REST then
                return true
            end
        end
        return false
    end
    local function lie(ped: string, kind: number)
        local at = HERS[kind]
        call("TASK::CLEAR_PED_TASKS_IMMEDIATELY", "h,b,b->", ped, false, false)
        call("TASK::TASK_START_SCENARIO_AT_POSITION", "h,u32,v3,f32,i32,b,b,u32,f32,b->", ped, kind, at[1], at[2], at[3], at[4], -1, false, true, 0, -1.0, false)
        lying = ped
    end
    -- Free to lie down: the bed stands and nobody is after her.
    local function free(ped: string): boolean
        local why = if not stands() then "there is no place"
            elseif vise.story.is_mission_active() then "a mission runs"
            elseif call("PLAYER::GET_PLAYER_WANTED_LEVEL", "h->i32", ped) ~= 0 then "she is wanted"
            elseif call("PED::IS_PED_ON_FOOT", "h->b", ped) ~= true then "not on foot"
            else "free"
        tell("bed", why)
        return why == "free"
    end
    local function lies(ped: string): boolean
        return call("PED::IS_PED_USING_ANY_SCENARIO", "h,b->b", ped, true) == true
    end
    -- Beside the bed again, from one moment to the next.
    local function rise(ped: string)
        call("TASK::CLEAR_PED_TASKS_IMMEDIATELY", "h,b,b->", ped, false, false)
        call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", ped, BESIDE[1], BESIDE[2], BESIDE[3], false, false, false, 0.0)
        call("ENTITY::SET_ENTITY_HEADING", "h,f32->", ped, BESIDE[4])
        lying = nil
    end
    local function get_up()
        darken()
        to("rising")
    end

    local function choose()
        local now = call("CLOCK::GET_CLOCK_HOURS", "->i32") or 0
        local answers: { Answer } = { { label = "Get up", act = get_up } }
        table.sort(TIMES, function(a, b) return (a[1] - now - 1) % 24 < (b[1] - now - 1) % 24 end)
        for _, t in TIMES do
            table.insert(answers, { label = "Sleep until " .. t[2], act = function()
                hour = t[1]
                darken()
                to("dark")
            end })
        end
        to("choosing")
        question("Sleep", answers, get_up, nil, true) -- the list alone, so she stays in view
        if not asking then
            get_up()
        end
    end

    -- A load, a switch or anything else that ends it: nothing of it stays.
    function Bed.stop()
        drop()
        look_away()
        if stage == "choosing" and asking then -- the list of the bed, no other question
            GameUI.close_menu()
            asking = false
        end
        local ped = lying
        lying = nil
        if ped and vise.native.handle_valid(ped) and call("ENTITY::DOES_ENTITY_EXIST", "h->b", ped) == true
            and lies(ped) then
            rise(ped)
            log("bed: up again, " .. stage)
        end
        light()
        if stage ~= "away" then
            to("away")
        end
    end

    local function here(): (string?, boolean)
        if not (settings.enabled and saved.on and saved.home == "keylento" and near.keylento) then
            return nil, false
        end
        local ped = player()
        if ped == nil or call("PLAYER::_GET_PLAYER_CHARACTER_HASH", "i32->u32", 0) ~= LUCIA then
            return nil, false
        end
        local ok, x, y, z = pcall(vise.native.call, "ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
        if not ok or type(x) ~= "number" or type(z) ~= "number" then
            return nil, false
        end
        return ped, (x - X) ^ 2 + (y - Y) ^ 2 < REACH ^ 2 and math.abs(z - Z) < 1.2
    end

    function Bed.update(step: number)
        spent += step
        since += step
        if since < 0.2 then
            return
        end
        since = 0
        if stage == "away" and not near.keylento then
            return
        end
        local ped, close = here()
        if ped == nil or not close then
            return Bed.stop()
        end
        if stage == "away" then
            if not asking and spent > 1 and free(ped) then
                -- On the bed itself, so it is in the picture wherever she stands.
                local made, why = GameUI.prompt_at(-2353.2, -5535.1, 6.8, "REST", function()
                    drop()
                    darken()
                    to("down")
                end)
                prompt = made
                if made == nil then
                    log("bed: no prompt: " .. tostring(why))
                end
                to(if made == nil then "away" else "offer")
            end
        elseif stage == "offer" then
            if asking or not free(ped) then
                Bed.stop()
            end
        elseif stage == "down" then
            if is_dark() then
                lie(ped, REST)
                look_at_bed()
                log("bed: Lucia lies down")
                to("lying")
            end
        elseif stage == "lying" then
            if spent > 1 then
                light()
            end
            if spent > 2 and lies(ped) then
                choose()
            elseif spent > 6 then
                log("bed: she did not lie down")
                get_up()
            end
        elseif stage == "choosing" then
            if not asking then -- the list is gone without an answer
                get_up()
            end
        elseif stage == "dark" then
            if is_dark() then
                call("CLOCK::ADVANCE_CLOCK_TIME_TO", "i32,i32,i32->", hour, 0, 0)
                call("PLAYER::_SET_PLAYER_STAMINA_BOOST_ACTIVE", "h,b,b->", ped, true, false)
                call("MISC::_REQUEST_AUTO_SAVE", "->u32")
                log(string.format("bed: slept until %d:00", hour))
                lie(ped, SLEEP)
                to("asleep")
            end
        elseif stage == "asleep" then
            if spent > 1 then
                light()
            end
            if spent > 4 then
                get_up()
            end
        elseif stage == "rising" then
            if is_dark() then
                rise(ped)
                look_away()
                to("waking")
            end
        elseif stage == "waking" then
            if spent > 0.6 then
                light()
            end
            if spent > 2 then
                to("away")
            end
        end
    end
end

-- ---------------------------------------------------------------- the partner at home
-- While the two are apart the title keeps the other one hidden far away. At Key Lento they live
-- together: in the evening, at night and in the morning the other one is at home and goes about the
-- house, on the title's own places there. How the title is asked for them, and the places, are from
-- Keys to the Keys by fb6cujo.
-- The PengVIn version can have the title's own routine for this home (by_title). That one knows only
-- Jason as the player, as in Chapter 1; with Lucia it is always this one.
local Partner = {}
local by_title = false
do
    local LUCIA, JASON = 0xD058819F, 0x072B3FF4
    local HOLD = 0x12 -- how strongly they are held: above the story's keeping away, below its missions
    local X, Y, Z = -2350.6, -5530.2, 7.0
    local LEAVES, RETURNS = 10, 18
    local SPOTS = {
        { kind = 0xBCD362C5, x = -2348.61, y = -5530.42, z = 5.98, name = "the counter" },
        { kind = 0x1A9338C9, x = -2350.32, y = -5529.48, z = 5.97, name = "Dolores" },
        { kind = 0x9825E48B, x = -2348.60, y = -5530.42, z = 5.96, name = "a drink at the counter" },
        { kind = 0xDFDDCBB6, x = -2352.21, y = -5522.37, z = 5.96, name = "coffee at the rail" },
        { kind = 0xCE178FBF, x = -2352.21, y = -5522.37, z = 5.96, name = "a beer at the rail" },
    }
    local BED = { kind = 0xA5EF17D5, x = -2353.07, y = -5535.06, z = 6.59, name = "asleep" } -- Jason's place in it
    local held: { who: number, thread: number, home: boolean, since: number, left: number, spot: number, asleep: boolean }? = nil

    local function person(who: number): any
        local one = call("PERSCHAR::_QUERY_PERSCHAR_INDEX_FROM_HASH", "u32->h", who)
        return if one ~= nil and vise.native.handle_valid(one) then one else nil
    end
    local function body(who: number): any
        local one = person(who)
        local ped = one and call("PERSCHAR::_GET_PERSCHAR_PED_INDEX", "h->h", one)
        return if ped ~= nil and vise.native.handle_valid(ped) and call("ENTITY::DOES_ENTITY_EXIST", "h->b", ped) == true then ped else nil
    end
    local function where(ped: any): (number?, number, number)
        local ok, x, y, z = pcall(vise.native.call, "ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
        if ok and type(x) == "number" and type(y) == "number" and type(z) == "number" then
            return x, y, z
        end
        return nil, 0, 0
    end
    local function point(spot): any
        local out = buffer.create(512)
        call("TASK::GET_SCENARIO_POINTS_IN_AREA", "v3,f32,buf->i32", spot.x, spot.y, spot.z, 1.0, out)
        local list = buffer.readu32(out, 0) + buffer.readu32(out, 4) * 0x100000000
        local head = if list > 0x10000 then vise.memory.read(list, 0x28) else nil
        if head == nil or buffer.readu32(head, 16) ~= 16 then
            return nil
        end
        for i = 0, math.min(buffer.readu32(head, 8), 16) - 1 do
            local one = vise.memory.read(list + 0x28 + i * 16, 16)
            local p = one and buffer.readstring(one, 0, 16)
            if p and call("TASK::DOES_SCENARIO_POINT_EXIST", "h->b", p) == true
                and call("TASK::_GET_SCENARIO_TYPE_OF_POINT", "h->u32", p) == spot.kind then
                return p
            end
        end
        return nil
    end
    -- Sends them to another place of the house; at_once: they are there already.
    local function go(ped: any, at_once: boolean)
        local h = held :: any
        local hour = call("CLOCK::GET_CLOCK_HOURS", "->i32") or 12
        h.asleep = false
        local bed = if h.who == JASON and (hour >= 23 or hour < 8) then point(BED) else nil
        if bed then
            call("TASK::TASK_USE_SCENARIO_POINT", "h,h,u32,i32,b,b,u32,b,f32,b,b->", ped, bed, 0, -1, not at_once, at_once, 0, false, -1, false, false)
            log("partner: " .. BED.name)
            h.asleep, h.left = true, 20
            return
        end
        for _ = 1, #SPOTS do
            h.spot = h.spot % #SPOTS + 1
            local spot = SPOTS[h.spot]
            local p = point(spot)
            local other = if p then call("TASK::_GET_PED_USING_SCENARIO_POINT", "h->h", p) else nil
            if p and not (other ~= nil and vise.native.handle_valid(other) and other ~= ped) then
                call("TASK::TASK_USE_SCENARIO_POINT", "h,h,u32,i32,b,b,u32,b,f32,b,b->", ped, p, 0, -1, not at_once, at_once, 0, false, -1, false, false)
                log("partner: " .. spot.name)
                h.left = math.random(50, 110)
                return
            end
        end
        h.left = 20
    end

    -- Back to the title, which has them where it wants them.
    function Partner.stop(why: string?)
        local h = held
        if h == nil then
            return
        end
        held = nil
        local one = person(h.who)
        if one and call("PERSCHAR::_DOES_THREAD_OWN_PERSCHAR", "h,u32,i32->b", one, h.thread, HOLD) == true then
            local gone = call("PERSCHAR::_RELEASE_PERSCHAR_OWNERSHIP", "h,u32,i32,b,i32->b", one, h.thread, HOLD, false, 0xFF)
            log(string.format("partner: let go (%s): %s", why or "the mod stops", tostring(gone)))
        else
            log(string.format("partner: gone already (%s)", why or "the mod stops"))
        end
    end

    -- Once a second: at = whether Key Lento stands by our doing and the player is near it.
    function Partner.second(at: boolean)
        local who = if call("PLAYER::_GET_PLAYER_CHARACTER_HASH", "i32->u32", 0) == LUCIA then JASON else LUCIA
        local h = held
        if h and h.who ~= who then
            return Partner.stop("the player is them now")
        end
        if by_title and who == LUCIA then
            return Partner.stop("the title does it")
        end
        if not (at and settings.partner and saved.home == "keylento") then
            return Partner.stop("not at home")
        end
        if vise.story.is_mission_active() or call("STREAMING::IS_PLAYER_SWITCH_IN_PROGRESS", "->b") == true
            or call("PLAYER::_IS_SWITCH_PARTNER_ACTIVE", "->b") == true then
            return Partner.stop("the title wants them")
        end
        local me = call("PLAYER::PLAYER_PED_ID", "->h")
        local mx, my = where(me)
        local ped = body(who)
        if ped == nil or mx == nil then
            return Partner.stop("nobody there")
        end
        local far = math.sqrt((mx - X) ^ 2 + (my - Y) ^ 2)
        local seen_there = call("CAMERA::IS_SPHERE_VISIBLE", "v3,f32->b", X, Y, Z + 0.8, 1.5) == true
        local hour = call("CLOCK::GET_CLOCK_HOURS", "->i32") or 0
        local out = hour >= LEAVES and hour < RETURNS
        if h == nil then
            if out or far > 200 or (far < 25 and seen_there) then
                return
            end
            -- Only when the title has them put away: hidden, and nowhere near.
            local x, y = where(ped)
            if x == nil or math.sqrt((x - X) ^ 2 + (y - Y) ^ 2) < 1000 or call("ENTITY::IS_ENTITY_VISIBLE", "h->b", ped) == true
                or call("ENTITY::IS_ENTITY_DEAD", "h,b->b", ped, false) == true then
                return tell("partner", "with the title")
            end
            local one, thread = person(who), call("SCRIPT::GET_ID_OF_THIS_THREAD", "->u32")
            if one == nil or type(thread) ~= "number" or thread == 0
                or call("PERSCHAR::_CAN_PERSCHAR_OWNERSHIP_BE_CLAIMED", "h,u32,i32->b", one, thread, HOLD) ~= true
                or call("PERSCHAR::_TRY_TO_CLAIM_PERSCHAR_OWNERSHIP", "h,u32,i32->b", one, thread, HOLD) ~= true then
                return tell("partner", "not ours to have")
            end
            tell("partner", "taken home")
            held = { who = who, thread = thread, home = false, since = clock, left = 0, spot = math.random(#SPOTS), asleep = false }
            return
        end
        if call("PERSCHAR::_DOES_THREAD_OWN_PERSCHAR", "h,u32,i32->b", person(who), h.thread, HOLD) ~= true then
            return Partner.stop("the title took them")
        end
        if far > 230 or (out and far > 40) then
            return Partner.stop(if out then "out for the day" else "the player left")
        end
        if not h.home then
            -- Shown by the title a moment after it let go of them; then put into the house unseen.
            if clock - h.since < 2 or (far < 25 and seen_there) then
                return
            end
            call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ped, false)
            call("TASK::CLEAR_PED_TASKS_IMMEDIATELY", "h,b,b->", ped, false, false)
            call("ENTITY::SET_ENTITY_COLLISION", "h,b,b->", ped, true, true)
            call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", ped, true)
            call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", ped, X, Y, Z, false, false, false, 0.0)
            h.home = true
            log("partner: at home")
            return go(ped, true)
        end
        if h.asleep and (hour >= 23 or hour < 8) then
            return
        end
        h.left -= 1
        if h.left <= 0 or h.asleep then
            go(ped, false)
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
    -- Only a clear no counts, not a call that failed.
    if not (saved.on or saved.over or saved.asked) or saved.back == "going" or call(N.has_tag, "u32->b", FIRST) ~= false then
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
local told_all = true -- what "all safehouses" did is said once, when it is switched on
local function keep_homes()
    if settings.all then
        open_all()
        if not told_all then
            GameUI.hint("EPILOGUE VI", if saved.rebuilt or lento_by_other() then "All safehouses are open and on the map."
                else "All safehouses but Key Lento are open and on the map. Key Lento joins them once it is rebuilt: pick it as your home, or switch on the free rebuild.", 10)
        end
    elseif saved.home == nil then
        close_others(nil)
    end
    told_all = true
    for _, home in HOMES do
        if saved.homes[home.key] and not estate_on(home.estate) then
            estate_set(home.estate, true)
            log("home " .. home.key .. " opened again")
        end
        if saved.home == home.key and estate_on(home.estate) then
            close_others(home) -- also in a savegame from before this rule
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

-- All of ours is taken back: the missions are on offer again, the homes as the story has them.
local function rest(why: string)
    if not saved.on and next(saved.held) == nil then
        return
    end
    for _, step in STEPS do
        give_back(step)
    end
    move_out()
    saved.on = false
    remember()
    GameUI.hint("EPILOGUE VI", why, 8)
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
        if asking then -- its answer would still be acted on
            GameUI.close_menu()
            asking = false
        end
        want_home, want_ask, want_back, want_start = nil, false, false, nil
        if saved.back == "wanted" and money_back() then -- not gone yet: it is not left for a later day
            saved.back = "stay"
            remember()
        end
        rest("Switched off: the last main missions are back on the map.")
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
    -- Only the early start held the story, and it is off again.
    if not (settings.early or over or saved.back == "done") and (saved.on or next(saved.held) ~= nil) then
        if asking then
            GameUI.close_menu()
            asking = false
        end
        rest("The story goes on: its missions are back on the map.")
        return looks()
    end
    local new = false
    if settings.early or saved.back == "done" then
        new = hold(STEPS[1])
    end
    if settings.early or over or saved.back == "done" then
        new = hold(STEPS[2]) or new
    end
    if new or (over and not saved.on) then
        local again = not saved.on
        saved.on = true
        saved.over = saved.over or over -- a load in the next seconds still knows it
        remember()
        -- Switched on again: the home picked before, which switching off closed. Key Lento is not paid twice.
        for _, home in HOMES do
            if again and saved.home == home.key and not move_in(home) then
                saved.home, saved.asked = nil, false -- asked anew
                remember()
                break
            end
        end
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
local function set(what: "enabled" | "early" | "free" | "all" | "partner", on: boolean)
    if settings[what] ~= on then
        settings[what] = on
        vise.storage.set(what, on)
        page:set_toggle(what, on)
        if what == "all" then
            told_all = not on
        end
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
page:add_toggle("all", "All safehouses", "On: every safehouse of the story is open and on the map while the epilogue runs. Off: only the home you picked.", settings.all, function(on)
    set("all", on)
end)
page:add_toggle("partner", "Partner at home", "On: with Key Lento as your home, you live there together: your partner is at home from the evening to the morning. Off: they stay away.", settings.partner, function(on)
    set("partner", on)
    if by_title and not on then
        GameUI.hint("EPILOGUE VI", "On PengVIn, switch Partner at home off on the mod's own settings page as well.", 8)
    end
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
local PAGE = { enabled = true, early = false, free = false, all = false, partner = true }
local function from_page(config, what: "enabled" | "early" | "free" | "all" | "partner")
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
    if type(config) == "table" and type(config.house) == "boolean" then
        by_title = config.house
    end
    if type(config) == "table" and (config.rev == nil or config.rev ~= revision) then
        revision = config.rev
        from_page(config, "enabled")
        from_page(config, "early")
        from_page(config, "free")
        from_page(config, "all")
        from_page(config, "partner")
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
    if vise.native.available() then
        Bed.update(step)
    end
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
        Partner.second(settings.enabled and saved.on and near.keylento == true)
    end
end)
if vise.on_unload then
    vise.on_unload(function()
        Bed.stop()
        Partner.stop()
        Tank.second(false)
    end)
end
log("ready, " .. VERSION)
