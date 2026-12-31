-- Epilogue VI: life after purgatory.
-- Once the story is over it stays over: the last main missions leave the map and the mission list,
-- and the player picks the home to live in from here on. Everything can be switched back.
-- Runs on VISE (game 1.0.2.1). Nothing of the story is skipped or passed: its waiting step stays
-- where it is, only not on offer, and what was held back is noted in the savegame itself.

local GameUI = require("game_ui")
local MenuBridge = require("menu_bridge")
local ListMenu = require("list_menu_helpers")

local VERSION = "0.5.3"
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

local LUCIA, JASON = 0xD058819F, 0x072B3FF4
local function exists(h: any): boolean
    return type(h) == "string" and vise.native.handle_valid(h) == true and call("ENTITY::DOES_ENTITY_EXIST", "h->b", h) == true
end
-- The one who is played: which of the two, and the body.
local function played(): number
    return call("PLAYER::_GET_PLAYER_CHARACTER_HASH", "i32->u32", 0) or 0
end
local function me(): string?
    local ped = call("PLAYER::PLAYER_PED_ID", "->h")
    return if type(ped) == "string" and vise.native.handle_valid(ped) then ped else nil
end
-- Where one is; the first is nil when the title does not say.
local function where(h: any): (number?, number, number)
    if h == nil then
        return nil, 0, 0
    end
    local ok, x, y, z = pcall(vise.native.call, "ENTITY::GET_ENTITY_COORDS", "h,b->v3", h, true)
    if not ok or type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then
        return nil, 0, 0
    end
    return x, y, z
end
-- The title's own place for doing something (a scenario point) of this kind, within r metres.
local function place_near(kind: number, x: number, y: number, z: number, r: number): string?
    local out = buffer.create(512)
    call("TASK::GET_SCENARIO_POINTS_IN_AREA", "v3,f32,buf->i32", x, y, z, r, out)
    local list = buffer.readu32(out, 0) + buffer.readu32(out, 4) * 0x100000000
    local head = if list > 0x10000 then vise.memory.read(list, 0x28) else nil
    if head == nil or buffer.readu32(head, 16) ~= 16 then
        return nil
    end
    for i = 0, math.min(buffer.readu32(head, 8), 16) - 1 do
        local one = vise.memory.read(list + 0x28 + i * 16, 16)
        local point = one and buffer.readstring(one, 0, 16)
        if point and call("TASK::DOES_SCENARIO_POINT_EXIST", "h->b", point) == true
            and call("TASK::_GET_SCENARIO_TYPE_OF_POINT", "h->u32", point) == kind then
            return point
        end
    end
    return nil
end
-- What became of an object asked for: false while it is on its way, then true and the object, if there is one.
local function made_of(request: number): (boolean, any)
    local ok, state, entity = pcall(vise.native.call, "VISE::_CREATE_RESULT", "u32->i32,h", request)
    if ok and state == 1 then
        return false, nil
    end
    call("VISE::_CREATE_RELEASE", "u32->", request)
    return true, if ok and state == 2 then entity else nil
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
    extended = vise.storage.get("extended") ~= false, -- the title's own home routine, where the library is
    cars = vise.storage.get("cars") ~= false, -- what the player leaves by the home stands there after a load
}
-- In the savegame: on (the epilogue runs), held (steps held back, with their old flags), homes
-- (opened by us), closed (the story's, closed by us), rebuilt (Key Lento paid for), home (the one picked), icons
-- (homes put on or off the map by us, as they were), back (the way back after the ending: "stay",
-- "going", "done"; "ahead" and "coming" on the way to the ending again), wallet and bank (the money from before going back).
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
-- then, and nothing is paid here. A savegame changed with an editor can have the ruin open: it waits too,
-- and is open again once the mod is off. Another mod's house needs a moment to be there after a load.
local ruin_for = 0
local function open_all()
    local changed = false
    if settings.free and not saved.rebuilt and not lento_by_other() then
        saved.rebuilt, changed = true, true
        log("Key Lento rebuilt, paid nothing")
    end
    for _, home in HOMES do
        if (home.key ~= "keylento" or saved.rebuilt or lento_by_other()) and open(home) then
            changed = true
            log(string.format("home %s opened with the others: on %s", home.key, tostring(estate_on(home.estate))))
        end
    end
    local lento = HOMES[1]
    if saved.rebuilt or saved.home == lento.key or saved.homes[lento.key] or lento_by_other() or not estate_on(lento.estate) then
        ruin_for = 0
    else
        ruin_for += 1
        if ruin_for >= 10 then
            ruin_for = 0
            estate_set(lento.estate, false)
            saved.closed[lento.key], changed = true, true
            log("home keylento closed: not rebuilt yet")
        end
    end
    if changed then
        remember()
    end
end

-- One home at a time, as in the story: the others leave the map. Those the story had open are
-- noted, and open again when the mod is switched off; their deeds and the marks of the story stay.
-- (The title refuses to take a deed back: both its calls for it skip property. A deed of a closed home shows nowhere.)
-- Without a home picked yet, only those opened by us are closed.
local function close_others(home: Home?)
    if settings.all then
        return
    end
    local changed = false
    for _, other in HOMES do
        if (if home then other.key ~= home.key else saved.homes[other.key] == true) and estate_on(other.estate) then
            estate_set(other.estate, false)
            changed = true
            if saved.homes[other.key] then
                saved.homes[other.key] = nil
                unmark(other)
            else
                saved.closed[other.key] = true
            end
            log(string.format("home %s closed: on %s", other.key, tostring(estate_on(other.estate))))
        end
    end
    if changed then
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
        -- Its mark goes too where the home itself was open before us, as in a savegame changed with an editor.
        -- After going back the story has set its own: those stay.
        if saved.back ~= "done" then
            unmark(home)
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

-- Both ways, back to the days after VCIA Takedown and, when the mod is switched off there, on to the ending again.
local WAYS = {
    back = { step = STEPS[1], wanted = "wanted", under = "going", failed = "stay", what = "going back",
        no = "The game would not go back just now. You stay where the story ended." },
    ahead = { step = STEPS[2], wanted = "ahead", under = "coming", failed = "done", what = "going on to the ending",
        no = "The game would not go on to the ending just now. Your story stays after VCIA Takedown." },
}
-- Once all is put back, the title is asked for one autosave of its own: the savegame is then as if the
-- mod had never been there, also for somebody who quits without saving.
local save_soon: number? = nil
local function keep_it()
    log("autosave asked for: " .. tostring(call("MISC::_REQUEST_AUTO_SAVE", "->u32")))
end
local function set_out(way)
    local wallet, bank = money(WALLET, 0), money(BANK, 0)
    if wallet < 0 or bank < 0 then
        return tell(way.what, "the money can't be read yet")
    end
    -- Asked for again after it failed: what was there the first time still counts.
    saved.back, saved.wallet, saved.bank = way.under, math.max(wallet, saved.wallet), math.max(bank, saved.bank)
    remember()
    local ok, why = vise.story.run_flow(way.step.node)
    if not ok then
        saved.back = way.wanted
        tries += 1
        tell(way.what, "not yet: " .. tostring(why))
        if tries > 60 and money_back() then
            saved.back = way.failed
            GameUI.hint("EPILOGUE VI", way.no, 10)
        end
        return remember()
    end
    tell(way.what, "asked for")
end

-- Whether it is still under way. The title may take minutes over it: while it is at work nothing is
-- given up, and the money stays noted until it is back.
local going_for = 0
local function under_way(way): boolean
    local state = vise.story.flow_status()
    tell(way.what, tostring(state))
    if state == "queued" or state == "running" then
        going_for = 0
        return true
    end
    if state == "blocked" or state == "faulted" or state == "unavailable" then
        tries += 1
        if tries <= 5 then
            saved.back = way.wanted
            remember()
        elseif money_back() then
            saved.back = way.failed
            remember()
            GameUI.hint("EPILOGUE VI", way.no, 10)
        end
        return true
    end
    if not offered(way.step) then
        going_for += 1
        if going_for > 180 and money_back() then -- three minutes after the title was done: it will not come
            going_for = 0
            saved.back = way.failed
            remember()
            log(way.what .. " did not finish; staying")
            GameUI.hint("EPILOGUE VI", way.no .. " Load your last save.", 10)
            return false
        end
        return true -- arrived, but the step is not open yet
    end
    if not money_back() then
        return true
    end
    going_for = 0
    -- The title has put its homes in order for that day: those that are open now are the story's own.
    for _, home in HOMES do
        if estate_on(home.estate) then
            saved.homes[home.key] = nil
            saved.marks[home.key] = nil
        end
    end
    saved.closed = {}
    if way == WAYS.ahead then
        log("at the ending again")
        saved.back = nil
        move_out()
        save_soon = 4
        GameUI.hint("EPILOGUE VI", "Your story stands at its ending again, with the last main missions on the map. The game saves within a minute.", 12)
        return false
    end
    -- The story no longer waits at its finale, so there is nothing of it to give back: switching off
    -- would put it on the map together with the story's real next step.
    -- Where the jump came before it was held, it is still on offer: taken off here, without a note.
    local last = STEPS[2]
    if offered(last) then
        call(N.offer, "u64,u64,b->", last.lo, last.hi, false)
        for _, flag in { ON_OFFER, LISTED } do
            call(N.flag_off, "u32,i32->", last.name, flag)
        end
    end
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

-- The doors of the homes, by the title's own numbers. After its chapter the title locks a home's front door
-- for good; asked to, it opens it, and once the request is withdrawn the door is as the story has it.
local DOORS = {
    motel = { "0xF2E266B20EA2A426" }, -- the room's
    hotel = { "0x82B13E826C872C4B" }, -- the suite's, on the 7th floor
    -- The flat's, from Bayside Safehouse by sjackp.
    bayside = { "0xB8C1F5FF1560638C", "0xC9AA803793A5E682", "0x2D99B0B940E953BA", "0x6812AB5A722AB8AD", "0x61A00594BE24B6DF" },
    tower = { -- on the two floors of the Penthouse
        "0xE668A0EB16B31306", "0x4FAD4570494A3818", "0xCA9EED8BE2957A57",
        "0x7E8FF577CB4A4523", "0x27525D93C68A46F5", "0x4B98347EBDF3CA68", "0x8107FFED74FDCADF", "0xC4B460A5F03392E6",
        "0xF65681F98C4C2D2C", "0xC71B6C42B6D7EDCA", "0xACC3A934F9A3AF2E", "0x7164A3767986F287", "0x83E0FF7A07187BBA",
    },
}
local asked: { [string]: boolean } = {} -- the doors with a request of ours
local function unlock(home: string)
    for _, id in DOORS[home] do
        if call("OBJECT::_IS_LOCKED_DOOR", "u64->b", id) == true then
            call("OBJECT::_REQUEST_SET_DOOR_FLAGS", "u64,b,i32,i32,i32->", id, true, 1, 0, 0)
            if not asked[id] then
                asked[id] = true
                log(home .. ": unlocked " .. id)
            end
        end
    end
end
local function lock_again(home: string)
    for _, id in DOORS[home] do
        if asked[id] then
            asked[id] = nil
            call("OBJECT::_CLEAR_DOOR_FLAGS_REQUEST", "u64,b->", id, true)
            log(home .. ": the story's again: " .. id)
        end
    end
end

-- The lifts. After Chapter 4 the title closes the suite's floor of the Y Hotel to them, and with nowhere left to
-- go they are not even offered in the lobby. That it is this floor was learnt from Y Hotel Safehouse by sjackp.
-- At the ending the Penthouse's own pair in the lobby stops below its floors in the same way.
local LIFTS = {
    hotel = { shut = 0x6438779E, note = "lift", x = 1960.4, y = 1571.3, up = 20 },
    tower = { shut = 0x0A70CF08, note = "towerlift", x = -28.6, y = -939.3, up = 100 },
}
-- Nobody is shut in upstairs: then the lifts wait until the player is down again.
local function upstairs(home: string): boolean
    local one = LIFTS[home]
    local ped = me()
    if ped == nil or not vise.native.handle_valid(ped) then
        return false
    end
    local x, y, z = where(ped)
    return x ~= nil and z > one.up and math.abs(x - one.x) < 90 and math.abs(y - one.y) < 90
end
local function lift(home: string, open: boolean)
    local shut, note = LIFTS[home].shut, LIFTS[home].note
    if open and tag(shut) then
        call(N.mark_off, "u32->", shut)
        saved.marks[note] = true
        remember()
        log(home .. ": the lifts go all the way up")
    elseif not open and saved.marks[note] and not upstairs(home) then
        local block = buffer.create(64)
        call("MISC::_CONDITION_GET_DATA", "u32,buf->", shut, block)
        buffer.writeu32(block, 0, shut)
        call(N.mark_on, "buf->", block)
        saved.marks[note] = nil
        remember()
        log(home .. ": the lifts are the story's again")
    end
end

-- The flat in Bayside, after Chapter 3: Boobie has it back, his things are in it and the bed is a bare frame.
-- The sets of furniture for how the two lived in it are from Bayside Safehouse by sjackp.
local LIVED_IN, HIS = 0x18C98709, { 0xC309302B, 0xAE090E6E } -- tidy and lived in; Boobie's things, the bare bed
local BEDS = { 0x3237D563, 0x95E49CC3, 0x1423A900, 0x49409B05 } -- the same bed made up in four ways
-- Changed only while nobody is in there to see it. True once it is as asked.
local his_again = false -- the flat is still to be Boobie's again
local ours_now = false -- it was furnished for the two and is not given back yet
local told_held = -1 -- in which savegame the player was told that Boobie's things stay for now
local flat_in, flat_for = -1, 0 -- the savegame, and for how many seconds it has been loaded
local function furnish(ours: boolean): boolean
    local flat = call("INTERIOR::GET_INTERIOR_AT_COORDS", "v3->i32", -475.0, 1235.3, 8.1)
    if type(flat) ~= "number" or flat == 0 or call("INTERIOR::IS_VALID_INTERIOR", "i32->b", flat) ~= true then
        return false
    end
    local function has(id: number): boolean
        return call("INTERIOR::IS_INTERIOR_ENTITY_SET_ACTIVE", "i32,u32->b", flat, id) == true
    end
    local function made(): boolean
        return has(BEDS[1]) or has(BEDS[2]) or has(BEDS[3]) or has(BEDS[4])
    end
    -- Not before somebody's eyes, except right after a load. Only a bed is always welcome.
    local ped = me()
    if ped == nil or flat_for > 20 and call("INTERIOR::GET_INTERIOR_FROM_ENTITY", "h->i32", ped) == flat then
        if ours and ped ~= nil and not made() then
            call("INTERIOR::ACTIVATE_INTERIOR_ENTITY_SET", "i32,u32,b->", flat, BEDS[1], true)
        end
        tell("the flat", "somebody is in")
        return false
    end
    local out, come = if ours then HIS else { LIVED_IN, table.unpack(BEDS) }, if ours then { LIVED_IN } else HIS
    if ours and not made() then
        table.insert(come, BEDS[1])
    end
    -- What is not wanted goes first; the rest comes once it is gone.
    local left, held = false, false
    for _, id in out do
        if has(id) then
            call("INTERIOR::DEACTIVATE_INTERIOR_ENTITY_SET", "i32,u32,b->", flat, id, true)
            left, held = true, held or has(id)
        end
    end
    if held then
        -- The title keeps a set of which one of its scripts holds a thing, but only once the flat is loaded.
        tell("the flat", "the title holds on to something in it")
        if ours and told_held ~= generation and call("INTERIOR::GET_INTERIOR_FROM_ENTITY", "h->i32", ped) ~= flat then
            local x, y = where(ped)
            if x ~= nil and math.sqrt((x + 475) ^ 2 + (y - 1235) ^ 2) < 60 then
                told_held = generation
                GameUI.hint("EPILOGUE VI", "Boobie's things are still in the flat. They are gone once you load a savegame, or come back from far away.", 10)
            end
        end
        if ours and not made() then
            call("INTERIOR::ACTIVATE_INTERIOR_ENTITY_SET", "i32,u32,b->", flat, BEDS[1], true)
        end
    end
    if left then
        return false
    end
    for _, id in come do
        if not has(id) then
            call("INTERIOR::ACTIVATE_INTERIOR_ENTITY_SET", "i32,u32,b->", flat, id, true)
            left = true
        end
    end
    if not left then
        tell("the flat", if ours then "as the two lived in it" else "as Boobie has it")
    end
    return not left
end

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
        wanted = function() return estate_on(0x25DAB739) end, -- whoever opened it: the story, a savegame editor or the mod
        come = function() table.clear(tries_of) end,
        -- Every second: the story's streaming may board it up again.
        stay = function()
            pieces(BOARDED, false)
            pieces(OPEN, true)
            unlock("motel")
        end,
        go = function()
            table.clear(tries_of)
            pieces(OPEN, false)
            pieces(BOARDED, true)
        end,
    },
    bayside = {
        x = -475.0, y = 1232.1,
        wanted = function() return estate_on(0x33D5374F) end,
        come = function() told["the flat"] = nil end,
        stay = function() unlock("bayside") end,
        go = function() end, -- not by walking away: see looks()
    },
    hotel = {
        x = 1960.4, y = 1571.3,
        wanted = function() return estate_on(0x23901020) end,
        come = function() end,
        stay = function()
            lift("hotel", true)
            unlock("hotel")
        end,
        go = function() end, -- see looks()
    },
    tower = {
        x = -28.6, y = -939.3,
        wanted = function() return estate_on(0xE8E19F36) end,
        come = function() end,
        stay = function()
            lift("tower", true)
            unlock("tower")
        end,
        go = function() end,
    },
}
local function unprompt(prompt: any)
    if prompt then
        pcall(function() prompt:remove() end)
    end
