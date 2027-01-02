-- A pretend title for tomas.luau. Places and lengths of the clips as measured in the game.
TW = { t = 0, ent = {}, clips = {}, log = {}, prompts = {}, store = {}, req = {}, made = 0, who = 0xD058819F, player = "LUCIA___________", rebuilt = true, live = true, scale = 1, bad = {}, packs = {}, most = 0, outfits = 0, hp = 200, volumes = 0, sets = 0, speed = 1.4, turns = true }
local W = TW
local function joaat(s) local h = 0
  for i = 1, #s do h = bit32.band(h + string.byte(string.lower(s), i), 0xFFFFFFFF) h = bit32.band(h + bit32.lshift(h, 10), 0xFFFFFFFF) h = bit32.bxor(h, bit32.rshift(h, 6)) end
  h = bit32.band(h + bit32.lshift(h, 3), 0xFFFFFFFF) h = bit32.bxor(h, bit32.rshift(h, 11)) return bit32.band(h + bit32.lshift(h, 15), 0xFFFFFFFF) end
W.joaat = W.joaat or joaat
local function wrong(why) if #W.bad < 20 then table.insert(W.bad, string.format("%.1f %s", W.t, why)) end end
W.wrong = wrong
local TOMAS, CRIB, BOTTLE = "0x669280337599EF83", "0xCCCCCCCCCCCCCCCC", "0xBBBBBBBBBBBBBBBB"
W.ent[W.player] = { kind = "lucia", x = -2351, y = -5529, z = 6.92, h = 0, vis = true, solid = true, home = true }
W.ent["JASON___________"] = { kind = "jason", x = -2345, y = -5530, z = 6.92, h = 0, vis = true, solid = true, home = true }
W.ent["CRIB____________"] = { kind = "crib", x = -2353.876, y = -5525.528, z = 5.982, h = 0, vis = true, home = true }
W.hides, W.list = {}, {}
W.ent["TEDDY___________"] = { kind = "teddy", x = -2354.15, y = -5526.10, z = 6.5, h = 0.4, vis = true, home = true, rot = { 3, -7, 20 } }
W.ent["PLANT___________"] = { kind = "plant", x = -2354.02, y = -5526.60, z = 5.98, h = 1, vis = true, home = true, rot = { 0, 0, 57 } }
W.ent["CHAIR___________"] = { kind = "chair", x = -2353.9, y = -5527.5, z = 5.98, h = 1, vis = true, home = true }
W.ent["CABINET_________"] = { kind = "cabinet", x = -2352.9, y = -5525.05, z = 5.98, h = 0, vis = true, home = true }
local PK, CA, FE = joaat("scripted@story@sfh_taxi@ig2_pick_up_baby"), joaat("scripted@story@sfh_taxi@ig3_baby_carry"), joaat("scripted@story@sfh_taxi@ig4_feed_bottle")
local HERS, HERL = { 0.956, 6.744, -0.014, 3.11 }, { 1.074, 6.853, -0.012, 1.86 }
local HIS, HISL = { 1.187, 6.108, 0.170, 1.39 }, { 0.973, 6.667, 0.038, 0.29 }
local F, G = { -3.854, -1.931, -0.021, 0.624 }, { -3.99, -1.94, 0.165, -0.85 }
local C = {} -- [pack .. clip] = { who, seconds, from, to }
local function clip(pack, name, who, len, a, b) C[pack .. "/" .. joaat(name)] = { who, len, a, b or a, name } end
clip(PK, "baby_loop_lucia", "lucia", 3.7, HERS) clip(PK, "baby_loop_thomas", "tomas", 3.7, HIS)
clip(PK, "action_lucia", "lucia", 8.6, HERS, HERL) clip(PK, "action_thomas", "tomas", 8.6, HIS, HISL)
clip(CA, "carry_loop_lucia", "lucia", 5.7, { 0, 0, 0.942, 0.12 }) clip(CA, "carry_loop_thomas", "tomas", 5.7, { -0.165, 0.1, 1.125, -1.45 })
for i = 1, 7 do clip(CA, "carry_idle_0" .. i .. "_lucia", "lucia", 6, { 0, 0, 0.942, 0.12 }) clip(CA, "carry_idle_0" .. i .. "_thomas", "tomas", 6, { -0.165, 0.1, 1.125, -1.45 }) end
W.C = C
for _, n in { "enter", "idle", "dialogue_01", "dialogue_02", "exit_pocket" } do local l = if n == "idle" then 10 elseif string.find(n, "dia") then 11 elseif n == "exit_pocket" then 1.35 else 6 clip(FE, n .. "_lucia", "lucia", l, F) clip(FE, n .. "_thomas", "tomas", l, G) clip(FE, n .. "_feed_bottle", "bottle", l, G) end
local function put(e, c, p) -- where a clip puts one
  local a, b, z = c.c[3], c.c[4], c.at
  local l = {} for i = 1, 4 do l[i] = a[i] + (b[i] - a[i]) * p end
  local t = math.rad(z[4])
  e.x, e.y, e.z = z[1] + l[1] * math.cos(t) - l[2] * math.sin(t), z[2] + l[1] * math.sin(t) + l[2] * math.cos(t), z[3] + l[3]
  e.h = (l[4] + t + math.pi) % (2 * math.pi) - math.pi
