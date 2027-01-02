-- A pretend title for scripts/epilogue_vi.luau. Run first, then the script, then cases.luau.
World = { faded = true, mission = false, tags = {}, on = {}, flags = {}, homes = {}, places = {}, bank = 100000, x = 0, y = 0, blob = nil, gen = 0, store = {}, hints = {}, pages = {}, unknown = {} }
local W = World
-- Where the title's program lies: PengVIn's place, or BASE = another one before this file (Windows puts it where it likes); BASE = false: VISE does not say.
local HOME = 0x140000000
W.base = if BASE == nil then HOME else BASE
local function joaat(s) local h = 0
  for i = 1, #s do h = bit32.band(h + string.byte(string.lower(s), i), 0xFFFFFFFF) h = bit32.band(h + bit32.lshift(h, 10), 0xFFFFFFFF) h = bit32.bxor(h, bit32.rshift(h, 6)) end
  h = bit32.band(h + bit32.lshift(h, 3), 0xFFFFFFFF) h = bit32.bxor(h, bit32.rshift(h, 11)) return bit32.band(h + bit32.lshift(h, 15), 0xFFFFFFFF) end
local N = {}
N["0x4EF42D5028285F5F"] = function(lo, hi) return W.on[lo .. hi] == true end
N["0x7467DC6EF5A16C74"] = function(lo, hi, on) W.on[lo .. hi] = on end
N["0x9F423A432B425A7F"] = function(n) return W.flags[n] or 0 end
N["0xF7049FB4CE6EA969"] = function(n, f) W.flags[n] = bit32.bor(W.flags[n] or 0, bit32.lshift(1, f)) end
N["0xC663AE0D5D968A80"] = function(n, f) W.flags[n] = bit32.band(W.flags[n] or 0, bit32.bnot(bit32.lshift(1, f))) end
N["0x0430B50DC8065BD9"] = function() return W.faded end
N["0xD0D3FDB70A5FEE95"] = function(t) return W.tags[t] == true or (t == joaat("FlowChapter1Complete") and not W.new) end
N["0x8E1A2837A38068D9"] = function(id) return W.homes[id] == true end
N["0x3A5FF20611E0852E"] = function(b, n) assert(n == 1) W.homes[buffer.readu32(b, 0)] = true end
N["0x95B2FC8B4221753B"] = function(b, n) assert(n == 1) W.homes[buffer.readu32(b, 0)] = false end
N["0xDB9375109C264048"] = function(b) W.tags[buffer.readu32(b, 0)] = true end
-- Orders for a map state. W.partsfor: as the title has it, read from its program: an order (with "at once") is taken in the next frame, and its
-- parts are there W.partsfor seconds later. A place the title has not loaded yet (W.unloaded) keeps the order; once it is loaded, the order is
-- taken only when the title's own test agrees (here: half a second after the picture) or in a frame in which it is forced.
-- W.never: a state whose parts never come. W.loading: the loading picture is up.
W.targets, W.begun, W.timid, W.forced, W.bright = {}, {}, {}, 0, 0
N["0xEB259A73699446F5"] = function(_, place, way, _, now) assert(now == true) if W.partsfor then W.targets[place] = way W.begun[place] = nil W.timid[place] = W.unloaded == true else W.places[place] = way end end
N["0xE52EA7D1124F58AF"] = function(_, place) W.targets[place], W.begun[place], W.places[place] = nil, nil, nil end
N["0xD27A19DCD53DA5DB"] = function(place) return (if W.begun[place] then W.targets[place] else W.places[place]) or 0 end
-- "Still to come" is only true from the moment an order is taken: one that is merely listed is not told of. Read from the title's program.
N["0x6D433D5A67282592"] = function(place) return W.begun[place] ~= nil and W.places[place] ~= W.targets[place] end
N["0xB3F14DF572966FCA"] = function() assert(W.loading or W.black or W.athome, "forced in plain sight") W.force = true W.forced += 1 end
N["0x13280013DA93A704"] = function(place) return W.targets[place] or W.places[place] or 0 end
N["0x6F9A64F38E2B40A7"] = function() return W.loading == true end
local function map_states(step)
  W.bright = if W.loading or W.black then 0 else W.bright + step
  for place, way in W.targets do
    if W.begun[place] then W.begun[place] += step if W.begun[place] >= W.partsfor and place ~= W.never then W.places[place] = way end
    elseif not W.unloaded and not (W.idle and W.loading) and (not W.timid[place] or W.force or W.bright > 0.5) then W.begun[place] = 0 end
  end
  W.force = false
  -- The title is done loading (W.ending): its picture goes once nobody asks for the dark any more, ours included. W.hasty: it does not wait.
  if W.ending and (W.hasty or not W.black) then W.loading, W.ending = false, false end
