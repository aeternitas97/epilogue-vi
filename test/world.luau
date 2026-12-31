-- A pretend title for scripts/epilogue_vi.luau. Run first, then the script, then cases.luau.
World = { faded = true, mission = false, tags = {}, on = {}, flags = {}, homes = {}, places = {}, bank = 100000, x = 0, y = 0, blob = nil, gen = 0, store = {}, hints = {}, unknown = {} }
local W = World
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
N["0xEB259A73699446F5"] = function(_, place, way) W.places[place] = way end
N["0xE52EA7D1124F58AF"] = function(_, place) W.places[place] = nil end
N["0xD27A19DCD53DA5DB"] = function(place) return W.places[place] or 0 end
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
N["STREAMING::IS_IPL_ACTIVE_HASH"] = function(n) return W.ipl[n] == true end
N["STREAMING::REQUEST_IPL_HASH"] = function(n) W.ipl[n] = true end
N["STREAMING::REMOVE_IPL_HASH"] = function(n) W.ipl[n] = nil end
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
local THINGS = -1073741822 -- 0xC0000002: where the savegames keep the deeds; the title knows no other inventory with them
local AWARDS = { [0xF4A0B45A] = 0x85E736E9, [0x199D5C74] = 0x2BFC1C7D, [0xBB891B76] = 0x3BBF01DD } -- the awards of the Y Hotel and the Penthouse bring nothing
N["INVENTORY::_INVENTORY_GET_ITEM_QUANTITY_WITH_ITEMID"] = function(inv, id) return if inv == THINGS and W.deeds[id] then 1 else 0 end
N["INVENTORY::_INVENTORY_CONSUME_ITEM_REQUEST"] = function(inv, b) assert(buffer.readu32(b, 8) == 0x43B7248B and buffer.readu32(b, 0) == 0x43EABFE1 and buffer.readu32(b, 4) == 1)
  local deed = AWARDS[buffer.readu32(b, 0x14)] if inv ~= THINGS or not deed then return 0 end W.deeds[deed] = true return 1 end
local TOP, LIST = 0x93247565, 0x9324756C
N["INVENTORY::INVENTORY_GET_GUID_FROM_ITEMID"] = function(inv, parent, item, slot, out)
  local under, found = buffer.readu32(parent, 12), nil
  if inv == THINGS and under == 0 and item == 0x48C58E62 and slot == 0xA1212100 then found = TOP
  elseif inv == THINGS and under == TOP and item == 0xBAD2E902 and slot == 0x7802A00F and not W.nolist then found = LIST end
  if not found then return false end
  buffer.writeu32(out, 0, 0x80000000) buffer.writeu32(out, 8, 0x0ED1E5AA) buffer.writeu32(out, 12, found) return true end
N["INVENTORY::_INVENTORY_ADD_ITEM_BY_GUID"] = function(inv, b)
  assert(inv == THINGS and buffer.readu32(b, 0) == 0x43EAE9DD and buffer.readu32(b, 4) == 1 and buffer.readu32(b, 8) == 0x43B7248B)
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
N["PERSCHAR::_CAN_PERSCHAR_OWNERSHIP_BE_CLAIMED"] = function(_, _, how) return how < W.them.holder end
N["PERSCHAR::_TRY_TO_CLAIM_PERSCHAR_OWNERSHIP"] = function(_, _, how) if how >= W.them.holder then return false end W.them.holder = how W.them.seen = true return true end
N["PERSCHAR::_DOES_THREAD_OWN_PERSCHAR"] = function(_, _, how) return W.them.holder == how end
N["PERSCHAR::_GET_OWNING_THREAD_OF_PERSCHAR"] = function(_, thread, how) buffer.writeu32(thread, 0, if W.them.holder == 254 then 0 else 7) buffer.writeu32(how, 0, W.them.holder) end
N["PERSCHAR::_RELEASE_PERSCHAR_OWNERSHIP"] = function(_, _, how) assert(W.them.holder == how, "let go of what is not ours") W.them.holder = 254 return true end
N["STREAMING::IS_PLAYER_SWITCH_IN_PROGRESS"] = function() return W.switching == true end
N["PLAYER::_IS_SWITCH_PARTNER_ACTIVE"] = function() return W.together == true end
N["SCRIPT::GET_ID_OF_THIS_THREAD"] = function() return 6 end
N["CAMERA::IS_SPHERE_VISIBLE"] = function() return W.looking == true end
N["ENTITY::IS_ENTITY_VISIBLE"] = function(h) return if h == "them" then W.them.seen else true end
N["ENTITY::IS_ENTITY_DEAD"] = function() return W.dead == true end
N["TASK::CLEAR_PED_TASKS_IMMEDIATELY"] = function(h) if h == "them" then W.them.bed = nil else W.lies = nil W.rose = (W.rose or 0) + 1 end end
N["ENTITY::SET_ENTITY_HEADING"] = function() end
N["ENTITY::HAS_COLLISION_LOADED_AROUND_ENTITY"] = function() return W.nofloor ~= true end
N["CAMERA::GET_FINAL_RENDERED_CAM_COORD"] = function() if W.eye then return W.eye[1], W.eye[2], 5 end return W.x, W.y, 5 end
N["CAMERA::_RESET_GAMEPLAY_CAM_HEADING_AND_PITCH"] = function() end
N["STREAMING::REQUEST_COLLISION_AT_COORD"] = function() end
N["ENTITY::SET_ENTITY_COLLISION"] = function() end
N["ENTITY::SET_ENTITY_VISIBLE"] = function() end
N["ENTITY::SET_ENTITY_COORDS_NO_OFFSET"] = function(h, x, y, z) if h ~= "them" then W.x, W.y, W.z = x, y, z return end assert(not W.looking, "moved in plain sight") W.them.x, W.them.y, W.them.z = x, y, z end
do
  local mine, freeze, use, list = N["ENTITY::GET_ENTITY_COORDS"], N["ENTITY::FREEZE_ENTITY_POSITION"], N["TASK::TASK_USE_SCENARIO_POINT"], N["TASK::GET_SCENARIO_POINTS_IN_AREA"]
  N["ENTITY::GET_ENTITY_COORDS"] = function(h, b) if h == "them" then return W.them.x, W.them.y, W.them.z end return mine(h, b) end
  N["ENTITY::FREEZE_ENTITY_POSITION"] = function(h, on) if h ~= "them" then freeze(h, on) end end
  N["TASK::TASK_USE_SCENARIO_POINT"] = function(h, ...) if h == "them" then W.them.tasks = (W.them.tasks or 0) + 1 else use(h, ...) end end
  N["TASK::GET_SCENARIO_POINTS_IN_AREA"] = function(x, y, z, r, out) W.house, W.px = x ~= -2352.46, x if x == -2352.46 then return list(x, y, z, r, out) end buffer.writeu32(out, 0, 0x20000) return 2 end