end
local function need(h, what) local e = W.ent[h] if e == nil then wrong(what .. " on nobody") return {} end return e end
local N = {}
TN = N
N["PLAYER::PLAYER_PED_ID"] = function() return W.player end
N["PLAYER::_GET_PLAYER_CHARACTER_HASH"] = function() return W.who end
N["PLAYER::GET_PLAYER_WANTED_LEVEL"] = function() return W.wanted or 0 end
N["PED::IS_PED_ON_FOOT"] = function() return not W.car end
N["PED::IS_PED_DEAD_OR_DYING"] = function() return W.dead == true end
N["ENTITY::GET_ENTITY_HEALTH"] = function() return W.hp end
N["MOBILE::_IS_PED_MOBILE_PHONE_ACTIVE"] = function() return W.phone == true end
N["STREAMING::IS_PLAYER_SWITCH_IN_PROGRESS"] = function() return W.switching == true end
N["ANIMSCENE::_IS_CUTSCENE_PLAYING"] = function() return W.scene == true end
N["WEAPON::SET_CURRENT_PED_WEAPON"] = function() end
N["MISC::SET_TIME_SCALE"] = function(s) W.scale = s end
N["ENTITY::DOES_ENTITY_EXIST"] = function(h) if h == "CRIB____________" and W.t - (W.lent or -9) > 0.3 then return false end return W.ent[h] ~= nil end
N["ENTITY::GET_ENTITY_COORDS"] = function(h) local e = need(h, "coords") return e.x, e.y, e.z end
N["ENTITY::GET_ENTITY_HEADING"] = function(h) return need(h, "heading").h end
local MODELS = { crib = CRIB, teddy = "0xC16ECDF2DC9CB6C5", plant = "0xEBAE6580DA0AEC1E", chair = "0x00000000000000C1" }
N["ENTITY::GET_ENTITY_MODEL"] = function(h) return MODELS[need(h, "model").kind] or "0x0000000000000001" end
N["ENTITY::GET_ENTITY_ROTATION"] = function(h) local q = need(h, "rotation").rot or { 0, 0, 0 } return q[1], q[2], q[3] end
N["ENTITY::SET_ENTITY_ROTATION"] = function(h, a, b, c) need(h, "rotate").rot = { a, b, c } end
local function hkey(x, y, z, r, m) return string.format("%.3f %.3f %.3f %.2f %s", x, y, z, r, m) end
N["ENTITY::CREATE_MODEL_HIDE_EXCLUDING_SCRIPT_OBJECTS"] = function(x, y, z, r, m) local k = hkey(x, y, z, r, m) if W.hides[k] then wrong("hidden twice") end W.hides[k] = true
  for _, e in W.ent do if e.home and MODELS[e.kind] == m and math.abs(e.x - x) + math.abs(e.y - y) < r then e.vis = false end end end
N["ENTITY::REMOVE_MODEL_HIDE"] = function(x, y, z, r, m) local k = hkey(x, y, z, r, m) if not W.hides[k] then wrong("shown without a hide") end W.hides[k] = nil
  for _, e in W.ent do if e.home and MODELS[e.kind] == m and math.abs(e.x - x) + math.abs(e.y - y) < r then e.vis = true end end end
N["ENTITY::SET_ENTITY_COORDS_NO_OFFSET"] = function(h, x, y, z, keep) local e = need(h, "place") e.x, e.y, e.z = x, y, z if not keep then W.clips[h] = nil end end
N["ENTITY::SET_ENTITY_HEADING"] = function(h, a) need(h, "turn").h = a end
N["ENTITY::SET_ENTITY_VISIBLE"] = function(h, on) local e = need(h, "visible") e.vis = on if on and e.kind == "tomas" and not (e.dressed and W.clips[h]) then wrong("Tomas shown undressed or without a clip") end end
N["ENTITY::SET_ENTITY_ALPHA"] = function(h) need(h, "alpha") end
N["ENTITY::SET_ENTITY_AS_MISSION_ENTITY"] = function(h) need(h, "ours") end
N["ENTITY::SET_ENTITY_INVINCIBLE"] = function(h) need(h, "invincible") end
N["ENTITY::SET_ENTITY_COLLISION"] = function(h, on) need(h, "collision").solid = on end
N["ENTITY::FREEZE_ENTITY_POSITION"] = function(h, on) need(h, "freeze").frozen = on end
N["ENTITY::SET_ENTITY_NO_COLLISION_ENTITY"] = function(a, b) need(a, "pass") if need(b, "pass").kind == "cabinet" then W.pass = W.t end end
N["PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS"] = function() end N["PED::SET_PED_CAN_RAGDOLL"] = function() end
-- gravity of a person: off by a clip's start (below), on by the title's waking him (a test sets light = false)
N["PED::SET_PED_GRAVITY"] = function(h, on) local e = need(h, "gravity") if e.kind ~= "tomas" or e.on or not W.clips[h] then wrong("gravity switched on one who does not lie") end e.light = not on W.steadied = (W.steadied or 0) + 1 end
local function delete(b) local h = buffer.tostring(b) local e = need(h, "delete") if e.home then wrong("deleted something of the title: " .. tostring(e.kind)) end W.ent[h], W.clips[h] = nil, nil end
N["PED::DELETE_PED"] = delete N["OBJECT::DELETE_OBJECT"] = delete
local function ask(kind, x, y, z) if W.refuse == kind then return 0 end W.made += 1 W.req[W.made] = { kind = kind, at = W.t + (W.slowkind and W.slowkind[kind] or W.slow or 0.5), x = x, y = y, z = z } return W.made end
N["VISE::_CREATE_PED_TRACKED"] = function(m, x, y, z) if m ~= TOMAS then wrong("another person") end return ask("tomas", x, y, z) end
N["VISE::_CREATE_OBJECT_TRACKED"] = function(m, x, y, z) for k, v in MODELS do if v == m then return ask(k, x, y, z) end end if m ~= BOTTLE then wrong("another thing") end return ask("bottle", x, y, z) end
N["VISE::_CREATE_RESULT"] = function(r) local q = W.req[r] if not q then return 0, nil end if W.t < q.at then return 1, nil end if W.never == q.kind then return 3, nil end
  if not q.h then q.h = string.sub(q.kind .. r .. string.rep("_", 16), 1, 16) W.ent[q.h] = { kind = q.kind, x = q.x, y = q.y, z = q.z, h = 0, vis = true, solid = true } end return 2, q.h end
