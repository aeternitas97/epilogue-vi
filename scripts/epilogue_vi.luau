-- Epilogue VI: life after purgatory.
-- Once the story is over it stays over: the last main missions leave the map and the mission list,
-- and the player picks the home to live in from here on. Everything can be switched back.
-- Runs on VISE (game 1.0.2.1). Nothing of the story is skipped or passed: its waiting step stays
-- where it is, only not on offer, and what was held back is noted in the savegame itself. Only the player's own
-- choice to go back to the days after VCIA Takedown, and on to the ending again, moves it.

local GameUI = require("game_ui")
local MenuBridge = require("menu_bridge")
local ListMenu = require("list_menu_helpers")

local VERSION = "0.5.5+hotfix1"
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
    place_waits = "0x6D433D5A67282592", places_now = "0xB3F14DF572966FCA", loading = "0x6F9A64F38E2B40A7",
}
local UNSEEN, LISTED = 6, 8 -- "not looked at yet", and that it is in the list at all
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
-- "Once the finale is over" as The World Is Yours reads it: chapter 5 complete, or an ending
-- begun and none of the finale's parts left.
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
    { vise.joaat("jasonsafehouseroof"), vise.joaat("fixed") }, -- "default" is the leaking one of the first days, under a tarp
    { vise.joaat("jasonsafehousekeysvehicles"), vise.joaat("enabled") }, { vise.joaat("jasonsafehouseflowers"), vise.joaat("disabled") },
}

-- Parts of the house that may be left broken: stairs, boards and the punching bag below. Only asked
-- for when they are (as Keys to the Keys does).
local MENDED, WHOLE = { vise.joaat("jasonsafehousesteps"), vise.joaat("jasonsafehouserail"), vise.joaat("jasonsafehouseheavybag") }, vise.joaat("fixed")

-- Homes that are closed for the moment of a save only (Handing, below): for all of this script they are open.
local lent: { [number]: boolean } = {}
local function estate_on(id: number): boolean
    return lent[id] == true or call(N.home_is, "u32,b->b", id, true) == true
end
local function estate_set(id: number, on: boolean)
    lent[id] = nil
    local list = buffer.create(16)
    buffer.writeu32(list, 0, id)
    call(if on then N.home_on else N.home_off, "buf,i32,b->", list, 1, true)
end

-- A deed goes with each home. The story hands it out with an award and takes it away again;
-- the same award is asked for here. The call wants an object of the title's own kind, told by a
-- number 16 bytes into its class: the title's program has that number in the check itself, so a
-- pointer to there will do. Looked at first; where it isn't so, no deed is asked for.
-- Where the program lies is the system's choice, and on Windows another one than elsewhere: VISE is asked for it. All
-- places in it are given from its start (game 1.0.2.1), never as an address.
local Game = {
    AWARD = { at = 0x3EABFE1, lo = 0x9322BA5B, hi = 0xC2C57075 },
    ADD = { at = 0x3EAE9DD, lo = 0xDF027728, hi = 0xD21B3990 },
}
-- The address of a place in the title's program, or nil when VISE does not say.
function Game.address(at: number): number?
    local base = call("VISE::_GAME_IMAGE_BASE", "->u64")
    base = if type(base) == "string" then tonumber(base) else base
    return if type(base) == "number" and base >= 65536 then base + at else nil
end
function Game.read(at: number, size: number): buffer?
    local address = Game.address(at)
    if address == nil then
        return nil
    end
    local ok, got = pcall(vise.memory.read, address, size)
    return if ok then got else nil
end
local AWARDS = 0x43B7248B -- why a thing is given: "awards"
-- The things both of them share lie under this number (0xC0000002) in every savegame looked at,
-- the deeds among them, whoever is played.
local THINGS = -1073741822
local function owns(home: Home): boolean?
    local count = call("INVENTORY::_INVENTORY_GET_ITEM_QUANTITY_WITH_ITEMID", "i32,u32,b->i64", THINGS, home.deed, false)
    return if type(count) == "number" then count > 0 else nil