end
N["0x622C67FF3C2BDB16"] = function(n) assert(type(n) == "number") W.tags[n] = nil end -- the number itself; the title does nothing with a block
W.seen = {}
N["0xABB2FEE2751F2952"] = function(id) return W.seen[id] == true end
N["0x480014E54CD33903"] = function(id, on) assert(type(on) == "boolean") W.seen[id] = on end
N["PAD::IS_CONTROL_PRESSED"] = function(_, what) return W.stick == what end
N["HUD::_SET_ENTITY_LIST_MENU_HIGHLIGHT"] = function(row) W.lit = row end
N["PLAYER::PLAYER_PED_ID"] = function() return "player" end
N["PED::GET_VEHICLE_PED_IS_USING"] = function() return nil end
N["ENTITY::DOES_ENTITY_EXIST"] = function(h) return h == "player" or h == "them" or h == "HER" or W.props ~= nil and W.props[h] ~= nil end
N["ENTITY::FREEZE_ENTITY_POSITION"] = function(h, on) if h == "player" then W.frozen = on return end W.props[h].frozen = on end
N["OBJECT::DELETE_OBJECT"] = function(b) W.props[buffer.tostring(b)] = nil end
N["VISE::_CREATE_OBJECT_TRACKED"] = function(model, x, y, z) W.asked_for = (W.asked_for or 0) + 1 if W.noprops then return 0 end W.coming = { model = model, x = x, y = y, z = z, wait = 2 } return 5 end
N["VISE::_CREATE_RESULT"] = function() local c = W.coming if c == nil then return 0, nil end c.wait -= 1 if c.wait > 0 then return 1, nil end W.coming = nil W.made = (W.made or 0) + 1 local h = string.format("prop%012d", W.made) W.props = W.props or {} W.props[h] = c return 2, h end
N["VISE::_CREATE_RELEASE"] = function() W.coming = nil end
N["ENTITY::GET_ENTITY_COORDS"] = function() return W.x + (if W.still then 0 else (W.ticks or 0) // 10 % 7), W.y, W.z or 0 end -- the player walks up and down
N["VISE::_BANK_DEBIT"] = function(n) if W.busybank then return -1 end if W.bank < n then return 0 end W.bank -= n return n end
N["VISE::_ADD_CASH"] = function(bucket, add) if add ~= 0 and W.nocash then return -1 end W.cash[bucket] = (W.cash[bucket] or 0) + add return W.cash[bucket] end
N["VISE::_BANK_CREDIT"] = function(n) if W.nocredit then return -1 end W.cash[0x545AA73A] = (W.cash[0x545AA73A] or 0) + n return n end
W.cash = {}
W.ipl = { lo_int1_01_boarded_windows = true, lo_int1_01_const_closed = true }
for _, n in { "pent_intact_balc_a", "pent_intact_balc_b", "pent_intact_balc_c", "pent_intact_balc_d", "pent_intact_helicrash", "sky_intact" } do W.ipl["bk_04_ext_" .. n] = true end
W.iplcalls = 0 -- all of them, also only asking; W.stuck: a piece that never takes
N["STREAMING::IS_IPL_ACTIVE_HASH"] = function(n) if string.sub(n, 1, 5) == "bk_04" then W.iplcalls += 1 end return W.ipl[n] == true end
local function ipl(n, on) if string.sub(n, 1, 5) == "bk_04" then W.iplcalls += 1 W.iplasked = (W.iplasked or 0) + 1 end if n ~= W.stuck then W.ipl[n] = on end end
N["STREAMING::REQUEST_IPL_HASH"] = function(n) ipl(n, true) end
N["STREAMING::REMOVE_IPL_HASH"] = function(n) ipl(n, nil) end
N["MISC::_CONDITION_GET_DATA"] = function(n, b) buffer.writeu32(b, 0, n) buffer.writeu32(b, 8, 0x72F9FD0C) end
-- As the title has it: a door goes by its number, a text of 18 signs; a request opens it, withdrawn it is as before.
W.shut, W.asked = { ["0xF2E266B20EA2A426"] = true, ["0x82B13E826C872C4B"] = true, ["0xC9AA803793A5E682"] = true }, {}
local function door_id(id) assert(type(id) == "string" and string.len(id) == 18 and string.sub(id, 1, 2) == "0x", "not a door's number") return id end
N["OBJECT::_IS_LOCKED_DOOR"] = function(id) return W.shut[door_id(id)] == true and not W.asked[id] end
N["OBJECT::_REQUEST_SET_DOOR_FLAGS"] = function(id, on, bits, want, x) assert(on == true and bits == 1 and want == 0 and x == 0) W.asked[door_id(id)] = true end
N["OBJECT::_CLEAR_DOOR_FLAGS_REQUEST"] = function(id) W.asked[door_id(id)] = nil end
-- The flat in Bayside: Boobie's things and the bare bed are in it; things only come when nothing goes in the same second.
W.sets, W.inside = { [0xC309302B] = true, [0xAE090E6E] = true }, 0
N["INTERIOR::GET_INTERIOR_AT_COORDS"] = function(x, y) return if W.noflat then 0 else 77 end
N["INTERIOR::IS_VALID_INTERIOR"] = function(i) return i == 77 end
N["INTERIOR::IS_INTERIOR_READY"] = function() return true end
N["INTERIOR::GET_INTERIOR_FROM_ENTITY"] = function() return W.inside end
N["INTERIOR::IS_INTERIOR_ENTITY_SET_ACTIVE"] = function(i, s) assert(i == 77) return W.sets[s] == true end
N["INTERIOR::DEACTIVATE_INTERIOR_ENTITY_SET"] = function(i, s) assert(i == 77) W.cleared = W.ticks if s ~= W.held then W.sets[s] = nil end end
N["INTERIOR::ACTIVATE_INTERIOR_ENTITY_SET"] = function(i, s) assert(i == 77 and (W.cleared ~= W.ticks or W.held ~= nil)) W.sets[s] = true end
W.deeds = {}
-- As VISE gives it: a number, and above 32 bits a text.
N["VISE::_GAME_IMAGE_BASE"] = function() return if not W.base then nil elseif W.base == HOME then HOME else string.format("0x%X", W.base) end
-- Whether a request begins with the address of that place in the program.
function W.points(b, at) return W.base ~= false and buffer.readu32(b, 4) * 0x100000000 + buffer.readu32(b, 0) == W.base + at end
-- The labels the lists borrow: W.nolabels = the title has none of them.
N["HUD::DOES_TEXT_LABEL_EXIST"] = function(n) assert(type(n) == "number") return not W.nolabels end
local THINGS = -1073741822 -- 0xC0000002: where the savegames keep the deeds; the title knows no other inventory with them
local AWARDS = { [0xF4A0B45A] = 0x85E736E9, [0x199D5C74] = 0x2BFC1C7D, [0xBB891B76] = 0x3BBF01DD } -- the awards of the Y Hotel and the Penthouse bring nothing
N["INVENTORY::_INVENTORY_GET_ITEM_QUANTITY_WITH_ITEMID"] = function(inv, id) return if inv == THINGS and W.deeds[id] then 1 else 0 end
N["INVENTORY::_INVENTORY_CONSUME_ITEM_REQUEST"] = function(inv, b) assert(buffer.readu32(b, 8) == 0x43B7248B and W.points(b, 0x3EABFE1), "not the title's own kind")
  local deed = AWARDS[buffer.readu32(b, 0x14)] if inv ~= THINGS or not deed then return 0 end W.deeds[deed] = true return 1 end
local TOP, LIST = 0x93247565, 0x9324756C
N["INVENTORY::INVENTORY_GET_GUID_FROM_ITEMID"] = function(inv, parent, item, slot, out)
  local under, found = buffer.readu32(parent, 12), nil
  if inv == THINGS and under == 0 and item == 0x48C58E62 and slot == 0xA1212100 then found = TOP
  elseif inv == THINGS and under == TOP and item == 0xBAD2E902 and slot == 0x7802A00F and not W.nolist then found = LIST end
  if not found then return false end
  buffer.writeu32(out, 0, 0x80000000) buffer.writeu32(out, 8, 0x0ED1E5AA) buffer.writeu32(out, 12, found) return true end
N["INVENTORY::_INVENTORY_ADD_ITEM_BY_GUID"] = function(inv, b)
  assert(inv == THINGS and W.points(b, 0x3EAE9DD) and buffer.readu32(b, 8) == 0x43B7248B)
  assert(buffer.readi32(b, 0x28) == 1 and buffer.readu32(b, 0x2C) == 0x80000000 and buffer.readu32(b, 0x38) == LIST and buffer.readu32(b, 0x3C) == 0xE99F1E83)
  W.adds = (W.adds or 0) + 1 W.deeds[buffer.readu32(b, 0x24)] = true return 1 end
-- Lucia's bed: two places (rest 1, sleep 2), who lies there, the clock and the fade.
W.who, W.clock, W.lies, W.boost, W.saves = 0x072B3FF4, 16, nil, 0, 0
local PLACE = { ["bedplace00000001"] = 0xB83C2322, ["bedplace00000002"] = 0xA5EF17D5 }
N["PLAYER::_GET_PLAYER_CHARACTER_HASH"] = function() return W.who end
N["PLAYER::GET_PLAYER_WANTED_LEVEL"] = function() return W.wanted or 0 end
N["PED::IS_PED_ON_FOOT"] = function() return true end
-- What the partner wears: W.worn, nil without a partner. A copy is a list of its own; putting one on needs it loaded.
N["PLAYER::_GET_PARTNER_PED"] = function() return if W.worn then "HER" else nil end
N["ENTITY::GET_ENTITY_MODEL"] = function(h) return if h == "HER" then 0x3F959856 else 0x9DE96B49 end
W.copies, W.copied, W.dressed = {}, 0, 0
N["MISC::_REQUEST_OUTFIT_COLLECTION"] = function() W.copied += 1 W.copies[W.copied] = {} return W.copied end
N["MISC::_RELEASE_OUTFIT_COLLECTION"] = function(c) W.copies[c] = nil end
N["MISC::_COPY_PED_OUTFIT_TO_COLLECTION"] = function(h, c) if h ~= "HER" then return false end W.copies[c] = table.clone(W.worn) return true end
N["MISC::_REMOVE_OUTFIT_COLLECTION_ITEM"] = function(c, item) for i, x in W.copies[c] do if tonumber(string.sub(x, -8), 16) == item then table.remove(W.copies[c], i) break end end return true end
N["VISE::_GET_OUTFIT_COLLECTION_ITEM"] = function(c, i) return (W.copies[c] or {})[i + 1] or "0x0000000000000000" end
N["VISE::_LOAD_OUTFIT_COLLECTION"] = function(c) return W.copies[c] ~= nil end
N["MISC::_GET_APPEARANCE_OF_OUTFIT_COLLECTION"] = function(c) return "LOOK" .. c end
N["MISC::_HAS_OUTFIT_REQUEST_LOADED"] = function() return true end
N["INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED"] = function(h, look) W.worn = table.clone(W.copies[tonumber(string.sub(look, 5)) :: number]) W.dressed += 1 return true end
-- What is said: W.talk = the conversations asked for by the title or by us; W.said = those played.
W.talk, W.said = {}, {}
N["AUDIO::_IS_SCRIPTED_CONVERSATION_CREATED"] = function(c) return W.talk[c] == true end
N["AUDIO::CREATE_NEW_SCRIPTED_CONVERSATION"] = function(c) W.talk[c] = true end
N["AUDIO::_PRELOAD_SCRIPTED_CONVERSATION"] = function() end
N["AUDIO::IS_SCRIPTED_CONVERSATION_LOADED"] = function(c) return W.talk[c] == true end
N["AUDIO::_PLAY_SCRIPTED_CONVERSATION"] = function(c) table.insert(W.said, c) end
N["AUDIO::ADD_PED_TO_CONVERSATION"] = function() end
N["AUDIO::STOP_SCRIPTED_CONVERSATION"] = function(c) W.talk[c] = nil end
N["STREAMING::REQUEST_ANIM_DICT"] = function() end N["STREAMING::HAS_ANIM_DICT_LOADED"] = function() return W.clips == true end
N["TASK::GET_SCENARIO_POINTS_IN_AREA"] = function(_, _, _, _, out) if not W.nobed then buffer.writeu32(out, 0, 0x20000) end return 2 end
-- Clips on people and things: W.moves = every clip begun; each runs for 2 s. W.broken = the clip is broken off.
W.moves = {}
N["TASK::PLAY_ENTITY_SCRIPTED_ANIM"] = function(h, b) assert(buffer.len(b) == 0x90) W.clip, W.clip_at = buffer.readu32(b, 12), W.ticks or 0 table.insert(W.moves, W.clip) end
N["ENTITY::GET_ENTITY_ANIM_CURRENT_TIME"] = function(_, _, clip) return if W.broken or clip ~= W.clip then 0 else math.min(1, 0.01 + ((W.ticks or 0) - W.clip_at) / 20) end
N["TASK::TASK_GO_STRAIGHT_TO_COORD"] = function() W.walks = (W.walks or 0) + 1 end
N["SHAPETEST::START_EXPENSIVE_SYNCHRONOUS_SHAPE_TEST_LOS_PROBE"] = function() return 0 end
N["TASK::DOES_SCENARIO_POINT_EXIST"] = function(p) return PLACE[p] ~= nil end
N["TASK::_GET_SCENARIO_TYPE_OF_POINT"] = function(p) return if W.house then (if W.px < -5000 then (if p == "bedplace00000001" then 0x9825E48B else 0x7E1043F0) elseif W.px > -1000 then (if p == "bedplace00000001" then 0x978F91CC else 0xDFDDCBB6) elseif p == "bedplace00000001" then 0xBCD362C5 else 0x1A9338C9) else PLACE[p] end
N["TASK::_SCENARIO_POINT_GET_COORDS"] = function() return -2353.2, -5535.1, 6.6 end
N["TASK::_GET_PED_USING_SCENARIO_POINT"] = function() return W.taken end
N["TASK::TASK_USE_SCENARIO_POINT"] = function(_, p, _, _, walk, warp) assert(walk ~= warp) if not W.nolie then W.lies = PLACE[p] end end
N["PED::IS_PED_USING_ANY_SCENARIO"] = function() return W.lies ~= nil end
N["TASK::TASK_START_SCENARIO_AT_POSITION"] = function(h, kind, x, y, z, head, ms, sit, warp) if h == "them" then assert(not W.looking or W.black, "goes to bed in plain sight") W.them.bed, W.them.x, W.them.y, W.them.z = kind, x, y, z return end assert(h ~= "them" and x < -2353 and y < -5535.7 and warp == true and ms == -1) assert(W.black, "lies down in plain sight") if not W.nolie then W.lies = kind end end
N["CAMERA::CREATE_CAMERA"] = function() W.cam = true return 3 end
N["CAMERA::DESTROY_CAM"] = function() W.cam = nil end
for _, n in { "SET_CAM_COORD", "POINT_CAM_AT_COORD", "SET_CAM_FOV", "SET_CAM_ACTIVE" } do N["CAMERA::" .. n] = function() assert(W.cam) end end
N["CAMERA::RENDER_SCRIPT_CAMS"] = function(on) W.view = on if not on then W.eye = nil end end
N["TASK::CLEAR_PED_TASKS"] = function() W.lies = nil end
W.day = 4
N["CLOCK::GET_CLOCK_MONTH"] = function() return 5 end N["CLOCK::GET_CLOCK_DAY_OF_MONTH"] = function() return W.day end
N["CLOCK::GET_CLOCK_HOURS"] = function() return W.clock end
N["CLOCK::ADVANCE_CLOCK_TIME_TO"] = function(h) assert(W.black, "the clock jumps in plain sight") W.clock = h end
N["PLAYER::_SET_PLAYER_SPECIAL_ABILITY_BOOST_ACTIVE"] = function(p, on) if on then W.focus = (W.focus or 0) + 1 end end
N["PLAYER::_SET_PLAYER_STAMINA_BOOST_ACTIVE"] = function(_, on) assert(on) W.boost += 1 end
N["MISC::_REQUEST_AUTO_SAVE"] = function() W.saves += 1 return 1 end
N["CAMERA::_INITIATE_SCREEN_FADE_OUT"] = function() W.black = true end
N["CAMERA::_REVOKE_SCREEN_FADE_OUT"] = function() W.black = false end
N["CAMERA::IS_SCREEN_FADED_OUT"] = function() return W.black == true end
-- The partner: hidden far away until somebody takes them, then shown a moment later.
W.sent = {}
W.them = { x = 4000, y = 4000, z = 2500, seen = false, holder = 254 }
N["PERSCHAR::_QUERY_PERSCHAR_INDEX_FROM_HASH"] = function(who) return "person" .. who end
N["PERSCHAR::_GET_PERSCHAR_PED_INDEX"] = function(p) return if W.alone then nil else "them" end
N["PERSCHAR::_CAN_PERSCHAR_OWNERSHIP_BE_CLAIMED"] = function(_, how, more) assert(more == nil and (how == 0x12 or how == 9 or how == 1), "the person and how strongly, nothing else") return how < W.them.holder end
N["PERSCHAR::_TRY_TO_CLAIM_PERSCHAR_OWNERSHIP"] = function(_, _, how) if how >= W.them.holder then return false end W.them.holder = how W.them.seen = true W.took = (W.took or 0) + (if how == 9 or how == 1 then 1 else 0) return true end
N["PERSCHAR::_DOES_THREAD_OWN_PERSCHAR"] = function(_, _, how) return W.them.holder == how end
N["PERSCHAR::_GET_OWNING_THREAD_OF_PERSCHAR"] = function(_, thread, how) buffer.writeu32(thread, 0, if W.them.holder == 254 then 0 else 7) buffer.writeu8(how, 0, W.them.holder) end
N["PERSCHAR::_RELEASE_PERSCHAR_OWNERSHIP"] = function(_, _, how) assert(W.them.holder == how, "let go of what is not ours") W.them.holder = 254 return true end
N["STREAMING::IS_PLAYER_SWITCH_IN_PROGRESS"] = function() return W.switching == true end
N["PAD::DISABLE_CONTROL_ACTION"] = function(p, action, on) assert(p == 0 and on == false) W.off = W.off or {} W.off[action] = (W.off[action] or 0) + 1 end
N["PLAYER::_IS_SWITCH_PARTNER_ACTIVE"] = function() return W.together == true end
N["SCRIPT::GET_ID_OF_THIS_THREAD"] = function() return 6 end
N["CAMERA::IS_SPHERE_VISIBLE"] = function() return W.looking == true end
-- seen: shown by the title. hid: hidden by a script, which the title never takes back.
function W.visible() return W.them.seen and not W.them.hid end
N["ENTITY::IS_ENTITY_VISIBLE"] = function(h) return if h == "them" then W.visible() else true end
N["ENTITY::IS_ENTITY_DEAD"] = function() return W.dead == true end
N["TASK::CLEAR_PED_TASKS_IMMEDIATELY"] = function(h) if h == "them" then W.them.bed = nil else W.lies = nil W.rose = (W.rose or 0) + 1 end end
N["ENTITY::SET_ENTITY_HEADING"] = function() end
N["ENTITY::HAS_COLLISION_LOADED_AROUND_ENTITY"] = function() return W.nofloor ~= true end
N["CAMERA::GET_FINAL_RENDERED_CAM_COORD"] = function() if W.film then return W.film[1], W.film[2], 5 end if W.eye then return W.eye[1], W.eye[2], 5 end return W.x, W.y, 5 end
N["CAMERA::_RESET_GAMEPLAY_CAM_HEADING_AND_PITCH"] = function() end
N["STREAMING::REQUEST_COLLISION_AT_COORD"] = function() end
N["ENTITY::SET_ENTITY_COLLISION"] = function() end
N["ENTITY::SET_ENTITY_VISIBLE"] = function(h, on) if h == "them" then W.them.hid = not on end end
N["PED::IS_PED_IN_ANY_VEHICLE"] = function(h) if h == "them" then return W.them.car == true end return W.car == true end
-- W.group: a companion, as the title's own script deals with them (0E8E47D1, 4490B9) and as a run in the game showed it. Held at 0 or 1: it ends the
-- company (group, "together", its claim) after W.slow s. Held at 2 to 0xE: kept in the group, for as long as it lasts. Held by nobody: it takes
-- them back, unless W.refused (the library says no to it): then they stay in the group all the same. And as long as they are in the group,
-- whoever put them elsewhere, they are back near the player. W.deaf: that script does not answer at all.
N["PED::_ARE_BOTH_PEDS_IN_SAME_BUDDY_GROUP"] = function(a, b) assert(a == "player" and b == "them") return W.group == true end
function W.companion(step)
  local t = W.them
  if not (W.group or W.together) then return end
  t.held = if t.holder <= 1 then (t.held or 0) + step else 0
  if t.held > (W.slow or 0) and not W.deaf then W.group, W.together, W.splits = false, false, (W.splits or 0) + 1 return end
  if t.holder == 254 and not W.refused and not W.deaf then t.holder, t.seen = 0xF, true W.fetched = (W.fetched or 0) + 1 end
  if t.x == 4000 then t.x, t.y, t.z = W.x + 65, W.y, W.z W.pulled = (W.pulled or 0) + 1 end
end
N["STREAMING::IS_LOAD_SCENE_ACTIVE"] = function() return W.loads == true end
N["ANIMSCENE::_IS_CUTSCENE_PLAYING"] = function() return W.scene == true end
N["PLAYER::_SET_IS_SWITCH_PARTNER_ACTIVE"] = function(on) W.together = on W.byhand = (W.byhand or 0) + 1 end
N["ENTITY::SET_ENTITY_COORDS_NO_OFFSET"] = function(h, x, y, z) if h ~= "them" then W.x, W.y, W.z = x, y, z return end if x == 4000 then W.them.car = nil W.parked = (W.parked or 0) + 1 else assert(not W.looking, "moved in plain sight") end W.them.x, W.them.y, W.them.z = x, y, z end
do
  local mine, freeze, use, list = N["ENTITY::GET_ENTITY_COORDS"], N["ENTITY::FREEZE_ENTITY_POSITION"], N["TASK::TASK_USE_SCENARIO_POINT"], N["TASK::GET_SCENARIO_POINTS_IN_AREA"]
  N["ENTITY::GET_ENTITY_COORDS"] = function(h, b) if h == "them" then return W.them.x, W.them.y, W.them.z end return mine(h, b) end
  N["ENTITY::FREEZE_ENTITY_POSITION"] = function(h, on) if h ~= "them" then freeze(h, on) else W.them.frozen = on if on then W.froze = (W.froze or 0) + 1 end end end -- W.froze: by a script, not by the title
  N["TASK::TASK_USE_SCENARIO_POINT"] = function(h, ...) if h == "them" then W.them.tasks = (W.them.tasks or 0) + 1 else use(h, ...) end end
  N["TASK::GET_SCENARIO_POINTS_IN_AREA"] = function(x, y, z, r, out) W.house, W.px = x ~= -2352.46, x if x == -2352.46 then return list(x, y, z, r, out) end buffer.writeu32(out, 0, 0x20000) return 2 end
end
-- W.zoo: animals (kind 1) and things (kind 3) of the title by handle: model, x, y, z, hid. W.without(name): the title does not know that call.
W.zoo, W.searched = {}, {}
do
  local is, at, model, show, seen = N["ENTITY::DOES_ENTITY_EXIST"], N["ENTITY::GET_ENTITY_COORDS"], N["ENTITY::GET_ENTITY_MODEL"], N["ENTITY::SET_ENTITY_VISIBLE"], N["ENTITY::IS_ENTITY_VISIBLE"]
  N["ENTITY::DOES_ENTITY_EXIST"] = function(h) return W.zoo[h] ~= nil or is(h) end
  N["ENTITY::GET_ENTITY_COORDS"] = function(h, b) local a = W.zoo[h] if a then return a.x, a.y, a.z end return at(h, b) end
  N["ENTITY::GET_ENTITY_MODEL"] = function(h) return if W.zoo[h] then W.zoo[h].model else model(h) end
  N["ENTITY::SET_ENTITY_VISIBLE"] = function(h, on) if W.zoo[h] then W.zoo[h].hid = not on W.zoo[h].told = (W.zoo[h].told or 0) + 1 else show(h, on) end end
  N["ENTITY::IS_ENTITY_VISIBLE"] = function(h) if W.zoo[h] then return not W.zoo[h].hid end return seen(h) end
  local sets, last = {}, 0
  function W.open_sets() local n = 0 for _ in sets do n += 1 end return n end
  N["ITEMSETS::CREATE_ITEMSET"] = function() last += 1 sets[last] = {} return last end
  N["ITEMSETS::DESTROY_ITEMSET"] = function(s) sets[s] = nil end
  N["ITEMSETS::GET_ITEMSET_SIZE"] = function(s) return #sets[s] end
  N["ITEMSETS::GET_INDEXED_ITEM_IN_ITEMSET"] = function(i, s) return s * 1000 + i end
  N["ENTITY::_GET_ENTITIES_NEAR_POINT"] = function(x, y, z, r, s, kind)
    W.searched[kind] = (W.searched[kind] or 0) + 1
    for h, a in W.zoo do if a.kind == kind and (a.x - x) ^ 2 + (a.y - y) ^ 2 + (a.z - z) ^ 2 <= r * r then table.insert(sets[s], h) end end return #sets[s] end
  local function item(i, kind) local h = sets[i // 1000][i % 1000 + 1] assert(W.zoo[h].kind == kind, "asked for as another kind") return h end
  N["MISC::_GET_PED_FROM_INDEXED_ITEM"] = function(i) return item(i, 1) end
  N["MISC::_GET_OBJECT_FROM_INDEXED_ITEM"] = function(i) return item(i, 3) end
  N["MISC::_GET_VEHICLE_FROM_INDEXED_ITEM"] = function(i) return item(i, 2) end
  function W.without(name) local f = N[name] N[name] = nil return function() N[name] = f W.unknown[name] = nil end end
end
local function bed_list(at, size)
  local b = buffer.create(size)
  if at == 0x20000 then buffer.writeu32(b, 8, 2) buffer.writeu32(b, 16, 16) return b end
  buffer.writestring(b, 0, if at == 0x20028 then "bedplace00000001" else "bedplace00000002") return b
end
local KINDS = { [0x3EABFF1] = { 0x9322BA5B, 0xC2C57075 }, [0x3EAE9ED] = { 0xDF027728, 0xD21B3990 } } -- as all places below: from the program's start
W.reads = {} -- what was read in the program
-- The title's prompts: W.prompts = rows { name, x, y, z, h = entity, flags, id }; W.noprompts = "list" or "row": that can't be read, a number: so many are told of.
W.prompts, W.listreads, W.rowreads, W.inhibits, W.includes = {}, 0, 0, {}, {}
local LIST, ROWS = 0x30000000, 0x31000000
local function prompt_by(id, flag, on) assert(id >= -0x80000000 and id < 0x80000000, "not an i32") for _, r in W.prompts do if r.id == id % 0x100000000 then r.flags = if on then bit32.bor(r.flags, flag) else bit32.band(r.flags, bit32.bnot(flag)) end end end
N["PLAYER::_INHIBIT_INTERACTION"] = function(id) table.insert(W.inhibits, id) prompt_by(id, 0x20, true) end
N["PLAYER::_INCLUDE_INTERACTION"] = function(id) table.insert(W.includes, id) prompt_by(id, 0x20, false) end
local function prompts(at, size)
  assert(size <= 4096)
  local b = buffer.create(size)
  if at == LIST + 0xAC then
    W.listreads += 1 if W.noprompts == "list" then return nil end
    buffer.writeu32(b, 0, if type(W.noprompts) == "number" then W.noprompts else #W.prompts)
    for i, r in W.prompts do buffer.writeu32(b, 4 + (i - 1) * 8, if W.noprompts == "nil" then 0 else ROWS + (r.at or i) * 0x1000) end -- at: where the row lies, else by its place in the list
    return b
  end
  W.rowreads += 1 if W.noprompts == "row" then return nil end
  local slot, from, r = (at - ROWS) // 0x1000, (at - ROWS) % 0x1000, nil
  for i, one in W.prompts do if (one.at or i) == slot then r = one end end
  local whole = buffer.create(0x260)
  buffer.writeu32(whole, 0x24, r.name) buffer.writef32(whole, 0x30, r.x) buffer.writef32(whole, 0x34, r.y) buffer.writef32(whole, 0x38, r.z)
  buffer.writeu32(whole, 0x58, r.h or 0x1FFFF) buffer.writeu32(whole, 0x8C, r.flags) buffer.writeu32(whole, 0x248, r.id)
  buffer.copy(b, 0, whole, from, size) return b
end
-- W.memreads: every read of memory there was; W.mostreads: the most in one frame.
W.memreads, W.mostreads = 0, 0
local function memory(at, size)
  W.memreads += 1
  if at >= LIST and at < ROWS + 0x1000000 then return prompts(at, size) end
  if at >= 0x20000 and at < 0x20100 then return bed_list(at, size) end
  local place = if W.base then at - W.base else -1
  if place == 0xA9B3E18 then local b = buffer.create(8) buffer.writeu32(b, 0, LIST) return b end
  if place == 0x1BFA991 then
    if W.queue == nil then return nil end
    local b = buffer.create(6) buffer.writestring(b, 0, "\x8B\x05\xD1\x23\xCD\x05") return b
  elseif place == 0x78CCD68 then
    W.reads.length = true
    local b = buffer.create(4) buffer.writeu32(b, 0, W.queue) return b
  end
  local k = KINDS[place]
  if k == nil then assert(W.base ~= HOME, "read elsewhere") return nil end -- nothing lies there
  local b = buffer.create(8)
  if not W.elsewhere then buffer.writeu32(b, 0, k[1]) buffer.writeu32(b, 4, k[2]) end
  return b
end
-- As VISE has it: a tick handler that ends with an error is never called again, and nobody is told. So only with W.faulty; else the error comes out here.
-- W.endless(): called by a pretend call, it is VISE's step limit: nothing more is done in this tick, no pcall helps, and the handler is gone.
W.handlers = {}
function W.endless() coroutine.yield("ended") end
function W.tick(step)
  for i = 1, #W.handlers do
    local f = W.handlers[i]
    if not W.faulty then f(step) elseif f then
      local thread = coroutine.create(f)
      local ok, why = coroutine.resume(thread, step)
      if not ok or coroutine.status(thread) ~= "dead" then W.handlers[i] = false W.ended = (W.ended or 0) + 1 W.why = why end
    end
  end
end
vise = { joaat = joaat, memory = { read = memory }, mm3_64 = function(n) return n end, log = function(m) if W.verbose then print("   " .. m) end W.last = m W.logs = W.logs or {} table.insert(W.logs, tostring(m)) if not W.faulty and string.find(m, "^epilogue_vi: part .*: error") then error(m, 0) end end, -- an error the script catches itself counts as one here, unless W.faulty
  native = { available = function() return true end, handle_valid = function(h) return h ~= nil end, call = function(id, sig, ...) local f = N[id] if f == nil then W.unknown[id] = true error("unknown native " .. id) end return f(...) end },
  storage = { get = function(k) return W.store[k] end, set = function(k, v) W.store[k] = v end },
  gameui = { save_get = function(name) if string.find(name, "^Epilogue VI cars") then W.carblobs = W.carblobs or {} return W.gen, W.carblobs[name] end if W.notread then return W.gen, nil, "not_read" end return W.gen, W.blob end, save_reset = function() W.gen += 1 W.blob = nil return W.gen end, save_set = function(name, g, t) if string.find(name, "^Epilogue VI cars") then W.carblobs[name] = t return true end if g ~= W.gen or W.nowrite then return false, "not_found" end W.blob = t return true end },
  story = { run_flow = function(node) if W.busy then return false, "cooldown" end W.jumped = node W.flow = "running" return true end, flow_status = function() return W.flow or "idle", 0 end, is_mission_active = function() return W.mission end },
  on_unload = function(f) W.unload = f end, events = { on = function(name, f) if name == "epilogue_vi:tomas_here" then W.tomas_here = f elseif name == "epilogue_vi:config" then W.config = f else error("nobody sends " .. tostring(name)) end end, emit = function(name, what) W.sent[name] = what if name == "epilogue_vi:tomas" and W.tomas_script then W.tomas_here({ here = true }) end end }, on_tick = function(f) table.insert(W.handlers, f) end }
local page = { add_toggle = function(_, id, label, _, _, f) W.rows = W.rows or {} W.rows[id] = label W[id .. "_toggle"] = f end, add_action = function(_, id, label, _, f) W.actions = W.actions or {} table.insert(W.actions, id .. " = " .. label) W[id .. "_action"] = f end, set_toggle = function() end }
local bridge = { add_menu = function() return page end, sync = function() end, poll = function() end, is_dirty = function() return false end }
require = function(n)
  if n == "menu_bridge" then return { new = function() return bridge end } end
  if n == "list_menu_helpers" then return { is_open = function() return W.ask ~= nil end, highlighted = function() return W.row or 1 end, LABEL_POOL = { "L1", "L2", "L3", "L4", "L5", "L6", "L7", "L8", "L9", "L10", "L11", "L12" } } end
  assert(n == "game_ui", n)
  return { prompt_at = function(_, _, _, text, press) W.prompt = { text = text, press = press, remove = function() W.prompt = nil end } return W.prompt end, update = function() end, hint = function(_, text) table.insert(W.hints, text) table.insert(W.pages, "hint: " .. text) end, close_menu = function() W.ask = nil end, ask = function(o) if o.body then table.insert(W.pages, "question: " .. o.body) end if W.noask and (W.noask ~= "words" or type(o.options[1]) == "string") then return false, "no label left in ListMenu.LABEL_POOL for row 1" end W.ask = o return true end }
end
-- W.parks: the title puts away whoever is held by nobody and over a kilometre from the player, within 4 s, and holds them still
-- there. Once the library refuses nothing any more, it brings them back itself 4 s later, as a companion: W.returned.
local function title_parks(step)
  local t = W.them
  local said = W.sent["epilogue_vi:partner"]
  local free = t.holder == 254 and not t.seen and t.x == 4000 and not W.mission and not W.switching and not (said and said.canon)
  t.back = if free then (t.back or 0) + step else 0
  if t.back > 4 then
    t.x, t.y, t.z, t.seen, t.frozen, t.holder, t.back = W.x + 3, W.y, W.z, true, false, 0xF, 0
    W.group, W.together, W.returned = true, true, (W.returned or 0) + 1
  end
  t.free = if t.holder == 254 and t.seen and math.sqrt((t.x - W.x) ^ 2 + (t.y - W.y) ^ 2) > 1000 then (t.free or 0) + step else 0
  if t.free > 4 then t.x, t.y, t.z, t.seen, t.frozen, t.free = 4000, 4000, 2500, false, true, 0 end
end
-- FPS = 60 before this file: 60 frames a second instead of 10; the pretend title's own clock (W.ticks) goes on ten times a second all the same.
local frame = 0
function W.seconds(n)
  local step = 1 / (FPS or 10)
  for _ = 1, n * (FPS or 10) do frame += 1 if FPS == nil or frame % (FPS // 10) == 0 then W.ticks = (W.ticks or 0) + 1 end local reads = W.memreads W.tick(step) W.mostreads = math.max(W.mostreads, W.memreads - reads) map_states(step) if W.parks then W.companion(step) title_parks(step) end end
end