end

-- ---------------------------------------------------------------- Dolores' tank at Key Lento
-- She is back on her table with the house, her glass tank with the blue lid is not: it is put over her.
-- She is fed once a day of the title's calendar, a mouse as in Chapter 1.
type Thing = { there: () -> boolean, put: () -> (), take: () -> () }
local function thing(model: any, x: number, y: number, z: number, news: string): Thing
    local request: number? = nil
    local handle: any = nil
    local tries = 0

    local function there(): boolean
        return exists(handle)
    end
    -- What became of the one asked for. False while it is still on its way.
    local function arrived(): boolean
        if request == nil then
            return true
        end
        local done, entity = made_of(request)
        if done then
            request = nil
            if entity ~= nil then
                handle, tries = entity, 0
            end
        end
        return done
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
    local X, Y, Z = -2349.593, -5529.572, 6.732 -- where the title has it in Chapter 1
    local tank = thing(vise.mm3_64("prop_am_tank_reptile_01b"), X, Y, Z, "Dolores has her tank")
    local mouse = thing(vise.mm3_64("prop_am_cs_snake_terrarium_mouse_01a"), X, Y - 0.32, Z + 0.08, "Dolores is fed")
    local prompt: any = nil
    local eats: number? = nil -- since when the mouse is there

    local function drop()
        unprompt(prompt)
        prompt = nil
    end
    local function today(): number
        return (call("CLOCK::GET_CLOCK_MONTH", "->i32") or 0) * 100 + (call("CLOCK::GET_CLOCK_DAY_OF_MONTH", "->i32") or 0) + 1
    end
    local function feed()
        drop()
        eats, saved.fed = clock, today()
        remember()
        mouse.put()
        call("PLAYER::_SET_PLAYER_SPECIAL_ABILITY_BOOST_ACTIVE", "h,b,b->", me(), true, false) -- focus, as in Chapter 1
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
        local ped = me()
        local x, y, z = where(ped)
        if x == nil then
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
    local ped = me()
    if ped == nil then
        return
    end
    local x, y = where(ped)
    if x == nil then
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
        if not now and LIFTS[key] then
            lift(key, false)
        end
        if now then
            look.stay()
        elseif away > 80 and DOORS[key] then -- never with the player still inside
            lock_again(key)
        end
    end
    -- Also from afar: before it is loaded the flat can always be changed.
    if flat_in ~= generation then
        flat_in, flat_for = generation, 0
    end
    flat_for += 1
    if settings.enabled and saved.on and LOOKS.bayside.wanted() then
        his_again, ours_now = false, true
        furnish(true)
    elseif ours_now then
        his_again, ours_now = true, false
    end
    if his_again and furnish(false) then
        his_again = false
    end
    Tank.second(near.keylento == true)
end

-- A savegame made at Bayside starts at its door. Soon after the picture comes the title holds what is in
-- the flat and nothing can be taken out any more until the player leaves: so it is done in the dark.
local function flat_first()
    if flat_in ~= generation then
        flat_in, flat_for = generation, 0
    end
    if flat_for == 0 and settings.enabled and saved.on and LOOKS.bayside.wanted() and not vise.story.is_mission_active() then
        his_again, ours_now = false, true
        furnish(true)
    end
end

-- ---------------------------------------------------------------- Lucia's bed at Key Lento
-- The title offers REST at this bed to Jason alone. For Lucia the same is done with the title's own
-- functions, on her own side by the wall: the place beside it is Jason's. She goes to bed with the title's
-- own movements from Chapter 1; without them, in the dark. The clock moves on, and she wakes rested.
-- The motel and the others have a bed for her, so this one is all there is to do.
-- With the library it is the title's own REST that asks for her, with its menu, the phone and the alarm, and the same
-- movements of hers. All this is then only for a savegame the library came too late for, until she has been away.
local Bed = {}
local bed_by_title = false -- the library has the title's own REST ask for her