end
local function bed_list(at, size)
  local b = buffer.create(size)
  if at == 0x20000 then buffer.writeu32(b, 8, 2) buffer.writeu32(b, 16, 16) return b end
  buffer.writestring(b, 0, if at == 0x20028 then "bedplace00000001" else "bedplace00000002") return b
end
local KINDS = { [0x143EABFF1] = { 0x9322BA5B, 0xC2C57075 }, [0x143EAE9ED] = { 0xDF027728, 0xD21B3990 } }
vise = { joaat = joaat, memory = { read = function(at, size) if at >= 0x20000 and at < 0x20100 then return bed_list(at, size) end local k = assert(KINDS[at]) local b = buffer.create(8) if not W.elsewhere then buffer.writeu32(b, 0, k[1]) buffer.writeu32(b, 4, k[2]) end return b end }, mm3_64 = function(n) return n end, log = function(m) if W.verbose then print("   " .. m) end W.last = m end,
  native = { available = function() return true end, handle_valid = function(h) return h ~= nil end, call = function(id, sig, ...) local f = N[id] if f == nil then W.unknown[id] = true error("unknown native " .. id) end return f(...) end },
  storage = { get = function(k) return W.store[k] end, set = function(k, v) W.store[k] = v end },
  gameui = { save_get = function(name) if string.find(name, "^Epilogue VI cars") then W.carblobs = W.carblobs or {} return W.gen, W.carblobs[name] end if W.notread then return W.gen, nil, "not_read" end return W.gen, W.blob end, save_reset = function() W.gen += 1 W.blob = nil return W.gen end, save_set = function(name, g, t) if string.find(name, "^Epilogue VI cars") then W.carblobs[name] = t return true end if g ~= W.gen or W.nowrite then return false, "not_found" end W.blob = t return true end },
  story = { run_flow = function(node) if W.busy then return false, "cooldown" end W.jumped = node W.flow = "running" return true end, flow_status = function() return W.flow or "idle", 0 end, is_mission_active = function() return W.mission end },
  on_unload = function(f) W.unload = f end, events = { on = function(_, f) W.config = f end, emit = function(name, what) W.sent[name] = what end }, on_tick = function(f) W.tick = f end }
local page = { add_toggle = function() end, add_action = function(_, id, _, _, f) W[id .. "_action"] = f end, set_toggle = function() end }
local bridge = { add_menu = function() return page end, sync = function() end, poll = function() end, is_dirty = function() return false end }
require = function(n)
  if n == "menu_bridge" then return { new = function() return bridge end } end
  if n == "list_menu_helpers" then return { is_open = function() return W.ask ~= nil end, highlighted = function() return W.row or 1 end } end
  assert(n == "game_ui", n)
  return { prompt_at = function(_, _, _, text, press) W.prompt = { text = text, press = press, remove = function() W.prompt = nil end } return W.prompt end, update = function() end, hint = function(_, text) table.insert(W.hints, text) end, close_menu = function() W.ask = nil end, ask = function(o) W.ask = o return true end }
end
function W.seconds(n) for _ = 1, n * 10 do W.ticks = (W.ticks or 0) + 1 W.tick(0.1) end end
