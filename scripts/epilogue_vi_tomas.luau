-- Tomas at Key Lento (experimental): the second script of Epilogue VI. Runs beside epilogue_vi.luau and does nothing without it.
-- Made by tomas/join.sh: this head, and below the line the script he was tried out with, unchanged. That one has a menu page, a switch
-- of its own and its own idea of whether the free play runs. Here Epilogue VI has the switch and the say, so the head stands in
-- between: no page, nothing stored, and whether he is there comes with the message "epilogue_vi:tomas", once a second.
-- After twenty faults the script below switches itself off. He is back once his switch in the menu is turned off and on again.
local require, vise = (function(title_require: any, real: any): (any, any)
    local press: { [string]: (boolean) -> () } = {} -- its two switches, "on" and "feeding"; both are off as it starts
    local is: { [string]: boolean } = { on = false, feeding = false }
    local free_play: ((any) -> ())? = nil
    local page = {
        add_toggle = function(_: any, id: string, _: any, _: any, _: any, act: (boolean) -> ()) press[id] = act end,
        set_toggle = function() end,
    }
    local bridge = { add_menu = function() return page end, poll = function() end, is_dirty = function() return false end, sync = function() end }
    real.events.on("epilogue_vi:tomas", function(what: any)
        if type(what) ~= "table" then
            return
        end
        if free_play then
            free_play({ place = if what.on == true then "keylento" else "" })
        end
        for _, id in { "feeding", "on" } do
            local now = what[id] == true
            if press[id] and is[id] ~= now then
                is[id] = now
                press[id](now)
            end
        end
        if what.leaving ~= true then
            real.events.emit("epilogue_vi:tomas_here", { here = true })
        end
    end)
    local events = setmetatable({ on = function(name: string, act: (any) -> ())
        if name == "epilogue_vi:partner" then
            free_play = act
        else
            real.events.on(name, act)
        end
    end }, { __index = real.events })
    local storage = { get = function(id: string) return if id == "on" then false else nil end, set = function() end }
    return function(name: string) return if name == "menu_bridge" then { new = function() return bridge end } else title_require(name) end,
        setmetatable({ events = events, storage = storage }, { __index = real })
end)(require, vise)
-- ---------------------------------------------------------------- from here on tomas/tomas.luau as it is
-- Tomas at Key Lento. He lies in his crib while Epilogue VI's free play runs; Lucia can pick him up, feed him and lay him down.
-- Runs beside Epilogue VI, which says when. The places and times below were measured in the game.
local GameUI = require("game_ui")
local MenuBridge = require("menu_bridge")
local Prompt = require("prompt_helpers")

local VERSION = "0.1.0"
-- ---------------------------------------------------------------- for the test run only
local APPROACH = "turn" -- "turn": to the nearest free place, turned, a long blend; "through": the TV cabinet should let her pass, but the title does not (0.38 m short, then as "turn"); "cut": in the game
-- Feeding, measured in the game: "dialogue_01" and "dialogue_02" are the feeding (hand at his mouth, bottle tilted), "idle" only holds the bottle, "enter" takes it from a table that is not here.
local FILM = false -- slow motion at the changes, for a series of pictures

-- ---------------------------------------------------------------- the crib further along the wall
local SHIFT = 0.45 -- metres along the wall, away from the TV (south): frees her own place (seen in the game: right). 0: nothing is moved, the cabinet stops her 0.39 m short
local PLANT = "corner" -- the plant stands where the crib then is. "corner": into the corner the crib leaves free; "along": as far as the crib, into the armchair's edge; "hide": not there
local PLANT_AT = { -2354.0, -5526.62 } -- its pot, from looking down
local PLANT_TO = { along = { 0, -SHIFT }, corner = { -0.05, 1.67 } }

-- ---------------------------------------------------------------- what was measured
local LUCIA = 0xD058819F
local TOMAS, LOOK, CRIB, BOTTLE = "0x669280337599EF83", 0x3F4D392B, "prop_am_bed_crib_01a", "prop_am_child_bottle_01a"
local HOME = { x = -2353.876, y = -5525.528, z = 5.982 } -- the crib of the rebuilt house
local AT = { x = HOME.x, y = HOME.y - SHIFT, z = HOME.z } -- where it stands with the mod
local ZERO = { -2359.805, -5523.796 - SHIFT, 6.933, 265.5 } -- the point the pick-up clips lie around: x, y, z, degrees
local STAND = { -2353.16, -5525.28 - SHIFT, 6.92, 1.46 } -- where she is in their first picture (heading in radians)
local BESIDE = { -2353.08, -5525.60 } -- the nearest place the cabinet leaves free
local FREE = { -2352.85, -5526.65 } -- open floor in front of the crib
local FLOOR = 5.98
local PROMPT_AT = 1.2 -- metres from her place at the crib: PICK UP is offered nearer than this, when she faces the crib (within 60 degrees).
local CARRY_TURN = 0.12 -- she against the point of the carry clip
local FEED = { -3.854, -1.931, 6.94, 0.624 } -- she against the point of the feeding clip: right, ahead, height of the point, turn
local PICK_PACK, CARRY_PACK, FEED_PACK = "scripted@story@sfh_taxi@ig2_pick_up_baby", "scripted@story@sfh_taxi@ig3_baby_carry", "scripted@story@sfh_taxi@ig4_feed_bottle"
local ONCE, LOOP = 2, 1
local HELD = 8 + 512 + 4096 + 0x8000 + 2048 -- as the title's scenes: not to be broken off, no falling, around the point
local NEAR, FAR = 45, 120 -- metres: he is made within NEAR, taken away beyond FAR
local ARMS = 600 -- with walking: ten minutes
-- seconds: laid down by herself
local GRIP = { 0, 0, 0 } -- the bottle in the hand that holds things (PH_R_Hand), as the title ties things there; its own clip only puts it down once and never moves it

-- ---------------------------------------------------------------- sound: the title's own conversations of the two (SFH_TAXI_...), played as it plays them
local SOUND = true -- set in tomas/join.sh
local CRIB_EVERY = 90 -- seconds between his noises in the crib, each time 60 to 140 % of it. Our choice, no number of the title was found
local HOLD_EVERY = 14 -- seconds between two of them in her arms, 60 to 140 %. Our choice too
local HEARD = 12 -- metres from the crib: farther away he makes no noise
local HIS = { "tommy" } -- his name among the speakers, read from the title in the game (026ACA01)
local HERS = 0x2FE5AF54 -- joaat("lucia")
local CRIB_NOISE = "TALK_TOMMY_RESP" -- what is heard from the crib. By its name only, its speaker is still to be read. NOT "BABY_CRY": its one line is spoken by lucia

-- ---------------------------------------------------------------- walking with him
local WAY = "ours" -- "title": its own carrying (TASK_CARRIABLE) with SETUP; "ours": her arm by the clip on her upper body, he tied to her
local SETUP = 0x00000000
local LEAVE = "back" -- over the limit: "back": he is in the crib at once, she walks on; "lay": she is put to the crib and lays him down
local LIMIT = "deck" -- "deck": house and deck, over at the third step of any stair (height); "title": the interior, as the title's home script asks
local DOWN = 1.48 -- metres under the house floor. 1.48: both decks, over on the third step to the ground. Both decks are allowed
local STEPS: any = nil -- his own clips for standing and walking, when their names are known
local SPRINT, JUMP = 0x8FFC75D6, vise.joaat("INPUT_JUMP")

local function call(id: string, sig: string, ...): (any, any, any, any)
    local ok, a, b, c = pcall(vise.native.call, id, sig, ...)
    if not ok then
        return nil
    end
    return a, b, c
end
local told: { [string]: string } = {}
local function log(text: string)
    vise.log("tomas: " .. text)
end
local function tell(what: string, state: string)
    if told[what] ~= state then
        told[what] = state
        log(what .. ": " .. state)
    end
end
local function exists(h: any): boolean
    return type(h) == "string" and vise.native.handle_valid(h) == true and call("ENTITY::DOES_ENTITY_EXIST", "h->b", h) == true
end
local function me(): string?
    local ped = call("PLAYER::PLAYER_PED_ID", "->h")
    return if type(ped) == "string" and vise.native.handle_valid(ped) then ped else nil
end
local function place(h: any): (number?, number, number, number)
    local x, y, z = call("ENTITY::GET_ENTITY_COORDS", "h,b->v3", h, true)
    if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then
        return nil, 0, 0, 0
    end
    return x, y, z, call("ENTITY::GET_ENTITY_HEADING", "h->f32", h) or 0
end
local function around(a: number): number
    return (a + math.pi) % (2 * math.pi) - math.pi
end
local function turned(x: number, y: number, a: number): (number, number)
    return x * math.cos(a) - y * math.sin(a), x * math.sin(a) + y * math.cos(a)
end

-- ---------------------------------------------------------------- state
local on = vise.storage.get("on") ~= false
local feeding = vise.storage.get("feeding") == true
local clock = 0
local baby: any, bottle: any = nil, nil
local crib_seen = -100 -- when it was last found: its handle is good for a moment only
local request: number?, want: string? = nil, nil -- what was asked of the title: "tomas" or "bottle"
local outfit: any = nil
local stage, since, tries = "none", 0, 0 -- none, asked, dressing, settling, placed, lies
local act: string? = nil -- what Lucia does with him; nil: nothing
local act_at, lost, looked, low = 0, 0, 0, 1
local holder: string? = nil -- her body while she has to do with him
local prompt: any, prompt_text = nil, ""
local pressed: string? = nil
local tape: { any } = {} -- the way of the two through the lift, for laying him back
local lift_blend = 0.25
local health = 0
local pushed: { string } = {}
local hold_point: { number }?, feed_point: { number }? = nil, nil
local bottle_at: number? = nil -- when it is to be seen
local heard, free_play = -100, false
local loaned = false -- the packs are asked for

local function stage_is(name: string)
    stage, since = name, clock
end
local begun = 0 -- the last press
local function act_is(name: string?)
    act, act_at, lost = name, clock, 0
    if name then
        log("PART " .. name)
        log(string.format("TIME %s %.2f s after the press", name, clock - begun))
    end
end
-- She stands: no more than 15 mm and 2 degrees in the last fifth of a second.
local rest = { x = 0, y = 0, h = 0, since = 0 }
local function halted(x: number, y: number, h: number): boolean
    if math.abs(x - rest.x) + math.abs(y - rest.y) > 0.015 or math.abs(around(h - rest.h)) > 0.035 then
        rest = { x = x, y = y, h = h, since = clock }
    end
    return clock - math.max(rest.since, act_at) > 0.2
end