do
    local REST, SLEEP = 0xB83C2322, 0xA5EF17D5 -- how one lies in this bed, awake and asleep
    -- Her side: where the title itself lays her at night in Chapter 1, 0.7 m from Jason's place.
    local HERS = { [REST] = { -2353.22, -5535.79, 6.58, 0.006 }, [SLEEP] = { -2353.08, -5535.77, 6.59, -1.665 } }
    local BESIDE = { -2351.9, -5534.3, 6.98, 1.57 }
    local X, Y, Z = -2352.46, -5534.38, 6.92
    local REACH = 1.9
    local FADE = vise.joaat("epiloguevi_bed")
    local TIMES = { { 6, "morning" }, { 12, "noon" }, { 18, "evening" }, { 0, "night" } }

    -- "down" to "waking": from one moment to the next, in the dark. The others: with her own movements.
    local stage: "away" | "offer" | "down" | "lying" | "choosing" | "dark" | "asleep" | "rising" | "waking"
        | "walk" | "into" | "back" | "fall" | "rouse" | "up" | "stand" = "away"
    local spent, since, hour = 0, 0, 0
    local prompt: any = nil
    local dark = false
    local lying: string? = nil -- who was sent to lie down by us
    local camera: number? = nil -- the usual one has no room between her and the wall

    local function drop()
        unprompt(prompt)
        prompt = nil
    end
    local function to(next_stage)
        stage, spent = next_stage, 0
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
    local function look_away(ms: number?)
        if camera then
            call("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", false, ms ~= nil, ms or 0, true, false, 0)
            call("CAMERA::DESTROY_CAM", "i32,b->", camera, false)
            camera = nil
        end
    end
    local function look_at_bed(ms: number?)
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
        call("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", true, ms ~= nil, ms or 0, true, false, 0)
    end
    -- ---- her own movements
    -- They are the title's: how she goes to bed at home in Chapter 1, all made around one point of the house.
    -- The mattress with its blanket and the four pillows have their own for each. The title makes its bed anew all
    -- the time, so a second one moves with her, and the title's is out of sight until she is up.
    local ROUTINE = vise.joaat("scripted@safehouse@buddy_routine@ch1@lucia@routine")
    local ORIGIN = { -2348.62, -5532.98, 5.99, 180.0 }
    local START = { -2352.90, -5534.30, 6.91, 111.2 } -- where she turns her back to the bed
    local ONCE, LOOP = 2, 1
    -- Leaves collision and gravity alone, stays as high as it is made, and can't be broken off.
    local AS_MADE, AROUND_ORIGIN = 8 + 512 + 4096 + 0x8000, 2048
    type Move = { name: string, from: number, till: number, how: number, at: { number }? }
    local MOVES: { [string]: Move } = {
        into = { name = "washroom_trans_bed_sit", from = 0.655, till = 0.775, how = ONCE, at = START },
        back = { name = "bed_sit_trans_bed_rest", from = 0, till = 0.98, how = ONCE },
        rest = { name = "bed_rest_base", from = 0, till = 1, how = LOOP },
        fall = { name = "bed_rest_trans_sleep", from = 0, till = 0.98, how = ONCE },
        sleep = { name = "sleep_base", from = 0, till = 1, how = LOOP },
        rouse = { name = "sleep_trans_bed_sit", from = 0, till = 0.97, how = ONCE },
        up = { name = "bed_rest_trans_bed_sit", from = 0, till = 0.97, how = ONCE },
        stand = { name = "bed_sit_trans_lean_counter_phone", from = 0.15, till = 0.265, how = ONCE },
    }
    local mover: string? = nil -- who is moved this way right now
    local move: Move? = nil
    local function play(thing: string, pack: number, clip: string, from: number, how: number, blend: number, at: { number }?)
        local place = at or ORIGIN
        local b = buffer.create(0x90)
        buffer.writeu32(b, 0x08, pack)
        buffer.writeu32(b, 0x0C, vise.joaat(clip))
        buffer.writef32(b, 0x10, from)
        buffer.writef32(b, 0x14, 1) -- speed
        buffer.writef32(b, 0x18, 1) -- weight
        buffer.writef32(b, 0x20, blend)
        buffer.writef32(b, 0x24, 0.25)
        buffer.writei32(b, 0x28, -1)
        buffer.writeu32(b, 0x38, how + AS_MADE + (if at then 0 else AROUND_ORIGIN))
        buffer.writeu32(b, 0x48, 1) -- the feet are not put on the floor: lying, that would lift her off the bed
        buffer.writef32(b, 0x50, -1)
        buffer.writef32(b, 0x58, place[1])
        buffer.writef32(b, 0x5C, place[2])
        buffer.writef32(b, 0x60, place[3])
        buffer.writef32(b, 0x70, place[4])
        call("TASK::PLAY_ENTITY_SCRIPTED_ANIM", "h,buf->", thing, b)
    end
    -- Where to look down for each, what it is, and the name of its part.
    local MATTRESS, PILLOW = 1726484608, 672439706
    local PARTS = {
        { model = MATTRESS, part = "mattress", spots = { { -2354.12, -5536.32 }, { -2353.0, -5535.5 }, { -2352.6, -5535.4 } } },
        { model = PILLOW, part = "pillow_l_top", spots = { { -2354.12, -5536.0 } } },
        { model = PILLOW, part = "pillow_r_top", spots = { { -2354.12, -5535.36 } } },
        { model = PILLOW, part = "pillow_l_bot", spots = { { -2353.84, -5536.32 } } },
        { model = PILLOW, part = "pillow_r_bot", spots = { { -2353.84, -5535.04 } } },
    }
    type Bedding = { title: string, part: string, request: number?, ours: any, gone: boolean? }
    local bedding: { Bedding } = {}
    local ours_shown, title_hidden = false, false

    local function in_hex(h: string): string
        local id = buffer.fromstring(h)
        return string.format("%08X%08X%08X%08X", buffer.readu32(id, 4), buffer.readu32(id, 0), buffer.readu32(id, 12), buffer.readu32(id, 8))
    end
    local function looked_down_at(spot: { number }): string?
        local test = call("SHAPETEST::START_EXPENSIVE_SYNCHRONOUS_SHAPE_TEST_LOS_PROBE", "v3,v3,i32,h,i32->i32",
            spot[1], spot[2], 8.2, spot[1], spot[2], 5.5, -1, me(), 4)
        if type(test) ~= "number" or test == 0 then
            return nil
        end
        local hit, where, normal, thing = buffer.create(16), buffer.create(16), buffer.create(16), buffer.create(16)
        call("SHAPETEST::GET_SHAPE_TEST_RESULT", "i32,buf,buf,buf,buf,b->i32", test, hit, where, normal, thing, false)
        local h = buffer.tostring(thing)
        return if exists(h) then h else nil
    end
    -- What was asked for is waited for, or it would be left standing.
    local function arrived(b: Bedding): boolean
        if b.request then
            local done, entity = made_of(b.request)
            if not done then
                return false
            end
            b.request, b.ours = nil, entity
            if exists(b.ours) then
                -- The red cover is this one bed's own. Only the library can give it to a second one.
                if exists(b.title) then
                    vise.events.emit("epilogue_vi:look", { from = in_hex(b.title), to = in_hex(b.ours) })
                end
                call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", b.ours, false)
                call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", b.ours, true)
                call("ENTITY::SET_ENTITY_COLLISION", "h,b,b->", b.ours, false, false)
            end
        end
        return true
    end
    -- Another in the bed has the title's moving already.
    local function bed_is_shared(): boolean
        local them = call("PLAYER::_GET_PARTNER_PED", "->h")
        if type(them) ~= "string" or not exists(them) then
            return false
        end
        local x, y, z = where(them)
        return x ~= nil and (x + 2353.2) ^ 2 + (y + 5536) ^ 2 < 4 and math.abs(z - 6.8) < 1
    end
    local function ask_for_bedding()
        if #bedding > 0 then
            return
        elseif bed_is_shared() then
            return log("bed: somebody is in it, the title moves the blanket")
        end
        local found: { Bedding } = {}
        for _, p in PARTS do
            for _, spot in p.spots do
                local h = looked_down_at(spot)
                if h and call("ENTITY::GET_ENTITY_MODEL", "h->u32", h) == p.model then
                    table.insert(found, { title = h, part = p.part })
                    break
                end
            end
        end
        if #found < #PARTS then
            return log(string.format("bed: %d of %d parts found, it stays made", #found, #PARTS))
        end
        for _, b in found do
            local x, y, z = where(b.title)
            local model = call("ENTITY::GET_ENTITY_MODEL", "h->u64", b.title)
            local got, why = nil :: any, nil :: any
            if x ~= nil then
                got, why = call("VISE::_CREATE_OBJECT_TRACKED", "u64,v3,b->u32", model, x, y, z, false)
            end
            b.request = if type(got) == "number" and got ~= 0 then got else nil
            if b.request == nil then
                log("bed: no second " .. b.part .. ", it stays made: " .. tostring(why))
            end
        end
        bedding = found
    end
    local function bedding_ready(): boolean
        local all = #bedding > 0
        for _, b in bedding do
            all = arrived(b) and exists(b.ours) and all
        end
        return all
    end
    -- Hers in place of the title's: first the one shows, then the other goes, so there is no gap.
    local function show_bedding()
        if ours_shown and not title_hidden then
            title_hidden = true
            for _, b in bedding do
                if exists(b.title) then
                    call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", b.title, false)
                end
            end
        end
    end
    -- True once nothing of it is left.
    local function put_bedding_back(): boolean
        for i = #bedding, 1, -1 do
            local b = bedding[i]
            if not b.gone and exists(b.title) then
                call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", b.title, true)
            end
            b.gone = true
            if arrived(b) then
                if exists(b.ours) then
                    call("OBJECT::DELETE_OBJECT", "buf->", buffer.fromstring(b.ours))
                end
                table.remove(bedding, i)
            end
        end
        ours_shown, title_hidden = false, false
        return #bedding == 0
    end
    local function begin(name: string)
        local ped = mover :: string
        local m = MOVES[name]
        move = m
        call("ENTITY::SET_ENTITY_COLLISION", "h,b,b->", ped, false, false) -- or the mattress pushes her off
        play(ped, ROUTINE, m.name .. "_ped_00", m.from, m.how, 0.25, m.at)
        if bedding_ready() then
            for _, b in bedding do
                play(b.ours, ROUTINE, m.name .. "_" .. b.part, m.from, m.how, if ours_shown then 0.25 else 0)
                call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", b.ours, true)
            end
            if not ours_shown then
                ours_shown = true
                log("bed: the blanket moves with her")
            end
        end
    end
    -- nil: it was broken off
    local function done(): boolean?
        local m, ped = move, mover
        if m == nil or ped == nil then
            return nil
        end
        local at = call("ENTITY::GET_ENTITY_ANIM_CURRENT_TIME", "h,u32,u32->f32", ped, ROUTINE, vise.joaat(m.name .. "_ped_00"))
        if type(at) ~= "number" or at <= 0 then
            return if spent > 0.8 then nil else false
        end
        return at >= m.till
    end
    -- Hers to move about again, where she is.
    local function let_her_go(ped: string)
        call("ENTITY::SET_ENTITY_COLLISION", "h,b,b->", ped, true, true)
        call("TASK::CLEAR_PED_TASKS", "h,b,b->", ped, true, false)
        mover, move = nil, nil
    end
    local function walk_to_bed(ped: string)
        local b = buffer.create(0x50)
        buffer.writef32(b, 0x00, START[1])
        buffer.writef32(b, 0x04, START[2])
        buffer.writef32(b, 0x08, START[3])
        buffer.writef32(b, 0x10, 1) -- walking
        buffer.writei32(b, 0x14, 5000)
        buffer.writeu8(b, 0x18, 1) -- and stops there
        buffer.writef32(b, 0x1C, 0.1)
        buffer.writef32(b, 0x20, math.rad(START[4]))
        local part = {}
        for i = 0, 4 do -- the title takes it as one block
            part[i + 1] = buffer.readstring(b, i * 16, 16)
        end
        call("TASK::TASK_GO_STRAIGHT_TO_COORD", "h,h,h,h,h,h->", ped, table.unpack(part))
    end

    -- Whether the bed stands: its own place for lying is there.
    local function stands(): boolean
        return place_near(REST, X, Y, Z, 2) ~= nil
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
        if mover then
            begin("up")
            to("up")
            return
        end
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
                if mover then
                    begin("fall")
                    to("fall")
                    return
                end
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
        local moved = mover
        if moved then
            local before = stage
            if exists(moved) then
                local x, y = where(moved)
                if before ~= "walk" and x ~= nil and (x - X) ^ 2 + (y - Y) ^ 2 < 9 then
                    rise(moved)
                end
                let_her_go(moved)
                log("bed: up again, " .. before)
            end
            mover, move = nil, nil
            put_bedding_back()
        end
        local ped = lying
        lying = nil
        if exists(ped) and lies(ped) then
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
        local ped = me()
        if ped == nil or played() ~= LUCIA then
            return nil, false
        end
        local x, y, z = where(ped)
        if x == nil then
            return nil, false
        end
        local reach = if mover then 3.2 else REACH
        return ped, (x - X) ^ 2 + (y - Y) ^ 2 < reach ^ 2 and math.abs(z - Z) < 1.2
    end

    -- Where the title's own is wanted for her: the library is asked for it.
    function Bed.title(): boolean
        return settings.enabled and settings.extended and saved.on and saved.home == "keylento"
    end

    function Bed.update(step: number)
        spent += step
        since += step
        if since < 0.2 then
            return
        end
        since = 0
        if mover then
            show_bedding()
        elseif #bedding > 0 then
            put_bedding_back()
        end
        if stage == "away" and not near.keylento then
            return
        end
        local ped, close = here()
        local titles = bed_by_title and settings.extended
        if titles and ped then -- her movements are there before she is
            call("STREAMING::REQUEST_ANIM_DICT", "u32->", ROUTINE)
        end
        if ped == nil or not close or (stage == "offer" and titles) then
            return Bed.stop()
        end
        if mover and stage ~= "walk" and stage ~= "choosing" and stage ~= "dark" and stage ~= "asleep" then
            local over = done()
            if over == nil then
                log("bed: she was disturbed, " .. stage)
                return Bed.stop()
            elseif not over then
                return
            elseif stage == "into" then
                begin("back")
                to("back")
            elseif stage == "back" then
                begin("rest")
                choose()
            elseif stage == "fall" then
                begin("sleep")
                darken()
                to("dark")
            elseif stage == "rouse" or stage == "up" then
                begin("stand")
                to("stand")
                look_away(1200)
            elseif stage == "stand" then
                let_her_go(ped)
                to("away")
            end
            return
        end
        if stage == "walk" then
            local x, y = where(ped)
            if spent > 5 or (x and (x - START[1]) ^ 2 + (y - START[2]) ^ 2 < 0.03) then
                begin("into")
                to("into")
            end
            return
        end
        if stage == "away" then
            if titles then
                return tell("bed", "the title's own")
            end
            if not asking and spent > 1 and free(ped) then
                call("STREAMING::REQUEST_ANIM_DICT", "u32->", ROUTINE)
                -- On the bed itself, so it is in the picture wherever she stands.
                local made, why = GameUI.prompt_at(-2353.2, -5535.1, 6.8, "REST", function()
                    drop()
                    if call("STREAMING::HAS_ANIM_DICT_LOADED", "u32->b", ROUTINE) == true then
                        mover = ped
                        ask_for_bedding()
                        walk_to_bed(ped)
                        look_at_bed(1500)
                        log("bed: Lucia goes to bed")
                        to("walk")
                        return
                    end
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
                if not mover then
                    lie(ped, SLEEP)
                end
                to("asleep")
            end
        elseif stage == "asleep" then
            if spent > 1 then
                light()
            end
            if spent > 4 then
                if mover then
                    begin("rouse")
                    to("rouse")
                else
                    get_up()
                end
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

-- ---------------------------------------------------------------- the cars at home
-- What the player drove and left by the chosen home stands there again after a load. A car the characters
-- own is always the title's own one: it is found by its number and put on its spot, never made. Only a car
-- from the street, which no garage and no app knows, is made anew when the title has not kept it. The lists of
-- vehicles come from Help Me!, the fitted parts (paint included) from Leonida Patrol, the number from Load Where Saved.
local Parking = {}
do
    local NOTE = "Epilogue VI cars " -- and the home: each has its own note in the savegame, asked for once it is lived in
    local MAX_NOTE = 4000 -- of the 4096 bytes a note may have
    local PLACES: { [string]: { x: number, y: number } } = {
        keylento = { x = -2350.0, y = -5536.6 }, motel = { x = -5362.8, y = 3483.1 }, bayside = { x = -466.6, y = 1231.9 },
        hotel = { x = 1960.4, y = 1571.3 }, tower = { x = -28.6, y = -939.3 },
    }
    local BY_HOME, SAME, MAX = 45, 2.5, 3 -- metres, metres, cars per home
    local CLOSE, VIEW, GONE = 12, 150, 250 -- a car comes back between the first two and is let go beyond the last
    local ROUND, WAIT = 800, 9 -- metres: the title may put its car on a road nearby; seconds a street car is looked for
    -- Right after a load the owned cars are awake wherever the title has put them, for some 12 seconds; then only near the player.
    local FRESH, WORLD, AWAKE = 20, 20000, 500 -- seconds, metres, metres
    local CALM = 3 -- seconds after a load before anything is touched
    local DOUBLE_S, DOUBLE_M = 90, 4 -- how long and how close the title's own copy of the last vehicle is looked for

    -- model as "0x" and capitals; h in radians, as the title gives and takes it; items nil = not known
    type Car = { home: string, model: string, x: number, y: number, z: number, h: number, items: { number }?,
        number: number?, own: boolean, back: number?, -- back: since a load it is looked for, this many seconds so far
        handle: string?, ours: boolean, used: boolean, made: number, again: number, beside: { [string]: boolean } }
    type Job = { car: Car, phase: "load" | "make" | "parts", waited: number, req: number? }
    local cars: { Car } = {} -- oldest first
    local gen = -1
    local books: { [string]: boolean } = {} -- the homes whose note is read; false = to be written
    local now, calm = 0, 0 -- in calls, one a second
    local early = 0 -- seconds since a savegame's note was first read
    local off_in = -1 -- the savegame in which this was switched off: what happened meanwhile is not undone
    local driving: string?, left: string?, left_for = nil, nil, 0
    local job: Job? = nil
    local out = buffer.create(64)

    -- ---- asking the title
    local function valid(h: any): boolean
        return type(h) == "string" and vise.native.handle_valid(h) == true
    end
    local function alive(h: any): boolean
        return exists(h) and call("ENTITY::IS_ENTITY_DEAD", "h->b", h) ~= true
    end
    local function model_of(h: string): string?
        local m = call("ENTITY::GET_ENTITY_MODEL", "h->u64", h)
        return if type(m) == "string" and string.match(m, "^0[xX]%x+$") then "0x" .. string.upper(string.sub(m, 3)) else nil
    end
    local function driver(h: string): string?
        local p = call("VEHICLE::GET_PED_IN_VEHICLE_SEAT", "h,i32->h", h, -1)
        return if valid(p) then p else nil
    end
    local function standing(h: string): boolean
        local speed = call("ENTITY::GET_ENTITY_SPEED", "h->f32", h)
        return type(speed) == "number" and speed < 0.3
    end
    local function far(ax: number, ay: number, bx: number, by: number): number
        return math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2)
    end
    -- A car of the player's own has a record in the title: number at 0x5C, 0x88 bytes each. Its garage and the Scooter Bros
    -- app keep it, so none is ever made a second time. Found by ViceGarage. Owned also when it cannot be told. Second: whether
    -- it is the one car a character has out in the world (who, at 0x58). The others belong in their garages, and a street car
    -- left in a home's own parking space is the title's to keep as well.
    local POOL, NUMBER = 0x7ED5610, 0x45EEBD7D
    -- The title's number of a vehicle it keeps, the same after a load.
    local function number_of(h: string): number?
        local number = if call("DECORATOR::DECOR_EXIST_ON", "h,u32->b", h, NUMBER) == true then call("DECORATOR::DECOR_GET_INT", "h,u32->u32", h, NUMBER) else nil
        return if type(number) == "number" and number ~= 0 then number else nil
    end
    -- The owned cars by their number, and whether each is that one car; nil when it cannot be told. Read in
    -- blocks: a read may have 4096 bytes, which is 30 records or the marks of a thousand.
    local ROW = 0x88
    local function garage(): { [number]: boolean }?
        local base = call("VISE::_GAME_IMAGE_BASE", "->u64")
        base = if type(base) == "string" then tonumber(base) else base
        if type(base) ~= "number" or base < 65536 then
            return nil
        end
        local function u64(b: buffer, at: number): number
            return buffer.readu32(b, at + 4) * 4294967296 + buffer.readu32(b, at)
        end
        local ok, all = pcall(function(): { [number]: boolean }?
            local pool = vise.memory.read(u64(vise.memory.read(base + POOL, 8), 0), 0x34)
            local rows, count, used = u64(pool, 0), buffer.readu32(pool, 0xC), buffer.readu32(pool, 0x30)
            if used == 0 or count > 1000 then
                return nil
            elseif count == 0 then
                return {}
            end
            local marks = vise.memory.read(u64(pool, 0x28), count * 4)
            local list: { [number]: boolean } = {}
            for first = 0, count - 1, 30 do
                local n = math.min(30, count - first)
                local block: buffer? = nil
                for i = 0, n - 1 do
                    if bit32.band(buffer.readu32(marks, (first + i) * 4), used) == used then
                        local b = block or vise.memory.read(rows + first * ROW, n * ROW)
                        block = b
                        local who = buffer.readu32(b, i * ROW + 0x58)
                        list[buffer.readu32(b, i * ROW + 0x5C)] = who == LUCIA or who == JASON
                    end
                end
            end
            return list
        end)
        return if ok then all else nil
    end
    local function own(number: number?): boolean
        if number == nil then
            return false
        end
        local all = garage()
        return all == nil or all[number] ~= nil
    end
    -- Boats, aircraft and trains are not parked.
    local by_land: { [string]: boolean } = {}
    local function land(model: string): boolean
        if by_land[model] == nil then
            local no = false
            for _, name in { "IS_THIS_MODEL_A_BOAT", "_IS_THIS_MODEL_A_JETSKI", "IS_THIS_MODEL_A_HELI", "IS_THIS_MODEL_A_PLANE", "IS_THIS_MODEL_A_TRAIN" } do
                no = no or call("VEHICLE::" .. name, "u64->b", model) == true
            end
            by_land[model] = not no
        end
        return by_land[model]
    end
    -- The vehicles within r of a point; nil when the title gives no list.
    local function around(x: number, y: number, z: number, r: number): { string }?
        local set = call("ITEMSETS::CREATE_ITEMSET", "b->i32", true)
        if type(set) ~= "number" then
            return nil
        end
        local found: { string }? = nil
        local asked = pcall(vise.native.call, "ENTITY::_GET_ENTITIES_NEAR_POINT", "v3,f32,i32,i32->i32", x, y, z, r, set, 2)
        local n = call("ITEMSETS::GET_ITEMSET_SIZE", "i32->i32", set)
        if asked and type(n) == "number" then
            local list: { string } = {}
            for i = 0, n - 1 do
                local item = call("ITEMSETS::GET_INDEXED_ITEM_IN_ITEMSET", "i32,i32->i32", i, set)
                local h = if item ~= nil then call("MISC::_GET_VEHICLE_FROM_INDEXED_ITEM", "i32->h", item) else nil
                if exists(h) then
                    table.insert(list, h)
                end
            end
            found = list
        end
        call("ITEMSETS::DESTROY_ITEMSET", "i32->", set)
        return found
    end

    -- ---- the parts on a car: the title fills in the address of an array, its count at 8, the parts from 0x28
    local function items_on(h: string): { number }?
        buffer.fill(out, 0, 0)
        if not pcall(vise.native.call, "VEHICLE::_GET_MOD_ITEMS_ON_VEHICLE", "h,buf->", h, out) then
            return nil
        end
        local at = buffer.readu32(out, 4) * 4294967296 + buffer.readu32(out, 0)
        if at < 65536 then
            return nil
        end
        local ok, head = pcall(vise.memory.read, at, 64)
        if not ok or head == nil then
            return nil
        end
        local count = buffer.readu32(head, 8)
        if count == 0 or count > 300 then -- none at all is no car's: better not known than all taken off
            return nil
        end
        local ok_all, all = pcall(vise.memory.read, at, 0x28 + count * 4)
        if not ok_all or all == nil then
            return nil
        end
        local list = {}
        for i = 0, count - 1 do
            table.insert(list, buffer.readu32(all, 0x28 + i * 4))
        end
        return list
    end
    local function missing(from: { number }, other: { number }): { number }
        local list = {}
        for _, item in other do
            if table.find(from, item) == nil then
                table.insert(list, item)
            end
        end
        return list
    end
    local function same_items(a: { number }?, b: { number }?): boolean
        return a ~= nil and b ~= nil and #missing(a, b) == 0 and #missing(b, a) == 0
    end
    local function put_parts(h: string, want: { number }?)
        local have = if want then items_on(h) else nil
        if want == nil or have == nil then
            return
        end
        for _, item in missing(want, have) do
            call("VEHICLE::_REMOVE_MOD_ITEM_FROM_VEHICLE", "h,u32->", h, item)
        end
        for _, item in missing(have, want) do
            call("VEHICLE::_ADD_MOD_ITEM_TO_VEHICLE", "h,u32,b->", h, item, false)
        end
    end

    -- ---- the note: "v3|model,x,y,z,heading,parts,number|...", a part as six signs, "own" after the number of an owned car. A car has some 170 of them.
    local SIGNS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local function pack(item: number): string
        local text = ""
        for _ = 1, 6 do
            local n = item % 64
            text ..= string.sub(SIGNS, n + 1, n + 1)
            item = (item - n) / 64
        end
        return text
    end
    local function unpack_items(text: string): { number }?
        local items = {}
        for at = 1, #text - 5, 6 do
            local item = 0
            for i = 5, 0, -1 do
                item = item * 64 + (string.find(SIGNS, string.sub(text, at + i, at + i), 1, true) :: number) - 1
            end
            if item < 4294967296 then
                table.insert(items, item)
            end
        end
        return if #items > 0 then items else nil
    end
    local function line(car: Car, parts: boolean): string
        local items = {}
        for _, item in (if parts then car.items or {} else {}) :: { number } do
            table.insert(items, pack(item))
        end
        return string.format("%s,%.2f,%.2f,%.2f,%.3f,%s,%s%s", car.model, car.x, car.y, car.z, car.h, table.concat(items),
            if car.number then string.format("%08X", car.number) else "", if car.own then "own" else "")
    end
    -- Too long: the parts go first from the oldest cars.
    local function encode(home: string): string
        local here: { Car } = {}
        for _, car in cars do
            if car.home == home then
                table.insert(here, car)
            end
        end
        for bare = 0, #here do
            local lines = { "v3" }
            for i, car in here do
                table.insert(lines, line(car, i > bare))
            end
            local all = table.concat(lines, "|")
            if #all <= MAX_NOTE then
                if bare > 0 then
                    log(string.format("parking: no room for the parts of %d cars by %s", bare, home))
                end
                return all
            end
        end
        return "v3"
    end
    local function decode(home: string, text: string)
        if string.sub(text, 1, 3) ~= "v3|" then -- from a trial version: it does not say which cars are owned
            return
        end
        for model, x, y, z, h, parts, no, whose in string.gmatch(text, "|(0x%x+),([%d%.%-]+),([%d%.%-]+),([%d%.%-]+),([%d%.%-]+),([%w%+/]*),(%x*)(%a*)") do
            local nx, ny, nz, nh = tonumber(x), tonumber(y), tonumber(z), tonumber(h)
            if nx and ny and nz and nh then
                table.insert(cars, { home = home, model = model, x = nx, y = ny, z = nz, h = nh, items = unpack_items(parts),
                    number = tonumber(no, 16), own = whose == "own", back = if no ~= "" and not (whose == "own" and off_in == gen) then 0 else nil,
                    ours = false, used = false, made = 0, again = 0, beside = {} })
            end
        end
    end

    -- ---- letting go
    -- A car may come nearer than CLOSE when the player looks elsewhere: Key Lento's bed is that near its drive.
    local function in_sight(car: Car, away: number): boolean
        return away < 5 or (away < CLOSE and call("CAMERA::IS_SPHERE_VISIBLE", "v3,f32->b", car.x, car.y, car.z + 0.7, 3.0) ~= false)
    end
    local function release(car: Car)
        if car.ours and exists(car.handle) then
            call("ENTITY::SET_ENTITY_AS_NO_LONGER_NEEDED", "buf->", buffer.fromstring(car.handle :: string))
        end
        car.ours = false
    end
    local function cancel()
        local j = job
        if j == nil then
            return
        end
        job = nil
        if j.req then
            call("VISE::_CREATE_RELEASE", "u32->", j.req)
        end
        if j.phase ~= "parts" then
            call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED", "u64->", j.car.model)
        end
    end
    local function forget(car: Car)
        if job and job.car == car then
            cancel()
        end
        release(car)
        local at = table.find(cars, car)
        if at then
            table.remove(cars, at)
        end
    end
    local function clear()
        cancel()
        for _, car in cars do
            release(car)
        end
        cars, books, driving, left, calm, gen, early = {}, {}, nil, nil, CALM, -1, 0
    end
    -- False until the home's note is read. A note that could not be read is never written over.
    local function recall(home: string): boolean
        local g, text, why = vise.gameui.save_get(NOTE .. home)
        if type(g) ~= "number" then
            return false
        end
        if g ~= gen then
            clear()
            gen = g
        end
        if books[home] == nil then
            if why == "not_read" then
                tell("the cars' note", home .. ": could not be read")
                return false
            end
            books[home] = true
            if type(text) == "string" then
                decode(home, text)
            end
            tell("the cars' note", string.format("%s: savegame %d, %d cars in all", home, g, #cars))
        end
        return true
    end

    local function car_of(h: string?, number: number?): Car?
        for _, car in cars do
            if h ~= nil and car.handle == h or number ~= nil and car.number == number then
                return car
            end
        end
        return nil
    end

    -- ---- a car is left by the home
    local function note(h: string, home: string)
        local model = model_of(h)
        local x, y, z = where(h)
        local heading = call("ENTITY::GET_ENTITY_HEADING", "h->f32", h)
        if model == nil or x == nil or type(heading) ~= "number" or not land(model) then
            return
        end
        local number = number_of(h)
        local car = car_of(h, number)
        if car then
            table.remove(cars, table.find(cars, car))
        else
            car = { home = home, model = model, x = x, y = y, z = z, h = heading, items = nil, number = number, own = false, back = nil, handle = h, ours = false, used = true, made = 0, again = 0, beside = {} }
        end
        assert(car)
        if books[car.home] ~= nil then
            books[car.home] = false -- it may leave another home's note for this one
        end
        car.home, car.model, car.x, car.y, car.z, car.h, car.used = home, model, x, y, z, heading, true
        car.handle, car.number, car.back = h, number or car.number, nil
        car.own = own(car.number)
        car.items = if car.own then nil else items_on(h) or car.items -- the title keeps the parts of an owned one
        local here: { Car } = {}
        for _, other in table.clone(cars) do
            if other.home == home then
                if far(other.x, other.y, x, y) < SAME and math.abs(other.z - z) < 3 then
                    forget(other)
                else
                    table.insert(here, other)
                end
            end
        end
        if #here >= MAX then
            local goes = here[1]
            for _, other in here do
                local ox, oy = nil, 0
                if alive(other.handle) then
                    ox, oy = where(other.handle :: string)
                end
                if ox and far(ox, oy, other.x, other.y) > SAME then -- it is out
                    goes = other
                    break
                end
            end
            log(string.format("parking: no room, %s is forgotten", goes.model))
            forget(goes)
        end
        table.insert(cars, car)
        books[home] = false
        log(string.format("parking: %s stands by %s at %.1f %.1f %.1f, %s parts", model, home, x, y, z, if car.own then "owned, its" elseif car.items then tostring(#car.items) else "unknown"))
    end
    local function follow(home: string, mission: boolean)
        local ped = me()
        local using = if valid(ped) then call("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", ped, false) else nil
        local at_wheel = exists(using) and driver(using) == ped
        if at_wheel and using ~= driving then
            left, left_for, driving = driving, 0, using
            -- After a load the title brings the player's last vehicle back where it was left: if that is
            -- one of these cars, it is out, and no second one is to be made.
            local known = car_of(using, number_of(using))
            if known then
                if known.handle ~= using then
                    release(known)
                    known.handle, known.ours = using, false
                end
                known.back = nil
            else
                local model, items = model_of(using), items_on(using)
                for _, car in cars do
                    local free = not alive(car.handle)
                    local x, y = where(using)
                    -- The title may have put two of them on the same spot: whichever is taken is the one noted.
                    local twin = not free and not car.used and x ~= nil and far(x, y, car.x, car.y) < SAME
                    if car.model == model and (twin or (free and same_items(car.items, items))) then
                        if job and job.car == car then
                            cancel()
                        end
                        release(car)
                        car.handle, car.ours = using, false
                        break
                    end
                end
            end
        elseif not at_wheel and driving then
            left, left_for, driving = driving, 0, nil
        end
        local mine = car_of(driving)
        if mine then
            mine.used = true
        end
        if left == nil or left == using then -- getting in again, or somebody still in it with the player
            return
        end
        left_for += 1
        if not alive(left) or left_for > 30 then
            left = nil
        elseif standing(left) then
            local h, place = left, PLACES[home]
            left = nil
            local x, y = where(h)
            local others = mission and car_of(h) == nil and call("ENTITY::IS_ENTITY_A_MISSION_ENTITY", "h->b", h) == true
            if x and not others and far(x, y, place.x, place.y) <= BY_HOME then
                note(h, home)
            elseif x then
                local car = car_of(h)
                if car and car.own then -- there is only this one, and it now stands elsewhere
                    log("parking: " .. car.model .. " was left elsewhere")
                    books[car.home] = if books[car.home] ~= nil then false else nil
                    forget(car)
                end
            end
        end
    end

    -- ---- a car comes back
    -- What is on its spot: false = something else, a handle = the same car, true = nothing. Second: the vehicles near it.
    local function spot(car: Car): (boolean | string, { [string]: boolean })
        local near_by = around(car.x, car.y, car.z, 7)
        local seen_here: { [string]: boolean } = {}
        if near_by == nil then
            return false, seen_here
        end
        local free = true
        for _, h in near_by do
            seen_here[h] = true
            local x, y, z = where(h)
            if x and math.abs(z - car.z) < 3 then
                local dx, dy = x - car.x, y - car.y
                local away = math.sqrt(dx * dx + dy * dy)
                local other = car_of(h)
                local ped = driver(h)
                if away < SAME and other == nil and model_of(h) == car.model and alive(h) and (h == driving or (ped == nil and standing(h))) then
                    return h, seen_here
                end
                -- a car is longer than it is wide; the player's other cars were parked that close themselves
                local ahead = math.abs(-math.sin(car.h) * dx + math.cos(car.h) * dy)
                local aside = math.abs(math.cos(car.h) * dx + math.sin(car.h) * dy)
                if away < SAME or (other == nil and ahead < 4.5 and aside < 1.9) then
                    free = false
                end
            end
        end
        return free, seen_here
    end
    local function adopt(car: Car, h: string)
        car.handle, car.ours = h, false
        call("VEHICLE::SET_VEHICLE_HAS_BEEN_OWNED_BY_PLAYER", "h,b->", h, true)
        put_parts(h, car.items)
        log("parking: " .. car.model .. " stands there already")
    end
    local function settle(car: Car, h: string)
        if not car.used then
            local x, y, z = where(h)
            if x and (far(x, y, car.x, car.y) > 1.5 or math.abs(z - car.z) > 1.5) then -- pushed away, or fell through ground not there yet
                call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", h, car.x, car.y, car.z + 0.3, false, false, false, 0.0)
                call("ENTITY::SET_ENTITY_HEADING", "h,f32->", h, car.h)
            end
            call("VEHICLE::SET_VEHICLE_ON_GROUND_PROPERLY", "h,b,i32,b->b", h, false, 0, false)
            call("VEHICLE::SET_VEHICLE_ENGINE_ON", "h,b,b,b->", h, false, true, false)
        end
        put_parts(h, car.items)
    end
    local function fail(j: Job, why: string)
        cancel()
        j.car.again = now + 30
        log("parking: " .. j.car.model .. " not made: " .. why)
    end
    local function work(j: Job, px: number, py: number)
        local car = j.car
        j.waited += 1
        if j.phase == "load" then
            if call("STREAMING::HAS_MODEL_LOADED", "u64->b", car.model) ~= true then
                if j.waited > 15 then
                    fail(j, "the model does not load")
                end
                return
            end
            local free, near_by = spot(car)
            local away = far(px, py, car.x, car.y)
            if free ~= true or in_sight(car, away) or away > VIEW then
                return cancel() -- looked at anew the next second
            end
            car.beside = near_by
            local req, why = call("VISE::_CREATE_VEHICLE_TRACKED", "u64,v3,f32->u32", car.model, car.x, car.y, car.z + 0.3, car.h)
            if type(req) ~= "number" or req == 0 then
                return fail(j, "refused " .. tostring(why or req))
            end
            j.req, j.phase, j.waited = req, "make", 0
        elseif j.phase == "make" then
            local ok, state, h = pcall(vise.native.call, "VISE::_CREATE_RESULT", "u32->i32,h", j.req)
            if ok and state == 2 and exists(h) then
                cancel() -- the order and the model; the car stays
                car.handle, car.ours, car.used, car.made = h, true, false, now
                call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h, true, true) -- else the title clears it away
                call("VEHICLE::SET_VEHICLE_HAS_BEEN_OWNED_BY_PLAYER", "h,b->", h, true)
                settle(car, h)
                job = { car = car, phase = "parts", waited = 0 }
                log(string.format("parking: %s is back by %s", car.model, car.home))
            elseif not ok or state ~= 1 or j.waited > 10 then
                fail(j, "state " .. tostring(state))
            end
        elseif j.waited >= 2 then
            job = nil
            if alive(car.handle) then
                settle(car, car.handle :: string) -- once more: parts and ground may come late
            end
        end
    end
    -- After a load: a street car the title has kept, somewhere around, goes to its spot. True while it is still given time.
    local function bring(car: Car, x: number, y: number): boolean
        if car.own or car.back == nil then
            return car.own -- see fetch
        end
        car.back += 1
        if car.back % 3 ~= 1 then
            return true
        end
        for _, h in around(car.x, car.y, car.z, ROUND) or {} do
            if number_of(h) == car.number and alive(h) then
                local hx, hy, hz = where(h)
                if hx == nil then
                    return true
                elseif h == driving or driver(h) ~= nil or not standing(h) then
                    car.handle, car.back, car.used = h, nil, true -- somebody has it: it is out
                elseif far(hx, hy, car.x, car.y) < 0.5 and math.abs(hz - car.z) < 1 then
                    car.handle, car.back = h, nil
                    log("parking: " .. car.model .. " stands in its place")
                else
                    local free, _ = spot(car)
                    local seen = call("CAMERA::IS_SPHERE_VISIBLE", "v3,f32->b", hx, hy, hz + 0.7, 3.0) ~= false and far(hx, hy, x, y) < 60
                    if (free == true or free == h) and (free == h or not in_sight(car, far(x, y, car.x, car.y))) and not seen then
                        car.handle, car.back, car.used = h, nil, false
                        settle(car, h)
                        log(string.format("parking: %s brought to its place from %.0f m away", car.model, far(hx, hy, car.x, car.y)))
                    end
                end
                return true
            end
        end
        if car.back < WAIT then
            return true
        end
        car.back = nil -- the title has not kept this one
        return false
    end
    -- After a load: an owned car goes back to its spot from wherever the title has put it. True: done with it.
    local function put_back(car: Car, h: string, px: number, py: number): boolean
        local x, y, z = where(h)
        if x == nil then
            return false
        elseif h == driving or driver(h) ~= nil or not standing(h) then
            car.handle, car.used = h, true -- somebody has it: it is out
            return true
        elseif far(x, y, car.x, car.y) < 1.5 and math.abs(z - car.z) < 1.5 then
            car.handle, car.used = h, false
            log("parking: " .. car.model .. " stands in its place")
            return true
        end
        local fresh = early <= FRESH
        if not fresh then -- moved only from where the title parks: elsewhere, somebody has sent for it
            local parked = false
            for home, place in PLACES do
                parked = parked or (home ~= car.home and far(x, y, place.x, place.y) <= BY_HOME)
            end
            if not parked then
                car.handle, car.used = h, true
                return true
            end
        end
        local away = far(px, py, car.x, car.y)
        local seen = not fresh and (in_sight(car, away) or (far(px, py, x, y) < 60 and call("CAMERA::IS_SPHERE_VISIBLE", "v3,f32->b", x, y, z + 0.7, 3.0) ~= false))
        local free = spot(car)
        if away >= 2 and not seen and (free == true or free == h) then
            car.used = false
            settle(car, h)
            log(string.format("parking: %s brought to its place from %.0f m away", car.model, far(x, y, car.x, car.y)))
        end
        return false -- looked at once more: the title may still be at it
    end
    -- The title builds its own copy of the player's last vehicle every 30 s, also where one stands.
    -- Then its copy stays and ours, which nobody has used, goes.
    local function no_double(car: Car)
        local mine = car.handle
        if mine == nil or car.own or not car.ours or car.used or now - car.made > DOUBLE_S then
            return
        end
        for _, h in around(car.x, car.y, car.z, DOUBLE_M) or {} do
            if h ~= mine and h ~= driving and h ~= left and not car.beside[h] and car_of(h) == nil and model_of(h) == car.model
                and alive(h) and driver(h) == nil and standing(h) then
                local ped = me()
                if not valid(ped) or call("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", ped, false) == mine then
                    return
                end
                if job and job.car == car then
                    cancel()
                end
                call("VEHICLE::DELETE_VEHICLE", "buf->", buffer.fromstring(mine))
                if exists(mine) then
                    call("ENTITY::DELETE_ENTITY", "buf->", buffer.fromstring(mine))
                end
                log("parking: the title brought " .. car.model .. " back itself, ours goes")
                return adopt(car, h)
            end
        end
    end

    -- ---- what the rest of the mod calls
    -- Of the open homes the one whose place is nearest: with all safehouses open, each keeps its cars.
    function Parking.nearest(x: number, y: number, open: (string) -> boolean): string?
        local best, least = nil, math.huge
        for key, place in PLACES do
            local away = far(x, y, place.x, place.y)
            if away < least and away < GONE and open(key) then
                best, least = key, away
            end
        end
        return best
    end
    -- The owned cars of the homes lived in, also while the screen is still black.
    function Parking.fetch(homes: { string }, x: number, y: number)
        local waiting: { Car } = {}
        for _, home in homes do
            if PLACES[home] ~= nil and recall(home) then
                for _, car in cars do
                    if car.home == home and car.own and car.back ~= nil then
                        table.insert(waiting, car)
                    end
                end
            end
        end
        early += 1
        if #waiting == 0 or (early > FRESH and early % 3 ~= 1) or vise.story.is_mission_active() == true then
            return
        end
        local by_number: { [number]: string } = {}
        for _, h in around(x, y, 0, if early <= FRESH then WORLD else AWAKE) or {} do
            local number = number_of(h)
            if number and alive(h) then
                by_number[number] = h
            end
        end
        local all = garage()
        for _, car in waiting do
            local h = by_number[car.number or 0]
            local active = all ~= nil and all[car.number or 0] == true
            if not active then -- put into a garage, or another one was sent for; at the very first the list may not be there yet
                car.back = if early > 5 then nil else car.back
            elseif h and put_back(car, h, x, y) then
                car.back = nil
            end
        end
    end
    function Parking.second(home: string?, active: boolean, x: number, y: number, z: number)
        now += 1
        if active and home ~= nil and PLACES[home] ~= nil and not recall(home) then
            return
        end
        for _, car in cars do
            if car.handle and not alive(car.handle) then -- despawned or a wreck
                release(car)
                car.handle = nil
            elseif car.ours and car.handle ~= driving then
                local cx, cy = where(car.handle :: string)
                if cx and far(cx, cy, x, y) > GONE then
                    release(car) -- the title may clear it away; the handle tells when it has
                end
            end
        end
        if not active or home == nil or PLACES[home] == nil then
            cancel()
            driving, left = nil, nil
            return
        end
        local mission = vise.story.is_mission_active() == true
        follow(home, mission)
        if calm > 0 then
            calm -= 1
        elseif mission then
            cancel()
        elseif job then
            work(job, x, y)
        else
            for _, car in cars do
                local away = far(x, y, car.x, car.y)
                if car.home ~= home or away > VIEW then
                    continue
                elseif car.handle then
                    no_double(car)
                elseif not bring(car, x, y) then
                    local on_it = spot(car)
                    if type(on_it) == "string" then
                        adopt(car, on_it)
                    elseif on_it and now >= car.again and not in_sight(car, away) then
                        call("STREAMING::REQUEST_MODEL", "u64->", car.model)
                        job = { car = car, phase = "load", waited = 0 }
                        break -- one at a time
                    end
                end
            end
        end
        for key, written in books do
            if not written then
                local ok, why = vise.gameui.save_set(NOTE .. key, gen, encode(key))
                books[key] = ok ~= false
                tell("the cars' note", key .. (if books[key] then ": written" else ": not written: " .. tostring(why)))
            end
        end
    end
    -- Another savegame: the note is read again, nothing is made before the world has settled.
    function Parking.reset()
        clear()
    end
    -- Not at work: our cars are the title's to clear away, none is deleted. off: by the player's switch.
    function Parking.leave(off: boolean?)
        if off then
            local g = vise.gameui.save_get(NOTE .. "keylento")
            off_in = if type(g) == "number" then g else off_in
        end
        clear()
    end
end

-- ---------------------------------------------------------------- the partner at home
-- While the two are apart the title keeps the other one hidden far away. In the homes of the first
-- three chapters they live together: in the evening, at night and in the morning the other one is at
-- home and goes about it, on the title's own places there. How the title is asked for them, and the
-- places at Key Lento, are from Keys to the Keys by fb6cujo.
-- With the library (by_title) and "Extended Home Life" the title's own routine for these homes runs. It gives only Lucia
-- something to do; when she is the player it holds Jason but lets him just stand there, so then he gets the places from here.
local Partner = {}
local by_title, library = false, false
do
    local HOLD = 0x12 -- how strongly they are held: above the story's keeping away, below its missions
    local LEAVES, RETURNS = 10, 18
    -- For each home: where they come in, the places they use, and where each of them lies at night.
    type Spot = { kind: number, x: number, y: number, z: number, name: string, only: number? }
    type Lying = { kind: number, x: number, y: number, z: number, h: number, walk: boolean? }
    type Place = { x: number, y: number, z: number, spots: { Spot }, beds: { [number]: Lying } }
    local PLACES: { [string]: Place } = {
        keylento = {
            x = -2350.6, y = -5530.2, z = 7.0,
            spots = {
                { kind = 0xBCD362C5, x = -2348.61, y = -5530.42, z = 5.98, name = "the counter" },
                { kind = 0x1A9338C9, x = -2350.32, y = -5529.48, z = 5.97, name = "Dolores" },
                { kind = 0x9825E48B, x = -2348.60, y = -5530.42, z = 5.96, name = "a drink at the counter" },
                { kind = 0xDFDDCBB6, x = -2352.21, y = -5522.37, z = 5.96, name = "coffee at the rail" },
                { kind = 0xCE178FBF, x = -2352.21, y = -5522.37, z = 5.96, name = "a beer at the rail" },
            },
            beds = {
                [JASON] = { kind = 0xA5EF17D5, x = -2353.07, y = -5535.06, z = 6.59, h = -1.665, walk = true },
                [LUCIA] = { kind = 0xA5EF17D5, x = -2353.08, y = -5535.77, z = 6.59, h = -1.665 },
            },
        },
        motel = {
            x = -5364.0, y = 3480.9, z = 66.8,
            spots = {
                { kind = 0x9825E48B, x = -5369.24, y = 3479.00, z = 65.81, name = "a drink at the counter" },
                { kind = 0xC14878ED, x = -5365.79, y = 3480.01, z = 66.30, name = "the chair by the TV" },
                { kind = 0x7E1043F0, x = -5368.89, y = 3478.33, z = 65.82, name = "the sink" },
                { kind = 0xCDF1912D, x = -5369.48, y = 3482.68, z = 66.26, name = "the sofa", only = LUCIA },
                { kind = 0xF65E45FB, x = -5369.41, y = 3479.37, z = 65.80, name = "the fridge" },
                { kind = 0x289A69E5, x = -5368.63, y = 3480.89, z = 65.80, name = "the bathroom door" },
            },
            beds = {
                [JASON] = { kind = 0xA5EF17D5, x = -5365.66, y = 3484.35, z = 66.40, h = -2.90 },
                [LUCIA] = { kind = 0xCFA764BC, x = -5366.18, y = 3484.03, z = 66.445, h = -2.60 },
            },
        },
        bayside = {
            x = -471.5, y = 1241.0, z = 8.1,
            spots = {
                { kind = 0x978F91CC, x = -467.95, y = 1246.24, z = 7.11, name = "the railing" },
                { kind = 0x56B25D88, x = -467.18, y = 1242.10, z = 7.55, name = "the sofa" },
                { kind = 0x7E1043F0, x = -467.40, y = 1236.21, z = 7.09, name = "the kitchen" },
                { kind = 0x58D27FFA, x = -467.81, y = 1238.48, z = 7.84, name = "a drink at the bar" },
                { kind = 0xDFDDCBB6, x = -468.68, y = 1246.21, z = 7.10, name = "coffee at the railing" },
                { kind = 0x9F93ADEA, x = -467.26, y = 1241.53, z = 7.54, name = "the other end of the sofa" },
                { kind = 0x65CCB4C3, x = -467.76, y = 1238.47, z = 7.84, name = "the bar" },
            },
            beds = {
                [JASON] = { kind = 0xA5EF17D5, x = -472.86, y = 1236.73, z = 7.70, h = 0.45 },
                [LUCIA] = { kind = 0xCFA764BC, x = -472.48, y = 1237.08, z = 7.70, h = 0.94 },
            },
        },
    }
    local held: { who: number, thread: number, key: string, place: Place, home: boolean, since: number, left: number, spot: number, asleep: boolean, put: boolean, titled: boolean? }? = nil

    local function person(who: number): any
        local one = call("PERSCHAR::_QUERY_PERSCHAR_INDEX_FROM_HASH", "u32->h", who)
        return if one ~= nil and vise.native.handle_valid(one) then one else nil
    end
    local function body(who: number): any
        local one = person(who)
        local ped = one and call("PERSCHAR::_GET_PERSCHAR_PED_INDEX", "h->h", one)
        return if exists(ped) then ped else nil
    end
    local function point(spot): any
        return place_near(spot.kind, spot.x, spot.y, spot.z, 1)
    end
    local function in_view(x: number, y: number, z: number): boolean
        return call("CAMERA::IS_SPHERE_VISIBLE", "v3,f32->b", x, y, z, 1.0) == true
    end
    -- Jason's place at Key Lento can be walked to (walk). Into any other they are put from one moment to
    -- the next, and out of it, so only while the player sees neither the bed nor them.
    local function unseen(ped: any, bed: Lying): boolean
        if call("CAMERA::IS_SCREEN_FADED_OUT", "->b") == true then
            return true
        end
        local x, y, z = where(ped)
        return x ~= nil and not in_view(x, y, z) and not in_view(bed.x, bed.y, bed.z + 0.3)
    end
    -- Sends them to another place of the home; at_once: they are there already.
    local function go(ped: any, at_once: boolean)
        local h = held :: any
        local hour = call("CLOCK::GET_CLOCK_HOURS", "->i32") or 12
        local bed = h.place.beds[h.who]
        if bed and (hour >= 23 or hour < 8) then
            local p, hidden = if bed.walk then point(bed) else nil, unseen(ped, bed)
            if p then
                call("TASK::TASK_USE_SCENARIO_POINT", "h,h,u32,i32,b,b,u32,b,f32,b,b->", ped, p, 0, -1, not hidden, hidden, 0, false, -1, false, false)
            elseif hidden then
                call("TASK::CLEAR_PED_TASKS_IMMEDIATELY", "h,b,b->", ped, false, false)
                call("TASK::TASK_START_SCENARIO_AT_POSITION", "h,u32,v3,f32,i32,b,b,u32,f32,b->", ped, bed.kind, bed.x, bed.y, bed.z, bed.h, -1, false, true, 0, -1.0, false)
            end
            if p or hidden then
                log("partner: asleep")
                h.asleep, h.put, h.left = true, p == nil, 20
                return
            end
        end
        if h.asleep and h.put then
            call("TASK::CLEAR_PED_TASKS_IMMEDIATELY", "h,b,b->", ped, false, false)
            call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", ped, h.place.x, h.place.y, h.place.z, false, false, false, 0.0)
        end
        h.asleep, h.put = false, false
        local spots = h.place.spots
        for _ = 1, #spots do
            h.spot = h.spot % #spots + 1
            local spot = spots[h.spot]
            local p = if spot.only == nil or spot.only == h.who then point(spot) else nil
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
        if h.titled then -- the title's all along
            return
        end
        local one = person(h.who)
        if one and call("PERSCHAR::_DOES_THREAD_OWN_PERSCHAR", "h,u32,i32->b", one, h.thread, HOLD) == true then
            local gone = call("PERSCHAR::_RELEASE_PERSCHAR_OWNERSHIP", "h,u32,i32,b,i32->b", one, h.thread, HOLD, false, 0xFF)
            log(string.format("partner: let go (%s): %s", why or "the mod stops", tostring(gone)))
        else
            log(string.format("partner: gone already (%s)", why or "the mod stops"))
        end
    end

    -- Whether the title has him at home, and not out with her or in a mission: how strongly he is held tells.
    local function at_home_by_title(who: number): boolean
        local one = person(who)
        local thread, strength = buffer.create(16), buffer.create(16)
        if one == nil or not pcall(vise.native.call, "PERSCHAR::_GET_OWNING_THREAD_OF_PERSCHAR", "h,buf,buf->", one, thread, strength) then
            return false
        end
        return buffer.readu32(thread, 0) ~= 0 and buffer.readu32(strength, 0) == HOLD
    end

    -- Jason, held by the title: only what he does comes from here. Not while she is next to him: then they may be talking.
    local function lively(place: Place, key: string)
        local h, ped = held, body(JASON)
        local mx, my = where(me())
        local x, y = nil, 0
        if ped then
            x, y = where(ped)
        end
        if ped == nil or mx == nil or x == nil or math.sqrt((x - place.x) ^ 2 + (y - place.y) ^ 2) > 40 or not at_home_by_title(JASON) then
            held = nil
            return
        end
        if h == nil then
            log("partner: the title has him at home, he gets something to do")
            h = { who = JASON, thread = 0, key = key, place = place, home = true, since = clock, left = 3, spot = math.random(#place.spots), asleep = false, put = false, titled = true }
            held = h
        end
        h.left -= 1
        local hour = call("CLOCK::GET_CLOCK_HOURS", "->i32") or 12
        local night, bed = hour >= 23 or hour < 8, place.beds[JASON]
        if (h.asleep and (night or (h.put and not unseen(ped, bed)))) or math.sqrt((mx - x) ^ 2 + (my - y) ^ 2) < 2.5 then
            return
        end
        if h.left <= 0 or h.asleep or (night and bed and ((bed.walk and point(bed) ~= nil) or unseen(ped, bed))) then
            go(ped, false)
        end
    end

    -- Once a second: at = whether the epilogue runs and the player is near the home that was picked.
    function Partner.second(at: boolean)
        local who = if played() == LUCIA then JASON else LUCIA
        local h = held
        if h and h.who ~= who then
            return Partner.stop("the player is them now")
        end
        local place = if saved.home then PLACES[saved.home] else nil
        if by_title and settings.extended then
            if h and not h.titled then
                Partner.stop("the title does it")
            elseif who == JASON and at and settings.partner and place and not vise.story.is_mission_active()
                and call("STREAMING::IS_PLAYER_SWITCH_IN_PROGRESS", "->b") ~= true then
                lively(place, saved.home :: string)
            else
                held = nil
            end
            return
        end
        if h and h.titled then
            held, h = nil, nil
        end
        if not (at and settings.partner and place) or (h and h.key ~= saved.home) then
            return Partner.stop("not at home")
        end
        local X, Y, Z = place.x, place.y, place.z
        if vise.story.is_mission_active() or call("STREAMING::IS_PLAYER_SWITCH_IN_PROGRESS", "->b") == true
            or call("PLAYER::_IS_SWITCH_PARTNER_ACTIVE", "->b") == true then
            return Partner.stop("the title wants them")
        end
        local me = me()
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
            held = { who = who, thread = thread, key = saved.home :: string, place = place, home = false, since = clock, left = 0, spot = math.random(#place.spots), asleep = false, put = false }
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
        local night, bed = hour >= 23 or hour < 8, place.beds[h.who]
        if h.asleep and (night or (h.put and not unseen(ped, bed))) then
            return
        end
        h.left -= 1
        if h.left <= 0 or h.asleep or (night and bed and ((bed.walk and point(bed) ~= nil) or unseen(ped, bed))) then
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
    local ped = me()
    local x, y = where(ped)
    if x == nil then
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
        -- Going back empties the deeds, and a savegame editor may open a home without one: it would be on, but not
        -- the player's. The request takes a moment: every ten seconds, five times at most.
        if (saved.homes[home.key] or saved.back == "done" or settings.all or saved.home == home.key) and estate_on(home.estate) and owns(home) == false then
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

local asking_ahead: number? = nil -- the savegame of the one question that is asked although the mod is switched off
local ahead_later: number? = nil -- the same, before it is asked
-- All of ours is taken back: the missions are on offer again, the homes as the story has them.
local function rest(why: string)
    if not saved.on and next(saved.held) == nil then
        return
    end
    for _, step in STEPS do
        give_back(step)
    end
    move_out()
    for home in LIFTS do
        lift(home, false)
    end
    saved.on = false
    remember()
    save_soon = 4
    GameUI.hint("EPILOGUE VI", why, 8)
end

-- Once a second while the switch is off.
local function switched_off()
    if asking and asking_ahead ~= generation then -- its answer would still be acted on
        GameUI.close_menu()
        asking = false
    end
    want_home, want_ask, want_back, want_start = nil, false, false, nil
    if saved.back == "wanted" and money_back() then -- not gone yet: it is not left for a later day
        saved.back = "stay"
        remember()
    end
    local was_back = saved.on and saved.back == "done"
    rest(if was_back then "Switched off: the story's next mission is back on the map. The game saves within a minute." else "Switched off: the last main missions are back on the map. The game saves within a minute.")
    if was_back then
        ahead_later = generation
    end
    if ahead_later == generation and not asking and walked() then -- as every question: not in the scene after a jump
        ahead_later, asking_ahead = nil, generation
        question("Your story went back to the days after VCIA Takedown. Where should it stand without the epilogue?", {
            { label = "Here: I play the last missions again" },
            { label = "At the ending, as before", act = function()
                asking_ahead, saved.back, tries = nil, "ahead", 0
                remember()
            end },
        }, function() asking_ahead = nil end)
    end
    return looks()
end

-- Somebody pressed "start by hand" in the menu.
local function start_wished()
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

-- The last missions off the map, as far as it is time for them. Whether one went just now.
local function hold_story(over: boolean): boolean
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
    return new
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
    if save_soon and not saved.on and saved.back ~= "going" and saved.back ~= "coming" then
        save_soon -= 1
        if save_soon <= 0 then
            save_soon = nil
            keep_it()
        end
    else
        save_soon = nil -- switched on again meanwhile
    end
    local state = {}
    for _, home in HOMES do
        table.insert(state, string.format("%s %s/%s", home.key, if estate_on(home.estate) then "on" else "off", tostring(owns(home))))
    end
    tell("homes, on or off / deed", table.concat(state, ", "))
    -- Also when just switched off: what is to be given back depends on where the story arrives.
    if saved.back == "going" and under_way(WAYS.back) or saved.back == "coming" and under_way(WAYS.ahead) then
        return
    end
    if saved.back == "ahead" then
        return set_out(WAYS.ahead)
    end
    if not settings.enabled then
        return switched_off()
    end
    ahead_later = nil
    if asking_ahead then -- switched on again meanwhile
        asking_ahead = nil
        if asking then
            GameUI.close_menu()
            asking = false
        end
    end
    if new_story() then
        return
    end
    if saved.on then
        keep_homes()
    end
    if want_start and not asking then
        start_wished()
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
        return set_out(WAYS.back)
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
    local new = hold_story(over)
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
local own_page = false -- PengVIn's version has these switches on a page of its own, too
local page = bridge:add_menu("epilogue_vi", "Epilogue VI", "Life after purgatory " .. VERSION)
local function set(what: string, on: boolean)
    if (settings :: any)[what] ~= on then
        (settings :: any)[what] = on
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
page:add_toggle("partner", "Partner at home", "On: your partner lives with you at Key Lento, the motel and Bayside. Off: they stay away. The newer homes are the game's own.", settings.partner, function(on)
    set("partner", on)
    if by_title and own_page and not on then
        GameUI.hint("EPILOGUE VI", "On PengVIn, switch Partner at home off on the mod's own settings page as well.", 8)
    end
end)
page:add_toggle("extended", "Extended Home Life", "On: at Key Lento, the motel and Bayside your partner has the game's own routine, with Head out and more, whichever of the two you play. Needs the mod's library. Off: the script's simpler version.", settings.extended, function(on)
    set("extended", on)
    if own_page then
        GameUI.hint("EPILOGUE VI", "On PengVIn, switch Extended Home Life on or off on the mod's own settings page as well.", 8)
    elseif on and not by_title then
        GameUI.hint("EPILOGUE VI", "Extended Home Life needs the mod's library, and it isn't there. Your partner has the simpler version.", 8)
    end
end)
page:add_toggle("cars", "Cars at home", "On: a car you leave at your home stands there again after loading. Off: the game does as it likes with them.", settings.cars, function(on)
    set("cars", on)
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
local PAGE = { enabled = true, early = false, free = false, all = false, partner = true, extended = true, cars = true }
local function from_page(config, what: string)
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
local told_no = function() end
vise.events.on("epilogue_vi:config", function(config)
    if type(config) == "table" and type(config.house) == "boolean" then
        by_title, library = config.house, true
        bed_by_title = config.bed == true
    end
    if type(config) == "table" and config.woke == true then
        told_no()
    end
    if type(config) == "table" and config.page == true then
        own_page = true
    end
    if type(config) == "table" and (config.rev == nil or config.rev ~= revision) then
        revision = config.rev
        for what in PAGE do
            from_page(config, what)
        end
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

local function cars()
    if not (settings.enabled and settings.cars and saved.on) then
        return Parking.leave(generation >= 0 and not (settings.enabled and settings.cars))
    end
    local ped = me()
    local x, y, z = where(ped)
    if generation < 0 or x == nil then
        return
    end
    local open: { string } = {}
    for _, one in HOMES do
        if one.key == saved.home or (settings.all and estate_on(one.estate)) then
            table.insert(open, one.key)
        end
    end
    Parking.fetch(open, x, y)
    if call(N.faded_in, "->b") ~= true then
        return
    end
    local home = saved.home
    if settings.all then
        home = Parking.nearest(x, y, function(key)
            return table.find(open, key) ~= nil
        end)
    end
    Parking.second(home, true, x, y, z)
end

-- ---------------------------------------------------------------- waking up at home
-- Loading a savegame, the title looks for a place it has prepared near where it was saved. Now and then it
-- finds none and takes one at the home the STORY has last, whichever was picked here. All that happens in the
-- dark: first the player stands where the game was saved, a moment later at that home. So it is seen, and
-- put right before the picture comes. That the title asks twice was learnt from Load Where Saved by utachiwana.
local Arrive = {}
do
    local VEIL = vise.joaat("epiloguevi_arrive")
    -- The middle of each home, how far it reaches (and from which height), and where to stand in it.
    local AT = {
        keylento = { x = -2350, y = -5533, r = 25, low = 0, to = { -2350.6, -5530.2, 7.0, 1.6 } },
        motel = { x = -5365, y = 3481, r = 12, low = 60, to = { -5367.0, 3481.5, 66.8, -1.2 } },
        bayside = { x = -471, y = 1241, r = 20, low = 5, to = { -471.5, 1241.0, 8.1, 2.5 } },
        hotel = { x = 2000, y = 1592, r = 25, low = 18, to = { 2003.0, 1594.0, 25.9, -2.3 } },
        tower = { x = 4, y = -951, r = 45, low = 150, to = { 4.4, -947.2, 189.0, -2.9 } },
    }
    local looked_at = -1 -- the savegame whose start is dealt with
    local first = true -- since the game was started no picture has been seen yet
    local last_x: number?, last_y = nil, 0
    local jumped = false
    local there, there_for = nil :: string?, 0 -- the wrong home, and since when they stand there
    -- On the way home. The title puts them at its place more than once: right at the start, and again behind a second
    -- dark just before the player may walk, after its opening view. So it is watched until that is over.
    local going: { key: string, from: string?, spent: number, calm: number, puts: number, second: number, wait: number, seen: boolean, again: boolean, save: number, after: number }? = nil
    local dark, dark_for, held = false, 0, false

    local function darken()
        if not dark then
            call("CAMERA::_INITIATE_SCREEN_FADE_OUT", "u32,i32,i32,i32,i32,b,i32,i32->", VEIL, 0, 0, 0, 0, false, 0, 0)
        end
        dark, dark_for = true, 0
    end
    local function reveal()
        local ped = if held then me() else nil
        if ped ~= nil then
            call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ped, false)
        end
        held = false
        if dark then
            dark = false
            call("CAMERA::_REVOKE_SCREEN_FADE_OUT", "u32,i32,i32->", VEIL, 800, 0)
        end
    end
    local function leave(why: string)
        going, first = nil, false
        reveal()
        log("waking up: " .. why)
    end
    local function put(ped: any, to: { number })
        call("TASK::CLEAR_PED_TASKS_IMMEDIATELY", "h,b,b->", ped, false, false)
        call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", ped, to[1], to[2], to[3], false, false, false, 0.0)
        call("ENTITY::SET_ENTITY_HEADING", "h,f32->", ped, to[4])
        call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ped, true) -- until there is a floor
        held = true
    end
    local function eye(): (number?, number)
        local ok, x, y = pcall(vise.native.call, "CAMERA::GET_FINAL_RENDERED_CAM_COORD", "->v3")
        if ok and type(x) == "number" and type(y) == "number" then
            return x, y
        end
        return nil, 0
    end
    -- The story's home the player was sent to, if it is one and not theirs.
    local function wrong(x: number, y: number, z: number): string?
        for _, home in HOMES do
            local at = AT[home.key]
            local away = math.sqrt((x - at.x) ^ 2 + (y - at.y) ^ 2)
            if home.key ~= saved.home then
                if away < at.r and z > at.low and not estate_on(home.estate) then
                    return home.key -- shut: nobody wakes up there by choice
                elseif settings.all and first and jumped and away < 80 then
                    return home.key -- open too, but the game was saved somewhere else
                end
            end
        end
        return nil
    end
    local function mine(): boolean
        for _, home in HOMES do
            if home.key == saved.home then
                return estate_on(home.estate)
            end
        end
        return false
    end

    local function start(ped: any, from: string?)
        looked_at = generation
        log(string.format("waking up: the title chose %s, home is %s", from or "the story's home, and was told no", saved.home :: string))
        going = { key = saved.home :: string, from = from, spent = 0, calm = 0, puts = 1, second = 0, wait = 0.25, seen = false, again = false, save = generation, after = 0 }
        darken()
        put(ped, AT[saved.home :: string].to)
    end
    -- With the library the title's question for a place at the story's home can be answered with "none".
    local asked_for: number? = nil
    local function ask_library(save: number?)
        if save == asked_for then
            return
        end
        asked_for = save
        local shut, open = {}, {}
        if save then
            for _, home in HOMES do
                if home.key ~= saved.home then
                    table.insert(if estate_on(home.estate) then open else shut, home.key)
                end
            end
        end
        vise.events.emit("epilogue_vi:wake", { shut = table.concat(shut, " "), open = if settings.all then table.concat(open, " ") else "" })
    end

    -- The home the player is in, going by where they stand.
    function Arrive.inside(): string?
        local x, y, z = where(me())
        if x ~= nil then
            for key, at in AT do
                if (x - at.x) ^ 2 + (y - at.y) ^ 2 < at.r ^ 2 and z > at.low then
                    return key
                end
            end
        end
        return nil
    end

    function Arrive.watch(step: number)
        local ped = me()
        if ped == nil or not vise.native.handle_valid(ped) then
            return
        end
        local x, y, z = where(ped)
        if x == nil then
            return
        end
        if going and going.save ~= generation then
            leave("another savegame")
        end
        if going then
            local now = going
            local to, at = AT[now.key].to, if now.from then AT[now.from] else nil
            now.spent += step
            now.second += step
            now.wait -= step
            now.calm += step
            dark_for += step
            local shown = call(N.faded_in, "->b") == true
            if at and (x - at.x) ^ 2 + (y - at.y) ^ 2 < 100 ^ 2 then -- sent there again
                darken()
                now.calm = 0
                if now.wait <= 0 then
                    now.wait = 0.25
                    now.puts += 1
                    put(ped, to)
                end
            elseif (x - to[1]) ^ 2 + (y - to[2]) ^ 2 > 100 ^ 2 then
                return leave("somebody else has a place for them")
            elseif now.seen and not now.again and not shown and not dark then
                now.again = true
                darken() -- the second dark: ours outlasts it
            end
            if now.second >= 0.5 then
                now.second = 0
                looks() -- the house as it should be, before it is seen
                -- The scene the title had for them there brings a camera, which stays behind without them.
                local seen_x, seen_y = eye()
                if at and seen_x and (seen_x - at.x) ^ 2 + (seen_y - at.y) ^ 2 < 100 ^ 2 then
                    log("waking up: the camera follows")
                    call("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", false, false, 0, true, false, 0)
                    call("CAMERA::_RESET_GAMEPLAY_CAM_HEADING_AND_PITCH", "->")
                end
            end
            if held then
                call("STREAMING::REQUEST_COLLISION_AT_COORD", "v3->", to[1], to[2], to[3])
            end
            local floor = call("ENTITY::HAS_COLLISION_LOADED_AROUND_ENTITY", "h->b", ped) == true
            if (held or dark) and (now.calm > 1.5 and dark_for > 3 and floor or now.calm > 12) then
                reveal()
            end
            now.seen = now.seen or shown
            now.after = if now.seen and not dark then now.after + step else now.after
            if now.after > 10 or now.spent > 120 then -- a load can take over half a minute; the second dark comes 6 s after the first picture
                leave(string.format("at home, %s, put there %d times", now.key, now.puts))
            end
            return
        end
        if call(N.faded_in, "->b") == true then
            ask_library(nil)
            if generation >= 0 then
                looked_at, first = generation, false
            end
            last_x, jumped = nil, false
            return
        end
        if last_x and (x - last_x) ^ 2 + (y - last_y) ^ 2 > 300 ^ 2 then
            jumped = true
        end
        last_x, last_y = x, y
        if not recall() or looked_at == generation then
            return
        end
        if not (settings.enabled and saved.on and saved.home and AT[saved.home]) or vise.story.is_mission_active() then
            return
        end
        ask_library(generation)
        local from = wrong(x, y, z)
        there_for = if from == there then there_for + step else 0
        there = from
        -- Not at once: loading from the pause menu, the player stands where the game before had them for a moment.
        if from == nil or there_for < 0.5 or not mine() then
            return
        end
        there = nil
        start(ped, from)
    end
    -- The library turned the story's home down: nobody was sent anywhere, they stand where the game was saved.
    function Arrive.turned_down()
        local ped = me()
        if going == nil and looked_at ~= generation and ped ~= nil and mine() then
            start(ped, nil)
        end
    end
    function Arrive.stop()
        ask_library(nil)
        if going then
            leave("left")
        end
    end
end

told_no = Arrive.turned_down

local since, synced, dark_for = 0, 0, 0
-- The title dresses the Lucia at home for Chapter 1, ankle monitor and all. Those days are over.
local Monitor = {}
do
    local HER_MODEL, MONITOR = 0x3F959856, 0x843B3916
    local her: any, clothes: number?, look: any, waited = nil, nil, nil, 0
    local able = true

    local function let_go()
        if clothes then
            call("MISC::_RELEASE_OUTFIT_COLLECTION", "i32->", clothes)
        end
        her, clothes, look, waited = nil, nil, nil, 0
    end
    -- To take a piece out succeeds whether it is in there or not: looked for first.
    local function has_it(all: number): boolean
        for i = 0, 200 do
            local piece, why = call("VISE::_GET_OUTFIT_COLLECTION_ITEM", "i32,i32->u64", all, i)
            if type(piece) ~= "string" then
                able = why == nil -- a VISE without it
                return false
            elseif string.sub(piece, -8) == "843B3916" then
                return true
            elseif piece == "0x0000000000000000" then
                return false
            end
        end
        return false
    end
    -- All that she wears but the monitor; true if she had it on and the rest is being loaded.
    local function undo(ped: any): boolean
        if not exists(ped) or call("ENTITY::GET_ENTITY_MODEL", "h->u32", ped) ~= HER_MODEL then
            return false
        end
        local got = call("MISC::_REQUEST_OUTFIT_COLLECTION", "->i32")
        if type(got) ~= "number" or got == 0 then
            return false
        end
        her, clothes = ped, got
        if call("MISC::_COPY_PED_OUTFIT_TO_COLLECTION", "h,i32->b", ped, got) ~= true or not has_it(got) or call("MISC::_REMOVE_OUTFIT_COLLECTION_ITEM", "i32,u32->b", got, MONITOR) ~= true then
            let_go()
            return false
        end
        local loads, why = call("VISE::_LOAD_OUTFIT_COLLECTION", "i32->b", got)
        if loads ~= true then
            able = why == nil -- a VISE without it
            let_go()
            return false
        end
        return true
    end
    function Monitor.stop()
        let_go()
    end
    -- Once a second.
    function Monitor.second(on: boolean)
        if clothes then
            waited += 1
            if not on or waited > 5 or not vise.native.handle_valid(her) then
                return let_go()
            end
            look = look or call("MISC::_GET_APPEARANCE_OF_OUTFIT_COLLECTION", "i32->h", clothes)
            if look and call("MISC::_HAS_OUTFIT_REQUEST_LOADED", "h->b", look) == true then
                if call("INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED", "h,h,b->b", her, look, false) == true then
                    log("Lucia: the ankle monitor is off")
                end
                let_go()
            end
        elseif on and able then
            if not undo(call("PLAYER::_GET_PARTNER_PED", "->h")) then
                undo(me())
            end
        end
    end
end

-- What the two say as they come back to the ruin at Key Lento. The house stands again: another line of the same one
-- takes its place, or none. Half a second lies between the title's asking for a line and its first word.
local Lines = {}
do
    local RUIN = { -- what they say of the burned house
        0x00407246, 0x0856CCCA, 0x1B0CEB4B, 0x23D58961, 0x26AB802A, 0x4862BE9E, 0x550B23EF,
        0x582F9CB0, 0x7E10DEE5, 0x89CCFE33, 0x930002DD, 0xB7CE85C2, 0xD587B9F5, 0xF22819ED,
        0x0748D048, 0x1CA72B13, 0x24F085FD, 0x4E7ED22E, 0x539659FF, 0x5B9821CA, 0x747D554B,
        0x8025B5E6, 0x807B5DD4, 0x9FB14E45, 0xAE9E1407, 0xDC0265E3, 0xE0CAFD11, 0xF24D7ABF,
    }
    local TOWER = { -- the talk made for the Penthouse
        0x0337C359, 0x0A95AE74, 0x0BD9BCD4, 0x0E395968, 0x10DF09D6, 0x143AABB2, 0x14A58641,
        0x1CD6B172, 0x2186FFF7, 0x22FB22EC, 0x2B0DAD32, 0x2E38F5BA, 0x3444A572, 0x38A94869,
        0x3FFB09AF, 0x4649C26C, 0x49161618, 0x4E81E367, 0x594B1AAD, 0x5B8DC0D4, 0x6099DA83,
        0x6A394B8C, 0x6AF99849, 0x6AFDBE12, 0x7769F2BF, 0x7DA87318, 0x7E2AE46C, 0x7F7D984A,
        0x8E2D736C, 0xACA65069, 0xBBE1910D, 0xC30ADF52, 0xCE5C3606, 0xD06E266C, 0xD1D5BCF5,
        0xD8F72C2C, 0xDAC0D4F0, 0xDC09D161, 0xDF58127D, 0xDF665816, 0xF1A9FCA1, 0xF2C0120B,
        0xF4BE82C6, 0xF91267DE, 0xFAF4148B, 0xFE58D9A8,
    }
    -- Everyday talk that fits any home, by who begins.
    local HERS, HIS = { 0xC7A63199, 0x2A9F86CA, 0x398CBD17, 0x258BE15A }, { 0x8040D793, 0x7F53BABB, 0x1CF07F52, 0x12538EC6, 0x7B77C2D1 }
    local inside: string?, since, came, save = nil, 0, false, -1
    local there: { [number]: boolean } = {}
    local mine: number?, waited, looked = nil, 0, 0

    -- The home they are to talk at (the Penthouse is left as it is), and whether the player has just come in.
    function Lines.home(): (string?, boolean)
        return inside, came
    end
    -- Once a second.
    function Lines.second(on: boolean)
        local at = if on and not vise.story.is_mission_active() then Arrive.inside() else nil
        if at == "tower" then
            at = nil
        end
        if at ~= inside then
            came = at ~= nil and since > 20 and save == generation -- not by loading
            inside, since, save = at, 0, generation
        end
        since += 1
        came = came and since < 90
    end

    function Lines.stop()
        if mine then
            call("AUDIO::STOP_SCRIPTED_CONVERSATION", "u32,b->", mine, false)
        end
        mine, there = nil, {}
    end
    -- Whether one of these was begun just now; it is cut off before the first word.
    local function cut(lines: { number }, of: string): boolean
        local any = false
        for _, line in lines do
            local asked = call("AUDIO::_IS_SCRIPTED_CONVERSATION_CREATED", "u32->b", line) == true
            if asked and not there[line] then
                call("AUDIO::STOP_SCRIPTED_CONVERSATION", "u32,b->", line, false)
                log(string.format("talk at home: line %08X belongs to the %s, left out", line, of))
                any = true
            end
            there[line] = asked
        end
        return any
    end
    -- Every frame; it looks ten times a second, well before the first word.
    function Lines.watch(step: number, ruin: boolean)
        looked += step
        if looked < 0.1 then
            return
        end
        local passed = looked
        looked = 0
        if not ruin and inside == nil then
            return if mine then Lines.stop() else nil
        end
        if ruin then
            cut(RUIN, "ruin")
        end
        if inside and cut(TOWER, "Penthouse") and not mine then
            local pool = if played() == LUCIA then HIS else HERS
            mine, waited = pool[math.random(#pool)], 0
            call("AUDIO::CREATE_NEW_SCRIPTED_CONVERSATION", "u32->", mine)
            call("AUDIO::_PRELOAD_SCRIPTED_CONVERSATION", "u32->", mine)
        end
        if mine then
            waited += passed
            if call("AUDIO::IS_SCRIPTED_CONVERSATION_LOADED", "u32->b", mine) == true then
                local partner = call("PLAYER::_GET_PARTNER_PED", "->h")
                if exists(partner) then
                    local hers = played() == LUCIA
                    call("AUDIO::ADD_PED_TO_CONVERSATION", "u32,h,u32->", mine, me(), if hers then 0x2FE5AF54 else 0x257E5BAC)
                    call("AUDIO::ADD_PED_TO_CONVERSATION", "u32,h,u32->", mine, partner, if hers then 0x257E5BAC else 0x2FE5AF54)
                    call("AUDIO::_PLAY_SCRIPTED_CONVERSATION", "u32->", mine)
                    mine = nil
                else
                    Lines.stop()
                end
            elseif waited > 3 then
                Lines.stop()
            end
        end
    end
end

-- So the library knows when to work, and rests once this is gone. Said also before it was heard of: it may
-- have spoken first, when nobody was listening yet, and a savegame that begins at home has no time to lose.
local function tell_library()
    local home, came = Lines.home()
    vise.events.emit("epilogue_vi:partner", {
        on = (by_title or not library) and settings.enabled and settings.partner and settings.extended and saved.on,
        talks = if home == nil then "" elseif played() == LUCIA then "jason" else "lucia",
        place = home or "",
        came = came,
        bed = Bed.title(),
    })
end

vise.on_tick(function(dt: number)
    local step = if dt > 0 and dt < 0.25 then dt else 1 / 60
    clock += step
    GameUI.update()
    in_step(step)
    if vise.native.available() then
        Bed.update(step)
        Arrive.watch(step)
        Lines.watch(step, settings.enabled and saved.on and near.keylento == true) -- near: rebuilt by us, too
    end
    bridge:poll()
    since += step
    synced += step
    if bridge:is_dirty() and synced >= 0.25 then
        synced = 0
        bridge:sync(false)
    end
    dark_for += step
    if dark_for >= 0.1 and vise.native.available() then
        dark_for = 0
        if call(N.faded_in, "->b") ~= true and recall() then
            flat_first()
            tell_library() -- before the house is there: whose the bed is, is settled as it loads
        end
    end
    if since >= 1 and vise.native.available() then
        since = 0
        second()
        Monitor.second(settings.enabled and saved.on)
        Partner.second(settings.enabled and saved.on and saved.home ~= nil and near[saved.home] == true)
        Lines.second(settings.enabled and saved.on and saved.home ~= nil)
        tell_library()
        cars()
    end
end)
if vise.on_unload then
    vise.on_unload(function(reason)
        -- Switched off in VISE's own list, or its file taken away while the game runs: the last chance to put it all back.
        if reason == "removed" and vise.native.available() then
            local was_on = saved.on
            rest("Epilogue VI is gone: the main missions are back on the map. The game saves within a minute.")
            if was_on then
                keep_it()
            end
        end
        if reason ~= "removed" then -- loaded anew: the next one asks again
            for key in DOORS do
                lock_again(key)
            end
        end
        Arrive.stop()
        Bed.stop()
        Monitor.stop()
        Lines.stop()
        Partner.stop()
        Tank.second(false)
        Parking.leave()
    end)
end
log("ready, " .. VERSION)