-- As VISE does it (core/src/tracked_spawn.cpp): one still on its way is only let go of, the title makes it all the same and nobody is told. W.norelease: the call fails.
W.releases, W.loose = {}, {}
N["VISE::_CREATE_RELEASE"] = function(r) W.releases[r] = (W.releases[r] or 0) + 1 if W.releases[r] > 1 then wrong("released twice") end if W.norelease then error("not available") end
  local q = W.req[r] W.req[r] = nil if q and W.t < q.at then table.insert(W.loose, q) end return q ~= nil end
N["VISE::_REQUEST_MODEL_OUTFIT"] = function(m, l) if m ~= TOMAS or l ~= 0x3F4D392B then wrong("another look") end W.outfits += 1 W.outfit_at = W.t return "OUTFIT__________" end
N["MISC::_HAS_OUTFIT_REQUEST_LOADED"] = function() return not W.nooutfit and W.t - W.outfit_at > 0.4 end
N["MISC::_RELEASE_OUTFIT_REQUEST"] = function() W.outfits -= 1 end
N["INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED"] = function(h) need(h, "dress").dressed = true return true end
N["STREAMING::REQUEST_ANIM_DICT"] = function(p) W.packs[p] = W.packs[p] or W.t end
N["STREAMING::HAS_ANIM_DICT_LOADED"] = function(p) return not W.nopacks and W.packs[p] ~= nil and W.t - W.packs[p] > 0.6 end
N["STREAMING::REMOVE_ANIM_DICT"] = function(p) W.packs[p] = nil for h, c in W.clips do if c.pack == p then wrong("pack taken away under a running clip") end end end
N["VOLUME::_CREATE_VOLUME_BY_HASH"] = function(_, x, y, z, _, _, _, a, b, c) W.volumes += 1 W.list = {}
  for h, e in W.ent do if h ~= "CRIB____________" and e.home and math.abs(e.x - x) < a / 2 and math.abs(e.y - y) < b / 2 then table.insert(W.list, h) end end table.sort(W.list) if W.ent["CRIB____________"] then table.insert(W.list, "CRIB____________") end if W.unlisted then W.list = {} end return 9 end N["VOLUME::DELETE_VOLUME"] = function() W.volumes -= 1 end
-- a thing that stands but is not in the title's list: W.unlisted; W.nohandle: the title's own question gives no handle either, W.nopool: nor does VISE; W.bare: the house is there without them
local ALIAS = { [MODELS.teddy] = "teddy", [MODELS.plant] = "plant", [CRIB] = "crib" }
local function at_place(x, y, z, r, kind) local best, off = nil, r for h, e in W.ent do local d = math.sqrt((e.x - x) ^ 2 + (e.y - y) ^ 2 + (e.z - z) ^ 2) if MODELS[e.kind] and (kind == nil or e.kind == kind) and d < off then best, off = h, d end end
  if W.bare and best and W.ent[best].home then return nil end if best == "CRIB____________" then W.lent = W.t end return best end