end
-- A new request of that kind, or nil where the title's program is not the one known.
local function request_of(kind): buffer?
    local address = Game.address(kind.at)
    local there = Game.read(kind.at + 0x10, 8)
    if address == nil or there == nil then
        log("no deed: the title's program could not be read")
        return nil
    elseif buffer.readu32(there, 0) ~= kind.lo or buffer.readu32(there, 4) ~= kind.hi then
        log("no deed: the title's program is another one")
        return nil
    end
    local ask = buffer.create(128)
    buffer.writeu32(ask, 0, address % 0x100000000)
    buffer.writeu32(ask, 4, address // 0x100000000)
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
        local ask = request_of(Game.ADD)
        if ask == nil then
            return false
        end
        buffer.writeu32(ask, 0x24, home.deed)
        buffer.writei32(ask, 0x28, 1)
        buffer.copy(ask, 0x2C, list, 0, 16)
        buffer.writeu32(ask, 0x3C, vise.joaat("slotid_property"))
        request = call("INVENTORY::_INVENTORY_ADD_ITEM_BY_GUID", "i32,buf->i32", THINGS, ask)
    else
        local ask = request_of(Game.AWARD)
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
    canon = vise.storage.get("canon") == true, -- free play follows the way the player's own story ended
    tomas = vise.storage.get("tomas") == true, -- he is at home at Key Lento (the second script, epilogue_vi_tomas.luau)
    feeding = vise.storage.get("feeding") == true, -- and can be given the bottle
}
-- In the savegame: on (the epilogue runs), asked (a home was asked for), over (the story is over), held (steps held back,
-- with their old flags), homes (opened by us), marks (the story's marks set by us, by home; also standing: Key Lento is
-- ordered by us, lift and towerlift: the lifts opened by us), fed (the day Dolores was last fed), closed (the story's, closed by us), rebuilt (Key Lento paid for), home (the one picked), icons
-- (homes put on or off the map by us, as they were), back (the way back after the ending: "stay",
-- "going", "done"; "ahead" and "coming" on the way to the ending again), wallet and bank (the money from before going back),
-- fate and washome (what the player said about the ending, a letter, and the home before that; see Fate),
-- barhome (the home picked because the Penthouse was closed; see Tower),
-- tomas (whether he should be there: "due" once Key Lento has become the home, "asked" when that is settled),
-- atx and aty (where the player was, plus NO_MINUS so that they are never below zero: after a load, where the game was saved).
local NO_MINUS = 100000
type Saved = { on: boolean, asked: boolean, over: boolean, home: string?, rebuilt: boolean, back: string?, wallet: number, bank: number, held: { [string]: number }, homes: { [string]: boolean }, closed: { [string]: boolean }, marks: { [string]: boolean }, icons: { [string]: string }, fate: string?, washome: string?, barhome: string?, tomas: string?, fed: number?, atx: number?, aty: number? }
local function fresh(): Saved
    return { on = false, asked = false, over = false, home = nil, rebuilt = false, back = nil, wallet = 0, bank = 0, held = {}, homes = {}, closed = {}, marks = {}, icons = {} }
end
local generation = -1
local saved = fresh()
local asking, tries, blocked = false, 0, 0 -- of the way back or on: how often the title would not begin, and how often it broke off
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
    if s.fate then
        table.insert(out, "fate=" .. s.fate)
    end
    if s.washome then
        table.insert(out, "washome=" .. s.washome)
    end
    if s.barhome then
        table.insert(out, "barhome=" .. s.barhome)
    end
    if s.tomas then
        table.insert(out, "tomas=" .. s.tomas)
    end
    if s.wallet > 0 or s.bank > 0 then
        table.insert(out, string.format("wallet=%d;bank=%d", s.wallet, s.bank))
    end
    if s.fed then
        table.insert(out, "fed=" .. s.fed)
    end
    if s.atx and s.aty then
        table.insert(out, string.format("atx=%d;aty=%d", s.atx, s.aty))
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
        elseif key == "home" or key == "back" or key == "fate" or key == "washome" or key == "barhome" or key == "tomas" then
            (s :: any)[key] = value
        elseif key == "wallet" or key == "bank" or key == "fed" or key == "atx" or key == "aty" then
            (s :: any)[key] = tonumber(value) or 0
        elseif key == "on" or key == "asked" or key == "over" or key == "rebuilt" then
            (s :: any)[key] = value == "1"
        end
    end
    return s
end
-- A savegame has the homes as the story has them, never as this mod does: so it is right however the mod is taken
-- out, also by deleting its files. The library puts that right in what is written, and is told here which homes. While
-- the way back or on is under way the game sets its homes itself, and a new story has none of these notes.
local FIRST = vise.joaat("FlowChapter1Complete")
local hands_back = false -- the library does this
local known = false -- the notes at hand are those of this savegame
local function in_order(): boolean
    return known and saved.back ~= "going" and saved.back ~= "coming" and tag(FIRST)
end
local function tell_saves()
    local on, off = {}, {}
    if in_order() then
        for key in saved.closed do
            table.insert(on, key)
        end
        for key in saved.homes do
            table.insert(off, key)
        end
    end
    -- Loaded anew, nothing is read yet: the homes are left out, and the library keeps what it was told before.
    local read = generation >= 0
    vise.events.emit("epilogue_vi:saves", { on = if read then table.concat(on, " ") else nil, off = if read then table.concat(off, " ") else nil, enabled = settings.enabled })
end
-- Without the library the story's own home is left open, only off the map: nobody could give it back in a savegame.
-- The library is asked with the first message to it and answers at once; five seconds are enough to know.
local clock = 0
-- One hint at a time, and never a hint and a question at once: both use the title's hint page, and opened twice in
-- one moment it leaves the pause menu without its buttons until the game is started again.
local Hint = { waiting = {} :: { { title: string, body: string, seconds: number, still: (() -> boolean)? } }, free_at = 0, page = -10, shown = "", open = nil :: (() -> ())? }
function Hint.show(title: string, body: string, seconds: number)
    Hint.free_at, Hint.page, Hint.shown = clock + seconds + 1.5, clock, body
    GameUI.hint(title, body, seconds)
end
-- The last word of a script that ends: nothing that waits is said any more. Left out within a second of another page.
function Hint.last(title: string, body: string, seconds: number)
    if clock - Hint.page >= 1 then
        Hint.show(title, body, seconds)
    end
end
-- still: whether it is true yet, asked once more if it had to wait.
function Hint.say(title: string, body: string, seconds: number, still: (() -> boolean)?)
    if clock >= Hint.free_at and clock - Hint.page >= 1 and not asking and #Hint.waiting == 0 then
        Hint.show(title, body, seconds)
        return
    end
    if clock < Hint.free_at and Hint.shown == body then -- it is still up
        return
    end
    for _, one in Hint.waiting do
        if one.body == body then
            return
        end
    end
    table.insert(Hint.waiting, { title = title, body = body, seconds = seconds, still = still })
end
-- A question's page: a second after the last one.
function Hint.question(open: () -> ())
    if clock - Hint.page >= 1 then
        Hint.page = clock
        open()
    else
        Hint.open = open
    end
end
function Hint.tick()
    local open = Hint.open
    if open and not asking then
        Hint.open = nil -- withdrawn meanwhile
    elseif open and clock - Hint.page >= 1 then
        Hint.open, Hint.page = nil, clock
        open()
    end
    if clock >= Hint.free_at and clock - Hint.page >= 1 and not asking then
        while #Hint.waiting > 0 do
            local one = table.remove(Hint.waiting, 1) :: any
            if one.still == nil or one.still() then
                return Hint.show(one.title, one.body, one.seconds)
            end
        end
    end
end
-- A list's words are lent labels of the title (VISE's list does that), and VISE has only so many for all mods together. When there is none
-- left, the rows are given as text keys of VISE's instead, which are counted apart. They are given back here, however the list ends.
local row_keys: { number } = {}
local function keys_back()
    if #row_keys == 0 then
        return
    end
    local back = 0
    for _, key in row_keys do
        local ok, done = pcall((vise.gameui :: any).text_key_release, key)
        if ok and done == true then
            back += 1
        end
    end
    log(string.format("text keys given back: %d of %d", back, #row_keys))
    table.clear(row_keys)
end
local function keys_for(labels: { string }): (boolean, string?)
    local api = vise.gameui :: any
    if type(api) ~= "table" or type(api.text_key) ~= "function" or type(api.text_key_release) ~= "function" then
        return false, "this VISE has no text keys"
    end
    keys_back()
    for _, words in labels do
        local ok, key, why = pcall(api.text_key, words)
        if not ok or type(key) ~= "number" or key == 0 then
            keys_back()
            return false, "no text key: " .. tostring(if ok then why else key)
        end
        table.insert(row_keys, key)
    end
    return true
end
-- The third way, when those are used up too: words set under names of our own, which VISE counts apart once more. There is one name for
-- each row, taken as the script starts and held until the game closes: a name once taken can always be given new words. Nothing is given back
-- after a list; when the script goes, VISE stops serving them itself.
local List: any = { names = {} :: { number }, held = {} :: { [number]: boolean }, look = 0, tries = 0 }
for i = 1, (ListMenu :: any).MAX_ROWS or 12 do
    List.names[i] = vise.joaat("epilogue_vi_row_" .. i)
end
function List.set(row: number, words: string): (boolean, string?)
    local api = vise.gameui :: any
    if type(api) ~= "table" or type(api.text_set) ~= "function" then
        return false, "this VISE has no set texts"
    elseif List.names[row] == nil then
        return false, "more rows than names"
    end
    local ok, done, why = pcall(api.text_set, List.names[row], words)
    if ok and done == true then
        List.held[row] = true
        return true
    end
    return false, "no set text: " .. tostring(if ok then why else done)
end
-- As the script starts; what can't be had then is tried for again once a second, for a minute, and when a list needs it.
function List.hold()
    if List.tries >= 60 or clock < List.look or asking then
        return
    end
    List.look, List.tries = clock + 1, List.tries + 1
    for row in List.names do
        if not List.held[row] then
            local ok, why = List.set(row, "-")
            if not ok then
                if List.tries == 1 then
                    log(string.format("set texts for lists: %d of %d held, %s", row - 1, #List.names, tostring(why)))
                end
                return
            end
        end
    end
    if List.tries > 1 then
        log("set texts for lists: all held now")
    end
    List.tries = 60
end
function List.rows_for(labels: { string }): ({ number }?, string?)
    local rows = {}
    for i, words in labels do
        local ok, why = List.set(i, words)
        if not ok then
            return nil, why
        end
        rows[i] = List.names[i]
    end
    return rows
end
-- The press that answers closes the list while the button is still down, and the game would take it, too: a jump over the railing. As VISE's
-- own menus do it: these actions are off while a question is there, and after its answer until the buttons are let go, for a second at most.
-- It holds for one frame each time, so nothing has to be given back. Never one of the list's own (INPUT_GAME_MENU_...).
List.OFF = { 0xD9D0E1C0, 0x8FFC75D6, 0xCEFD9220, 0xDE794E3E, 0xDB096B85, 0x06052D11, 0xE30CD707, 0xB2F377E8, 0xB73BCA77, 0xF19BE385 } -- jump, sprint, enter, cover, duck, dive, reload, melee, context, context secondary
List.READ = { 0x43DBF61F, 0x37933367, 0xC7B5340A, 0x308588E6, 0x22A3B800, 0x156F7119 } -- accept and back, each for the game's menus, for scripts and for the front end
function List.pressed(): boolean
    for _, action in List.READ do
        if call("PAD::IS_CONTROL_PRESSED", "i32,u32->b", 0, action) == true then
            return true
        end
    end
    local ok, down = pcall(function()
        local input = vise.input :: any
        return input.pad_is_down("A") or input.pad_is_down("B") or input.is_down(0x0D) or input.is_down(0x1B) or input.is_down(0x08) -- Enter, Esc, Backspace
    end)
    return ok and down == true
end
-- Every tick. Whatever ends a question ends this: an answer with the buttons let go, everything else at once.
function List.guard()
    local answered = List.answered
    if asking and (Hint.open ~= nil or ListMenu.is_open()) then
        List.answered, List.down = nil, clock
    elseif answered == nil or clock - answered >= 1 then
        List.answered = nil
        return
    else
        if List.pressed() then
            List.down = clock
        elseif clock - (List.down or answered) >= 0.2 then
            List.answered = nil
            return
        end
    end
    for _, action in List.OFF do
        call("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, action, false)
    end
end
local function close_list()
    List.answered = nil
    GameUI.close_menu()
    keys_back()
end
-- VISE's list does not notice when the game can't show it any more, and would go on reading the buttons: what is open is closed without an
-- answer. Nothing was noted, so a question asked by itself comes again the usual way; the bed sees that its list is gone.
function List.withdraw(why: string)
    if asking then
        close_list()
        asking, Hint.open = false, nil
        List.wait()
        log("a question was closed: " .. why)
    end
end

local spoken: number? = nil
local function alone(): boolean
    return not hands_back and spoken ~= nil and clock - spoken > 5
end

local function remember(): boolean
    pcall(tell_saves)
    local called, ok, why = pcall(vise.gameui.save_set, SAVE_NAME, generation, encode(saved))
    if not called then
        ok, why = false, ok
    end
    if ok == false then
        log("not noted in the savegame: " .. tostring(why))
    end
    return ok ~= false
end
local deed_wait: { [string]: number } = {} -- seconds a deed has been missing, by home
local near: { [string]: boolean } = {} -- the homes the player is close to, whose look is ours
-- False until the savegame's own notes are read.
local function recall(): boolean
    local gen, text, why = vise.gameui.save_get(SAVE_NAME)
    known = false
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
            close_list()
        end
        asking, tries, blocked, seen = false, 0, 0, {}
        List.answered = nil
        table.clear(Hint.waiting) -- of the savegame before
        table.clear(deed_wait)
        table.clear(lent) -- closed for a save of the one before: nothing is opened for that here
        table.clear(near) -- the world is new: what is wanted there is asked for again, nothing taken back
        saved = if type(text) == "string" then decode(text) else fresh()
        log("savegame " .. gen .. ": " .. encode(saved))
    end
    known = true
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
    for _, flag in { UNSEEN, LISTED } do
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
    for _, flag in { LISTED, UNSEEN } do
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
-- may be saved with the game, so our own order is noted too; as it stands across a load of another savegame, whose
-- notes know nothing of it, it is remembered here as well. Seen by the roof: other mods order the leaking one of the
-- first days, or the mended one. The story has it at neither once Chapter 1 is over: burnt, "posthouseattack".
local lento_ours = false
local function lento_by_other(): boolean
    if saved.marks.standing or lento_ours then
        return false
    end
    local roof = call(N.place_is, "u32->u32", LENTO[3][1])
    return roof == vise.joaat("fixed") or roof == vise.joaat("default")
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
-- "True Canon Endings" closes the Penthouse once the story is over, whichever ending is set. Whoever lives there, or has picked no home
-- yet, lives at the Starlet Motel from that moment on (Tower.stand) and is asked for another home then. Said to the player only then, never
-- before the ending. Notes: barhome, and among the marks barstand (the motel is ours, the question is still to be answered), barnone (there was
-- no home before) and towershut (the story's own mark that stops the lifts was missing, and we put it there).
local Tower = { home = HOMES[5], x = -28.6, y = -939.3, asked = -1, tell = nil :: number?, said = -1, up = false } -- asked: the savegame of that question; tell: when to say that it is closed; said: in which savegame that went with the motel; up: the player is in it
function Tower.back() end -- see "True Canon Endings", as Tower.watch
function Tower.watch(_: number) end
function Tower.stop(_: boolean) end
local TOWER_SHUT = "The Penthouse is closed while True Canon Endings is on."
local TOWER_STAND = TOWER_SHUT .. " The Starlet Motel is your home for now, and you can pick another one."
-- Whether "True Canon Endings" has anything to do at all: free play after the ending. After going back to the days after
-- VCIA Takedown all of it rests, until the story is over again.
local function canon_now(): boolean
    return settings.canon and settings.enabled and saved.on and saved.over and (saved.back == nil or saved.back == "stay")
end
-- Not to be lived in.
function Tower.barred(home: Home): boolean
    return home == Tower.home and canon_now()
end
-- And closed.
function Tower.shut(home: Home): boolean
    return Tower.barred(home) and saved.home ~= nil and saved.home ~= home.key
end
-- Never with the player in it: then it waits until they are down again.
function Tower.waits(home: Home): boolean
    if not Tower.barred(home) then
        return false
    end
    local x, y, z = where(me())
    return x ~= nil and z > 100 and math.abs(x - Tower.x) < 90 and math.abs(y - Tower.y) < 90
end
-- For a hint that is shown anyway.
function Tower.told(): string
    local is = Tower.tell ~= nil
    Tower.tell = nil
    return if is then " " .. TOWER_SHUT else ""
end
local ruin_for = 0 -- how long Key Lento has been open without having been rebuilt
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
            want = saved.home == home.key or (settings.all and estate_on(home.estate) and not Tower.shut(home) and not (home.key == "keylento" and ruin_for >= 10))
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
-- and is open again once the mod is off. Without the library it is only taken off the map. Another mod's house needs a moment to be there after a load.
local function open_all()
    local changed = false
    if settings.free and not saved.rebuilt and not lento_by_other() then
        saved.rebuilt, changed = true, true
        log("Key Lento rebuilt, paid nothing")
    end
    for _, home in HOMES do
        if not Tower.shut(home) and (home.key ~= "keylento" or saved.rebuilt or lento_by_other()) and open(home) then
            changed = true
            log(string.format("home %s opened with the others: on %s", home.key, tostring(estate_on(home.estate))))
        end
    end
    local lento = HOMES[1]
    if saved.rebuilt or saved.home == lento.key or saved.homes[lento.key] or lento_by_other() or not estate_on(lento.estate) then
        ruin_for = 0
    else
        ruin_for += 1
        if ruin_for >= 10 and hands_back then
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
-- Without a home picked yet, only those opened by us are closed. The story's own only where the library sees to it that
-- a savegame has them open; without it they stay open, and icons() takes them off the map.
local function close_others(home: Home?)
    local changed = false
    for _, other in HOMES do
        if settings.all and not Tower.shut(other) or Tower.waits(other) then
            continue
        end
        local not_picked = home == nil or other.key ~= home.key
        if not_picked and (saved.homes[other.key] or home ~= nil and hands_back) and estate_on(other.estate) then
            estate_set(other.estate, false)
            changed = true
            if Tower.barred(other) and Tower.said ~= generation and (settings.all or not saved.closed[other.key]) then
                Tower.tell = clock + 10 -- behind the hint about the new home, or with it
                Tower.said = generation -- once in a load, also when another mod opens it again and again
            end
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

-- Key Lento, not rebuilt yet and nobody else's: that costs, unless it is free.
local function to_be_paid(home: Home): boolean
    return home.key == "keylento" and not saved.rebuilt and not lento_by_other()
end
local function move_in(home: Home): boolean
    if home.key == "keylento" and not saved.rebuilt and lento_by_other() then
        log("Key Lento stands already, by another mod: nothing to pay")
    elseif home.key == "keylento" and not saved.rebuilt then
        local paid = pay(if settings.free then 0 else home.price)
        if paid == "busy" then
            Hint.say("EPILOGUE VI", "The bank does not answer just now, and nothing was paid. Pick again from the mod menu in a moment.", 10)
            return false
        elseif paid == "short" then
            Hint.say("EPILOGUE VI", "Rebuilding Key Lento costs $75,000, and your bank account does not hold that much. Pick again from the mod menu, or switch on the free rebuild there.", 10)
            return false
        end
        saved.rebuilt = true
        log("Key Lento rebuilt, paid " .. (if settings.free then "nothing" else tostring(home.price)))
    end
    if open(home) and home.key == "keylento" then
        Tower.lento = { at = clock, save = generation, told = false } -- see Tank.watch
    end
    close_others(home)
    hand_deed(home)
    if home.key == "keylento" and saved.home ~= home.key and saved.tomas == nil then
        saved.tomas = "due" -- see Fate.second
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

-- The player picks a home themselves.
local function pick_home(home: Home): boolean
    local stood = saved.marks.barstand and saved.home == saved.barhome -- at the motel, but not by their own choice
    local from_there = (saved.home == Tower.home.key or stood and not saved.marks.barnone) and Tower.barred(Tower.home)
    local done = move_in(home)
    if done and (from_there or stood) then
        saved.barhome = if from_there then home.key else nil -- the Penthouse is theirs again once it is open
        saved.marks.barstand, saved.marks.barnone = nil, nil
        remember()
    end
    return done
end
-- The Penthouse is closed and there is no other home: the motel, which costs nothing.
function Tower.stand(motel: Home)
    local none = saved.home == nil
    Tower.said = generation -- its own word, not that of close_others
    move_in(motel)
    saved.barhome, saved.marks.barstand, saved.marks.barnone = motel.key, true, if none then true else nil
    remember()
    log("the Penthouse is closed: the motel for now, before it " .. (if none then "no home" else "the Penthouse"))
    Hint.say("EPILOGUE VI", TOWER_STAND, 8, function() return Tower.barred(Tower.home) and saved.home == motel.key end)
end
-- It is open again: back to what there was, if they still live where that took them.
function Tower.again()
    local back, none = saved.home == saved.barhome, saved.marks.barnone
    saved.barhome, saved.marks.barstand, saved.marks.barnone = nil, nil, nil
    if back and none then
        move_out()
        saved.home = nil
        Hint.say("EPILOGUE VI", "The Penthouse is open again.", 8)
    elseif back and move_in(Tower.home) then
        Hint.say("EPILOGUE VI", Tower.home.label .. " is your home again.", 8)
    end
    remember()
end

-- "True Canon Endings", see there, and Tomas. now: what the option says at the moment, as last told; news: the savegame in which
-- an ending was just set; again: the savegame in which its question did not open and is asked again; said: false as long as it is to be
-- said that the option is on; tomas_at: when his script last answered; tomas_look: when it is looked at whether it did.
local Fate: any = { now = "", news = -1, again = -1, tomas_at = -1e9 }
Fate.WHEEL_LAST = " You can also switch True Canon Endings off in the mod menu."
-- What switching off says; the guard at the end of this file says the same.
Fate.OFF = "Switched off: the last main missions are back on the map. The game saves within a minute."
Fate.OFF_BACK = "Switched off: the story's next mission is back on the map. The game saves within a minute."

-- A question of ours. An answer within its first second is no answer: a button still held down as
-- the list opens can count as a press. It is asked again then, three times at most. The first
-- answer is always the one that changes nothing.
type Answer = { label: string, act: (() -> ())? }
local ask_after = 0 -- after a list that did not open: nothing is asked by itself before this
function List.wait()
    ask_after = math.max(ask_after, clock + 10)
end
-- Lists in a row that did not open, whichever question it was. After the third nothing is asked by itself any more until the game is
-- started again, or until a list opens that the player asked for; that it does not is said then, and after each such try.
local unopened = 0
-- The cure, where it can be one: the game knows the labels, and VISE has none left to lend.
List.CURE = "If another mod has used up VISE's text labels, this can help: in vise.ini under [vise] set text_label_max_overrides = 4096 and text_label_store_kib = 2048, then start the game again."
-- No list any more in this game start, see Guard: nothing would read its buttons.
List.GONE = "Epilogue VI: its questions and prompts stopped after an error (see vise.log) and are back after the next start of the game. The rest goes on; switching Epilogue off in the menu still works."
-- Given up: with the last missions held or the epilogue running, and where there is nothing of it to switch off.
List.GIVEN_UP = "Epilogue VI can't show its questions here: VISE could not set the answers' texts (see vise.log). No choice was made. The last missions stay held; switch Epilogue off in the menu to get them back. You can try again from the VISE menu."
List.GIVEN_UP_FREE = "Epilogue VI can't show its questions here: VISE could not set the answers' texts (see vise.log). No choice was made. You can try again from the VISE menu."
local function question(body: string, answers: { Answer }, later: () -> (), early: number?, bare: boolean?, shut: (() -> ())?)
    if List.off then
        if not bare then -- only what was asked for by hand comes here: ask_after holds the others back
            Hint.say("EPILOGUE VI", List.GONE, 10)
        end
        return
    end
    local opened, labels = clock, {}
    for i, answer in answers do
        labels[i] = answer.label
    end
    local function given(index: number?)
        keys_back()
        List.answered = clock
        local after = clock - opened
        log(string.format("answer %s after %.1f s: %s", tostring(index), after, body))
        if after < 1 then
            local count = (early or 0) + 1
            if count < 3 then
                return question(body, answers, later, count, bare, shut)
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
    local function open()
        opened = clock
        local function list(rows: { any }, page: boolean): (boolean, string?)
            return GameUI.ask({
                title = if page then "EPILOGUE VI" else nil, body = if page then body else nil, options = rows,
                seconds = if page then math.clamp(2 + #body / 20, 4, 8) else nil, -- while the page is up the list hears no button
                on_select = function(index: number) given(index) end,
                on_cancel = function() given(nil) end,
            })
        end
        local ok, why = list(labels, not bare)
        local cure = false
        if not ok then -- once more with text keys, then with set texts; the page is up already
            if type(ListMenu.LABEL_POOL) == "table" then -- for the log: VISE does not say when the game lacks a label
                local known = 0
                for _, name in ListMenu.LABEL_POOL do
                    known += if call("HUD::DOES_TEXT_LABEL_EXIST", "u32->b", vise.joaat(name)) == true then 1 else 0
                end
                log(string.format("labels for lists: the game knows %d of %d", known, #ListMenu.LABEL_POOL))
                cure = known == #ListMenu.LABEL_POOL and string.find(tostring(why), "no label left", 1, true) ~= nil
            end
            local made, no = keys_for(labels)
            if made then
                ok, no = list(row_keys, false)
            end
            if ok then
                log("a question's list opened the second way (text keys): " .. tostring(why))
            else
                keys_back()
                why = tostring(why) .. "; the second way: " .. tostring(no)
                local rows, none = List.rows_for(labels)
                if rows then
                    ok, none = list(rows, false)
                end
                if ok then
                    log("a question's list opened the third way (set texts): " .. why)
                else
                    why ..= "; the third way: " .. tostring(none)
                end
            end
        end
        if ok then
            unopened, ask_after = 0, 0
            return
        end
        asking = false
        log("a question did not open: " .. tostring(why))
        if not bare then -- the bed's own list is no question: she gets up again, and it does not count
            unopened += 1
            ask_after = if unopened < 3 then clock + 10 else math.huge
        end
        if unopened == 3 and not bare then
            log("the questions are given up for this game start: 3 lists did not open (" .. tostring(why) .. ")" .. (if cure then ". " .. List.CURE else ""))
        end
        if unopened >= 3 then
            local ours = saved.on or next(saved.held) ~= nil -- as in rest(): whether switching off gives anything back
            Hint.say("EPILOGUE VI", if ours then List.GIVEN_UP else List.GIVEN_UP_FREE, 12, function() return unopened >= 3 end)
            if cure and unopened == 3 and not bare then -- a page of its own behind that one, once
                Hint.say("EPILOGUE VI", List.CURE, 14, function() return unopened >= 3 end)
            end
        end
        if shut then
            shut()
        end
    end
    asking = true
    if bare then -- the list alone, without a page
        open()
    else
        Hint.question(open)
    end
end

local function ask_rebuild(yes: () -> (), no: () -> ())
    question("Rebuild Key Lento for $75,000 from your bank account?", { { label = "Not now" }, { label = "Rebuild it", act = yes } }, no)
end
-- The answer to where to live, from the list or from a home's row in the menu. barred: the Penthouse was not among the homes.
function Fate.settle(home: Home?, barred: boolean)
    saved.asked = true
    if barred then
        Tower.asked = generation -- once it is answered, not before: the list may not open
        if home == nil then
            saved.marks.barstand = nil -- the motel stays
        end
    end
    if home then
        Fate.kept()
    end
    remember()
    if home and pick_home(home) then
        Hint.say("EPILOGUE VI", home.label .. " is your home now." .. Tower.told(), 8)
    end
end
local function ask_home()
    local barred = Tower.barred(Tower.home)
    local function settle(home: Home?)
        Fate.settle(home, barred)
    end
    local answers: { Answer } = { { label = "Decide later" } }
    for _, home in HOMES do
        if Tower.barred(home) then
            continue
        end
        local rebuild = to_be_paid(home)
        table.insert(answers, {
            label = home.label .. (if not rebuild then "" elseif settings.free then " (rebuild: free)" else " (rebuild: $75,000)"),
            act = function()
                if not rebuild or settings.free then -- nothing to pay, nothing to ask twice
                    return settle(home)
                end
                ask_rebuild(function() settle(home) end, function() settle(nil) end)
            end,
        })
    end
    question((if barred then TOWER_SHUT .. " " else "") .. "Where do you want to live from here on?", answers, function() settle(nil) end)
end
-- A home's row in the menu: the same as that answer, without the title's list, which may not open (see question()). What has to
-- be paid is paid at a second press, 1 to 15 seconds after the page with the price came up.
-- Going back has such a row, too (home = nil). It changes the whole story and can't be taken back without a save, and the list says so
-- before the answer: here the page says it, and the second press is the answer.
function Fate.press(home: Home?)
    Fate.row = { home = home, at = clock, generation = generation }
end
Fate.BACK = "Your story goes back to the days after VCIA Takedown. This is experimental: save the game first. Your money stays yours. Press the row again within 15 seconds to go back."
Fate.PRICE = "Rebuilding Key Lento costs $75,000 from your bank account. Press the row again within 15 seconds to pay and move in."
function Fate.tell_price(home: Home?, told: any, text: string)
    Fate.price = told -- pressed twice in one go: the page stays up, and its time runs on
    local function up(): boolean
        Fate.price = { home = home, at = clock, generation = generation }
        return true
    end
    Hint.say("EPILOGUE VI", text, 12, up)
    if Hint.shown == text and Hint.page == clock then
        up()
    end
end
function Fate.pressed(over: boolean)
    local row = Fate.row
    if row == nil then
        return
    end
    local home: Home, told = row.home, Fate.price
    Fate.row, Fate.price = nil, nil
    local again = told and told.home == home and told.generation == generation and row.at - told.at >= 1 and row.at - told.at <= 15
    local text = if home then Fate.PRICE else Fate.BACK
    if asking or row.generation ~= generation or clock - row.at > 10 then
        Hint.say("EPILOGUE VI", "That was not possible just then, and your " .. (if home then "home" else "story") .. " was not changed. Press the row again.", 8)
    elseif not saved.on then
        Hint.say("EPILOGUE VI", "This is set when the mod is activated on your save.", 8)
    elseif home == nil and saved.back == "done" then
        Hint.say("EPILOGUE VI", "Your story is back in the days after VCIA Takedown already.", 8)
    elseif home == nil and not over then
        Hint.say("EPILOGUE VI", "Going back is possible once your story is over.", 8)
    elseif home == nil and again then -- as that answer in the list; the next second sets out
        log("going back: by the row in the menu")
        saved.back = "wanted"
        remember()
    elseif home == nil then
        Fate.tell_price(nil, told, text)
    elseif Tower.barred(home) then
        Hint.say("EPILOGUE VI", TOWER_SHUT, 8, function() return Tower.barred(home) end)
    elseif not to_be_paid(home) or settings.free then
        Fate.settle(home, Tower.barred(Tower.home))
    elseif again then
        Fate.settle(home, Tower.barred(Tower.home))
    else
        Fate.tell_price(home, told, text)
    end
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
    Tower.back() -- before the title is asked
    Tower.unshut()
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
            Hint.say("EPILOGUE VI", way.no, 10)
        end
        return remember()
    end
    tries = 0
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
        blocked += 1
        if blocked <= 5 then
            saved.back = way.wanted
            remember()
        elseif money_back() then
            saved.back = way.failed
            remember()
            Hint.say("EPILOGUE VI", way.no, 10)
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
            Hint.say("EPILOGUE VI", way.no .. " Load your last save.", 10)
            return false
        end
        return true -- arrived, but the step is not open yet
    end
    if not money_back() then
        return true
    end
    going_for, blocked = 0, 0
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
        Hint.say("EPILOGUE VI", "Your story stands at its ending again, with the last main missions on the map. The game saves within a minute.", 12)
        return false
    end
    -- The story no longer waits at its finale, so there is nothing of it to give back: switching off
    -- would put it on the map together with the story's real next step.
    -- Where the jump came before it was held, it is still on offer: taken off here, without a note.
    local last = STEPS[2]
    if offered(last) then
        call(N.offer, "u64,u64,b->", last.lo, last.hi, false)
        for _, flag in { UNSEEN, LISTED } do
            call(N.flag_off, "u32,i32->", last.name, flag)
        end
    end
    saved.held.last = nil
    log("back after VCIA Takedown")
    saved.back = "done"
    remember()
    return false
end

local function ask_back(with_library: boolean)
    local function choose(what: string)
        saved.back = what
        remember()
    end
    local answers: { Answer } = { { label = "Here, where the story ended (Recommended)" } }
    if with_library then -- True Canon Endings needs it for all of it. Whoever turns back at its warning stays as with the first answer.
        table.insert(answers, { label = "Here, the way my own ending left it (True Canon Endings)", act = function()
            choose("stay")
            Fate.ask()
        end })
    end
    table.insert(answers, { label = "Back in the days after VCIA Takedown (experimental)", act = function() choose("wanted") end })
    question("The story is told. Where should life go on? Going back is experimental: save the game first. Your money stays yours.", answers, function() choose("stay") end)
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
local function mark_again(shut: number)
    local block = buffer.create(64)
    call("MISC::_CONDITION_GET_DATA", "u32,buf->", shut, block)
    buffer.writeu32(block, 0, shut)
    call(N.mark_on, "buf->", block)
end
local function lift(home: string, open: boolean)
    local shut, note = LIFTS[home].shut, LIFTS[home].note
    if open and tag(shut) then
        call(N.mark_off, "u32->", shut)
        saved.marks[note] = true
        remember()
        log(home .. ": the lifts go all the way up")
    elseif not open and saved.marks[note] and not upstairs(home) then
        mark_again(shut)
        saved.marks[note] = nil
        remember()
        log(home .. ": the lifts are the story's again")
    end
end

-- The Penthouse is closed, and the player is in it all the same: lifts and doors stay open until they are down again. Not for somebody on its roof.
function Tower.held(): boolean
    if not upstairs("tower") then
        Tower.up = false
    elseif not Tower.up then
        local ped = me()
        local _, _, z = where(ped)
        local room = call("INTERIOR::GET_INTERIOR_FROM_ENTITY", "h->i32", ped)
        Tower.up = z ~= nil and z > 150 and type(room) == "number" and room ~= 0
    end
    return Tower.up
end
-- The story's own mark stops the lifts below the Penthouse. Where a savegame has lost it, it is put there while the Penthouse is closed, and
-- taken away again by Tower.unshut: once it is open again, as the epilogue is switched off or taken out, and before the story goes back.
function Tower.keep_shut(close: boolean)
    local one = LIFTS.tower
    if not (settings.enabled and saved.on and Tower.shut(Tower.home)) then
        return Tower.unshut()
    end
    if close and not tag(one.shut) and not saved.marks[one.note] and not upstairs("tower") then
        saved.marks.towershut = true -- noted first
        if remember() then
            mark_again(one.shut)
            log("tower: the lifts had no stop below the Penthouse: put there")
        else
            saved.marks.towershut = nil
        end
    end
end
function Tower.unshut()
    if saved.marks.towershut then
        if tag(LIFTS.tower.shut) then
            call(N.mark_off, "u32->", LIFTS.tower.shut)
        end
        saved.marks.towershut, saved.marks[LIFTS.tower.note] = nil, nil -- it was not there before us
        remember()
        log("tower: the stop we put there is gone again")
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
                Hint.say("EPILOGUE VI", "Boobie's things are still in the flat. They are gone once you load a savegame, or come back from far away.", 10)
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
            -- Still standing from a version that ordered the leaking roof.
            if saved.marks.standing and call(N.place_is, "u32->u32", LENTO[3][1]) == vise.joaat("default") then
                call(N.place_leave, "u32,u32,b->", OURS, LENTO[3][1], true)
            end
            saved.marks.standing, lento_ours = true, true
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
        stay = function()
            if not saved.marks.standing then -- another savegame was loaded in the house
                saved.marks.standing = true
                remember()
            end
        end,
        go = function()
            saved.marks.standing, lento_ours = nil, false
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
        wanted = function() -- closed: the lifts and doors are the story's
            if Tower.shut(Tower.home) then
                return Tower.held()
            end
            return estate_on(0xE8E19F36)
        end,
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
        Hint.say("DOLORES", "Dolores has her mouse. You get a small focus boost. She is hungry again tomorrow.", 5)
    end

    -- The story's visit to the ruin has Dolores and her eggs under the porch stairs, also beside the house we show rebuilt: out of sight for as
    -- long. Never the title's own on the table inside, at 6.72.
    local BELOW = 5.5 -- the deck is at 5.0
    local SNAKE, EGGS = vise.mm3_64("crr_snake_corn_m_00"), vise.mm3_64("prop_am_ld_mission_dolores_eggs_01a")
    local under: { [string]: string } = {} -- hidden by us, with the model
    local function is_a(h: string, model: string): boolean
        local is = call("ENTITY::GET_ENTITY_MODEL", "h->u64", h)
        return type(is) == "string" and string.lower(is) == string.lower(model)
    end
    -- Within r of a point, 256 at most. Kinds: 1 people and animals, 2 vehicles, 3 things.
    function Tank.around(x: number, y: number, z: number, r: number, kind: number): { string }
        local list: { string } = {}
        local set = call("ITEMSETS::CREATE_ITEMSET", "b->i32", true)
        if type(set) ~= "number" then
            return list
        end
        call("ENTITY::_GET_ENTITIES_NEAR_POINT", "v3,f32,i32,i32->i32", x, y, z, r, set, kind)
        local n = call("ITEMSETS::GET_ITEMSET_SIZE", "i32->i32", set)
        for i = 0, (if type(n) == "number" then n else 0) - 1 do
            local item = call("ITEMSETS::GET_INDEXED_ITEM_IN_ITEMSET", "i32,i32->i32", i, set)
            local h = if item ~= nil then call(if kind == 1 then "MISC::_GET_PED_FROM_INDEXED_ITEM" else "MISC::_GET_OBJECT_FROM_INDEXED_ITEM", "i32->h", item) else nil
            if exists(h) then
                table.insert(list, h)
            end
        end
        call("ITEMSETS::DESTROY_ITEMSET", "i32->", set)
        return list
    end
    local function hide(list: { string }, model: string, news: string)
        for _, h in list do
            local x, y, z = where(h)
            -- What the title itself has out of sight is left to it.
            if under[h] == nil and x ~= nil and z < BELOW and is_a(h, model) and call("ENTITY::IS_ENTITY_VISIBLE", "h->b", h) ~= false then
                under[h] = model
                log(string.format("%s (%s, %.2f %.2f %.2f)", news, model, x, y, z))
            end
        end
    end
    -- The title's look-at mark stays without her: a row of its prompt manager, often made anew. So it is looked for again and again, and
    -- inhibited the title's own way. Where the offsets are from: test/check-bytes.py.
    local PROMPTS = 0xA9B3E18
    local u32 = buffer.readu32
    local mark: any = { at = -1, turn = 0, seen = {} }
    local function need(at: number, size: number): buffer
        return (if at >= 65536 then vise.memory.read(at, size) else nil) or error("no answer", 0)
    end
    local function u64(b: buffer, at: number): number
        return u32(b, at + 4) * 4294967296 + u32(b, at)
    end
    -- Reads are slow on Windows: only hers, new ones and one or two in turn, 8 a frame.
    local function rows(give: boolean)
        mark.home = mark.home or u64(need(Game.address(PROMPTS) or 0, 8), 0)
        local list = need(mark.home + 0xAC, 2052)
        local count = u32(list, 0)
        if count > 256 then
            error(count .. " rows", 0)
        end
        for _ = if mark.row then 2 else 1, if mark.more or count == 0 then 0 else 2 do
            mark.turn = mark.turn % count + 1
            mark.seen[u64(list, mark.turn * 8 - 4)] = nil
        end
        local now, left, found = {}, if give then 256 else 8, false
        mark.more = false
        for i = 1, count do
            local at = u64(list, i * 8 - 4)
            if mark.seen[at] and not give then
                now[at] = true
            elseif left == 0 then
                mark.more = true
            else
                left -= 1
                local row = need(at + 0x24, 0x228)
                local x, y, z = buffer.readf32(row, 12), buffer.readf32(row, 16), buffer.readf32(row, 20)
                now[at] = u32(row, 0) ~= 0x5D040C4D or bit32.band(u32(row, 0x34), 0x1FFFF) ~= 0x1FFFF -- on an entity
                    or (x + 2356.77) ^ 2 + (y + 5523.59) ^ 2 + (z - 1.9) ^ 2 > 0.25
                local id = u32(row, 0x224)
                found = found or not now[at]
                if not now[at] and id ~= 0 and bit32.btest(u32(row, 0x68), 0x20) == give then
                    local _, why = call("PLAYER::_" .. (if give then "INCLUDE" else "INHIBIT") .. "_INTERACTION", "i32->", bit32.bxor(id, 0x80000000) - 0x80000000)
                    if why then
                        error(why, 0)
                    elseif give or mark.id ~= id then
                        log(string.format("Dolores under the stairs: %s (id %X)", if give then "look-at mark given back" else "the title's look-at mark is off", id))
                    end
                    mark.ours, mark.id = not give, id
                end
            end
        end
        if mark.row and not found then -- maybe where another was: all once more
            now, mark.more = {}, true
        end
        mark.row, mark.seen = found, now
    end
    local function look(give: boolean): boolean
        local ok, got = pcall(rows, give)
        mark.home = ok and mark.home
        if not ok and not give then -- as the game closes nothing can be read: no fault
            mark.off = true
            log("Dolores under the stairs: the title's look-at mark is left alone from here on: " .. tostring(got))
        end
        return ok
    end
    function Tank.mark()
        if not mark.on or mark.off or not near.keylento then
            return
        elseif not mark.more then
            if clock - mark.at < 0.2 then
                return
            end
            mark.at = clock
            local x, y = where(me())
            if x == nil or (x + 2356.77) ^ 2 + (y + 5523.59) ^ 2 > 6400 then
                mark.seen, mark.home = {}, nil
                return
            end
        end
        look(false)
    end
    function Tank.under(at: boolean)
        mark.on = at
        if not at and mark.ours then
            mark.ours = not look(true) -- not read: tried again in a second
            mark.id = 0
        end
        if at then
            hide(Tank.around(LOOKS.keylento.x, LOOKS.keylento.y, 5, 30, 1), SNAKE, "Dolores under the stairs: hidden")
            for h, model in table.clone(under) do
                if not exists(h) then
                    under[h] = nil -- the title makes her anew for each visit
                elseif model == SNAKE then
                    local x, y, z = where(h)
                    if x ~= nil then
                        hide(Tank.around(x, y, z, 5, 3), EGGS, "Dolores under the stairs: her eggs hidden")
                    end
                end
            end
            for h in under do -- every time: her script may show her again
                call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", h, false)
            end
        elseif next(under) ~= nil then
            local n = 0
            for h, model in under do
                if exists(h) and is_a(h, model) then
                    call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", h, true)
                    n += 1
                end
            end
            table.clear(under)
            log("Dolores under the stairs: given back, " .. n)
        end
    end
    -- Every frame. Key Lento has just become the home: what the title changes at the house for that waits while the player is there
    -- (a bedroom half built). For 3 s it is let through, as in House.first.
    function Tank.watch()
        Tank.mark()
        local new = Tower.lento
        if new == nil then
            return
        end
        if clock - new.at > 3 or new.save ~= generation or saved.home ~= "keylento" or not settings.enabled or new.told and not near.keylento then
            Tower.lento = nil
        elseif near.keylento and not vise.story.is_mission_active() then -- just rebuilt: within a second
            if not new.told then
                new.told = true
                log("Key Lento: chosen while there, the title's waiting changes are let through for 3 s")
            end
            call(N.places_now, "->")
        end
    end

    -- Once a second: at = whether the house stands by our doing and the player is near it.
    function Tank.second(at: boolean)
        Tank.under(at)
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
        local may = far < 2.2 and math.abs(z - 7) < 1.5 and tank.there() and saved.fed ~= today() and not asking and not List.off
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
-- How many seconds our dark may last longer, so that the house at Key Lento is whole when it is first seen: 4 seconds in all without the
-- loading picture, 4 + this while the picture waits with it. 0: no longer at all.
local HOUSE_HOLD = 4.0
-- Whether something ordered for the house at Key Lento is not there yet. The title says "still to come" only from the moment it has
-- taken an order, until its parts are in; of one that is merely listed it says nothing. So it is also asked what the place is now.
local function lento_waits(): boolean
    for _, part in LENTO do
        if call(N.place_is, "u32->u32", part[1]) ~= part[2] or call(N.place_waits, "u32->b", part[1]) == true then
            return true
        end
    end
    return false
end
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
        elseif not now and (near[key] or (key == "keylento" and (saved.marks.standing or lento_ours))) then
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
    Tower.keep_shut(math.sqrt((x - LOOKS.tower.x) ^ 2 + (y - LOOKS.tower.y) ^ 2) < NEAR)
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

-- The script is taken out while the game runs: what was ordered near a home goes back now, as by walking away. Only the
-- furniture at Bayside stays until the next load: the title puts things in only once others are gone, a moment later.
local function leave_looks()
    for key, look in LOOKS do
        if near[key] or (key == "keylento" and (saved.marks.standing or lento_ours)) then
            log(key .. ": left to the story")
            look.go()
        end
        near[key] = false
    end
    Tank.under(false)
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

-- A savegame has the story's homes. The game picks the place to wake up while it is still dark, so they are changed to
-- the picked one before that; again and again, as the game may still be reading its own list. Nothing new is noted.
local function homes_first()
    if not (settings.enabled and saved.on and in_order()) or vise.story.is_mission_active() then
        return
    end
    for _, home in HOMES do
        local want = nil
        if saved.homes[home.key] then
            want = true
        elseif saved.closed[home.key] and hands_back and (not settings.all or Tower.shut(home) or home.key == "keylento" and not saved.rebuilt) then
            want = false
        end
        if want ~= nil and estate_on(home.estate) ~= want then
            estate_set(home.estate, want)
            log(string.format("home %s %s in the dark: on %s", home.key, if want then "opened" else "closed", tostring(estate_on(home.estate))))
        end
    end
end

-- Without the library a home of ours is closed for as long as the game has a save to write: it is copied as the story
-- has it. Read from the length of the game's list of saves, where that is; looked at first, as with the deeds.
local Handing = {}
do
    -- mov eax, [rip + 0x5CD23D1]: the length, in the function that puts a save on the list. Where the length lies is
    -- taken from there: that far behind the end of these six bytes.
    local CODE, STARTS, MOST = 0x1BFA991, "\x8B\x05\xD1\x23\xCD\x05", 24
    local LENGTH = CODE + #STARTS + 0x5CD23D1
    local there: boolean? = nil
    local since, over = 0, false
    local function waiting(): boolean
        if there == nil then
            local code = Game.read(CODE, #STARTS)
            there = code ~= nil and buffer.readstring(code, 0, #STARTS) == STARTS
            log("saves without the library: " .. (if there then "the game's list is watched" else "the game's list is not where it was, a home opened here stays open in the savegame"))
        end
        local length = if there then Game.read(LENGTH, 4) else nil
        local n = if length ~= nil then buffer.readu32(length, 0) else 0
        return n > 0 and n <= MOST
    end
    function Handing.back()
        for id in table.clone(lent) do
            estate_set(id, true)
        end
        if since > 0 then
            log(string.format("saves without the library: open again after %.2f s", since))
        end
        since = 0
    end
    -- Every frame.
    function Handing.watch(step: number)
        if not (alone() and settings.enabled and saved.on and in_order() and next(saved.homes) ~= nil) or not waiting() then
            over = false
            return if next(lent) ~= nil then Handing.back() else nil
        end
        if over then
            return
        end
        if next(lent) == nil then
            since = 0
            for _, home in HOMES do
                if saved.homes[home.key] and estate_on(home.estate) then
                    estate_set(home.estate, false)
                    lent[home.estate] = true
                end
            end
            log("saves without the library: a save waits, the homes are as the story has them")
        end
        since += step
        if since > 30 then -- no save takes this long
            over = true
            Handing.back()
        end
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
            call("CAMERA::_REVOKE_SCREEN_FADE_OUT", "u32,i32,i32->", FADE, 800, 0)
            dark = false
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

    -- At the least, should the rest of Bed.stop fail: the picture and the title's camera.
    function Bed.light()
        light()
        look_away()
    end
    -- A load, a switch or anything else that ends it: nothing of it stays.
    function Bed.stop()
        drop()
        look_away()
        if stage == "choosing" and asking then -- the list of the bed, no other question
            close_list()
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
            if not asking and not List.off and spent > 1 and free(ped) then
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
            if asking or List.off or not free(ped) then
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
    function Parking.second(home: string?, x: number, y: number, z: number)
        now += 1
        if home ~= nil and PLACES[home] ~= nil and not recall(home) then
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
        if home == nil or PLACES[home] == nil then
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
    Partner.PARKED = { 4000.0, 4000.0, 2500.0 } -- where the title keeps the one who is not played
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

    Partner.person, Partner.body = person, body
    -- Whether that is where the title keeps the one who is not played, however far they may have fallen there.
    function Partner.away(x: number, y: number): boolean
        return (x - Partner.PARKED[1]) ^ 2 + (y - Partner.PARKED[2]) ^ 2 < 2500
    end
    -- How strongly the title holds them: the lower, the stronger. 0xFE: nobody has them. Nil: not known.
    function Partner.holder(who: number): number?
        local one = person(who)
        local thread, strength = buffer.create(16), buffer.create(16)
        if one == nil or not pcall(vise.native.call, "PERSCHAR::_GET_OWNING_THREAD_OF_PERSCHAR", "h,buf,buf->", one, thread, strength) then
            return nil
        end
        return if buffer.readu32(thread, 0) == 0 then 0xFE else buffer.readu8(strength, 0)
    end
    -- Whether the title has him at home, and not out with her or in a mission: how strongly he is held tells.
    local function at_home_by_title(who: number): boolean
        return Partner.holder(who) == HOLD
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
                or call("PERSCHAR::_CAN_PERSCHAR_OWNERSHIP_BE_CLAIMED", "h,i32->b", one, HOLD) ~= true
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

-- ---------------------------------------------------------------- "True Canon Endings"
-- Free play as the player's own story left it. The game keeps no word of how it ended, so the player says it, behind a
-- warning. Off unless switched on. Everything here lasts only while the mod runs, except three notes in the savegame:
-- fate (a letter), washome (the home before it: its key, "none", or "kept": the player has chosen for themselves) and
-- barhome (see Tower).
-- SPOILERS from here on. Texts that name anybody or anything are in FATES, and are shown after the warning only.
-- The character wheel doesn't open while somebody is gone: all it has is about them (switching, MEET UP, CHECK IN).
local want_fate = false -- Fate itself stands further up: the first question needs it
do
    type Way = { label: string, left: string?, home: string? }
    local ORDER = { "a", "b", "c", "d" }
    local FATES: { [string]: Way } = {
        a = { label = "Both of them made it" },
        b = { label = "Only Lucia made it", left = "lucia", home = "motel" },
        c = { label = "They parted, and Jason got away", left = "jason", home = "keylento" },
        d = { label = "Another way" },
    }
    -- The tower goes with it, whichever way is set and also with none set (Tower.barred decides). Map pieces, seen in the
    -- game on 31 December; the shapes for far away follow by themselves. The names are from OpenVI-CE.
    local WHOLE = { -- on, as the title has it
        "bk_04_ext_pent_intact_balc_a", "bk_04_ext_pent_intact_balc_b", "bk_04_ext_pent_intact_balc_c", "bk_04_ext_pent_intact_balc_d",
        "bk_04_ext_pent_intact_helicrash", "bk_04_ext_sky_intact",
    }
    local DESTROYED = { -- off
        "bk_04_ext_pent_des_balc_a", "bk_04_ext_pent_des_balc_b", "bk_04_ext_pent_des_balc_c", "bk_04_ext_pent_des_balc_d",
        "bk_04_ext_pent_des_helicrash", "bk_04_ext_sky_wrecked", "bk_04_ext_sky_fallenrubble_destroyed", "bk_04_craneend",
    }
    local WHEEL, SWITCH = 0xF72F6DE8, 0x970EED9E -- INPUT_SHOW_SWITCH_CHARACTER, INPUT_SWITCH_CHARACTER

    local function chosen(): Way?
        return if canon_now() and saved.fate then FATES[saved.fate] else nil
    end
    -- Whether it counts now: free play, and nobody is just being switched to.
    local function counts(way: Way?): boolean
        return way ~= nil and way.left ~= nil and in_order() and not vise.story.is_mission_active()
            and call("STREAMING::IS_PLAYER_SWITCH_IN_PROGRESS", "->b") ~= true
    end
    -- Who is left, while the player is them. Is it the other one, all rests until the player has switched.
    function Fate.left(): string
        local way = chosen()
        Fate.now = if counts(way) and played() == (if (way :: Way).left == "lucia" then LUCIA else JASON) then (way :: Way).left :: string else ""
        return Fate.now
    end
    -- Every frame: the button of the wheel is off, so it does not open.
    function Fate.wheel()
        if Fate.now ~= "" then
            call("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, WHEEL, false)
            call("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, SWITCH, false)
        end
    end

    -- ---- The other one is still here when it begins to count: switched on with both together, a load, the end of a mission.
    -- They go, up to five times (MOST), to where the title keeps whoever is not played: taken over as a mission takes them, put there, let go of.
    -- Held by nobody and far from the player, the title puts them away itself, hidden and held up there, and brings them back
    -- itself; next to the player it lets them stand, and its own way to send people off (_FLAG_PERSCHAR_FOR_DESPAWN) leaves out
    -- the player's partner. So they are only put far away here. Nothing is hidden or frozen: that would have to be undone.
    -- Whoever goes about with the player is split from them first, by the title's own companion script: it ends the company
    -- altogether (group, tasks, map dot, its claim, "together") as soon as somebody asks for them at 0 or 1. Anything weaker
    -- it takes for a short while only: it keeps them in the group and fetches them back.
    -- Not in the player's sight, but at the latest when the player is over 30 m away (FAR), gets in or out of a car or a house,
    -- or the screen is black.
    local TAKE, SPLIT, STORY = 9, 1, 0xA -- how strongly we ask; SPLIT: of a companion; whoever holds them more strongly than STORY is a mission and keeps them
    local FAR, NEAR, UNSEEN_FOR, HELD, PAUSE, MOST = 30, 400, 2, 5, 10, 5 -- metres; seconds; how often until they are left to the title
    type Apart = { who: number, load: number, times: number, last: number, unseen: number, due: boolean, car: boolean?, house: number?, thread: number?, how: number, split: boolean, left: boolean }
    local apart: Apart? = nil
    local function park(ped: any)
        call("TASK::CLEAR_PED_TASKS_IMMEDIATELY", "h,b,b->", ped, false, false) -- also out of a car
        call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", ped, Partner.PARKED[1], Partner.PARKED[2], Partner.PARKED[3], false, false, false, 0.0)
    end
    local function release(a: Apart)
        local one, thread = Partner.person(a.who), a.thread
        a.thread = nil
        if one and thread and call("PERSCHAR::_DOES_THREAD_OWN_PERSCHAR", "h,u32,i32->b", one, thread, a.how) == true then
            call("PERSCHAR::_RELEASE_PERSCHAR_OWNERSHIP", "h,u32,i32,b,i32->b", one, thread, a.how, false, 0xFF)
        end
    end
    -- Only asked, never set: the title's script clears it itself when the two split up, and tells its own others.
    local function company(mine: any, ped: any): boolean
        return call("PED::_ARE_BOTH_PEDS_IN_SAME_BUDDY_GROUP", "h,h->b", mine, ped) == true or call("PLAYER::_IS_SWITCH_PARTNER_ACTIVE", "->b") == true
    end
    -- The only way out, whatever ends it: the claim is all that is ever ours of them.
    local function let_go()
        if apart then
            release(apart)
            apart = nil
        end
    end
    local function in_car(ped: any): boolean
        return call("PED::IS_PED_IN_ANY_VEHICLE", "h,b,b,b->b", ped, false, false, false) == true
    end
    -- Once a second. left: who is left, "" while it does not count; then all is the title's again.
    function Fate.apart(left: string)
        local who = if left == "lucia" then JASON elseif left == "jason" then LUCIA else 0
        if apart and (apart.who ~= who or apart.load ~= generation) then
            let_go()
        end
        if who == 0 then
            return
        end
        local a = apart
        if a == nil then
            a = { who = who, load = generation, times = 0, last = -1e9, unseen = 0, due = false, how = TAKE, split = false, left = false }
            apart = a
        end
        local a = a :: Apart
        local mine, ped = me(), Partner.body(who)
        local mx, my, mz = where(mine)
        local x, y, z = where(ped)
        if mx == nil or x == nil then
            -- No body any more: let go of, so the title can make it again. Only the player not to be seen: the usual limit.
            if a.thread and (x == nil or clock - a.last >= HELD) then
                a.split = false
                release(a)
                tell("the other one", "let go of: " .. (if x == nil then "no body any more" else "the player is not to be seen"))
            end
            return
        end
        if a.thread then -- taken a second ago
            local took, one = clock - a.last, Partner.person(who)
            if one == nil or call("PERSCHAR::_DOES_THREAD_OWN_PERSCHAR", "h,u32,i32->b", one, a.thread, a.how) ~= true then
                a.thread, a.split = nil, false -- somebody else has them now: hands off
                return tell("the other one", "taken from us by somebody else")
            end
            if a.split then -- not moved before the title has split them: a companion is only fetched back
                if not company(mine, ped) then
                    a.split = false
                    park(ped)
                    tell("the other one", string.format("split up by the title after %.0f s", took))
                elseif took >= HELD then
                    a.split = false
                    release(a)
                    tell("the other one", string.format("let go of after %.0f s, still a companion, not moved", took))
                end
                return
            end
            park(ped) -- the title may have moved whoever is taken, so once more
            release(a)
            return tell("the other one", string.format("let go of after %.0f s", took))
        end
        local up = Partner.away(x, y)
        if up and a.times > 0 and z < Partner.PARKED[3] - 50 then
            park(ped) -- the title has not taken hold of them yet
            tell("the other one", "falls: put back up")
        end
        local car, house = in_car(mine), call("INTERIOR::GET_INTERIOR_FROM_ENTITY", "h->i32", mine) or 0
        local moved = a.car ~= nil and (a.car ~= car or a.house ~= house)
        a.car, a.house = car, house
        local d = math.sqrt((mx - x) ^ 2 + (my - y) ^ 2 + (mz - z) ^ 2)
        -- Where they are counts, not whether they can be seen: one who is here and hidden can be shown at any moment.
        if up or d > NEAR or call("ENTITY::IS_ENTITY_DEAD", "h,b->b", ped, false) == true then
            a.unseen, a.due = 0, false
            return
        end
        a.due = a.due or moved
        local seen = call("ENTITY::IS_ENTITY_VISIBLE", "h->b", ped) == true and call("CAMERA::IS_SPHERE_VISIBLE", "v3,f32->b", x, y, z, 1.5) == true
        a.unseen = if seen then 0 else a.unseen + 1
        if a.left or clock - a.last < PAUSE or (car and in_car(ped) and d < 5) or call("ANIMSCENE::_IS_CUTSCENE_PLAYING", "->b") == true then
            return
        end
        local holder = Partner.holder(who)
        if holder == nil or holder < STORY then
            return tell("the other one", string.format("a mission's or not known (%s), left alone", tostring(holder)))
        end
        local why = if call("CAMERA::IS_SCREEN_FADED_OUT", "->b") == true then "the screen is black"
            elseif a.due then "a car or a house"
            elseif d > FAR then "far enough"
            elseif a.unseen >= UNSEEN_FOR then "out of sight"
            else nil
        if why == nil then
            return tell("the other one", string.format("is here, held 0x%X", holder))
        end
        if a.times >= MOST then
            a.left = true
            return tell("the other one", string.format("comes back each time, held 0x%X: left to the title", holder))
        end
        local split = company(mine, ped)
        if split or holder ~= 0xFE then
            local one, thread, how = Partner.person(who), call("SCRIPT::GET_ID_OF_THIS_THREAD", "->u32"), if split then SPLIT else TAKE
            if one == nil or type(thread) ~= "number" or thread == 0
                or call("PERSCHAR::_CAN_PERSCHAR_OWNERSHIP_BE_CLAIMED", "h,i32->b", one, how) ~= true
                or call("PERSCHAR::_TRY_TO_CLAIM_PERSCHAR_OWNERSHIP", "h,u32,i32->b", one, thread, how) ~= true then
                return tell("the other one", string.format("not to be had, held 0x%X", holder))
            end
            a.thread, a.how, a.split = thread, how, split
        end
        a.times, a.last, a.unseen, a.due = a.times + 1, clock, 0, false
        if not split then
            park(ped)
        end
        tell("the other one", string.format("goes (time %d): %s, %.0f m away, held 0x%X%s", a.times, why, d, holder, if split then ", a companion: to be split up first" else ""))
    end

    -- ---- The tower. Seen from over a mile, so it is held everywhere. Changed only while the player is away from it: on a
    -- balcony one ends up inside a slab, and what has come down lies as far as the water. But the title's own missions
    -- change the same pieces: for them it is put back at once, wherever the player is, and then left alone.
    local AWAY, LOOK, CALM, TRIES = 250, 3, 5, 5 -- metres; seconds between two looks; seconds after a mission; how often a piece is asked for
    local look: boolean? = nil -- true: ours is on; false: it is being put back; nil: the title's, not touched
    local since, calm, asked = 0, 0, 0
    local checked = false -- whether the one before this script left our look on
    local settled, counted = -1, -1 -- the savegame whose start is over: its picture was seen; and the one asked is counted in
    local function change(names: { string }, on: boolean, all: boolean?, only_count: boolean?): number
        local n = 0
        for _, name in names do
            local id = vise.mm3_64(name)
            if all or call("STREAMING::IS_IPL_ACTIVE_HASH", "u64->b", id) == not on then
                if not only_count then
                    call(if on then "STREAMING::REQUEST_IPL_HASH" else "STREAMING::REMOVE_IPL_HASH", "u64->", id)
                end
                n += 1
            end
        end
        return n
    end
    local function to(new: boolean, why: string)
        look, since, asked = new, 0, 1
        pcall(vise.storage.set, "tower_ours", new) -- the pieces count for more than the note
        -- Put back: all of them, also one that was asked for a moment ago and is not there yet.
        local n = change(if new then WHOLE else DESTROYED, false, not new) + change(if new then DESTROYED else WHOLE, true, not new)
        log(string.format("tower: %s, %d pieces, %s", if new then "our look" else "the title's look", n, why))
    end
    -- At once, and not looked at again: whoever comes now may change them too.
    function Tower.back()
        if look ~= nil then
            to(false, "at once")
            look = nil
        end
    end
    local function far(x: number, y: number): boolean
        return (x - Tower.x) ^ 2 + (y - Tower.y) ^ 2 > AWAY ^ 2
    end
    -- Every frame, but nothing is asked while the option is off and nothing of ours is there.
    function Tower.watch(step: number)
        local want = Tower.barred(Tower.home)
        if not checked and known and saved.on and call(N.faded_in, "->b") == true then
            -- Loaded anew while the game runs, this script finds what the one before it left near the player: asked once.
            checked = true
            -- Only if it said so: the title may have pieces of its own there.
            if not want and vise.storage.get("tower_ours") == true and not vise.story.is_mission_active() and change(DESTROYED, false, nil, true) > 0 then
                look = true
            end
        end
        if look == nil and not want then
            calm = 0
            return
        end
        local flow = vise.story.flow_status()
        if vise.story.is_mission_active() == true or flow == "queued" or flow == "running" or not (saved.back == nil or saved.back == "stay" or saved.back == "done") then
            calm = 0
            return Tower.back()
        end
        calm += step
        since += step
        -- All is as wanted, in a savegame whose start is over: nothing is done before the next look, so nothing is asked.
        if known and settled == generation and counted == generation and want == (look == true) and since < LOOK then
            return
        end
        if not known or call("STREAMING::IS_PLAYER_SWITCH_IN_PROGRESS", "->b") == true then
            return
        end
        local x, y = where(me())
        if x == nil then
            return
        end
        local shown = call(N.faded_in, "->b") == true
        if shown then
            settled = generation
        end
        if counted ~= generation then
            counted, asked, since = generation, 0, LOOK -- looked at right away
        end
        local loading = settled ~= generation
        local away = far(x, y)
        if loading and want then
            -- Still in the dark. They may stand where the game before had them, so the place it was saved at counts as well.
            away = away and saved.home ~= Tower.home.key and saved.atx ~= nil and saved.aty ~= nil and far(saved.atx - NO_MINUS, saved.aty - NO_MINUS)
            if look and not away then
                return Tower.back()
            end
        end
        if want ~= (look == true) and not (look == false and not want) then
            if want and away and (loading or calm >= CALM) then
                to(true, if loading then "while loading" else "the player is away")
            elseif not want and (away or loading) then
                to(false, if loading then "another savegame" else "the player is away")
            end
        elseif since >= LOOK and (away or loading) then
            since = 0
            local n = if asked < TRIES then change(if want then WHOLE else DESTROYED, false) + change(if want then DESTROYED else WHOLE, true) else 0
            if n > 0 then
                asked += 1
                log(string.format("tower: %d pieces asked for again%s", n, if asked == TRIES then ", the last time" else ""))
            elseif not want then
                look = nil -- all is the title's again
            end
        end
    end
    -- The script goes. Loaded anew, with the option still on, the next one finds it as it should be.
    function Tower.stop(gone: boolean)
        if gone or not Tower.barred(Tower.home) then
            Tower.back()
        end
    end

    local function home_of(key: string?): Home?
        for _, home in HOMES do
            if home.key == key then
                return home
            end
        end
        return nil
    end
    -- The home before is noted again as the one picked, if the player has not chosen another meanwhile. Nil: nothing to do.
    local function before(): string?
        local was, way = saved.washome, if saved.fate then FATES[saved.fate] else nil
        saved.washome = nil
        return if was ~= nil and was ~= "kept" and way and saved.home == way.home then was else nil
    end
    local function go_back(quiet: boolean?)
        if saved.washome == nil then
            return
        end
        local was = before()
        local home = home_of(was)
        if home and was ~= saved.home and Tower.barred(home) then
            saved.barhome = saved.home
        elseif was ~= nil and was ~= saved.home then
            if home and not to_be_paid(home) then
                move_in(home)
                if not quiet and (saved.barhome ~= was or canon_now()) then -- else the Penthouse is, a moment later
                    Hint.say("EPILOGUE VI", home.label .. " is your home again.", 8)
                end
            else
                move_out()
                saved.home = nil
            end
            log("ending: the home before, " .. tostring(saved.home))
        end
        remember()
    end
    -- The epilogue is switched off, and all homes are given back anyway.
    function Fate.rest()
        local was = before()
        if was ~= nil then
            saved.home = if home_of(was) then was else nil
        end
    end
    local function move(home: Home, free: boolean)
        if saved.home == home.key then
            saved.washome = home.key
            remember()
        elseif to_be_paid(home) and not settings.free then
            if not free then
                return
            end
            question("Rebuild " .. home.label .. " for $75,000 from your bank account?", {
                { label = "Not now" },
                { label = "Rebuild it", act = function()
                    local was = saved.home or "none"
                    saved.washome = if move_in(home) then was else "kept"
                    remember()
                end },
            }, function()
                saved.washome = "kept" -- not asked again until it is switched on anew
                remember()
            end)
        else
            local was = saved.home or "none"
            move_in(home) -- nothing to pay here, so it can't fail
            saved.washome = was
            remember()
            Hint.say("EPILOGUE VI", home.label .. " is your home now." .. Tower.told(), 8)
        end
    end

    local function choose(letter: string)
        go_back(true)
        saved.fate = letter
        remember()
        log("ending: set to " .. letter)
        Fate.news = if FATES[letter].left then generation else -1
        Fate.switch_on()
    end
    local function shut() -- a page that did not open: the answer that led to it is not lost
        Fate.again = generation
    end
    -- A home picked by hand counts more than the ending's, also in the second before that one is set.
    function Fate.kept()
        local way = chosen()
        if saved.washome or (way and way.home) then
            saved.washome = "kept"
        end
    end
    function Fate.ask()
        question("SPOILERS. The next page is about how the story ends. Go on only if you have finished it. Your choice can change who you can play and where you live.", {
            { label = "Back" },
            { label = "I have finished the story", act = function()
                local answers: { Answer } = { { label = "Not now" } }
                for _, letter in ORDER do
                    local way = FATES[letter]
                    local home = home_of(way.home)
                    -- "starts at": the player may pick another home afterwards, and it stays.
                    table.insert(answers, { label = way.label .. (if home then " (starts at " .. home.label .. ")" else ""), act = function() choose(letter) end })
                end
                question("How did your story end?", answers, function() end, nil, nil, shut)
            end },
        }, function() end, nil, nil, shut)
    end
    -- Whether the ending sees to the home: nobody is asked for one that would be changed a moment later.
    function Fate.houses(): boolean
        local way = chosen()
        return way ~= nil and way.home ~= nil and saved.washome ~= "kept"
    end
    -- Once after an ending is set that leaves one of them: as soon as it counts, so after the switch to them.
    local function tell_news(way: Way?)
        if Fate.news ~= generation or way == nil or way.left == nil or saved.washome == nil or asking or Fate.left() == "" then
            return
        end
        Fate.news = -1
        local her, home = way.left == "lucia", home_of(way.home)
        local text = "Only " .. (if her then "Lucia" else "Jason") .. " can be played now. The character wheel stays closed while True Canon Endings is on."
        if home and saved.home == home.key and saved.washome ~= "kept" then
            text ..= " " .. home.label .. " is " .. (if her then "her" else "his") .. " home at first; you can pick another one in the mod menu."
        end
        Hint.say("EPILOGUE VI", text, 14, function() return chosen() == way and Fate.left() ~= "" end)
    end

    -- ---- Tomas at Key Lento is a script of its own, epilogue_vi_tomas.luau; whether he is there is said here, once a second.
    -- With True Canon Endings only where both are there. Key Lento itself, the crib and the moment are looked at over there.
    function Fate.tomas_may(): boolean
        local way = chosen()
        return settings.enabled and saved.on and in_order() and (way == nil or way.left == nil)
    end
    function Fate.tomas_here(): boolean -- his script answers each second
        return clock - Fate.tomas_at < 5
    end
    function Fate.tell_tomas(leaving: boolean?)
        vise.events.emit("epilogue_vi:tomas", { on = not leaving and settings.tomas and Fate.tomas_may(), feeding = settings.feeding, leaving = leaving == true })
        if Fate.tomas_look and clock >= Fate.tomas_look and not leaving then -- switched on, from whichever menu
            Fate.tomas_look = nil
            if settings.tomas and not Fate.tomas_here() then
                Hint.say("EPILOGUE VI", "Tomas comes with the full download (the ZIP), not with the single script file. Put its epilogue_vi_tomas.luau beside epilogue_vi.luau.", 10)
            end
        end
    end
    -- Once in a savegame, when Key Lento has become the home (move_in notes it); behind the word about the new home.
    local function ask_tomas(free: boolean)
        if saved.tomas ~= "due" or saved.home ~= "keylento" then
            return
        end
        local function settled()
            saved.tomas = "asked"
            remember()
        end
        if settings.tomas then
            settled()
        elseif Fate.tomas_here() and free and not asking and Fate.tomas_may() and clock >= Hint.free_at and #Hint.waiting == 0 then
            question("Tomas can be at home at Key Lento. This is experimental: only Lucia can pick him up, and glitchy animations are to be expected for now. Should he be there?", {
                { label = "Not now" },
                { label = "Yes, Tomas is home", act = function()
                    settled()
                    Fate.tomas_on()
                end },
            }, settled)
        end
    end

    local told_of, told_when = -1, -1e9
    local wheel_told, wheel_in = 0, -1 -- how often the word about the wheel came, and in which savegame loaded
    -- Once a second, in free play, while the epilogue is switched on. over: the story is; may: whether a question may be asked.
    function Fate.second(over: boolean, may: () -> boolean)
        if want_fate and not asking then
            want_fate = false
            if saved.on and over and saved.back ~= "done" then
                Fate.again = -1 -- this is that question: not once more behind it
                Fate.ask()
            else
                Hint.say("EPILOGUE VI", "This can be set once your story is over.", 8)
            end
        end
        if not saved.on then
            return
        end
        if Fate.again == generation and may() and not asking then
            Fate.again = -1
            if over and saved.back ~= "done" then
                Fate.ask()
            end
        end
        local way = chosen()
        if way == nil or way.home == nil then
            go_back()
        elseif saved.washome == nil and not asking then
            move(home_of(way.home) :: Home, may())
        end
        -- The Penthouse: the motel at once for whoever lives there or has no home, then the question, once; and back when it is open again.
        local tower = Tower.home
        if not Tower.barred(tower) then
            Tower.asked, Tower.tell = -1, nil
            if saved.barhome then
                Tower.again()
            end
        elseif saved.home == nil or saved.home == tower.key then
            Tower.stand(home_of("motel") :: Home)
        elseif saved.marks.barstand and Tower.asked ~= generation and may() and not asking and not Fate.houses() and clock >= Hint.free_at and #Hint.waiting == 0 then
            ask_home() -- once the word about it has been read
        elseif Tower.tell and clock >= Tower.tell and not asking then
            Tower.tell = nil
            Hint.say("EPILOGUE VI", TOWER_SHUT, 8, function() return Tower.barred(tower) end)
        end
        if canon_now() and over and saved.fate == nil and told_of ~= generation and may() and not asking then
            told_of = generation
            Hint.say("EPILOGUE VI", "Set your ending in the mod menu.", 10, function() return canon_now() and saved.fate == nil end)
        end
        tell_news(way)
        ask_tomas(may())
        if wheel_in ~= generation then
            wheel_told, wheel_in = 0, generation
        end
        if way and wheel_told < 3 and Fate.left() == "" and clock - told_when >= 120 and counts(way) then -- the title's own wheel is open for this
            told_when = clock
            wheel_told += 1
            if wheel_told == 3 then -- the wheel may be out of reach, by another mod for one: not without end
                log("the word about the character wheel came three times, no more until the next load")
            end
            Hint.say("EPILOGUE VI", "Switch to " .. (if way.left == "lucia" then "Lucia" else "Jason") .. " with the character wheel." .. (if wheel_told == 3 then Fate.WHEEL_LAST else ""), 10, function() return chosen() == way and Fate.left() == "" and counts(way) end)
        end
    end
end

-- What was opened stays open, also after a load.
local told_all = true -- what "all safehouses" did is said once, when it is switched on
local function keep_homes()
    if settings.all then
        open_all()
        if not told_all then
            local all = "All safehouses are open and on the map."
            if not (saved.rebuilt or lento_by_other()) then
                all = "All safehouses but Key Lento are open and on the map. Key Lento joins them once it is rebuilt: pick it as your home, or switch on the free rebuild."
            end
            Hint.say("EPILOGUE VI", if Tower.shut(Tower.home) then all .. " " .. TOWER_SHUT else all, 10)
        end
    elseif saved.home == nil then
        close_others(nil)
    end
    told_all = true
    if alone() and next(saved.closed) ~= nil then -- from a version before this rule, or the library is gone
        for _, home in HOMES do
            if saved.closed[home.key] then
                estate_set(home.estate, true)
                log("home " .. home.key .. " is the story's own: open, and off the map")
            end
        end
        saved.closed = {}
        remember()
    end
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
local function homes_changed(): boolean -- also in savegames where a home was picked before the epilogue ran (up to 0.5.3)
    return next(saved.homes) ~= nil or next(saved.closed) ~= nil
end
local function rest(why: string, last: boolean?)
    local ran = saved.on or next(saved.held) ~= nil
    if not ran and not homes_changed() then
        return
    end
    for _, step in STEPS do
        give_back(step)
    end
    Fate.rest()
    move_out()
    Tower.unshut()
    for home in LIFTS do
        lift(home, false)
    end
    saved.on = false
    remember()
    if ran then
        save_soon = 4
        if last then
            Hint.last("EPILOGUE VI", why, 8)
        else
            Hint.say("EPILOGUE VI", why, 8)
        end
    end
end

-- Once a second while the switch is off.
local function switched_off()
    if asking and asking_ahead ~= generation then -- its answer would still be acted on
        close_list()
        asking = false
    end
    want_home, want_ask, want_back, want_start = nil, false, false, nil
    if Fate.row then
        Fate.row = nil
        Hint.say("EPILOGUE VI", "This is set when the mod is activated on your save.", 8)
    end
    if want_fate then
        want_fate = false
        Hint.say("EPILOGUE VI", "This can be set while the epilogue is switched on.", 8)
    end
    if saved.back == "wanted" and money_back() then -- not gone yet: it is not left for a later day
        saved.back = "stay"
        remember()
    end
    local was_back = saved.on and saved.back == "done"
    rest(if was_back then Fate.OFF_BACK else Fate.OFF)
    if was_back then
        ahead_later = generation
    end
    if ahead_later == generation and not asking and clock >= ask_after and walked() then -- as every question: not in the scene after a jump
        asking_ahead = generation
        question("Your story went back to the days after VCIA Takedown. Where should it stand without the epilogue?", {
            { label = "Here: I play the last missions again" },
            { label = "At the ending, as before", act = function()
                ahead_later, asking_ahead, saved.back, tries, blocked = nil, nil, "ahead", 0, 0
                remember()
            end },
        }, function() ahead_later, asking_ahead = nil, nil end)
    end
    return looks()
end

-- Somebody pressed "start by hand" in the menu.
local function start_wished()
    local how = want_start
    want_start = nil
    local last = STEPS[2]
    if saved.over then
        Hint.say("EPILOGUE VI", "The epilogue runs already.", 6)
    elseif not (tag(ABE_DONE) or ended() or call(N.offered, "u64,u64->b", last.lo, last.hi) == true) then
        Hint.say("EPILOGUE VI", "This savegame has not reached the finale yet. For free play before it, use Start after VCIA Takedown.", 10)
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
        -- Switched on again: the home picked before, which switching off closed. Key Lento is not paid twice, and never
        -- unasked: where another mod had it standing and has it no more, a home is asked for anew.
        for _, home in HOMES do
            if again and saved.home == home.key and (to_be_paid(home) and not settings.free or not move_in(home)) then
                saved.home, saved.asked = nil, false -- asked anew
                remember()
                break
            end
        end
        Hint.say("EPILOGUE VI", "The story rests. The last main missions are off the map; the mod menu brings them back.", 10)
    end
    return new
end

local function second()
    if not recall() then
        List.withdraw("the savegame's notes can't be read")
        return tell("waiting for", "the savegame's notes")
    end
    if call(N.faded_in, "->b") ~= true then
        List.withdraw("the dark")
        return tell("waiting for", "the picture")
    end
    if asking and call("ENTITY::IS_ENTITY_DEAD", "h,b->b", me(), false) == true then
        List.withdraw("death")
    end
    if vise.story.is_mission_active() then
        List.withdraw("a mission")
        if want_start or want_fate or Fate.row then
            want_start, want_fate, Fate.row = nil, false, nil
            Hint.say("EPILOGUE VI", "Not during a mission. Try again once you are free to roam.", 8)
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
            close_list()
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
    local function may(): boolean -- looked at each time: a list may have failed to open just now
        return free and clock >= ask_after
    end
    if over and saved.back == nil and not asking and may() then
        ask_back(library)
    end
    if want_back and over and not asking and saved.back ~= "done" then
        saved.back = "wanted"
    end
    want_back = false
    if saved.back == "wanted" then
        return set_out(WAYS.back)
    end
    -- Only the early start held the story, and it is off again.
    if not (settings.early or over or saved.back == "done") and (saved.on or next(saved.held) ~= nil or homes_changed()) then
        if asking then
            close_list()
            asking = false
        end
        rest("The story goes on: its missions are back on the map.")
        return looks()
    end
    local new = hold_story(over)
    Fate.pressed(over)
    if saved.back == "wanted" then
        return
    end
    if saved.on and not saved.asked and not asking and may() and not new and not Fate.houses() and Fate.again ~= generation then
        ask_home()
    end
    if want_home and saved.on then
        local home: Home = want_home
        local function take()
            Fate.kept()
            pick_home(home)
        end
        if Tower.barred(home) then
            Hint.say("EPILOGUE VI", TOWER_SHUT, 8, function() return Tower.barred(home) end)
        elseif not to_be_paid(home) or settings.free then
            take()
        elseif not asking then -- as from the menu: nothing is paid without a question
            ask_rebuild(take, function() end)
        end
    end
    want_home = nil
    if want_ask and not saved.on then
        Hint.say("EPILOGUE VI", "This is set when the mod is activated on your save.", 8)
    elseif want_ask and not asking then
        ask_home()
    end
    want_ask = false
    -- Just switched on, by whichever menu: some of it waits for the player to be away or out of a house. Once.
    if Fate.said == false and canon_now() then
        Fate.said = true
        Hint.say("EPILOGUE VI", "True Canon Endings is on. Some of it takes a moment.", 8, canon_now)
    end
    Fate.second(over, may)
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
        if what == "canon" and on then
            Fate.said = false
        end
        if what == "tomas" and on then
            Fate.tomas_look = clock + 3 -- time for his script to answer
        end
        if what == "enabled" then
            tell_saves() -- at once: the library keeps the switch for the next start of the game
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
        Hint.say("EPILOGUE VI", "On PengVIn, switch Partner at home off on the mod's own settings page as well.", 8)
    end
end)
page:add_toggle("extended", "Extended Home Life", "On: at Key Lento, the motel and Bayside your partner has the game's own routine, with Head out and more, whichever of the two you play. Needs the mod's library. Off: the script's simpler version.", settings.extended, function(on)
    set("extended", on)
    if own_page then
        Hint.say("EPILOGUE VI", "On PengVIn, switch Extended Home Life on or off on the mod's own settings page as well.", 8)
    elseif on and not by_title then
        Hint.say("EPILOGUE VI", "Extended Home Life needs the mod's library, and it isn't there. Your partner has the simpler version.", 8)
    end
end)
page:add_toggle("cars", "Cars at home", "On: a car you leave at your home stands there again after loading. Off: the game does as it likes with them.", settings.cars, function(on)
    set("cars", on)
end)
page:add_toggle("tomas", "Tomas at Key Lento (experimental)", "Experimental: only at Key Lento and only with Lucia, who can pick him up. Expect glitchy animations until further patches. Off: he isn't there.", settings.tomas, function(on)
    set("tomas", on)
end)
page:add_toggle("feeding", "Feeding", "For Tomas at Key Lento. On: with him in her arms, Lucia can give him the bottle. Off: she only holds him.", settings.feeding, function(on)
    set("feeding", on)
end)
function Fate.tomas_on()
    set("tomas", true)
end
function Fate.switch_on()
    set("canon", true)
end
page:add_toggle("canon", "True Canon Endings", "Free play follows the way your own story ended. For finished stories only. The Penthouse stays closed and damaged while this is on. Off: nothing changes.", settings.canon, function(on)
    set("canon", on)
end)
page:add_action("ending", "Set your ending", "For True Canon Endings. Opens a spoiler warning first.", function()
    want_fate = true
end)
page:add_action("start", "Start the epilogue now", "Only if your story has ended and the epilogue did not start by itself.", function()
    set("enabled", true)
    want_start = "ask"
end)
page:add_action("home", "Choose your home", "Pick the home you live in.", function()
    want_ask = true
end)
-- The same without the list, one row each. New rows go to the end: the others keep their places.
for _, home in HOMES do
    local more = if home.key == "keylento" then " Costs $75,000 if it is not rebuilt yet, unless the free rebuild is on." elseif home.key == "tower" then " Closed while True Canon Endings is on." else ""
    page:add_action("home_" .. home.key, "Home: " .. home.label, "Move in here, without the list." .. more, function()
        Fate.press(home)
    end)
end
page:add_action("back", "Go back to the days after VCIA Takedown", "Experimental: save first, then press it twice. Your story goes back to that day, and your money stays yours.", function()
    Fate.press(nil)
end)
bridge:sync(true)

-- For launchers with a settings page of their own. Such a page is sent whole at every start (page =
-- true): only what was changed there since the last time counts, or it would undo this menu's.
local revision = nil
local PAGE = { enabled = true, early = false, free = false, all = false, partner = true, extended = true, cars = true, tomas = false, feeding = false, canon = false }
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
-- The library's own messages have neither a number, a home nor a switch in them: they leave the page's number alone.
local function from_outside(config): boolean
    for what in PAGE do
        if config[what] ~= nil then
            return true
        end
    end
    return config.rev ~= nil or config.home ~= nil
end
local told_no = function() end
vise.events.on("epilogue_vi:tomas_here", function()
    Fate.tomas_at = clock
end)
vise.events.on("epilogue_vi:config", function(config)
    if type(config) == "table" and type(config.house) == "boolean" then
        by_title, library = config.house, true
        bed_by_title = config.bed == true
    end
    if type(config) == "table" and config.saves == true then
        hands_back = true
    end
    if type(config) == "table" and config.woke == true then
        told_no()
    end
    if type(config) == "table" and config.page == true then
        own_page = true
    end
    if type(config) == "table" and from_outside(config) and (config.rev == nil or config.rev ~= revision) then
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
        elseif config.home == "ending" then
            want_fate = true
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
        if one.key == saved.home or (settings.all and estate_on(one.estate) and not Tower.shut(one)) then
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
    Parking.second(home, x, y, z)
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
        bayside = { x = -471, y = 1241, r = 20, low = 5, to = { -469.35, 1241.52, 8.1, -1.0 } },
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
    local going: { key: string, from: string?, spent: number, calm: number, puts: number, second: number, wait: number, away: number, seen: boolean, again: boolean, save: number, after: number }? = nil
    local dark, dark_for, held = false, 0, false
    local MOST = 40 -- so often are they put home, some 10 s; 19 was the most ever seen to be needed
    Arrive.GIVEN_UP = "Epilogue VI could not bring you home: something else keeps moving you. Use the map to get there."
    local gave_up = false -- to be said once the picture is there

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
            call("CAMERA::_REVOKE_SCREEN_FADE_OUT", "u32,i32,i32->", VEIL, 800, 0)
            dark = false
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
    -- Whether the game was saved at this home. Unknown in savegames from before 0.5.4: no.
    local function saved_at(at: any): boolean
        return saved.atx ~= nil and saved.aty ~= nil and (saved.atx - NO_MINUS - at.x) ^ 2 + (saved.aty - NO_MINUS - at.y) ^ 2 < 100 ^ 2
    end
    local noted = 0
    local function note(step: number, x: number, y: number)
        noted += step
        if noted < 2 or not saved.on then
            return
        end
        noted = 0
        if saved.atx == nil or saved.aty == nil or (saved.atx - NO_MINUS - x) ^ 2 + (saved.aty - NO_MINUS - y) ^ 2 > 25 ^ 2 then
            saved.atx, saved.aty = math.floor(x) + NO_MINUS, math.floor(y) + NO_MINUS
            remember()
        end
    end
    -- The story's home the player was sent to, if it is one and not theirs.
    local function wrong(x: number, y: number, z: number): string?
        for _, home in HOMES do
            local at = AT[home.key]
            local away = math.sqrt((x - at.x) ^ 2 + (y - at.y) ^ 2)
            if home.key ~= saved.home then
                -- Inside it, that is: the title never puts them on the street in front, but a game may be saved there.
                if away < at.r and z > at.low then
                    if saved.closed[home.key] or not estate_on(home.estate) or Tower.shut(home) then
                        return home.key -- shut: nobody wakes up there by choice
                    elseif not (hands_back or settings.all or saved.homes[home.key]) then -- the story's, left open without the library
                        return if not saved_at(at) and (saved.atx ~= nil or jumped) then home.key else nil
                    elseif settings.all and first and jumped and not saved_at(at) then
                        return home.key -- open too, but the game was saved somewhere else
                    end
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

    local lit: number? = nil -- see Arrive.watch
    local function start(ped: any, from: string?)
        looked_at, lit = generation, nil
        local x, y, z = where(ped)
        log(string.format("waking up: the title chose %s, home is %s; they stood at %.0f %.0f %.0f", from or "the story's home, and was told no", saved.home :: string, x or 0, y or 0, z or 0))
        going = { key = saved.home :: string, from = from, spent = 0, calm = 0, puts = 1, second = 0, wait = 0.25, away = 10, seen = false, again = false, save = generation, after = 0 }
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
                    -- By the notes first: the savegame has the story's homes, and may only just be read.
                    local is_open = not Tower.shut(home) and (saved.homes[home.key] or not saved.closed[home.key] and estate_on(home.estate))
                    table.insert(if is_open then open else shut, home.key)
                end
            end
        end
        vise.events.emit("epilogue_vi:wake", { shut = table.concat(shut, " "), open = table.concat(open, " ") })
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

    -- Key Lento is ordered while the title's loading picture (or our dark) is still up: once a second, after the picture, is too late for
    -- the title's first view of the house. An order from before the house was loaded waits for the title's own test, which looks at where
    -- the player and the camera are: behind the picture that is skipped, the title's own way. Never once there is something to see.
    local House = { near_for = 0, save = -1, dark = nil :: number?, seen = 0, gen = -1, done = -1 }
    function House.first(step: number, x: number, y: number): boolean -- true: ordered, and not whole yet
        if not (dark or call(N.loading, "->b") == true) or not recall() then
            return false
        end
        if House.save ~= generation then
            House.save, House.near_for = generation, 0
        end
        local look = LOOKS.keylento
        if not (settings.enabled and saved.on) or vise.story.is_mission_active() or (x - look.x) ^ 2 + (y - look.y) ^ 2 >= NEAR ^ 2 then
            House.near_for = 0
            return false
        end
        House.near_for += step
        if not near.keylento then
            -- Loading from the pause menu, they stand where the game before had them for a moment.
            if (not first and House.near_for < 0.5) or not look.wanted() then
                return false
            end
            log("keylento: it looks as it did, before the picture")
            look.come()
            near.keylento = true
        end
        if not lento_waits() then
            return false
        end
        call(N.places_now, "->")
        return true
    end
    -- Until the house is whole we ask for the dark as well. The title ends its loading picture only once nobody asks for the dark any more, so
    -- the picture stays that much longer; should it go all the same, the dark is already there. Asked for by name: the title's own is not touched.
    -- dark: how long ours is there already, nil: not at all; seen: how long of that without the picture; done: the savegame it is over for.
    function House.hold(step: number, waits: boolean)
        if House.dark ~= nil and (going ~= nil or House.gen ~= generation) then
            House.dark = nil -- the way home has a dark of its own; another savegame begins anew
            if going == nil then
                reveal()
            end
        end
        if going ~= nil then
            return
        end
        if House.dark == nil then
            if waits and HOUSE_HOLD > 0 and House.done ~= generation and not dark then
                House.dark, House.seen, House.gen = 0, 0, generation
                darken()
            end
            return
        end
        House.dark += step
        if call(N.loading, "->b") ~= true then
            House.seen += step
        end
        -- A load shows its picture for some 3 to 4 seconds anyway; how long it would have without us cannot be known.
        if waits and House.seen < HOUSE_HOLD and House.dark < 4 + HOUSE_HOLD then
            return
        end
        log(string.format("keylento: %s after %.1f s, %.1f s of them without the title's picture", if waits then "not whole yet" else "ready", House.dark, House.seen))
        House.dark, House.done = nil, generation
        reveal()
    end

    -- With the picture there and nobody on the way home only the next dark has to be noticed at once: that is asked in every
    -- frame, the rest ten times a second. lit: how long ago the rest was done; nil: it was dark, or is not done yet.
    function Arrive.watch(step: number)
        if House.dark ~= nil then
            lit = nil -- whatever the title says of the picture: a dark of ours is watched in every frame until it is gone
        end
        if lit ~= nil then
            if call(N.faded_in, "->b") ~= true then
                lit = nil
            else
                lit += step
                if lit < 0.1 then
                    return
                end
                step = lit
            end
        end
        local ped = me()
        if ped == nil or not vise.native.handle_valid(ped) then
            House.hold(step, House.dark ~= nil)
            return
        end
        local x, y, z = where(ped)
        if x == nil then
            House.hold(step, House.dark ~= nil)
            return
        end
        if lit == nil then
            House.hold(step, House.first(step, x, y))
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
            now.away += step
            dark_for += step
            local shown = call(N.faded_in, "->b") == true
            if at and (x - at.x) ^ 2 + (y - at.y) ^ 2 < 100 ^ 2 then -- sent there again
                if now.puts >= MOST and now.wait <= 0 then
                    gave_up = true
                    return leave(string.format("something else keeps moving them, put there %d times: given up", now.puts))
                end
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
                    now.away = 0
                    call("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", false, false, 0, true, false, 0)
                    call("CAMERA::_RESET_GAMEPLAY_CAM_HEADING_AND_PITCH", "->")
                end
            end
            if held then
                call("STREAMING::REQUEST_COLLISION_AT_COORD", "v3->", to[1], to[2], to[3])
            end
            local floor = call("ENTITY::HAS_COLLISION_LOADED_AROUND_ENTITY", "h->b", ped) == true
            -- Saved in the home before the pick, the title begins its opening scene there, before any script runs. It stays dark
            -- until that is over, or the old home would be seen. The title says so itself: its load scene is on from just after they
            -- were moved until the scene ends, its cutscene a moment longer, long before the scene's camera comes (seen in three
            -- starts). After that only the camera has to be gone. Where neither ever comes on there is no such scene, and it is as
            -- without one: at least 3 seconds. One that never ends is waited for 15 seconds more at most.
            local filmed = at ~= nil and dark_for < 18
                and (now.away < 1.5 or call("STREAMING::IS_LOAD_SCENE_ACTIVE", "->b") == true or call("ANIMSCENE::_IS_CUTSCENE_PLAYING", "->b") == true)
            if (held or dark) and not filmed and (now.calm > 1.5 and dark_for > 3 and floor and (dark_for > 3 + HOUSE_HOLD or now.key ~= "keylento" or not near.keylento or not lento_waits()) or now.calm > 12) then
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
            if gave_up then
                gave_up = false
                Hint.say("EPILOGUE VI", Arrive.GIVEN_UP, 10)
            end
            ask_library(nil)
            if generation >= 0 then
                looked_at, first = generation, false
            end
            last_x, jumped = nil, false
            if recall() then
                note(step, x, y)
            end
            lit = 0
            return
        end
        if not recall() then
            last_x, jumped = nil, false -- still where the game before had them: the way to the save's place is no jump
            return
        end
        if last_x and (x - last_x) ^ 2 + (y - last_y) ^ 2 > 300 ^ 2 then
            jumped = true
        end
        last_x, last_y = x, y
        if looked_at == generation then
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
        elseif House.dark ~= nil then
            House.dark = nil
        end
        reveal() -- whatever was going on: nothing where there is no dark of ours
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
    local seen_partner: any, seen_me: any, seen_save, seen_for = nil, nil, -1, 0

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
            -- Looked through every second while it can have changed: after a new body or a load, for ten seconds. Then every ten.
            local partner, mine = call("PLAYER::_GET_PARTNER_PED", "->h"), me()
            if partner ~= seen_partner or mine ~= seen_me or seen_save ~= generation then
                seen_partner, seen_me, seen_save, seen_for = partner, mine, generation, 0
            end
            seen_for += 1
            if (seen_for <= 10 or seen_for % 10 == 0) and not undo(partner) then
                undo(mine)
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
-- lives and held are for the phone texts of the two: the picked home, wherever the player is, and whether the last
-- missions are off the map. The game chooses those texts by the chapter of the story, so after it they write from the
-- Penthouse, and some remind of a mission that isn't there. Only the library can change that, inside the game's own
-- choice; without it, or with Extended Home Life off, the texts stay as the game has them. leaving: this script ends.
-- starts is for the switch from one to the other: the picked home while free play after the story runs and it is open.
-- Whoever is switched to after two minutes starts there; without the library, where the game puts them.
-- canon is only there for True Canon Endings; see Fate.
local function starts_at(): string
    if settings.enabled and saved.on and saved.over and (saved.back == nil or saved.back == "stay" or saved.back == "done")
        and not vise.story.is_mission_active() then
        for _, home in HOMES do
            if home.key == saved.home and estate_on(home.estate) then
                return home.key
            end
        end
    end
    return ""
end
-- left: who is left, see Fate.
local function tell_library(left: string, leaving: boolean?)
    local home, came = Lines.home()
    if left ~= "" then
        home, came = nil, false
    end
    local texts = not leaving and settings.enabled and settings.extended and saved.on
    vise.events.emit("epilogue_vi:partner", {
        on = (by_title or not library) and settings.enabled and settings.partner and settings.extended and saved.on and left == "",
        talks = if home == nil then "" elseif played() == LUCIA then "jason" else "lucia",
        place = home or "",
        came = came,
        bed = Bed.title(),
        lives = if texts and saved.home then saved.home else "",
        held = texts and next(saved.held) ~= nil,
        starts = if leaving or left ~= "" then "" else starts_at(),
        canon = if left ~= "" then left else nil,
    })
    Fate.tell_tomas(leaving)
    if not leaving then -- once this script has gone, what is written stays right
        spoken = spoken or clock
        tell_saves()
    end
end

-- ---------------------------------------------------------------- the guard
-- One error nobody catches and VISE never calls a tick handler again: then our dark would stay, the player would stand still, and not
-- even switching off would do anything. So each part of the tick runs on its own. After an error it gives back what it had of the title's,
-- in the next tick; after the third it is off until the game is started again, which the log and one page say. The others go on.
-- most: at which error it is off, 3 if not said. keep: never off, tried again each time. text: its page, "" for none. lost: at once as it
-- goes off. back: what it gives back.
local Guard: any = { at = 1, busy = false, part = nil, PARTS = {} }
Guard.PAGE = "Epilogue VI: a part of the mod stopped after an error (see vise.log). The rest goes on; switching Epilogue off in the menu still works."
Guard.STORY = "Epilogue VI: the main part of the mod stopped after an error (see vise.log). To get the last missions back, switch Epilogue off in the menu. To go on with the epilogue, start the game again."
Guard.MENU = "Epilogue VI: its page in the mod menu ran into errors (see vise.log), and its switches may not answer. The rest goes on. Starting the game again may help."
-- Tried three times: most of what gives back gets past the step that failed when it is called again.
function Guard.try(name: string, work: (...any) -> ...any, ...): any
    local why
    for _ = 1, 3 do
        local ok, what = pcall(work, ...)
        if ok then
            return what
        end
        why = why or what
    end
    log(string.format("part %s: error while giving back: %s", name, tostring(why)))
    return nil
end
Guard.PARTS = {
    questions = { most = 1, text = List.GONE, lost = function() -- VISE's GameUI.update does nothing any more after an error in it
        List.off, ask_after = true, math.huge
    end, back = function()
        asking, Hint.open = false, nil
        close_list()
    end },
    bed = { back = function()
        Guard.try("bed", Bed.stop)
        Bed.light()
    end },
    ["the way home"] = { back = Arrive.stop, lost = function()
        told_no = function() end -- the library's word would begin it again
    end },
    ["the tower"] = { back = Tower.back },
    ["saves without the library"] = { back = Handing.back },
    ["the character wheel"] = { back = function()
        Fate.now = ""
        Fate.apart("")
    end },
    ["Key Lento's changes"] = { back = function()
        Tower.lento = nil
    end },
    ["talk at home"] = { back = function()
        Lines.stop()
        Lines.second(false)
    end },
    menu = { keep = true, text = Guard.MENU },
    ["the homes in the dark"] = {},
    ["the library's news"] = { keep = true },
    story = { text = Guard.STORY, back = function()
        if asking and Hint.open == nil and not ListMenu.is_open() then
            asking = false -- it failed while it asked
        end
    end },
    ["switching off"] = { keep = true, text = "" },
    ["the ankle monitor"] = { back = Monitor.stop },
    partner = { back = Partner.stop },
    cars = { back = Parking.leave },
}
function Guard.fault(name: string, why: any)
    local part = Guard.PARTS[name]
    part.errors, part.due = (part.errors or 0) + 1, part.back ~= nil
    part.due = part.due and part.errors <= 5 -- a give-back that ends the tick itself is not tried without end
    if part.errors <= 3 then
        log(string.format("part %s: error %d: %s", name, part.errors, tostring(why)))
    end
    -- VISE's step limit ends a whole handler, and there are eight: from the fifth on nothing is tried twice.
    local most = if Guard.at > 4 then 1 else part.most or 3
    if part.off or part.errors < most or part.keep and part.errors ~= most then
        return
    end
    if not part.keep then
        part.off = true
        log(string.format("part %s is off for this game start: %d errors, last: %s", name, part.errors, tostring(why)))
        if part.lost then
            part.lost()
        end
    end
    if part.text ~= "" then
        pcall(Hint.say, "EPILOGUE VI", part.text or Guard.PAGE, 12)
    end
end
function Guard.run(name: string, work: (...any) -> ...any, ...): any
    local part = Guard.PARTS[name]
    if part.off or part.due then
        return nil
    end
    Guard.part = name
    local ok, what = pcall(work, ...)
    if ok then
        Guard.part = nil
        return what
    end
    Guard.fault(name, what) -- past VISE's step limit not even this call is made: see the handlers below
    Guard.part = nil
    return nil
end
function Guard.able(): boolean
    local ok, is = pcall(vise.native.available)
    return ok and is == true
end
function Guard.give_back()
    for name, part in Guard.PARTS do
        if part.due then
            part.due = false
            Guard.part = name
            Guard.try(name, part.back)
            Guard.part = nil
        end
    end
end
function Guard.questions(step: number)
    GameUI.update()
    if vise.native.available() then
        List.hold()
        Hint.tick()
        List.guard()
    end
    in_step(step)
end
function Guard.sync()
    if bridge:is_dirty() and synced >= 0.25 then
        synced = 0
        bridge:sync(false)
    end
end
function Guard.is_dark(): boolean
    return call(N.faded_in, "->b") ~= true and recall()
end
function Guard.tell_first()
    tell_library(Fate.left()) -- before the house is there: whose the bed is, is settled as it loads
end
function Guard.both(): boolean
    return Fate.left() == ""
end
-- Once a second when the story's part is off: the switch "Epilogue" still gives everything back.
function Guard.switched_off()
    if settings.enabled then
        return
    end
    local read, is = pcall(recall)
    if read and not is or not known or call(N.faded_in, "->b") ~= true or saved.back == "going" or saved.back == "coming" then
        return
    end
    local told, mission = pcall(vise.story.is_mission_active)
    if told and mission then
        return
    end
    local ran = saved.on or next(saved.held) ~= nil
    if ran or homes_changed() then
        rest(if saved.on and saved.back == "done" then Fate.OFF_BACK else Fate.OFF)
        if ran then
            keep_it()
        end
    end
    looks()
end
function Guard.tick(dt: number)
    local step = if dt > 0 and dt < 0.25 then dt else 1 / 60
    clock += step
    Guard.give_back()
    if List.off then
        pcall(Hint.tick) -- the pages go on without the questions
    end
    Guard.run("questions", Guard.questions, step)
    if Guard.able() then
        Guard.run("bed", Bed.update, step)
        Guard.run("the way home", Arrive.watch, step)
        Guard.run("the tower", Tower.watch, step)
        Guard.run("saves without the library", Handing.watch, step)
        Guard.run("the character wheel", Fate.wheel)
        Guard.run("Key Lento's changes", Tank.watch)
        Guard.run("talk at home", Lines.watch, step, settings.enabled and saved.on and near.keylento == true) -- near: rebuilt by us, too
    end
    Guard.run("menu", bridge.poll, bridge)
    since += step
    synced += step
    Guard.run("menu", Guard.sync)
    dark_for += step
    if dark_for >= 0.1 and Guard.able() then
        dark_for = 0
        if Guard.run("the homes in the dark", Guard.is_dark) then
            Guard.run("the homes in the dark", homes_first)
            Guard.run("the homes in the dark", flat_first)
            Guard.run("the library's news", Guard.tell_first)
        end
    end
    if since >= 1 and Guard.able() then
        since = 0
        Guard.run("story", second)
        if Guard.PARTS.story.off then
            Guard.run("switching off", Guard.switched_off)
        end
        Guard.run("the ankle monitor", Monitor.second, settings.enabled and saved.on)
        local both = Guard.run("the character wheel", Guard.both)
        if both == nil then
            both = not canon_now()
        end
        Guard.run("partner", Partner.second, both and settings.enabled and saved.on and saved.home ~= nil and near[saved.home] == true)
        Guard.run("the character wheel", Fate.apart, Fate.now)
        Guard.run("talk at home", Lines.second, both and settings.enabled and saved.on and saved.home ~= nil)
        Guard.run("the library's news", tell_library, Fate.now)
        Guard.run("cars", cars)
    end
end
function Guard.spare(handler: (number) -> ())
    pcall(vise.on_tick, handler) -- a VISE that takes fewer: then there are fewer
end
-- Past VISE's limit of steps in one tick every further call fails, in here too, and VISE ends the handler for good. Handlers can only be
-- named while the script loads, so there are eight, each with steps of its own: one works, and the next takes over should it end.
for i = 1, 8 do
    (if i == 1 then vise.on_tick else Guard.spare)(function(dt: number)
        if Guard.at == i then
            Guard.busy = true
            Guard.tick(dt)
            Guard.busy = false
        elseif Guard.busy and Guard.at == i - 1 then
            Guard.at, Guard.busy = i, false
            local name = Guard.part
            Guard.part = nil
            log(string.format("tick handler %d of 8 was ended by VISE, in the part %s", i - 1, tostring(name)))
            if name then
                Guard.fault(name, "VISE ended the tick in it")
            end
        end
    end)
end
if vise.on_unload then
    vise.on_unload(function(reason)
        -- Each on its own: one that fails must not keep the others from giving back.
        local try, able = Guard.try, Guard.able()
        -- Switched off in VISE's own list, or its file taken away while the game runs: the last chance to put it all back.
        if reason == "removed" and able then
            local was_on = saved.on
            try("looks", leave_looks)
            try("story", rest, "Epilogue VI is gone: the main missions are back on the map. The game saves within a minute.", true)
            if was_on then
                try("story", keep_it)
            end
        end
        if able then
            local inside = if reason == "removed" then try("doors", Arrive.inside) else nil -- loaded anew: the next one asks again
            for key in DOORS do
                if key ~= inside then -- nobody is locked in: that door stays open until the next load
                    try("doors", lock_again, key)
                end
            end
            try("the tower", Tower.stop, reason == "removed")
        end
        try("saves without the library", Handing.back)
        try("the way home", Arrive.stop)
        try("bed", Bed.stop)
        try("bed", Bed.light)
        try("questions", keys_back) -- VISE's own list goes by itself
        try("the ankle monitor", Monitor.stop)
        try("talk at home", Lines.stop)
        try("partner", Partner.stop)
        if able then
            try("the character wheel", Fate.apart, "")
        end
        try("Dolores", Tank.second, false)
        try("cars", Parking.leave)
        try("the library's news", tell_library, "", true)
    end)
end
pcall(tell_saves) -- the switch as it is now, before a savegame is there
log("ready, " .. VERSION)