-- ---------------------------------------------------------------- clips
local function play(h: string, pack: string, clip: string, from: number, rate: number, how: number, at: { number }, blend: number)
    local b = buffer.create(0x90)
    buffer.writeu32(b, 0x08, vise.joaat(pack))
    buffer.writeu32(b, 0x0C, vise.joaat(clip))
    buffer.writef32(b, 0x10, from)
    buffer.writef32(b, 0x14, rate)
    buffer.writef32(b, 0x18, 1)
    buffer.writef32(b, 0x20, blend)
    buffer.writef32(b, 0x24, 0.25)
    buffer.writei32(b, 0x28, -1)
    buffer.writeu32(b, 0x38, how + HELD)
    buffer.writeu32(b, 0x48, 1)
    buffer.writef32(b, 0x50, -1)
    buffer.writef32(b, 0x58, at[1])
    buffer.writef32(b, 0x5C, at[2])
    buffer.writef32(b, 0x60, at[3])
    buffer.writef32(b, 0x70, at[4])
    call("TASK::PLAY_ENTITY_SCRIPTED_ANIM", "h,buf->", h, b)
end
local function runs(h: any, pack: string, clip: string): boolean
    return exists(h) and call("ENTITY::IS_ENTITY_PLAYING_ANIM", "h,u32,u32,i32->b", h, vise.joaat(pack), vise.joaat(clip), 1) == true
end
local function phase(h: any, pack: string, clip: string): number
    return call("ENTITY::GET_ENTITY_ANIM_CURRENT_TIME", "h,u32,u32->f32", h, vise.joaat(pack), vise.joaat(clip)) or 0
end
local function packs(): boolean
    local all = true
    for _, p in if feeding then { PICK_PACK, CARRY_PACK, FEED_PACK } else { PICK_PACK, CARRY_PACK } do
        if call("STREAMING::HAS_ANIM_DICT_LOADED", "u32->b", vise.joaat(p)) ~= true then
            call("STREAMING::REQUEST_ANIM_DICT", "u32->", vise.joaat(p))
            loaned, all = true, false
        end
    end
    return all
end
-- Both in one call and around one point, so they start in the same frame.
local function both(pack: string, clip: string, from: number, rate: number, how: number, at: { number }, blend: number)
    lost = 0
    play(holder :: string, pack, clip .. "_lucia", from, rate, how, at, blend)
    play(baby, pack, clip .. "_thomas", from, rate, how, at, blend)
end
local function crib_loop(blend: number)
    call("ENTITY::SET_ENTITY_COLLISION", "h,b,b->", baby, false, false)
    call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", baby, false)
    play(baby, PICK_PACK, "baby_loop_thomas", 0, 1, LOOP, ZERO, blend)
end
-- His clip lies 0.12 m higher than a body at rest and keeps him there by switching his gravity off as it starts (0x8000 in HELD), and on again as it ends.
-- But one made far from the player has a resting body, and when the title wakes it (player near, the place loaded) it switches gravity on, clip or not:
-- he sank to 1.00 some 10 s after she came in. So while he lies it is switched off again, the same switch as the clip's; the clip's end gives it back.
local function steady()
    if exists(baby) and runs(baby, PICK_PACK, "baby_loop_thomas") then
        call("PED::SET_PED_GRAVITY", "h,b->", baby, false)
    end
end

-- ---------------------------------------------------------------- the prompts: one on Y, and in her arms a second one on X
-- The title has a kind of prompt for each button (its partner menu: Y C11A5A52, B 8EF9F631, A 0E235304, X 2FE1502C; found by Better Crims).
-- Should the one for X not show by itself, it goes into the corner, by the title's other prompts (HUD::_UI_PROMPT_..., as The Contractor does).
local ON_X = 0x2FE1502C
local second: { id: number?, corner: number?, text: string, hidden: number, tries: number } = { text = "", hidden = 0, tries = 0 }
local function unprompt_second()
    if second.id then
        pcall(Prompt.remove, second.id)
    end
    if second.corner then
        call("HUD::_UI_PROMPT_DELETE", "i32->", second.corner)
    end
    second.id, second.corner, second.text, second.hidden = nil, nil, "", 0
end
local function unprompt_first()
    if prompt then
        pcall(function()
            prompt:remove()
        end)
    end
    prompt, prompt_text = nil, ""
end
local function unprompt()
    unprompt_first()
    unprompt_second()
end
local function offer(text: string, x: number, y: number, z: number)
    if prompt and prompt_text == text then
        local ok, there = pcall(function()
            return prompt:exists()
        end)
        if not ok or there then
            return
        end
    end
    unprompt_first()
    local made, why = GameUI.prompt_at(x, y, z, text, function()
        pressed = text
    end)
    prompt, prompt_text = made, if made then text else ""
    if made == nil then
        tell("prompt", "refused, " .. tostring(why))
    end
end
-- PICK UP and LAY DOWN: the same place, the same distance, and she faces the crib.
local function faces_crib(x: number, y: number, h: number): boolean
    local dx, dy = AT.x - x, AT.y - y
    return dy * math.cos(h) - dx * math.sin(h) > 0.5 * math.sqrt(dx * dx + dy * dy)
end
local function at_crib(x: number, y: number, z: number, h: number): boolean
    return math.sqrt((x - STAND[1]) ^ 2 + (y - STAND[2]) ^ 2) < PROMPT_AT and faces_crib(x, y, h) and math.abs(z - STAND[3]) < 1
end
local function offer_at_crib(text: string)
    offer(text, AT.x + 0.1, AT.y, 6.75)