N["OBJECT::DOES_OBJECT_OF_TYPE_EXIST_AT_COORDS"] = function(x, y, z, r, m) return at_place(x, y, z, r, ALIAS[m] or wrong("asked for another model")) ~= nil end
N["OBJECT::GET_CLOSEST_OBJECT_OF_TYPE"] = function(x, y, z, r, m) if W.nohandle then return nil end return at_place(x, y, z, r, ALIAS[m] or wrong("asked for another model")) end
N["VISE::_POOL_FIND_NEAREST"] = function(k, x, y, z, r) if k ~= 2 then wrong("another store") end if W.nopool then return nil end return at_place(x, y, z, r) end
N["ITEMSETS::CREATE_ITEMSET"] = function() W.sets += 1 return 8 end N["ITEMSETS::DESTROY_ITEMSET"] = function() W.sets -= 1 end
N["0xD0BFF476779E8E5E"] = function() return #W.list end
N["ITEMSETS::GET_INDEXED_ITEM_IN_ITEMSET"] = function(i) local h = W.list[i + 1] if h == "CRIB____________" then W.lent = W.t end return h end
N["MISC::_GET_OBJECT_FROM_INDEXED_ITEM"] = function(h) return if W.ent[h] then h else nil end
N["SHAPETEST::START_EXPENSIVE_SYNCHRONOUS_SHAPE_TEST_LOS_PROBE"] = function() return if W.noray then 0 else 5 end
N["SHAPETEST::GET_SHAPE_TEST_RESULT"] = function(_, hit, _, _, thing) buffer.writei32(hit, 0, 1) buffer.writestring(thing, 0, "CABINET_________") return 2 end
N["TASK::PLAY_ENTITY_SCRIPTED_ANIM"] = function(h, b)
  local e = need(h, "clip") if buffer.len(b) ~= 0x90 then wrong("block") end
  local pack, cl = buffer.readu32(b, 8), buffer.readu32(b, 12) local c = C[pack .. "/" .. cl]
  if not c then return wrong("no such clip " .. cl) end
  if c[1] ~= e.kind then wrong(c[5] .. " on " .. tostring(e.kind)) end
  if e.frozen then wrong(c[5] .. " played on somebody frozen") end
  if not N["STREAMING::HAS_ANIM_DICT_LOADED"](pack) then return wrong("the pack is not there: " .. c[5]) end
  if W.refuseclip == c[5] then return end
  local old = { e.x, e.y, e.z }
  local now = { c = c, pack = pack, clip = cl, name = c[5], p = buffer.readf32(b, 0x10), rate = buffer.readf32(b, 0x14), loop = bit32.band(buffer.readu32(b, 0x38), 1) == 1, at = { buffer.readf32(b, 0x58), buffer.readf32(b, 0x5C), buffer.readf32(b, 0x60), buffer.readf32(b, 0x70) } }
  if e.kind == "lucia" and now.name == "action_lucia" and not (W.clips[h] and W.clips[h].name == "action_lucia") then W.before = { math.sqrt((e.x + 2353.16) ^ 2 + (e.y + 5525.73) ^ 2), math.abs(1.46 - e.h) } end
  W.clips[h] = now W.walk = if e.kind == "lucia" then nil else W.walk
  if now.rate > 0 then put(e, now, now.p) local d = math.sqrt((old[1] - e.x) ^ 2 + (old[2] - e.y) ^ 2 + (old[3] - e.z) ^ 2)
    if e.vis and e.kind ~= "bottle" then table.insert(W.log, string.format("%.1f %s begins, moves %.3f m", W.t, now.name, d)) W.jump = math.max(W.jump or 0, if e.kind == "lucia" then d else 0) end
  elseif e.vis then table.insert(W.log, string.format("%.1f %s backwards", W.t, now.name)) end end
N["ENTITY::IS_ENTITY_PLAYING_ANIM"] = function(h, p, c) local n = W.clips[h] return n ~= nil and n.pack == p and n.clip == c end
N["ENTITY::GET_ENTITY_ANIM_CURRENT_TIME"] = function(h, p, c) local n = W.clips[h] return if n and n.pack == p and n.clip == c then n.p else 0 end
N["ENTITY::GET_ENTITY_BONE_INDEX_BY_NAME"] = function() return 7 end
N["ENTITY::ATTACH_ENTITY_TO_ENTITY"] = function(a, b) need(a, "tie") need(b, "tie").has = a need(a, "tie").on = b end
N["ENTITY::DETACH_ENTITY"] = function(a) need(a, "untie").on = nil end
N["TASK::CLEAR_PED_TASKS"] = function(h) need(h, "tasks") W.clips[h] = nil W.walk = nil end
N["TASK::TASK_ACHIEVE_HEADING"] = function(h, a) W.walk = nil W.aim = a W.aimed = W.t W.turned = (W.turned or 0) + 1 end
N["TASK::TASK_GO_STRAIGHT_TO_COORD"] = function(h, a, b) if h ~= W.player then wrong("somebody else walks") end local q = buffer.fromstring(a) local r = buffer.fromstring(b) W.aim = nil W.over = nil W.walk = { buffer.readf32(q, 0), buffer.readf32(q, 4) } W.walkh = 1.46 end
local X = {} W.x = nil -- the second prompt
N["MISC::GET_GAME_TIMER"] = function() if W.notimer then return nil end return math.floor(W.t * 1000) end
N["PLAYER::_IS_INTERACTION_DISABLED"] = function(id) return false end
N["PLAYER::_IS_INTERACTION_INACTIVE"] = function(id) if not (W.x and W.x.id == id) then wrong("asked about another prompt") end return W.xhidden == true end
-- W.nolabel: VISE has none left to lend. W.texts: what other names say (text keys, set texts); the prompt copies its words as it is given the name.
N["VISE::_SET_TEXT_LABEL"] = function(l, b) if W.nolabel then return false end W.label = string.sub(buffer.tostring(b), 1, -2) return true end N["VISE::_CLEAR_TEXT_LABEL"] = function() W.label = nil return true end
N["HUD::_UI_PROMPT_REGISTER_BEGIN"] = function() if W.x then wrong("two second prompts") end W.x = { id = 77, corner = true, text = W.label } return 77 end
N["HUD::_UI_PROMPT_SET_CONTROL_ACTION"] = function(_, c) if c ~= joaat("INPUT_CONTEXT_X") then wrong("another button") end return 1 end
N["HUD::UI_PROMPT_SET_TEXT"] = function(_, l) if l ~= joaat("INTERACT_GREET") then W.x.text = W.texts and W.texts[l] end end
for _, n in { "HUD::_UI_PROMPT_SET_STANDARD_MODE", "HUD::_UI_PROMPT_SET_VISIBLE", "HUD::_UI_PROMPT_SET_ENABLED", "HUD::_UI_PROMPT_END_REGISTRATION" } do N[n] = function() end end
N["HUD::_UI_PROMPT_IS_VALID"] = function(id) return W.x ~= nil and W.x.id == id end
N["HUD::_UI_PROMPT_IS_JUST_PRESSED"] = function() local p = W.pressx W.pressx = nil return p == true end
N["HUD::_UI_PROMPT_DELETE"] = function(id) if not (W.x and W.x.id == id) then wrong("deleted another prompt") end W.x = nil end
W.P = { DEFINITION = 0x86466347, at = function(x, y, z, t) if W.P.DEFINITION ~= 0x2FE1502C then wrong("the second prompt is on Y") end if W.x then wrong("two second prompts") end W.made += 1 W.x = { id = 1000 + W.made, text = t } return W.x.id end,
  exists = function(id) return W.x ~= nil and W.x.id == id end, pressed = function(id) local p = W.pressx W.pressx = nil return p == true end, remove = function(id) if W.x and W.x.id == id then W.x = nil end return true end }
function W.step(dt)
  if W.paused then return end
  W.t += dt
  local me = W.ent[W.player]
  if W.walk and me and not W.blocked then
    local dx, dy = W.walk[1] - me.x, W.walk[2] - me.y local d = math.sqrt(dx * dx + dy * dy)
    local go = math.min(d, W.speed * dt)
    local nx, ny = if d > 0 then me.x + dx / d * go else me.x, if d > 0 then me.y + dy / d * go else me.y
    if ny > -5525.56 and nx < -2352.5 and W.pass ~= W.t - dt and W.pass ~= W.t then ny = math.min(me.y, -5525.56) end -- the cabinet
    if d > 0.06 and not W.over then me.h = math.atan2(-dx, dy) me.x, me.y = nx, ny W.wh = { me.x, me.y } else -- a run in the game: she keeps her heading and shuffles on
      if not W.over then W.over = W.t end if W.t - W.over < 1.1 then me.x += -math.sin(me.h) * 0.12 * dt me.y += math.cos(me.h) * 0.12 * dt end end
  end
  if W.aim and me and W.turns and W.t - W.aimed > (W.late or 0.7) then local a = (W.aim - me.h + math.pi) % (2 * math.pi) - math.pi me.h += math.clamp(a, -1.2 * dt, 1.2 * dt) end
  for h, c in W.clips do local e = W.ent[h]
    c.p += dt * c.rate / c.c[2]
    if c.loop then c.p %= 1 elseif c.rate > 0 and c.p > 1.02 or c.rate < 0 and c.p < 0 then W.clips[h] = nil continue end
    if c.rate > 0 then put(e, c, math.min(c.p, 1)) end end
  local n = 0 for _, e in W.ent do if e.kind == "tomas" then n += 1 end end W.most = math.max(W.most, n)
  if n > 1 then wrong("two of him") end
end
W.ticks, W.unloads, W.heard = {}, {}, {}
local function count(sig) local n = 0 for a in string.gmatch(string.match(sig, "^(.-)%->") or "", "[^,]+") do n += if a == "v3" then 3 else 1 end return n end
function W.native(id, sig, ...) local f = N[id] if f == nil then wrong("unknown native " .. id) error("unknown native " .. id) end
  if select("#", ...) ~= count(sig) then wrong(id .. ": " .. select("#", ...) .. " values for " .. sig) end return f(...) end