end
-- Its words: a name of the title lent for a moment. VISE has only so many to lend for all mods together; when there is none left, a text key
-- of VISE's, and when those are used up too, words set under a name of our own, taken as the script starts. The prompt copies the words at once.
local OWN = vise.joaat("epilogue_vi_feed")
local function corner_prompt(text: string): number?
    local label, words = vise.joaat("INTERACT_GREET"), buffer.create(#text + 1)
    buffer.writestring(words, 0, text)
    local lent, key = call("VISE::_SET_TEXT_LABEL", "u32,buf->b", label, words) == true, nil :: number?
    if not lent then
        local api = vise.gameui :: any
        local ok, made, why = pcall(function()
            return api.text_key(text)
        end)
        if ok and type(made) == "number" and made ~= 0 then
            label, key = made, made
            tell("its words", "by a text key: no label could be lent")
        else
            local first = tostring(if ok then why else made)
            ok, made, why = pcall(function()
                return api.text_set(OWN, text)
            end)
            if not ok or made ~= true then
                tell("its words", "none: no label, no text key (" .. first .. "), no set text (" .. tostring(if ok then why else made) .. ")")
                return nil
            end
            label = OWN
            tell("its words", "by a set text: no label could be lent, no text key (" .. first .. ")")
        end
    end
    local id = call("HUD::_UI_PROMPT_REGISTER_BEGIN", "->i32")
    if type(id) == "number" and id ~= 0 then
        call("HUD::_UI_PROMPT_SET_CONTROL_ACTION", "i32,u32->i32", id, vise.joaat("INPUT_CONTEXT_X"))
        call("HUD::UI_PROMPT_SET_TEXT", "i32,u32->", id, label)
        call("HUD::_UI_PROMPT_SET_STANDARD_MODE", "i32,i32->", id, 1)
        call("HUD::_UI_PROMPT_SET_VISIBLE", "i32,b->", id, true)
        call("HUD::_UI_PROMPT_SET_ENABLED", "i32,b->", id, true)
        call("HUD::_UI_PROMPT_END_REGISTRATION", "i32->", id)
    else
        id = nil
    end
    if lent then
        call("VISE::_CLEAR_TEXT_LABEL", "u32->b", label)
    elseif key then
        pcall(function()
            (vise.gameui :: any).text_key_release(key)
        end)
    end
    return id
end
-- Every frame while it is offered: made, looked after, asked for a press.
local function offer_second(text: string, x: number, y: number, z: number)
    if second.text ~= text then
        unprompt_second()
        second.text, second.tries = text, 0
    end
    if second.corner then
        if call("HUD::_UI_PROMPT_IS_VALID", "i32->b", second.corner) ~= true then
            second.corner = nil
        elseif call("HUD::_UI_PROMPT_IS_JUST_PRESSED", "i32->b", second.corner) == true then
            pressed = text
        end
    elseif second.id then
        if not Prompt.exists(second.id) then
            second.id = nil
        elseif Prompt.pressed(second.id) then
            pressed = text
        elseif call("PLAYER::_IS_INTERACTION_DISABLED", "i32->b", second.id) == true or call("PLAYER::_IS_INTERACTION_INACTIVE", "i32->b", second.id) == true then
            second.hidden = if second.hidden == 0 then clock else second.hidden
            if clock - second.hidden > 1 then
                pcall(Prompt.remove, second.id)
                second.id, second.tries = nil, 9
            end
        else
            second.hidden = 0
            tell("second prompt", "shown beside the first")
        end
    elseif second.tries < 3 then
        second.tries += 1
        local plain = Prompt.DEFINITION
        Prompt.DEFINITION = ON_X
        local ok, id = pcall(Prompt.at, x, y, z, text)
        Prompt.DEFINITION = plain
        second.id = if ok and type(id) == "number" then id else nil
    elseif second.tries < 12 then
        second.tries += if second.tries < 9 then 7 else 1
        second.corner = corner_prompt(text)
        tell("second prompt", if second.corner then "in the corner" else "none could be made")
    end
end

-- ---------------------------------------------------------------- slow motion for the pictures
local film_end: number? = nil
local function film(name: string?)
    if name and FILM then
        call("MISC::SET_TIME_SCALE", "f32->", 0.15)
        film_end = clock + 30
        log("FILM begins " .. name)
    elseif name == nil and film_end then
        call("MISC::SET_TIME_SCALE", "f32->", 1.0)
        film_end = nil
        log("FILM over")
    end
end

-- ---------------------------------------------------------------- sound
local ready: { [string]: number } = {} -- made and loaded ahead, by us
local speaking: any, following: any = nil, nil
local cut_at = -9 -- when we last cut off our own words
local answer: any = nil -- what follows by itself, as soon as the last one has died away
local next_cry, next_idle, next_look, idle_turn = 0, 0, 0, 0
local function talk_id(name: string): number
    return vise.joaat("SFH_TAXI_" .. name)
end
local function spread(seconds: number): number
    return seconds * (0.6 + 0.8 * math.random())
end
local function prepare(name: string): boolean
    if ready[name] then
        return true
    elseif not SOUND or call("AUDIO::_IS_SCRIPTED_CONVERSATION_CREATED", "u32->b", talk_id(name)) == true then -- the title's own: left alone
        return false
    end
    call("AUDIO::CREATE_NEW_SCRIPTED_CONVERSATION", "u32->", talk_id(name))
    call("AUDIO::_PRELOAD_SCRIPTED_CONVERSATION", "u32->", talk_id(name))
    ready[name] = clock
    return true
end
local function put_away(name: string)
    if ready[name] then
        call("AUDIO::STOP_SCRIPTED_CONVERSATION", "u32,b->", talk_id(name), false)
        ready[name] = nil
    end
end
-- The one that is heard now, cut off.
local function quiet(why: string)
    following = nil
    if speaking then
        log(string.format("SOUND %s ends: %s", speaking.name, why))
        put_away(speaking.name)
        speaking, cut_at = nil, clock
    end
end
-- All of ours given back.
local function hush(why: string)
    answer = nil
    quiet(why)
    for name in table.clone(ready) do
        put_away(name)
    end
end
-- Something is heard. Not "ONGOING": that counts every conversation that only exists, ours loaded ahead and the remains of stopped ones too (everything was left out).
local function others_talk(): boolean
    return call("AUDIO::_IS_ANY_SCRIPTED_CONVERSATION_PLAYING", "b->b", false) == true
end
-- One at a time. "with" begins the clips in the frame the sound begins; "wait": after the one that is heard now.
local function speak(name: string, why: string, with: (() -> ())?, wait: boolean?, reply: string?): boolean
    if not SOUND then
        return false
    elseif speaking then
        if wait then
            following = { name = name, why = why }
        end
        return false
    elseif others_talk() and clock - cut_at < 0.5 then
        answer = { name = name, why = why, since = clock }
        return false
    elseif others_talk() then
        log(string.format("SOUND %s left out, something is heard: %s", name, why))
        return false
    elseif not prepare(name) then
        log(string.format("SOUND %s left out, the title has it itself: %s", name, why))
        return false
    end
    speaking = { name = name, why = why, asked = clock, with = with, reply = reply }
    return true
end
local function she_is_played(): string?
    return if call("PLAYER::_GET_PLAYER_CHARACTER_HASH", "i32->u32", 0) == LUCIA then me() else nil
end
-- Every frame.
local function sounds()
    local s = speaking
    if s == nil then
        local a = answer
        if a and clock - a.since > 2 then
            log(string.format("SOUND %s left out, something is heard for 2 s: %s", a.name, a.why))
            answer = nil
        elseif a and clock - a.since > 0.3 and not others_talk() then
            answer = nil
            speak(a.name, a.why)
        end
        return
    elseif not exists(baby) then
        return hush("he is gone")
    end
    local id = talk_id(s.name)
    if s.again and ready[s.name] == nil then
        if clock - s.again > 0.3 then
            call("AUDIO::_CLEAR_CONVERSATION_LINE_HISTORY", "u32->", id)
            s.asked = clock
            if not prepare(s.name) then
                quiet("the title has it itself")
            end
        end
    elseif s.at == nil then
        if call("AUDIO::IS_SCRIPTED_CONVERSATION_LOADED", "u32->b", id) == true then
            local her = she_is_played()
            if her then
                call("AUDIO::ADD_PED_TO_CONVERSATION", "u32,h,u32->", id, her, HERS)
            end
            for _, n in HIS do
                call("AUDIO::ADD_PED_TO_CONVERSATION", "u32,h,u32->", id, baby, vise.joaat(n))
            end
            call("AUDIO::_PLAY_SCRIPTED_CONVERSATION", "u32->", id)
            s.at = clock
            log(string.format("SOUND %s begins: %s (%d lines, %.2f s after it was asked for)", s.name, s.why, call("AUDIO::_GET_SCRIPTED_CONVERSATION_NUM_LINES", "u32->i32", id) or -1, clock - s.asked))
            if s.with then
                s.with()
            end
        elseif s.again == nil and clock - s.asked > 0.6 then -- it loads in 0.2 s. The title gives each variant of a line once (read at 2A979D0), then none until its history is cleared
            log(string.format("SOUND %s: every variant was heard, its history is cleared", s.name))
            put_away(s.name)
            s.again = clock
        elseif clock - s.asked > 3 then
            quiet("it was not loaded")
        end
    elseif clock - s.at > 0.5 and call("AUDIO::IS_SCRIPTED_CONVERSATION_PLAYING", "u32->b", id) ~= true or clock - s.at > 40 then
        local after = following
        quiet(string.format("over after %.1f s", clock - s.at))
        if after then
            answer = { name = after.name, why = after.why, since = clock }
        elseif s.reply and she_is_played() then
            local x, y = place(me())
            if x and math.sqrt((x - AT.x) ^ 2 + (y - AT.y) ^ 2) < 6 then
                answer = { name = s.reply, why = "the answer to " .. s.name, since = clock }
            end
        end
    end
end
-- Six times a second while he lies there and nobody has to do with him.
local function sounds_in_crib()
    if not SOUND or act or stage ~= "lies" then
        next_cry = 0
        return
    end
    local ped = me()
    local x, y, z = nil, 0, 0
    if ped then
        x, y, z = place(ped)
    end
    local off = if x then math.sqrt((x - AT.x) ^ 2 + (y - AT.y) ^ 2 + (z - 6.92) ^ 2) else 9999
    if next_cry == 0 then
        next_cry = clock + spread(CRIB_EVERY)
    elseif clock >= next_cry then
        next_cry = clock + spread(CRIB_EVERY)
        if off < HEARD then
            speak(CRIB_NOISE, "his time in the crib", nil, nil, "SOOTHE")
        end
    end
    if off < 1.9 and she_is_played() and clock >= next_look then
        if next_look > 0 then
            speak("LOOK_AT_BABY", "she stands at the crib")
        end
        next_look = clock + (if next_look == 0 then 3 else 2 * CRIB_EVERY) -- also when it was left out
    elseif off > 4 and next_look < clock then
        next_look = 0
    end
end

-- ---------------------------------------------------------------- the way back
local function drop_bottle()
    bottle_at = nil
    if exists(bottle) then
        call("ENTITY::DETACH_ENTITY", "h,b,b->", bottle, false, false)
        call("OBJECT::DELETE_OBJECT", "buf->", buffer.fromstring(bottle))
    end
    bottle = nil
end
-- Out of her hand and out of sight, kept for the next time.
local function hide_bottle()
    bottle_at = nil
    if exists(bottle) then
        call("ENTITY::DETACH_ENTITY", "h,b,b->", bottle, false, false)
        call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", bottle, true)
        call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", bottle, false)
    end
end
local carrying: string? = nil
local walks: any = {}
local function carry_off(why: string)
    if carrying == nil then
        return
    end
    log("CARRY off: " .. why)
    if exists(baby) then
        if carrying == "title" then
            call("PED::DETACH_CARRIABLE_ENTITY", "h,b,b->", baby, false, false)
        end
        if call("ENTITY::IS_ENTITY_ATTACHED", "h->b", baby) == true then
            call("ENTITY::DETACH_ENTITY", "h,b,b->", baby, false, false)
        end
        local x, _, _, h = place(baby)
        if x and carrying == "ours" then -- he leaned with her back
            call("ENTITY::SET_ENTITY_ROTATION", "h,v3,i32,b->", baby, 0, 0, h, 2, false)
        end
    end
    if exists(holder) then
        call("TASK::CLEAR_PED_SECONDARY_TASK", "h->", holder)
        call("PED::_CLEAR_PED_MAX_MOVE_BLEND_RATIO", "h->", holder)
    end
    carrying, walks = nil, {}
end
-- From any point: he lies in the crib, whoever was held is free, no prompt and no slow motion is left.
local function finish(why: string)
    if act == nil then
        return
    end
    log("ENDS " .. act .. ": " .. why)
    local walks_on = carrying == "ours"
    carry_off(why)
    film(nil)
    unprompt()
    pressed = nil
    act_is(nil)
    drop_bottle()
    hush(why)
    if exists(baby) and not runs(baby, PICK_PACK, "baby_loop_thomas") then
        crib_loop(0.25)
    end
    if exists(holder) then -- also when the other one is played by now
        call("ENTITY::SET_ENTITY_COLLISION", "h,b,b->", holder, true, true)
        if not walks_on then
            call("TASK::CLEAR_PED_TASKS", "h,b,b->", holder, true, false)
        end
    end
    holder, tape, pushed, hold_point, feed_point = nil, {}, {}, nil, nil
    log(string.format("TIME free %.2f s after the press", clock - begun))
    if why == "he is laid down" then
        speak("SOOTHE", "she has laid him down")
    end
end
local function release_outfit()
    if outfit then
        call("MISC::_RELEASE_OUTFIT_REQUEST", "h->", outfit)
        outfit = nil
    end
end
local give_back: (string) -> () = function() end -- the furniture, below
local function take_away(why: string)
    finish(why)
    hush(why)
    unprompt()
    release_outfit()
    give_back(why)
    if exists(baby) then
        call("PED::DELETE_PED", "buf->", buffer.fromstring(baby))
        log("Tomas is taken away: " .. why)
    end
    baby = nil
    if loaned then
        for _, p in { PICK_PACK, CARRY_PACK, FEED_PACK } do
            call("STREAMING::REMOVE_ANIM_DICT", "u32->", vise.joaat(p))
        end
        loaned = false
    end
    if stage ~= "none" then
        stage_is("none") -- one still on its way is taken in he()
    end
end
-- What became of the one asked for: false while on its way, then true and the thing if there is one.
local function arrived(): (boolean, any)
    if request == nil then
        return true, nil
    end
    local ok, state, h = pcall(vise.native.call, "VISE::_CREATE_RESULT", "u32->i32,h", request)
    if ok and state == 1 then
        return false, nil
    end
    call("VISE::_CREATE_RELEASE", "u32->", request)
    request = nil
    return true, if ok and state == 2 then h else nil
end

-- ---------------------------------------------------------------- when
-- The crib of the house, sought in a small box around its corner: the title's list ends at 256 things.
local function find_crib(): any
    local id = string.upper(vise.mm3_64(CRIB))
    local box = call("VOLUME::_CREATE_VOLUME_BY_HASH", "u32,v3,v3,v3->i32", vise.joaat("volbox"), HOME.x, HOME.y, HOME.z + 0.9, 0, 0, 0, 2.4, 2.4, 2.4)
    local set = call("ITEMSETS::CREATE_ITEMSET", "b->i32", true)
    local found = nil
    if box and set then
        for i = 0, math.min(call("0xD0BFF476779E8E5E", "i32,i32,i32->i32", box, set, 3) or 0, 256) - 1 do
            local item = call("ITEMSETS::GET_INDEXED_ITEM_IN_ITEMSET", "i32,i32->h", i, set)
            local e = item and call("MISC::_GET_OBJECT_FROM_INDEXED_ITEM", "h->h", item)
            if exists(e) and string.upper(tostring(call("ENTITY::GET_ENTITY_MODEL", "h->u64", e))) == id then
                found = e
            end
        end
    end
    if set then
        call("ITEMSETS::DESTROY_ITEMSET", "i32->", set)
    end
    if box then
        call("VOLUME::DELETE_VOLUME", "i32->", box)
    end
    return found
end
-- That list is not all that stands: it goes through the things with a part of their own (CObjectDynamicComponent) and through the first 4096 places of those
-- only (5B81710, D78C40), and after a long way round the crib was not in it for over a minute. The title's own question for one thing of a model at a
-- place looks through the world itself (2672050), as its hiding of a model does.
local function crib_stands(): boolean
    if find_crib() then
        tell("the title's crib", "in its list")
        return true
    elseif call("OBJECT::DOES_OBJECT_OF_TYPE_EXIST_AT_COORDS", "v3,f32,u64,b->b", HOME.x, HOME.y, HOME.z, 0.3, vise.mm3_64(CRIB), false) == true then
        tell("the title's crib", "stands, not in its list")
        return true
    end
    return false
end
-- The three that are moved, as they stood in every run (74 times the same): for when the list leaves one out.
local KNOWN = {
    { model = nil, x = HOME.x, y = HOME.y, z = HOME.z }, -- the crib
    { model = "0xC16ECDF2DC9CB6C5", x = -2354.108, y = -5526.080, z = 6.457 }, -- the teddy in it
    { model = "0xEBAE6580DA0AEC1E", x = -2354.020, y = -5526.622, z = 5.982 }, -- the plant
}
-- One of them by its model and place, or else whatever VISE finds in the title's store of things there.
local function known_thing(k: any): any
    local e = call("OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", "v3,f32,u64,b,b->h", k.x, k.y, k.z, 0.15, k.model or vise.mm3_64(CRIB), false, false)
    if exists(e) then
        return e
    end
    e = call("VISE::_POOL_FIND_NEAREST", "i32,f32,f32,f32,f32->h", 2, k.x, k.y, k.z, 0.15)
    return if exists(e) then e else nil
end
-- ---------------------------------------------------------------- the crib, what lies in it, and the plant
-- The title's own way to have a thing of a house elsewhere: it hides the one of the map by model and place, script objects left out
-- (CREATE_MODEL_HIDE_EXCLUDING_SCRIPT_OBJECTS; kept through streaming until the same place, radius and model are given back), and a script puts its own there.
local HIDE = 0.3 -- metres around the thing's own place
local moved = "none" -- none, asked, stands
local moved_at, moves, counted = 0, 0, 0
local things: { any } = {}
local late: { number } = {} -- asked for and no longer wanted
local function drop_late()
    for i = #late, 1, -1 do
        local ok, state, h = pcall(vise.native.call, "VISE::_CREATE_RESULT", "u32->i32,h", late[i])
        if not (ok and state == 1) then
            call("VISE::_CREATE_RELEASE", "u32->", late[i])
            if ok and state == 2 and exists(h) then
                call("OBJECT::DELETE_OBJECT", "buf->", buffer.fromstring(h))
            end
            table.remove(late, i)
        end
    end
end
-- The one place where the house gets its things back: switch, leaving, load, mission, fault, script end.
give_back = function(why: string)
    if moved == "none" then
        return
    end
    for _, t in things do
        if t.hidden then
            call("ENTITY::REMOVE_MODEL_HIDE", "v3,f32,u64,b->", t.x, t.y, t.z, HIDE, t.model, false)
            t.hidden = false
        end
        if t.request then
            table.insert(late, t.request)
            t.request = nil
        end
        if exists(t.ours) then
            call("OBJECT::DELETE_OBJECT", "buf->", buffer.fromstring(t.ours))
        end
        t.ours = nil
    end
    drop_late()
    log(string.format("SHIFT given back, %d things: %s", #things, why))
    things, moved = {}, "none"
end
-- What stands there: the crib, everything with its place in it (the teddy), and what stands in the plant's place.
local function seek_things(): boolean
    local id, crib = string.upper(vise.mm3_64(CRIB)), false
    local function take(e: any)
        local x, y, z, h = nil, 0, 0, 0
        if exists(e) then
            x, y, z, h = place(e)
        end
        if x == nil then
            return
        end
        local model = call("ENTITY::GET_ENTITY_MODEL", "h->u64", e)
        local name = string.upper(tostring(model))
        local kind = if name == id then "crib"
            elseif math.abs(x - HOME.x) < 0.43 and math.abs(y - HOME.y) < 0.75 and z > FLOOR + 0.2 and z < FLOOR + 1.3 then "in it"
            elseif math.sqrt((x - PLANT_AT[1]) ^ 2 + (y - PLANT_AT[2]) ^ 2) < 0.3 and z < FLOOR + 1.3 then "plant"
            else nil
        local known = false
        for _, t in things do
            known = known or t.name == name and math.abs(t.x - x) + math.abs(t.y - y) + math.abs(t.z - z) < 0.02
        end
        if kind and not known and #things < 12 then
            local a, b, c = call("ENTITY::GET_ENTITY_ROTATION", "h,i32->v3", e, 2)
            local to = if kind == "plant" then PLANT_TO[PLANT] else { 0, -SHIFT }
            table.insert(things, { kind = kind, model = model, name = name, x = x, y = y, z = z, turn = { a or 0, b or 0, c or 0 }, to = to })
            log(string.format("SHIFT thing %s: %s at %.3f %.3f %.3f h %.3f", kind, name, x, y, z, h))
            crib = crib or kind == "crib"
        end
    end
    for _, box_at in { { HOME.x, HOME.y }, PLANT_AT } do
        local box = call("VOLUME::_CREATE_VOLUME_BY_HASH", "u32,v3,v3,v3->i32", vise.joaat("volbox"), box_at[1], box_at[2], FLOOR + 0.8, 0, 0, 0, 1.0, 1.7, 1.7)
        local set = call("ITEMSETS::CREATE_ITEMSET", "b->i32", true)
        if box and set then
            for i = 0, math.min(call("0xD0BFF476779E8E5E", "i32,i32,i32->i32", box, set, 3) or 0, 256) - 1 do
                local item = call("ITEMSETS::GET_INDEXED_ITEM_IN_ITEMSET", "i32,i32->h", i, set)
                take(item and call("MISC::_GET_OBJECT_FROM_INDEXED_ITEM", "h->h", item))
            end
        end
        if set then
            call("ITEMSETS::DESTROY_ITEMSET", "i32->", set)
        end
        if box then
            call("VOLUME::DELETE_VOLUME", "i32->", box)
        end
    end
    for _, k in KNOWN do
        local have = false
        for _, t in things do
            have = have or math.abs(t.x - k.x) + math.abs(t.y - k.y) + math.abs(t.z - k.z) < 0.15
        end
        if not have then
            take(known_thing(k))
        end
    end
    if not crib then
        tell("the crib to be moved", "stands, but the title does not hand it out")
    end
    return crib
end
-- Twice a second while he is wanted. True: the crib stands where the mod wants it.
local function furniture(): boolean
    drop_late()
    if SHIFT == 0 then
        return true
    elseif moved == "none" then
        if moves >= 3 or #late > 0 then
            return false
        end
        things = {}
        if not seek_things() or #things ~= counted then -- twice the same: the room is all there
            counted = #things
            things = {}
            return false
        end
        moves += 1
        counted = 0
        for _, t in things do
            if t.to then -- asked for under the floor, as the bottle
                local got = call("VISE::_CREATE_OBJECT_TRACKED", "u64,v3,b->u32", t.model, t.x, t.y, FLOOR - 4, false)
                t.request = if type(got) == "number" and got ~= 0 then got else nil
            end
        end
        moved, moved_at = "asked", clock
    elseif moved == "asked" then
        local all = true
        for _, t in things do
            if t.request then
                local ok, state, h = pcall(vise.native.call, "VISE::_CREATE_RESULT", "u32->i32,h", t.request)
                if not (ok and state == 1) then
                    call("VISE::_CREATE_RELEASE", "u32->", t.request)
                    t.request = nil
                    t.ours = if ok and state == 2 and exists(h) then h else nil
                    if t.ours then
                        call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", h, false)
                        call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", h, true)
                    end
                end
            end
            all = all and (t.to == nil or exists(t.ours))
        end
        if all then -- in one frame: the map's away, ours there
            for _, t in things do
                call("ENTITY::CREATE_MODEL_HIDE_EXCLUDING_SCRIPT_OBJECTS", "v3,f32,u64,b->", t.x, t.y, t.z, HIDE, t.model, false)
                t.hidden = true
                if t.ours then
                    call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", t.ours, t.x + t.to[1], t.y + t.to[2], t.z, false, false, false, 0.0)
                    call("ENTITY::SET_ENTITY_ROTATION", "h,v3,i32,b->", t.ours, t.turn[1], t.turn[2], t.turn[3], 2, false)
                    call("ENTITY::SET_ENTITY_COLLISION", "h,b,b->", t.ours, true, true)
                    call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", t.ours, true)
                end
            end
            moved, moves = "stands", 0
            log(string.format("SHIFT stands, %d things, %.2f m", #things, SHIFT))
        elseif clock - moved_at > 10 then
            give_back("the title did not make them")
        end
    end
    return moved == "stands"
end
-- Ours still there? One gone: all back, and anew.
local function furniture_whole(): boolean
    for _, t in things do
        if t.to and not exists(t.ours) then
            return false
        end
    end
    return true
end

-- Epilogue VI says once a second how things stand; its note in the savegame is the second way to know.
vise.events.on("epilogue_vi:partner", function(what: any)
    if type(what) == "table" then
        heard = clock
        free_play = (what.lives or "") ~= "" or (what.starts or "") ~= "" or (what.place or "") ~= ""
    end
end)
local function epilogue(): boolean
    if clock - heard < 5 then
        tell("free play", if free_play then "yes, Epilogue VI says so" else "no, Epilogue VI says so")
        return free_play
    end
    local ok, _, text = pcall(vise.gameui.save_get, "Epilogue VI")
    local yes = ok and type(text) == "string" and string.find(";" .. text .. ";", "[^%w]on=1[^%w]") ~= nil
    tell("free play", if yes then "yes, by the note in the savegame" else "no, neither heard nor noted")
    return yes
end
-- Not now, for anything of ours in the house.
local function title_busy(): string?
    if vise.story.is_mission_active() then
        return "a mission runs"
    elseif call("ANIMSCENE::_IS_CUTSCENE_PLAYING", "->b") == true then
        return "a scene of the title plays"
    end
    return nil
end
-- Not now, for Lucia with him in her arms.
local function she_must_stop(): string?
    local ped = me()
    local busy = title_busy()
    if busy then
        return busy
    elseif ped == nil or call("PED::IS_PED_DEAD_OR_DYING", "h,b->b", ped, true) == true then
        return "she is down"
    elseif call("PLAYER::_GET_PLAYER_CHARACTER_HASH", "i32->u32", 0) ~= LUCIA or (holder and ped ~= holder) then
        return "somebody else is played"
    elseif call("STREAMING::IS_PLAYER_SWITCH_IN_PROGRESS", "->b") == true then
        return "a switch begins"
    elseif (call("PLAYER::GET_PLAYER_WANTED_LEVEL", "h->i32", ped) or 0) > 0 then
        return "she is wanted"
    elseif call("MOBILE::_IS_PED_MOBILE_PHONE_ACTIVE", "h->b", ped) == true then
        return "the phone is out"
    end
    local now = call("ENTITY::GET_ENTITY_HEALTH", "h->i32", ped) or 0
    if act and now < health then
        return "she is hurt"
    end
    health = now
    return nil
end

-- ---------------------------------------------------------------- he
local function make_ready(ped: string)
    call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", ped, true, true)
    call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", ped, true)
    call("PED::SET_PED_CAN_RAGDOLL", "h,b->", ped, false)
    call("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", ped, true)
    call("ENTITY::SET_ENTITY_COLLISION", "h,b,b->", ped, false, false)
    call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ped, true)
    call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", ped, false)
end
local crib_looked = -100
-- Twice a second.
local function he()
    local ped = me()
    local x, y = nil, 0
    if ped then
        x, y = place(ped)
    end
    local far = if x then math.sqrt((x - AT.x) ^ 2 + (y - AT.y) ^ 2) else 9999
    if request and want == "tomas" and stage ~= "asked" then -- no longer wanted while he was on his way
        local done, h = arrived()
        if done and exists(h) then
            call("PED::DELETE_PED", "buf->", buffer.fromstring(h))
        end
        return
    end
    if stage ~= "none" and stage ~= "asked" and not exists(baby) then -- a load, or the title took him
        log("he is gone, " .. stage)
        finish("he is gone")
        unprompt()
        release_outfit()
        baby = nil
        stage_is("none")
    end
    if far < FAR and clock - crib_looked > 2 then
        crib_looked = clock
        if moved == "stands" or crib_stands() then -- the hidden one is not sought
            crib_seen = clock
        end
    end
    local why = if not on then "switched off"
        elseif far > (if stage == "none" and moved == "none" then NEAR else FAR) then "far away"
        else title_busy() or (if not epilogue() then "no free play" elseif clock - crib_seen > 6 then "no crib" elseif moved == "stands" and not furniture_whole() then "the crib is gone" else nil)
    tell("Tomas", why or "wanted")
    if why then
        if stage ~= "none" or moved ~= "none" then
            take_away(why)
        end
        drop_late()
        if why == "far away" then
            tries, moves = 0, 0
        end
        return
    end
    if not furniture() then
        return
    end
    if stage == "none" then
        if tries >= 3 or request then
            return
        end
        tries += 1
        packs()
        local got = call("VISE::_CREATE_PED_TRACKED", "u64,v3,f32->u32", TOMAS, AT.x, AT.y, FLOOR - 4, 0)
        if type(got) == "number" and got ~= 0 then
            request, want = got, "tomas"
            stage_is("asked")
        end
    elseif stage == "asked" then
        local done, h = arrived()
        if done and exists(h) then
            baby = h
            make_ready(h)
            stage_is("dressing")
        elseif done then
            log("the title did not make him")
            stage_is("none")
        end
    elseif stage == "dressing" then
        if outfit == nil then
            local r = call("VISE::_REQUEST_MODEL_OUTFIT", "u64,u32->h", TOMAS, LOOK)
            outfit = if type(r) == "string" and r ~= string.rep("\0", 16) then r else nil
        elseif call("MISC::_HAS_OUTFIT_REQUEST_LOADED", "h->b", outfit) == true
            and call("INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED", "h,h,b->b", baby, outfit, false) == true then
            stage_is("settling")
        end
        if stage == "dressing" and clock - since > 15 then
            take_away("his clothes did not come") -- without them there is nothing to see of him
        end
    elseif stage == "settling" then
        if clock - since >= 2 and packs() then
            crib_loop(0)
            stage_is("placed")
        elseif clock - since > 20 then
            take_away("the clips did not come")
        end
    elseif stage == "placed" then
        if runs(baby, PICK_PACK, "baby_loop_thomas") then
            call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", baby, true)
            call("ENTITY::SET_ENTITY_ALPHA", "h,i32,b->", baby, 255, false)
            tries = 0
            stage_is("lies")
            log("Tomas lies in his crib")
        elseif clock - since > 3 then
            take_away("the clip does not take him")
        end
    elseif stage == "lies" and act == nil and not runs(baby, PICK_PACK, "baby_loop_thomas") and packs() then
        crib_loop(0)
        log("his clip was gone, it runs again")
    end
end

-- ---------------------------------------------------------------- she
local turning: any, closest = nil, 9
local function walk(x: number, y: number, h: number, ms: number)
    turning, closest = nil, 9
    local b = buffer.create(0x50)
    buffer.writef32(b, 0x00, x)
    buffer.writef32(b, 0x04, y)
    buffer.writef32(b, 0x08, STAND[3])
    buffer.writef32(b, 0x10, 1)
    buffer.writei32(b, 0x14, ms)
    buffer.writeu8(b, 0x18, 1)
    buffer.writef32(b, 0x1C, 0.05)
    buffer.writef32(b, 0x20, h)
    local part = {}
    for i = 0, 4 do
        part[i + 1] = buffer.readstring(b, i * 16, 16)
    end
    call("TASK::TASK_GO_STRAIGHT_TO_COORD", "h,h,h,h,h,h->", holder, table.unpack(part))
end
-- The things that stand around her place, by looking down on them. Only she passes them, and only while she walks there.
local function things_in_the_way(): { string }
    local found: { string } = {}
    for _, p in { { -2353.2, -5525.05 }, { -2352.95, -5525.05 }, { -2352.65, -5525.05 }, { -2353.2, -5525.2 }, { -2352.9, -5524.9 } } do
        local test = call("SHAPETEST::START_EXPENSIVE_SYNCHRONOUS_SHAPE_TEST_LOS_PROBE", "v3,v3,i32,h,i32->i32", p[1], p[2], 7.6, p[1], p[2], 5.7, -1, holder, 4)
        if type(test) == "number" and test ~= 0 then
            local hit, at, up, thing = buffer.create(16), buffer.create(16), buffer.create(16), buffer.create(16)
            call("SHAPETEST::GET_SHAPE_TEST_RESULT", "i32,buf,buf,buf,buf,b->i32", test, hit, at, up, thing, false)
            local h = buffer.tostring(thing)
            if buffer.readi32(hit, 0) ~= 0 and exists(h) and h ~= baby and string.upper(tostring(call("ENTITY::GET_ENTITY_MODEL", "h->u64", h))) ~= string.upper(vise.mm3_64(CRIB)) and table.find(found, h) == nil then
                table.insert(found, h)
            end
        end
    end
    return found
end
local function goal(): { number }
    return if SHIFT > 0 or APPROACH == "through" and #pushed > 0 then STAND else BESIDE
end
-- Straight into the lift: the loop before it has her only stand there (3.7 s), and both clips begin at the same places.
local lifts = 0
local function begin_lift(blend: number)
    lifts += 1
    quiet("she lifts him")
    speak("IG2_PICK_UP_BABY" .. (lifts - 1) % 2 + 1, "she lifts him")
    call("ENTITY::SET_ENTITY_COLLISION", "h,b,b->", holder, false, false)
    call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", baby, false)
    film("approach")
    lift_blend = blend
    both(PICK_PACK, "action", 0, 1, ONCE, ZERO, blend)
    act_is("lift")
end
local hold_clip = "carry_loop" -- what the two do in her arms
-- A pair of the carry pack where she stands.
local function pair(clip: string, how: number, blend: number)
    hold_clip = clip
    if carrying == "ours" then
        walks.pair(clip, how, blend)
    elseif carrying == nil then
        both(CARRY_PACK, clip, 0, 1, how, hold_point :: { number }, blend)
    end
    looked = clock + 0.5
end
local function in_arms(blend: number)
    hold_clip, next_idle = "carry_loop", clock + spread(HOLD_EVERY) * 0.5
    if hold_point == nil then -- so that she stays exactly where the lift leaves her
        local x, y, _, h = place(holder)
        hold_point = { x or STAND[1], y, FLOOR, math.deg(around(h - CARRY_TURN)) }
    end
    both(CARRY_PACK, "carry_loop", 0, 1, LOOP, hold_point :: { number }, blend)
    act_is("hold")
end
local function start()
    local ped = me()
    if ped == nil or act or stage ~= "lies" then
        return
    end
    holder, tape, low, pushed, hold_point, begun = ped, {}, 1, {}, nil, clock
    health = call("ENTITY::GET_ENTITY_HEALTH", "h->i32", ped) or 0
    call("WEAPON::SET_CURRENT_PED_WEAPON", "h,u32,b,i32,b,b,i32->", ped, 0xA2719263, true, 0, false, false, 4) -- empty hands
    if APPROACH == "through" then
        pushed = things_in_the_way()
        log(#pushed .. " things around her place let her pass")
    end
    local x, y = place(ped)
    if x and y > -5526.2 - SHIFT and x > -2353.3 then -- she is on the free side already
        act_is("arrive")
        local to = goal()
        walk(to[1], to[2], STAND[4], 5000)
    else
        act_is("walk")
        walk(FREE[1], FREE[2], STAND[4], 8000)
    end
end
-- Where the two are at this phase of the lift, from the way they took upwards.
local function way(p: number): any
    local a, b = tape[1], tape[#tape]
    for i = 2, #tape do
        if tape[i].p >= p then
            a, b = tape[i - 1], tape[i]
            break
        end
    end
    local f = if b.p > a.p then math.clamp((p - a.p) / (b.p - a.p), 0, 1) else 0
    local function mix(u: { number }, w: { number }): { number }
        return { u[1] + (w[1] - u[1]) * f, u[2] + (w[2] - u[2]) * f, u[3] + (w[3] - u[3]) * f, u[4] + around(w[4] - u[4]) * f }
    end
    return { hers = mix(a.hers, b.hers), his = mix(a.his, b.his) }
end
local function feed_start()
    carry_off("she feeds him") -- feeding keeps her where she stands
    local x, y, _, h = place(holder)
    if x == nil then
        return
    end
    local t = around(h - FEED[4]) -- the point is laid so that she stays where she is
    local ox, oy = turned(FEED[1], FEED[2], t)
    feed_point = { x - ox, y - oy, FEED[3], math.deg(t) }
    local hand = call("ENTITY::GET_ENTITY_BONE_INDEX_BY_NAME", "h,u32->i32", holder, vise.joaat("PH_R_Hand"))
    if exists(bottle) and type(hand) == "number" and hand >= 0 then
        call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", bottle, false)
        call("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->", bottle, holder, hand, GRIP[1], GRIP[2], GRIP[3], 0, 0, 0, false, false, false, false, 2)
        bottle_at = clock + 0.35 -- shown when her hand is up
    else
        log("feeding without a bottle: none was made")
    end
    unprompt()
    begun = clock
    film("feed")
    quiet("she feeds him")
    speak("IG4_FEED_BOTTLE1", "she feeds him")
    both(FEED_PACK, "dialogue_01", 0, 1, ONCE, feed_point :: { number }, 0.5)
    act_is("feed")
end
local function back_to_arms()
    hold_point = nil -- where she stands now
    in_arms(0.5)
    hide_bottle()
end
-- Broken off = two looks one after the other, 0.3 s apart, at which one of the two is not in the clip.
local function broken(pack: string, clip: string): boolean
    if clock - act_at < 0.8 or clock - looked < 0.3 then
        return false
    end
    looked = clock
    lost = if runs(holder, pack, clip .. "_lucia") and runs(baby, pack, clip .. "_thomas") then 0 else lost + 1
    return lost >= 2
end
local PLAYS = { -- the pack and clip of each part
    lift = { PICK_PACK, "action" }, hold = { CARRY_PACK, "carry_loop" },
    feed = { FEED_PACK, "dialogue_01" }, ["feed on"] = { FEED_PACK, "dialogue_02" }, ["feed out"] = { FEED_PACK, "exit_pocket" },
}
-- The last steps to her place, then the title's own turn. Measured in the game: she is there after 1.4 s, but the turn task begins later than 0.5 s;
-- standing still before that is no end of the turn (that cut it off, 1.16 left every time; with 1.6 s it was 0.12 to 0.54).
local function settled(to: { number }, spent: number): boolean
    local x, y, _, h = place(holder)
    if x == nil then
        return false
    end
    local off, aside = math.sqrt((x - to[1]) ^ 2 + (y - to[2]) ^ 2), math.abs(around(STAND[4] - h))
    local stands = halted(x, y, h)
    if turning == nil then
        local passed = off < 0.3 and off > closest + 0.01 -- she only shuffles on from here
        closest = math.min(closest, off)
        if not (off < 0.12 or passed or spent > 5 or stands and (spent > 2.5 or spent > 0.6 and off < 0.5)) then
            return false
        end
        if aside <= 0.1 then
            return true
        end
        log(string.format("she turns, %.2f to go, at %.2f m after %.2f s: %s", aside, off, spent, if off < 0.12 then "near" elseif passed then "passed it" elseif spent > 5 then "time" else "she stands"))
        call("TASK::TASK_ACHIEVE_HEADING", "h,f32,i32->", holder, STAND[4], 3000)
        turning = { at = clock, h = h }
        return false
    end
    local since, begun_to = clock - turning.at, math.abs(around(h - turning.h)) > 0.1
    return aside <= 0.1 or since > 3 or begun_to and stands or since > 1.5 and not begun_to
end
local function arrive(spent: number)
    local x, y, _, h = place(holder)
    if x == nil then
        return finish("she is nowhere")
    end
    if act == "walk" then
        local d = math.sqrt((x - FREE[1]) ^ 2 + (y - FREE[2]) ^ 2)
        if d < 0.3 or d < 0.6 and (spent > 8 or spent > 0.6 and halted(x, y, h)) then
            act_is("arrive")
            local to = goal()
            walk(to[1], to[2], STAND[4], 5000)
        elseif spent > 8 then
            finish(string.format("she can't get there, %.2f m short", d))
        end
        return
    end
    for _, thing in pushed do
        if exists(thing) then
            call("ENTITY::SET_ENTITY_NO_COLLISION_ENTITY", "h,h,b->", holder, thing, true) -- true: for this frame
        end
    end
    local to = goal()
    local off, aside = math.sqrt((x - STAND[1]) ^ 2 + (y - STAND[2]) ^ 2), around(STAND[4] - h)
    if APPROACH == "cut" then
        if spent <= 3 and math.sqrt((x - to[1]) ^ 2 + (y - to[2]) ^ 2) >= 0.3 then
            return
        end
    else
        local was = turning
        if not settled(to, if act == "turn" then 9 else spent) then
            if was == nil and turning and off <= 0.7 then
                act_is("turn")
            elseif turning and off > 0.7 then
                finish(string.format("she can't get there, %.2f m short", off))
            end
            return
        end
    end
    if off > 0.7 then
        return finish(string.format("she can't get there, %.2f m short", off))
    end
    log(string.format("she is there after %s: %.2f m (%.3f %.3f) and %.2f of a turn off", act, off, x - STAND[1], y - STAND[2], aside))
    begin_lift(if APPROACH == "cut" or off < 0.15 and math.abs(aside) < 0.15 then 0.25 else 0.6)
end
-- Asked for while she lifts him, so that it is there when it is wanted.
local function get_bottle()
    if feeding and bottle == nil and want ~= "bottle" and request == nil then
        local x, y = place(holder)
        local got = call("VISE::_CREATE_OBJECT_TRACKED", "u64,v3,b->u32", vise.mm3_64(BOTTLE), x or STAND[1], y, FLOOR - 4, false)
        request, want = if type(got) == "number" and got ~= 0 then got else nil, "bottle"
    elseif want == "bottle" and request then
        local done, h = arrived()
        if done and exists(h) then
            bottle = h
            call("ENTITY::SET_ENTITY_COLLISION", "h,b,b->", h, false, false)
            call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", h, true)
            call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", h, false)
        end
    end
end
-- ---- carrying
local function play_free(h: string, clip: string, how: number, blend: number, pack: string?)
    local b = buffer.create(0x90) -- no point and not "around it": the body goes on by itself
    buffer.writeu32(b, 0x08, vise.joaat(pack or CARRY_PACK))
    buffer.writeu32(b, 0x0C, vise.joaat(clip))
    buffer.writef32(b, 0x14, 1)
    buffer.writef32(b, 0x18, 1)
    if bit32.band(how, 16) ~= 0 then -- flag 16 alone masks nothing (read at 13956B0): the title names the mask, as in its own upper-body clip (47554CF). Without it her legs stand still
        buffer.writeu32(b, 0x1C, vise.joaat("BONEMASK_UPPERONLY"))
    end
    buffer.writef32(b, 0x20, blend)
    buffer.writef32(b, 0x24, 0.25)
    buffer.writei32(b, 0x28, -1)
    buffer.writeu32(b, 0x38, how)
    if bit32.band(how, 32) ~= 0 then
        buffer.writeu32(b, 0x40, 1)
    end
    buffer.writef32(b, 0x50, -1)
    call("TASK::PLAY_ENTITY_SCRIPTED_ANIM", "h,buf->", h, b)
end
local function house(): number
    return call("INTERIOR::GET_INTERIOR_AT_COORDS", "v3->i32", AT.x + 1, AT.y, FLOOR + 1) or 0
end
-- Where somebody is, and his three axes (right, ahead, up), in the world.
local function frame(h: string): ({ number }?, { { number } })
    local p, m = {}, {}
    for i, at in { { 0, 0, 0 }, { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } } do
        local x, y, z = call("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", "h,v3->v3", h, at[1], at[2], at[3])
        if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then
            return nil, {}
        end
        p[i] = { x, y, z }
        if i > 1 then
            local a, b, c = x - p[1][1], y - p[1][2], z - p[1][3]
            local long = math.max(math.sqrt(a * a + b * b + c * c), 1e-6)
            m[i - 1] = { a / long, b / long, c / long }
        end
    end
    return p[1], m
end
local function dot(a: { number }, b: { number }): number
    return a[1] * b[1] + a[2] * b[2] + a[3] * b[3]
end
local function less(a: { number }, b: { number }): { number }
    return { a[1] - b[1], a[2] - b[2], a[3] - b[3] }
end
local BACK = { "SKEL_Spine5", "SKEL_Spine4", "SKEL_Spine3" } -- the top of her back: it carries both arms and is moved by the clip and by her steps alike.
-- Not her hand: his own clip moves him with her arm already (his place beside hers stays the same through the whole clip), on the hand it would count twice.
local function bone_of(h: string, name: string): number
    local i = call("ENTITY::GET_ENTITY_BONE_INDEX_BY_NAME", "h,u32->i32", h, vise.joaat(name))
    return if type(i) == "number" then i else -1
end
-- Ties him to this bone so that he stays exactly where and how he is now. Read in the title (3C36900, 4FAA920): the offset and the turn are in the bone's
-- own axes, the turn in radians, order 2 = Rz * Rx * Ry; her size (0.94) shrinks the offset too; he is put there within the call. So: first
-- without offset, which shows the bone's place and axes, then with it, then with her size taken out.
local function tie_to(bone: number): string?
    local was, his = frame(baby)
    if was == nil then
        return "his place can't be read"
    end
    local function pin(o: { number }, t: { number }): ({ number }?, { { number } })
        call("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->", baby, holder, bone, o[1], o[2], o[3], t[1], t[2], t[3], false, false, false, false, 2)
        return frame(baby)
    end
    local from, its = pin({ 0, 0, 0 }, { 0, 0, 0 })
    if from == nil then
        return "the bone can't be read"
    end
    local way_to = less(was, from)
    local far = math.sqrt(dot(way_to, way_to))
    if far > 1 or far < 0.02 then
        return string.format("the bone is %.2f m from him", far)
    end
    local o = { dot(its[1], way_to), dot(its[2], way_to), dot(its[3], way_to) }
    local t = { math.asin(math.clamp(dot(its[3], his[2]), -1, 1)), math.atan2(-dot(its[3], his[1]), dot(its[3], his[3])), math.atan2(-dot(its[1], his[2]), dot(its[2], his[2])) }
    local now = pin(o, t)
    if now == nil then
        return "his place can't be read"
    end
    local got = less(now, from)
    local size = math.sqrt(dot(got, got)) / far
    if size < 0.5 or size > 1.5 then
        return string.format("put at %.2f of the way", size)
    end
    local there, axes = pin({ o[1] / size, o[2] / size, o[3] / size }, t)
    if there == nil then
        return "his place can't be read"
    end
    local left = less(there, was)
    local off = math.sqrt(dot(left, left))
    local leans = math.min(dot(axes[1], his[1]), dot(axes[2], his[2]), dot(axes[3], his[3]))
    if off > 0.02 or leans < 0.995 then
        return string.format("%.3f m off, turned %.3f", off, leans)
    end
    log(string.format("CARRY tied to bone %d: at %.3f %.3f %.3f, turn %.2f %.2f %.2f, her size %.3f, moved by %.4f m", bone, o[1] / size, o[2] / size, o[3] / size, t[1], t[2], t[3], size, off))
    return nil
end
local function carry_on()
    local x, y, z, h = place(holder)
    local a, b, c, d = place(baby)
    if x == nil or a == nil then
        return
    end
    if WAY == "title" then
        if walks.asked == nil then
            walks = { asked = clock }
            call("TASK::_REQUEST_CARRIABLE_CONFIG", "u32,h->", SETUP, holder)
        end
        if call("TASK::_HAS_REQUESTED_CARRIABLE_CONFIG_LOADED", "u32,h->b", SETUP, holder) ~= true then
            if clock - walks.asked > 5 then
                walks.refused = true
                log("CARRY the title does not load this setup")
            end
            return
        end
    end
    local r, f, u = call("ENTITY::GET_OFFSET_FROM_ENTITY_GIVEN_WORLD_COORDS", "h,v3->v3", holder, a, b, c)
    if type(r) ~= "number" or math.abs(r) > 1 or math.abs(f) > 1 or math.abs(u) > 1.2 then
        r, f, u = -0.138, 0.141, 0.183 -- a run in the game
    end
    local aside = around(d - h)
    call("TASK::CLEAR_PED_TASKS", "h,b,b->", holder, true, false)
    call("ENTITY::SET_ENTITY_COLLISION", "h,b,b->", holder, true, true)
    walks = { from = { x, y, z, h }, last = { x, y, z }, said = clock, house = house(), at = { r, f, u, aside }, fixes = 0, began = clock }
    carrying = WAY
    if WAY == "title" then
        call("TASK::TASK_CARRIABLE", "h,u32,h,u32,i32->", baby, SETUP, holder, vise.joaat("human_left_hand"), 0)
    else
        local tied = false
        for _, name in { BACK[1], BACK[2], BACK[3], "her own place" } do -- the last one as before: he does not follow her back then
            local own = name == "her own place"
            local bone = if own then -1 else bone_of(holder, name)
            if (own or bone >= 0) and not tied then
                local why = tie_to(bone)
                tied = why == nil
                walks.back = if tied and not own then bone else nil
                log(string.format("CARRY %s: %s", name, why or "holds him"))
                if why then -- back to where he was, for the next one
                    call("ENTITY::DETACH_ENTITY", "h,b,b->", baby, false, false)
                    call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", baby, a, b, c, false, false, false, 0.0)
                    call("ENTITY::SET_ENTITY_ROTATION", "h,v3,i32,b->", baby, 0, 0, d, 2, false)
                end
            end
        end
        if not tied then -- nothing could be measured
            call("ENTITY::ATTACH_ENTITY_TO_ENTITY", "h,h,i32,v3,v3,b,b,b,b,i32->", baby, holder, -1, r, f, u, 0, 0, aside, false, false, false, false, 2)
        end
        walks.pair = function(clip: string, how: number, blend: number)
            play_free(holder :: string, clip .. "_lucia", how + 16 + 32, blend) -- upper body, second slot: the stick moves her
            play_free(baby, clip .. "_thomas", how + 8, blend)
        end
        walks.pair("carry_loop", LOOP, 0.25)
    end
    hold_clip = "carry_loop"
    log(string.format("CARRY on, %s, he at %.3f %.3f %.3f turn %.2f, house %d, limit %s, leave %s", WAY, r, f, u, aside, walks.house, LIMIT, LEAVE))
end
-- He goes back from where she stands at the crib, along the way of the lift.
local function lay_now()
    carry_off("she lays him down")
    unprompt()
    local to = tape[#tape].hers
    call("ENTITY::SET_ENTITY_COLLISION", "h,b,b->", holder, false, false)
    call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", holder, to[1], to[2], to[3], false, false, false, 0.0)
    call("ENTITY::SET_ENTITY_HEADING", "h,f32->", holder, to[4])
    low = 1
    both(PICK_PACK, "action", 0.98, -1, ONCE, ZERO, 0.25)
    act_is("lay")
end
local function over(x: number, y: number, z: number, step: number): string?
    local room = call("INTERIOR::GET_INTERIOR_FROM_ENTITY", "h->i32", holder) or 0
    walks.room = room
    if LIMIT == "title" then
        walks.out = if room ~= walks.house then (walks.out or 0) + step else 0
        return if walks.out > 0.2 then string.format("out of the interior, %d", room) else nil
    elseif z < FLOOR + 0.94 - DOWN then
        return string.format("down a stair or over the rail, interior %d", room)
    elseif math.sqrt((x - AT.x) ^ 2 + (y - AT.y) ^ 2) > 25 then
        return "too far from the house"
    end
    return nil
end
local walked = 0
-- Every frame while she walks with him.
local function carried(spent: number)
    local step = clock - walked
    walked = clock
    local x, y, z, h = place(holder)
    if x == nil then
        return finish("she is nowhere")
    end
    local l = walks.last
    local jump = math.sqrt((x - l[1]) ^ 2 + (y - l[2]) ^ 2 + (z - l[3]) ^ 2)
    walks.last = { x, y, z }
    if jump > 2.5 then
        return finish(string.format("she was put elsewhere, %.1f m", jump))
    elseif call("CAMERA::IS_SCREEN_FADED_OUT", "->b") == true then
        return finish("the picture went dark")
    elseif call("PED::IS_PED_RAGDOLL", "h->b", holder) == true then
        return finish("she fell")
    elseif call("PED::IS_PED_ON_FOOT", "h->b", holder) ~= true then
        return finish("she is not on foot")
    end
    call("PED::SET_PED_MAX_MOVE_BLEND_RATIO", "h,f32->", holder, 1.0) -- a walk at most
    call("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, SPRINT, true) -- for this frame
    call("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, JUMP, true)
    local speed = call("ENTITY::GET_ENTITY_SPEED", "h->f32", holder) or 0
    walks.top = math.max(walks.top or 0, speed)
    local out = over(x, y, z, step)
    if clock - walks.said >= 0.5 then
        walks.said = clock
        local a, b, c = place(baby)
        local r, f, u = call("ENTITY::GET_OFFSET_FROM_ENTITY_GIVEN_WORLD_COORDS", "h,v3->v3", holder, a or 0, b, c)
        local parts = ""
        for name, bone in { back = walks.back or -1, hand = bone_of(holder, "SKEL_L_Hand"), hips = bone_of(holder, "SKEL_Pelvis") } do
            if bone >= 0 then
                local i, j, k = call("ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE", "h,i32->v3", holder, bone)
                if type(i) == "number" then
                    i, j, k = call("ENTITY::GET_OFFSET_FROM_ENTITY_GIVEN_WORLD_COORDS", "h,v3->v3", holder, i, j, k)
                    parts ..= string.format(" %s %.3f %.3f %.3f", name, i or 9, j or 9, k or 9)
                end
            end
        end
        log("CARRY bones" .. parts)
        log(string.format("CARRY at %.2f %.2f %.2f h %.2f speed %.2f top %.2f interior %d | he %.3f %.3f %.3f tied %s state %s | clips %s %s", x, y, z, h, speed, walks.top, walks.room or -1, r or 9, f or 9, u or 9,
            tostring(call("ENTITY::IS_ENTITY_ATTACHED", "h->b", baby)), tostring(call("ENTITY::GET_CARRIABLE_ENTITY_STATE", "h->i32", baby)), tostring(runs(holder, CARRY_PACK, hold_clip .. "_lucia")), tostring(runs(baby, CARRY_PACK, hold_clip .. "_thomas"))))
    end
    if out then
        log(string.format("CARRY over the limit at %.2f %.2f %.2f: %s", x, y, z, out))
        if LEAVE == "lay" then
            walks.last = nil
            return lay_now()
        end
        return finish("over the limit: " .. out)
    end
    if carrying == "ours" then
        if STEPS and hold_clip == "carry_loop" then -- his own for standing and walking
            local want_step = if speed > 0.3 then 2 else 1
            if walks.step ~= want_step and call("STREAMING::HAS_ANIM_DICT_LOADED", "u32->b", vise.joaat(STEPS[want_step][1])) == true then
                walks.step = want_step
                play_free(baby, STEPS[want_step][2], LOOP + 8, 0.3, STEPS[want_step][1])
            elseif walks.step ~= want_step then
                call("STREAMING::REQUEST_ANIM_DICT", "u32->", vise.joaat(STEPS[want_step][1]))
            end
        end
        if clock - walks.began > 0.8 and clock - looked > 0.5 then
            looked = clock
            local hers = runs(holder, CARRY_PACK, hold_clip .. "_lucia")
            local his = walks.step ~= nil and hold_clip == "carry_loop" or runs(baby, CARRY_PACK, hold_clip .. "_thomas")
            if not (hers and his) then
                walks.fixes += 1
                log(string.format("CARRY clip lost, hers %s his %s, begun again", tostring(hers), tostring(his)))
                if walks.fixes > 5 then
                    return finish("the carrying clip does not stay")
                end
                walks.pair("carry_loop", LOOP, 0.25)
                hold_clip = "carry_loop"
            end
        end
    elseif clock - walks.began > 2 and call("ENTITY::IS_ENTITY_ATTACHED", "h->b", baby) ~= true then
        return finish("the title does not carry him")
    end
    local by = math.sqrt((x - STAND[1]) ^ 2 + (y - STAND[2]) ^ 2) < 1.9 -- near enough to walk back by herself, when the time is over
    local a, b, c = place(baby)
    if a and at_crib(x, y, z, h) then
        offer_at_crib("LAY DOWN")
    else
        unprompt_first()
    end
    get_bottle()
    if a and feeding and packs() and (bottle ~= nil or want == "bottle" and request == nil) then
        offer_second("FEED", a, b, c)
    else
        unprompt_second()
    end
    if pressed == "FEED" then
        pressed = nil
        return feed_start()
    elseif pressed == "LAY DOWN" or spent > ARMS then
        pressed, begun = nil, clock
        quiet("she lays him down")
        unprompt()
        if #tape < 20 or tape[1].p > 0.2 then
            return finish("no way back was seen, he is laid down at once")
        elseif not by then
            return lay_now()
        end
        local to = tape[#tape].hers
        walk(to[1], to[2], to[4], 5000)
        act_is("return")
    end
end
local function returning(spent: number)
    local x, y, _, h = place(holder)
    local to = tape[#tape].hers
    local d = if x then math.sqrt((x - to[1]) ^ 2 + (y - to[2]) ^ 2) else 9
    if settled(to, spent) then
        log(string.format("CARRY back at the crib after %.1f s: %.2f m and %.2f of a turn off", spent, d, around(h - to[4])))
        lay_now()
    end
end
-- In her arms: in turn one of the title's seven pairs, clips and words together, and every third time TALK with his answer.
local function sounds_in_arms()
    if hold_clip ~= "carry_loop" and runs(baby, CARRY_PACK, hold_clip .. "_thomas") and phase(baby, CARRY_PACK, hold_clip .. "_thomas") >= 0.98 then
        log(string.format("SOUND clip %s over", hold_clip))
        pair("carry_loop", LOOP, 0.4)
        next_idle = clock + spread(HOLD_EVERY)
    elseif SOUND and hold_clip == "carry_loop" and speaking == nil and clock >= next_idle then
        next_idle = clock + spread(HOLD_EVERY)
        idle_turn += 1
        if idle_turn % 3 == 0 then
            speak("TALK", "she talks to him", nil, nil, "TALK_TOMMY_RESP")
        else
            local n = (idle_turn - idle_turn // 3 - 1) % 7 + 1
            speak("IG3_CARRY_IDLE" .. n, "in her arms", function()
                pair("carry_idle_0" .. n, ONCE, 0.4)
            end)
        end
    end
end
local function holding(spent: number)
    sounds_in_arms()
    if carrying then
        return carried(spent)
    elseif spent > 0.6 and film_end == nil and not walks.refused then
        walked = clock
        carry_on()
    end
    if film_end and spent > 0.3 and phase(baby, CARRY_PACK, "carry_loop_thomas") > 0.35 then
        film(nil)
    end
    get_bottle()
    local x, y, z = place(baby)
    if x and film_end == nil then -- both, all the time; nothing is fed without a press
        local hx, hy, hz, hh = place(holder)
        if walks.refused or hx and at_crib(hx, hy, hz, hh) then -- refused: she can't walk, she stands at the crib
            offer_at_crib("LAY DOWN")
        else
            unprompt_first()
        end
        if feeding and packs() and (bottle ~= nil or want == "bottle" and request == nil) then
            offer_second("FEED", x, y, z)
            if pressed == "FEED" then
                pressed = nil
                return feed_start()
            end
        else
            unprompt_second()
        end
    end
    if pressed == "LAY DOWN" or spent > ARMS then
        quiet("she lays him down")
        pressed, begun = nil, clock
        unprompt()
        if #tape < 20 or tape[1].p > 0.2 then
            return finish("no way back was seen, he is laid down at once")
        end
        low = 1
        both(PICK_PACK, "action", 0.98, -1, ONCE, ZERO, 0.25)
        act_is("lay")
    end
end
-- Backwards the clip leaves both where they are: they are put along the way of the lift, frame by frame.
local function laying(spent: number)
    if runs(baby, PICK_PACK, "action_thomas") and runs(holder, PICK_PACK, "action_lucia") then
        local p = phase(baby, PICK_PACK, "action_thomas")
        low = math.min(low, p)
        local w = way(p)
        for h, at in { [holder :: string] = w.hers, [baby] = w.his } do
            call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", h, at[1], at[2], at[3], true, true, false, 0.0) -- first true: the clip goes on
            call("ENTITY::SET_ENTITY_HEADING", "h,f32->", h, at[4])
        end
    end
    if low <= 0.03 then
        finish("he is laid down")
    elseif broken(PICK_PACK, "action") then
        finish("broken off")
    elseif spent > 20 then
        finish("laying down took too long")
    end
end
-- Every frame while she has to do with him.
local function she()
    call("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, 0xDB096B85, true) -- no crouching with him, for this frame: INPUT_DUCK (VISE ui_kit_game.luau:54; on foot the only one; B in the layout "Standard", L3 in "Classic")
    local spent = clock - act_at
    if act == "walk" or act == "arrive" or act == "turn" then
        return arrive(spent)
    elseif act == "lay" then
        return laying(spent)
    end
    local now = PLAYS[act :: string]
    if act == "return" then
        return returning(spent)
    elseif act == "hold" then
        if carrying then
            return holding(spent)
        end
        now = { CARRY_PACK, hold_clip }
    end
    if broken(now[1], now[2]) then
        return finish("broken off")
    end
    local p = phase(baby, now[1], now[2] .. "_thomas")
    if act == "lift" then
        get_bottle()
        if film_end and p > 0.12 then
            film(nil)
        end
        if runs(baby, PICK_PACK, "action_thomas") and spent > lift_blend + 0.1 then -- not the way she glides in
            local x, y, z, h = place(holder)
            local a, b, c, d = place(baby)
            if x and a and (#tape == 0 or p > tape[#tape].p) and #tape < 4000 then
                table.insert(tape, { p = p, hers = { x, y, z, h }, his = { a, b, c, d } })
            end
            if p >= 0.98 then
                return in_arms(0.4)
            end
        end
        if spent > 20 then
            finish("the lift took too long")
        end
    elseif act == "hold" then
        holding(spent)
    elseif act == "feed" or act == "feed on" then
        if bottle_at and clock >= bottle_at and exists(bottle) then
            call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", bottle, true)
            bottle_at = nil
        end
        if film_end and spent > 0.3 and p > 0.12 then
            film(nil)
        end
        if spent > 0.8 and p >= 0.98 or spent > 60 then
            log(string.format("%s took %.1f s", now[2], spent))
            if act == "feed" then
                both(FEED_PACK, "dialogue_02", 0, 1, ONCE, feed_point :: { number }, 0.25)
                speak("IG4_FEED_BOTTLE2", "she feeds him on", nil, true)
                return act_is("feed on")
            end
            film("back")
            both(FEED_PACK, "exit_pocket", 0, 1, ONCE, feed_point :: { number }, 0.25) -- she puts the bottle away
            act_is("feed out")
        end
    elseif act == "feed out" then
        if p > 0.38 and exists(bottle) then
            call("ENTITY::SET_ENTITY_VISIBLE", "h,b->", bottle, false)
        end
        if spent > 0.8 and p >= 0.98 or spent > 15 then
            back_to_arms()
        end
    end
end
-- Does she look at the crib, within 60 degrees?
-- Six times a second, while nothing is going on: is he offered?
-- Does she crouch? Her hips against her own place: -0.03 m standing, -0.48 m crouched.
local function crouches(ped: string): boolean
    local bone = bone_of(ped, "SKEL_Pelvis")
    if bone < 0 then
        return false
    end
    local _, _, z = place(ped)
    local _, _, hips = call("ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE", "h,i32->v3", ped, bone)
    return type(z) == "number" and type(hips) == "number" and hips - z < -0.25
end
local function offer_him()
    if act then
        return
    end
    local ped = me()
    local x, y, z, h = nil, 0, 0, 0
    if ped and stage == "lies" then
        x, y, z, h = place(ped)
    end
    local may = x ~= nil and at_crib(x, y, z, h) and she_must_stop() == nil
        and call("PED::IS_PED_ON_FOOT", "h->b", ped) == true and not GameUI.is_menu_open() and packs() and not crouches(ped)
    if may then
        offer_at_crib("PICK UP")
    else
        unprompt()
    end
end

-- ---------------------------------------------------------------- the menu
local bridge = MenuBridge.new()
local page = bridge:add_menu("tomas_test", "Tomas (test)", "Tomas at Key Lento " .. VERSION)
page:add_toggle("on", "Tomas at Key Lento", "On: he lies in his crib while the epilogue's free play runs, and Lucia can pick him up.", on, function(now)
    on, tries, moves = now, 0, 0
    vise.storage.set("on", now)
    page:set_toggle("on", now)
end)
page:add_toggle("feeding", "Feeding", "On: with him in her arms, a second prompt offers the bottle. Only when you press it.", feeding, function(now)
    feeding = now
    vise.storage.set("feeding", now)
    page:set_toggle("feeding", now)
end)

local half, synced, faults, quick = 0, 0, 0, 0
local timer: number?, stood = nil, 0 -- the game's own clock stands in the pause menu
local function guarded(what: string, f: () -> ())
    local ok, why = pcall(f)
    if ok then
        return
    end
    faults += 1
    if faults <= 5 then
        log("FAULT in " .. what .. ": " .. tostring(why))
    end
    pcall(finish, "a fault")
    if faults == 20 then -- better none than a mess
        on = false
    end
end
vise.on_tick(function(dt: number)
    local step = if dt > 0 and dt < 0.25 then dt else 1 / 60
    synced += step
    GameUI.update()
    bridge:poll()
    if bridge:is_dirty() and synced >= 0.25 then
        synced = 0
        bridge:sync(false)
    end
    if not vise.native.available() then
        return
    end
    local now = call("MISC::GET_GAME_TIMER", "->i32")
    stood = if type(now) == "number" and now == timer then stood + step else 0
    timer = if type(now) == "number" then now else nil
    if stood > 0.1 then -- paused: no clip moves, so nothing is judged and no time passes
        return
    end
    if clock == 0 then -- the place for the prompt's words, while there still is one
        pcall(function()
            (vise.gameui :: any).text_set(OWN, "-")
        end)
    end
    clock += step
    half += step
    quick += step
    if film_end and clock > film_end then
        film(nil)
    end
    if act == nil and pressed then
        local what = pressed
        pressed = nil
        unprompt()
        if what == "PICK UP" and she_must_stop() == nil then
            guarded("start", start)
        end
    end
    if act then
        guarded("she", function()
            local why = if not exists(baby) then "he is gone" else she_must_stop()
            if why then
                finish(why)
            else
                she()
            end
        end)
    end
    if act == nil and stage == "lies" then
        guarded("steady", steady)
    end
    guarded("sounds", sounds)
    if act == nil and want == "bottle" then -- one that came too late
        guarded("bottle", function()
            local done, h = arrived()
            if done then
                want = nil
                if exists(h) then
                    call("OBJECT::DELETE_OBJECT", "buf->", buffer.fromstring(h))
                end
            end
        end)
    end
    if half >= 0.5 then
        half = 0
        guarded("he", he)
    end
    if quick >= 0.15 then
        quick = 0
        guarded("offer", offer_him)
        guarded("sounds in the crib", sounds_in_crib)
    end
end)
if vise.on_unload then
    vise.on_unload(function()
        if not vise.native.available() then
            return
        end
        local kind = want
        pcall(take_away, "the script ends")
        drop_late()
        local done, h = arrived()
        if done and exists(h) then -- it came in this moment
            call(if kind == "tomas" then "PED::DELETE_PED" else "OBJECT::DELETE_OBJECT", "buf->", buffer.fromstring(h))
        end
        -- Nobody asks again after this, and VISE keeps a script's requests beyond its end (64 places for all scripts together): let go of the rest.
        -- The title still makes what was on its way, 4 m under the floor; VISE has no call that stops it.
        if request then
            table.insert(late, request)
            request = nil
        end
        for _, t in things do -- only if taking away failed on its way there
            if t.request then
                table.insert(late, t.request)
                t.request = nil
            end
        end
        if #late > 0 then
            log(#late .. " still on its way, let go of")
        end
        for _, id in late do
            call("VISE::_CREATE_RELEASE", "u32->", id)
        end
        table.clear(late)
    end)
end
log("ready, " .. VERSION .. ", " .. APPROACH .. (if SHIFT > 0 then string.format(", SHIFT %.2f, plant %s", SHIFT, PLANT) else ""))