W.vise = { joaat = joaat, mm3_64 = function(n) return if n == "prop_am_bed_crib_01a" then CRIB else BOTTLE end, log = function(t) table.insert(W.log, string.format("%.1f %s", W.t, t)) if string.find(t, "FAULT") then wrong(t) end end,
  native = { available = function() return not W.away end, handle_valid = function(h) return type(h) == "string" and #h == 16 end, call = W.native },
  storage = { get = function(k) return W.store[k] end, set = function(k, v) W.store[k] = v end },
  gameui = { save_get = function() if W.nonote then return 0, nil, "not_read" end return 1, if W.rebuilt then "on=1;homes=1;rebuilt=1" else "on=0;rebuilt=0" end },
  story = { is_mission_active = function() return W.mission == true end },
  on_unload = function(f) table.insert(W.unloads, f) end, on_tick = function(f) table.insert(W.ticks, f) end,
  events = { on = function(name, f) W.heard[name] = f end, emit = function() end } }
W.menu = {}
local page = { add_toggle = function(_, id, _, _, on, f) W.menu[id] = f end, set_toggle = function() end }
W.require = function(n)
  if n == "menu_bridge" then return { new = function() return { add_menu = function(_, id) W.page = id return page end, sync = function() end, poll = function() end, is_dirty = function() return false end } end } end
  if n == "prompt_helpers" then return W.P end
  assert(n == "game_ui", n)
  return { is_menu_open = function() return W.open == true end, update = function() if W.press then local p = W.prompts[1] W.press = nil if p then p.press(p) end end end,
    prompt_at = function(px, py, pz, text, press) local p = { text = text, press = press, at = { px, py, pz } } p.remove = function() local i = table.find(W.prompts, p) if i then table.remove(W.prompts, i) end end p.exists = function() return table.find(W.prompts, p) ~= nil end
      table.insert(W.prompts, p) if #W.prompts > 1 then wrong("two prompts of ours") end return p end } end
-- conversations
W.talks, W.said, W.other, W.room, W.calls = {}, {}, false, 140545, {}
local NAMES = {} for _, n in { "BABY_CRY", "SOOTHE", "LOOK_AT_BABY", "TALK", "TALK_TOMMY_RESP", "IG2_PICK_UP_BABY1", "IG2_PICK_UP_BABY2", "IG4_FEED_BOTTLE1", "IG4_FEED_BOTTLE2" } do NAMES[joaat("SFH_TAXI_" .. n)] = n end
for i = 1, 7 do NAMES[joaat("SFH_TAXI_IG3_CARRY_IDLE" .. i)] = "IDLE" .. i end
local function talk(id, what) if not NAMES[id] then wrong("no such conversation") end local c = W.talks[id] if not c then wrong(what .. " of one not made: " .. tostring(NAMES[id])) return {} end return c end
N["AUDIO::_IS_SCRIPTED_CONVERSATION_CREATED"] = function(id) return W.talks[id] ~= nil end
N["AUDIO::CREATE_NEW_SCRIPTED_CONVERSATION"] = function(id) if not NAMES[id] then wrong("no such conversation") end if W.talks[id] then wrong("made twice") end W.talks[id] = { at = W.t } end
N["AUDIO::_PRELOAD_SCRIPTED_CONVERSATION"] = function(id) talk(id, "load") end
N["AUDIO::IS_SCRIPTED_CONVERSATION_LOADED"] = function(id) if W.notalk then return false end local c = W.talks[id] if not c then return false end if (NAMES[id] == "TALK" or NAMES[id] == "TALK_TOMMY_RESP") and (W.used[id] or 0) >= 5 then W.empty += 1 return false end return W.t - c.at > 0.2 end
W.used, W.empty, W.clears = {}, 0, 0
N["AUDIO::_CLEAR_CONVERSATION_LINE_HISTORY"] = function(id) if not NAMES[id] then wrong("history of no conversation") end if W.talks[id] then wrong("history cleared while it exists") end W.used[id] = 0 W.clears += 1 end
N["AUDIO::ADD_PED_TO_CONVERSATION"] = function(id, h) need(h, "speaker") talk(id, "people") end
N["AUDIO::_GET_SCRIPTED_CONVERSATION_NUM_LINES"] = function() return 2 end
N["AUDIO::_PLAY_SCRIPTED_CONVERSATION"] = function(id) local c = talk(id, "play") c.began = W.t W.used[id] = (W.used[id] or 0) + 1 for k, o in W.talks do if k ~= id and o.began and W.t - o.began < 4.5 then wrong("two sounds at once") end end if W.other then wrong("spoke into the title's talk") end
  local e for _, x in W.ent do if x.kind == "tomas" then e = x end end table.insert(W.said, { NAMES[id], W.t, W.clips[W.player] and W.clips[W.player].name or "-" }) end
N["AUDIO::IS_SCRIPTED_CONVERSATION_PLAYING"] = function(id) local c = W.talks[id] return c ~= nil and c.began ~= nil and W.t - c.began < 4.5 end
N["AUDIO::STOP_SCRIPTED_CONVERSATION"] = function(id) local c = talk(id, "stop") if not c.began then W.left = (W.left or 0) + 1 else W.fades = W.t end W.talks[id] = nil end -- never played: its remains stay
N["AUDIO::_IS_ANY_SCRIPTED_CONVERSATION_ONGOING"] = function() return W.other or next(W.talks) ~= nil or (W.left or 0) > 0 end
N["AUDIO::_IS_ANY_SCRIPTED_CONVERSATION_PLAYING"] = function() for _, c in W.talks do if c.began then return true end end return W.other or W.t - (W.fades or -9) < 0.2 end
-- walking
N["INTERIOR::GET_INTERIOR_AT_COORDS"] = function() return 140545 end
N["INTERIOR::GET_INTERIOR_FROM_ENTITY"] = function() return W.room end
N["CAMERA::IS_SCREEN_FADED_OUT"] = function() return W.dark == true end
N["PED::IS_PED_RAGDOLL"] = function() return W.falls == true end
N["ENTITY::GET_ENTITY_SPEED"] = function() return W.speedy or 0 end
N["ENTITY::IS_ENTITY_ATTACHED"] = function(h) return need(h, "tied?").on ~= nil end
N["ENTITY::GET_CARRIABLE_ENTITY_STATE"] = function() return 1 end
N["ENTITY::GET_OFFSET_FROM_ENTITY_GIVEN_WORLD_COORDS"] = function(h, x, y, z) local e = need(h, "offset") local a, b = x - e.x, y - e.y return a * math.cos(e.h) + b * math.sin(e.h), -a * math.sin(e.h) + b * math.cos(e.h), z - e.z end
N["PED::SET_PED_MAX_MOVE_BLEND_RATIO"] = function(h, v) if v ~= 1 then wrong("not a walk") end W.limit = h end
N["PED::_CLEAR_PED_MAX_MOVE_BLEND_RATIO"] = function() W.limit = nil end
N["PAD::DISABLE_CONTROL_ACTION"] = function(g, c, on) if on ~= true then wrong("the button") end W.nosprint = W.t end
N["TASK::CLEAR_PED_SECONDARY_TASK"] = function(h) if W.clips[h] and W.clips[h].free then W.clips[h] = nil end end
N["TASK::_REQUEST_CARRIABLE_CONFIG"] = function(c) if c == 0x512CE4D6 then wrong("the setup for the dead") end W.config = W.t end
N["TASK::_HAS_REQUESTED_CARRIABLE_CONFIG_LOADED"] = function() return not W.noconfig and W.t - (W.config or 1e9) > 0.5 end
N["TASK::TASK_CARRIABLE"] = function(b, c, h, slot) if slot ~= 0xC9843C43 then wrong("slot") end local q = need(b, "carried") if q.frozen then wrong("carried frozen") end W.clips[b] = nil q.on, q.off = h, { -0.14, 0.14, 0.18, -1.57 } end
N["PED::DETACH_CARRIABLE_ENTITY"] = function(h) need(h, "let go").on = nil end
local tie = N["ENTITY::ATTACH_ENTITY_TO_ENTITY"]
N["ENTITY::ATTACH_ENTITY_TO_ENTITY"] = function(a, b, bone, x, y, z, ...) tie(a, b) if W.ent[a].kind == "tomas" then W.ent[a].off = { x, y, z, select(3, ...) } end end
local fixed = N["TASK::PLAY_ENTITY_SCRIPTED_ANIM"]
N["TASK::PLAY_ENTITY_SCRIPTED_ANIM"] = function(h, b) if buffer.readu32(b, 0x48) == 1 then if need(h, "clip").on then wrong("a clip at a place while he is tied") end return fixed(h, b) end
  local e, c = need(h, "clip"), W.C[buffer.readu32(b, 8) .. "/" .. buffer.readu32(b, 12)] if not c then return wrong("no such free clip") end if c[1] ~= e.kind then wrong(c[5] .. " on " .. e.kind) end
  local how = buffer.readu32(b, 0x38) if e.kind == "lucia" and bit32.band(how, 48) ~= 48 then wrong("she could not walk") end if e.kind == "tomas" and not e.on then wrong("he floats") end
  W.clips[h] = { c = c, pack = buffer.readu32(b, 8), clip = buffer.readu32(b, 12), name = c[5], p = 0, rate = 0, loop = bit32.band(how, 1) == 1, free = true, mask = buffer.readu32(b, 0x1C), at = { 0, 0, 0, 0 } } end
local step = W.step
function W.step(dt) step(dt) if W.paused then return end for h, c in W.clips do if c.free then c.p += dt / c.c[2] if c.loop then c.p %= 1 elseif c.p > 1.02 then W.clips[h] = nil end end end
end

-- 3 x 3, m[row][column]
local function mul(a, b) local o = {} for r = 1, 3 do o[r] = {} for c = 1, 3 do o[r][c] = a[r][1] * b[1][c] + a[r][2] * b[2][c] + a[r][3] * b[3][c] end end return o end
local function on(a, x, y, z) return a[1][1] * x + a[1][2] * y + a[1][3] * z, a[2][1] * x + a[2][2] * y + a[2][3] * z, a[3][1] * x + a[3][2] * y + a[3][3] * z end
local function rx(a) local c, s = math.cos(a), math.sin(a) return { { 1, 0, 0 }, { 0, c, -s }, { 0, s, c } } end
local function ry(a) local c, s = math.cos(a), math.sin(a) return { { c, 0, s }, { 0, 1, 0 }, { -s, 0, c } } end
local function rz(a) local c, s = math.cos(a), math.sin(a) return { { c, -s, 0 }, { s, c, 0 }, { 0, 0, 1 } } end
local function turn(x, y, z) return mul(rz(z), mul(rx(x), ry(y))) end
W.size, W.sway = 0.94, 0
local BONES = { [vise and 0 or 0] = false } BONES = {}
local function J(n) return W.vise.joaat(n) end
W.index = { [J("PH_R_Hand")] = 7, [J("SKEL_Spine3")] = 41, [J("SKEL_Spine5")] = 43, [J("SKEL_L_Hand")] = 18 }
-- her bones in her own space: the chest leans and turns with the steps (W.sway -1 to 1), its axes are not hers
function W.bone(i) local s = W.sway
  local chest = mul(turn(0.09 * s, 0.05 * s, 0.12 * s), turn(1.45, 0.2, -1.5))
  if i == 43 then return { 0.03 * s, 0.02 + 0.03 * s, 0.42 + 0.02 * s }, chest elseif i == 41 then return { 0.02 * s, 0.01 + 0.02 * s, 0.25 + 0.02 * s }, chest end
  return { -0.1, 0.25, 0.1 }, turn(0.3, 0.4, 0.5) end
local function frame(e) return e.m or rz(e.h) end W.frame, W.mul, W.on = frame, mul, on
local function seat(e) local o, her = e.tie, W.ent[e.on] if not (o and her) then return end
  local b, B = { 0, 0, 0 }, rz(0) if o.bone >= 0 then b, B = W.bone(o.bone) end
  local x, y, z = on(B, o[1], o[2], o[3]) local H = frame(her)
  x, y, z = on(H, W.size * (b[1] + x), W.size * (b[2] + y), W.size * (b[3] + z))
  e.x, e.y, e.z, e.m = her.x + x, her.y + y, her.z + z, mul(H, mul(B, turn(o[4], o[5], o[6]))) e.h = math.atan2(-e.m[1][2], e.m[2][2]) end
N["ENTITY::GET_ENTITY_BONE_INDEX_BY_NAME"] = function(h, n) need(h, "bone") return W.index[n] or -1 end
N["ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE"] = function(h, i) local e = need(h, "bone") local b = W.bone(i) local x, y, z = on(frame(e), W.size * b[1], W.size * b[2], W.size * b[3]) return e.x + x, e.y + y, e.z + z end
N["ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS"] = function(h, x, y, z) local e = need(h, "frame") local a, b, c = on(frame(e), x, y, z) return e.x + a, e.y + b, e.z + c end
N["ENTITY::ATTACH_ENTITY_TO_ENTITY"] = function(a, b, bone, x, y, z, p, q, r, f1, f2, f3, f4, order) tie(a, b) if order ~= 2 then wrong("order") end local e = W.ent[a] if e.kind == "tomas" then if f1 or f2 or f3 then wrong("flags") end e.tie = { x, y, z, p, q, r, bone = bone } if not W.tielate then seat(e) end end end
N["ENTITY::SET_ENTITY_ROTATION"] = function(h, x, y, z, order) local e = need(h, "turned") if e.kind ~= "tomas" then e.rot = { x, y, z } return end if e.on then wrong("turned while tied") end e.m = nil e.h = z if x ~= 0 or y ~= 0 then wrong("not upright") end end
local untie = N["ENTITY::DETACH_ENTITY"] N["ENTITY::DETACH_ENTITY"] = function(a, ...) untie(a, ...) local e = W.ent[a] if e.kind == "tomas" then e.tie = nil end end
local play = N["TASK::PLAY_ENTITY_SCRIPTED_ANIM"]
N["TASK::PLAY_ENTITY_SCRIPTED_ANIM"] = function(h, b) local e = need(h, "clip") if bit32.btest(buffer.readu32(b, 0x38), 0x8000) then e.light = true end if e.kind == "tomas" and not e.on and e.m then if e.m[3][3] < 0.9999 then wrong("a clip on him while he leans") end e.m = nil end return play(h, b) end
local before = W.step
function W.step(dt) before(dt) if W.paused then return end for _, e in W.ent do if e.kind == "tomas" and e.on and e.tie then seat(e) end end end
if not BOTH then vise, require = W.vise, W.require end
function W.run(s) local dt = 1 / 30 for _ = 1, math.floor(s / dt) do W.step(dt * W.scale) if W.live and W.heard["epilogue_vi:partner"] and not W.silent and math.floor(W.t) ~= math.floor(W.t - dt) then W.heard["epilogue_vi:partner"]({ lives = if W.rebuilt then "key_lento" else "", place = "", starts = "" }) end for _, f in W.ticks do f(dt * W.scale) end end end
function W.wait(f, s) local t0 = W.t while W.t - t0 < s do if f() then return true end W.run(0.1) end return f() end
-- crouching: her hips, the duck input and what switches it off for a frame (-0.03 standing, -0.48 crouched)
do
  W.index[W.vise.joaat("SKEL_Pelvis")] = 5 W.duck_off = -9
  local bone = W.bone function W.bone(i) if i == 5 then return { 0, 0, if W.crouched then -0.48 else -0.03 }, { { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } } end return bone(i) end
  local pad = N["PAD::DISABLE_CONTROL_ACTION"] N["PAD::DISABLE_CONTROL_ACTION"] = function(g, c, on) if c == 0xDB096B85 then W.duck_off = W.t end return pad(g, c, on) end
  function W.tap() if W.t - W.duck_off > 0.05 then W.crouched = not W.crouched end end
end
