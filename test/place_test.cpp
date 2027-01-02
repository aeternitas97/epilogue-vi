// Offline check of namespace start_place: where a loaded game starts, by the script's note in the savegame.
// From this folder: g++ -std=c++17 -O2 -Wall -Wextra test/place_test.cpp -o /tmp/place_test && /tmp/place_test
#include "../library/epilogue_vi_home.cpp"

namespace {
namespace p = start_place;
int bad = 0, hooks = 0, named = 0;
void check(const char* what, bool ok) { std::printf("%s %s\n", ok ? "ok    " : "WRONG ", what), bad += !ok; }

// The title: the two functions' first bytes at their places, a savegame's block "the player", and where the title put them.
std::vector<std::uint8_t> exe(p::CALL - p::AFTER_LOAD + 0x100);
struct Block {
    std::uint8_t head[p::PLACE];
    float at[4];
    std::uint8_t rest[p::HAS_PLACE - p::PLACE - 16], placed, more[7];
};
static_assert(offsetof(Block, placed) == p::HAS_PLACE);
Block block{};
float player[4];
int steps = 0;
GAMES_OWN void behind(void* b) { std::memcpy(player, static_cast<Block*>(b)->at, sizeof player), ++steps; }
bool block_kept = true;
void after_load()
{
    const Block before = block;
    steps = 0, p::after_load(&block);
    block_kept = block_kept && steps == 1 && std::memcmp(&before, &block, sizeof block) == 0;
}
GAMES_OWN std::uint64_t behind_apply(void*) { return 0; }

// VISE: one note, and the number of the load. Before the first savegame it has neither.
std::string note;
std::uint64_t load = 0;
std::int32_t there = 0;
bool ready = false;
std::uint32_t version = 1, misses = 0; // of VISE's table: its version, and the bytes missing at its end
vise_status_t refuses = VISE_OK;
vise_status_t VISE_CALL get(void*, const char* name, std::uint64_t* out_load, char* to, std::uint32_t room, std::uint32_t* length, std::int32_t* is)
{
    named += std::strcmp(name, "Epilogue VI") == 0;
    *out_load = load, *length = static_cast<std::uint32_t>(note.size()), *is = there;
    if (note.size() > room)
        return VISE_ERR_OUT_OF_MEMORY;
    if (to && !note.empty())
        std::memcpy(to, note.data(), note.size());
    return VISE_OK;
}
int VISE_CALL table(void* to, std::uint32_t size)
{
    if (!ready)
        return 0;
    p::Table all{};
    all.size = std::min<std::uint32_t>(size, sizeof all - misses), all.version = version, all.ctx = &note, all.save_data_get = get; // the size is what was copied
    std::memcpy(to, &all, all.size);
    return 1;
}
std::vector<std::string> lines;

// A savegame is read with these homes open in it, then the title puts the player in their place.
struct Place {
    float x, y, z;
};
constexpr unsigned KEYLENTO = 1, MOTEL = 2, BAYSIDE = 4, HOTEL = 8, TOWER = 16;
Place loaded(const std::string& with, unsigned open, Place at, bool anew = true)
{
    note = with, there = !with.empty(), load += anew;
    std::uint8_t group[saves::GROUP];
    std::memset(group, 0, sizeof group), std::memset(group, 0x80, saves::SLOTS);
    for (std::size_t i = 0; i < saves::ESTATES.size(); ++i) {
        std::uint8_t* const one = group + saves::SLOTS + i * saves::SLOT;
        group[i] = 1, std::memcpy(one, &saves::ESTATES[i], 4), one[4] = open >> i & 1, one[5] = saves::HOME;
    }
    struct {
        std::uint64_t first;
        std::uint32_t groups, more;
        void* list;
    } list{0, 1, 0, group};
    saves::apply(&list);
    block.at[0] = at.x, block.at[1] = at.y, block.at[2] = at.z, block.at[3] = 1, block.placed = 1;
    after_load();
    lines.clear(), p::frame(0.1);
    return {player[0], player[1], player[2]};
}
bool is(const Place& a, const Place& b) { return a.x == b.x && a.y == b.y && a.z == b.z; }
bool is_home(const Place& a, std::size_t i) { return a.x == start::PLACES[i].x && a.y == start::PLACES[i].y && a.z == start::PLACES[i].z; }
bool said(const char* words)
{
    return std::any_of(lines.begin(), lines.end(), [&](const std::string& l) { return l.find(words) != std::string::npos; });
}
} // namespace

int main()
{
    std::uint8_t* const call = exe.data() + (p::CALL - p::AFTER_LOAD);
    std::memcpy(call, p::CALL_BEGINS, sizeof p::CALL_BEGINS);
    std::memcpy(exe.data(), p::BODY, sizeof p::BODY);
    game = reinterpret_cast<Address>(exe.data()) - p::AFTER_LOAD;
    vise_host_api_v1 api{};
    api.abi_major = 1, api.abi_minor = 6;
    api.log = [](void*, auto, vise_str_view_t s) { lines.emplace_back(s.data, s.len); };
    api.register_hook = [](void*, const vise_hook_desc_v1* h, vise_handle_t*) -> vise_status_t {
        ++hooks;
        if (refuses != VISE_OK)
            return refuses;
        if (h->target_rva == p::HAND_OVER) { // what it does: mover_test.cpp
            check("the script's record: 17 bytes, six whole instructions", h->expected_len == 17);
            return VISE_OK;
        }
        check("the hook is at the block's own step, 13 bytes, five whole instructions", h->target_rva == 0x28822C0 && h->expected_len == 13);
        *h->original = reinterpret_cast<void*>(behind);
        return VISE_OK;
    };
    api.invoke_native = [](auto...) -> vise_status_t { return VISE_OK; };
    host = &api;
    saves::games_apply = behind_apply;
    p::find = [] { return p::GetTable(table); };

    // The notes of two savegames made at the home before the pick: in both the story has the Penthouse open, and no other.
    const std::string key_lento = "v1;on=1;asked=1;over=1;rebuilt=1;home=keylento;back=stay;washome=bayside;atx=99530;aty=101241;held.last=321;open.keylento=1;shut.tower=1;icon.bayside=on";
    const std::string motel = "v1;on=1;asked=1;over=1;rebuilt=1;home=motel;back=stay;washome=tower;held.last=321;open.motel=1;shut.tower=1;icon.tower=on";
    const Place bayside{-470, 1241, 8.1f}, tower{4, -948, 189}, lobby{-28.6f, -935.8f, 9.6f}, street{500, 500, 4};

    for (const vise_status_t code : {VISE_ERR_ALREADY_REGISTERED, VISE_ERR_NOT_FOUND}) { // VISE knows of the other mod, or only the first bytes are others
        lines.clear(), hooks = 0, refuses = code, p::start();
        check("another mod was first: left out, and said once", hooks == 1 && !p::taken && lines.size() == 1 && said("another mod seems to have this call already") && p::want_note() && named == 0);
    }
    lines.clear(), exe[0x1C] ^= 1, refuses = VISE_OK, p::start();
    check("another function there: not taken, and said once", hooks == 1 && !p::taken && lines.size() == 1 && said("another mod"));
    lines.clear(), exe[0x1C] ^= 1, p::start();
    check("taken: both calls say that they are ready", lines.size() == 2 && lines[0] == "epilogue_vi: library: start place, the script's record: ready" && lines[1] == "epilogue_vi: library: start place: ready");
    check("taken; VISE has no table yet: asked again later", p::taken && !p::asked && !p::want_note());
    for (int i = 0; i < 1000; ++i)
        p::want_note();
    check("... also after a thousand times, but then once a second", !p::want_note() && !p::asked);
    std::this_thread::sleep_for(std::chrono::milliseconds(1050));
    check("a load before the note was asked for: the title's place", is(loaded(motel, TOWER, tower), tower) && named == 0);
    for (const bool newer : {true, false}) {
        ready = true, version = newer ? 2 : 1, misses = newer ? 0 : 8, lines.clear(), p::tries = 0;
        const bool settled = p::want_note() && p::want_note();
        check(newer ? "VISE's table has another version: not used, said once" : "... or ends before the place that is needed: the same", settled && !p::asked && named == 0 && lines.size() == 1 && said("not the one this was made for"));
        p::asked = p::no_table = false, p::table = {};
    }
    check("... a load then: the title's place", is(loaded(motel, TOWER, tower), tower) && named == 0);
    version = 1, misses = 0, load = 0, note.clear();
    check("then VISE is asked for the note, by the script's name for it, once", p::want_note() && p::asked && p::want_note() && named == 1);

    check("Penthouse, shut in the note: starts at the motel", is_home(loaded(motel, TOWER, tower), 1) && said("starts at motel"));
    check("... saved in its lobby, too", is_home(loaded(motel, TOWER, lobby), 1));
    check("Bayside, which the note does not name and the story has closed: starts at Key Lento", is_home(loaded(key_lento, TOWER, bayside), 0) && said("starts at keylento"));
    check("... the fourth number is left as it was", player[3] == 1);
    check("the step is taken twice in one load: the same both times", is_home(loaded(key_lento, TOWER, bayside, false), 0));
    const std::string_view speaks = "{\"on\":\"\",\"off\":\"\"}";
    saves::on_saves(nullptr, {}, {speaks.data(), speaks.size()});
    check("... again while the game is running, without a savegame: the title's place", is(loaded(key_lento, TOWER, bayside, false), bayside));
    check("... and the next savegame is answered again", is_home(loaded(key_lento, TOWER, bayside), 0));
    block.at[0] = bayside.x, block.at[1] = bayside.y, block.placed = 0, ++load, after_load();
    check("a block that puts nobody anywhere: passed on as it is", player[0] == bayside.x);
    block.placed = 1, ++load, after_load();
    check("the homes' list is still the last savegame's: it is not used, Bayside is not named", player[0] == bayside.x);
    block.at[0] = tower.x, block.at[1] = tower.y, block.at[2] = tower.z, ++load, after_load();
    check("... the Penthouse is, and needs no list", player[0] == start::PLACES[0].x);
    p::frame(0.1);

    check("no note: the title's place", is(loaded("", TOWER, bayside), bayside) && lines.empty());
    check("a note of another version: the title's place", is(loaded("v2" + key_lento.substr(2), TOWER, bayside), bayside) && is(loaded("v10;on=1;home=motel;shut.tower=1", TOWER, tower), tower));
    check("the epilogue does not run in it: the title's place", is(loaded("v1;on=0;asked=1;over=1;home=motel;shut.tower=1", TOWER, tower), tower));
    check("on the way back: the title's place", is(loaded("v1;on=1;back=going;home=motel;shut.tower=1", TOWER, tower), tower));
    check("saved in the street, far from every home: the title's place", is(loaded(motel, TOWER, street), street));
    check("saved in the picked home: the title's place", is(loaded(motel, TOWER, {-5365, 3481, 66}), {-5365, 3481, 66}));
    check("no home picked, or an unknown one: the title's place", is(loaded("v1;on=1;shut.tower=1", TOWER, tower), tower) && is(loaded("v1;on=1;home=attic;shut.tower=1", TOWER, tower), tower));
    check("the picked home is closed itself: the title's place", is(loaded("v1;on=1;home=tower;shut.tower=1;shut.hotel=1", TOWER | HOTEL, {2000, 1592, 25}), {2000, 1592, 25}));
    const std::string all = "v1;on=1;home=keylento;open.keylento=1;open.bayside=1;open.motel=1;open.hotel=1";
    check("All safehouses, nothing is shut: the title's place", is(loaded(all, TOWER, tower), tower) && is(loaded(all, TOWER, bayside), bayside));
    check("All safehouses, only the Penthouse shut: Bayside stays, the Penthouse does not", is(loaded(all + ";shut.tower=1", TOWER, bayside), bayside) && is_home(loaded(all + ";shut.tower=1", TOWER, tower), 0));
    check("a home the story has open and the note does not name: the title's place", is(loaded(key_lento, TOWER | BAYSIDE, bayside), bayside));
    check("the savegame's list does not fit the note: only what the note names", is(loaded(key_lento, 0, bayside), bayside) && is_home(loaded(key_lento, 0, tower), 0));
    saves::story = 0, note = key_lento, ++load, block.at[0] = bayside.x, block.at[1] = bayside.y, after_load();
    check("the savegame's list was not seen: the same", player[0] == bayside.x);

    const std::string_view off = "{\"enabled\":false,\"on\":\"\",\"off\":\"\"}", on = "{\"enabled\":true,\"on\":\"\",\"off\":\"\"}";
    // The next start of the game: nothing is known but what is beside the library, and the script has not spoken.
    const auto next_start = [] { saves::start_place_off = false, saves::start_place_off = mark::start(); };
    const auto hears = [](std::string_view what) { saves::on_saves(nullptr, {}, {what.data(), what.size()}); };
    next_start(), hears(on), next_start();
    const auto file = mark::file;
    check("its file is beside the library", file.size() > 21 && file.substr(file.size() - 21) == "/epilogue_vi_home.off" && file.find("vise-hot") == file.npos);
    check("no file, the script has not spoken: starts at the picked home", !mark::is_there(file) && is_home(loaded(motel, TOWER, tower), 1));
    saves::ready = false, hears(off);
    check("switched off, and VISE refused the savegame's calls: heard all the same", is(loaded(motel, TOWER, tower), tower));
    check("... and kept", mark::is_there(file));
    next_start();
    check("switched off, the next start of the game, the script has not spoken: the title's place", is(loaded(motel, TOWER, tower), tower) && is(loaded(key_lento, TOWER, bayside), bayside));
    hears(off), check("... still off: the file stays", mark::is_there(file));
    hears(on), check("... on again: gone", !mark::is_there(file) && is_home(loaded(motel, TOWER, tower), 1));
    next_start(), check("... and the start after that: starts at the picked home", is_home(loaded(motel, TOWER, tower), 1));
    mark::file = "/proc/none/epilogue_vi_home.off", lines.clear(), hears(off), hears(off);
    check("it can't be written: said once, and off all the same", lines.size() == 1 && is(loaded(motel, TOWER, tower), tower));
    mark::file = file, hears(off);
    check("... not tried again each second", !mark::is_there(file));
    mark::again = {}, hears(off);
    check("... but later, and then it is kept", mark::is_there(file) && lines.empty());
    mark::file = "/proc/self/stat", hears(on), hears(on); // there, and can't be taken away
    check("switched on and the file can't be taken away: said once, not taken for done", lines.size() == 1 && mark::off);
    mark::file = file, mark::again = {}, hears(on);
    check("... later it is gone", !mark::is_there(file) && !mark::off);
    saves::ready = true, hears(off);
    check("switched off in the menu: the title's place", is(loaded(motel, TOWER, tower), tower));
    saves::on_saves(nullptr, {}, {on.data(), on.size()});
    check("... on again", is_home(loaded(motel, TOWER, tower), 1) && !mark::is_there(file));

    call[0] = 0xE9; // as Load Where Saved's jump, which may come after this library
    check("Load Where Saved is there: the title's place, said once", is(loaded(motel, TOWER, tower), tower) && said("another mod") && is(loaded(key_lento, TOWER, bayside), bayside) && lines.empty());
    check("in every case the savegame's block was as before afterwards, and the title's step ran once", block_kept);
    std::puts(bad ? "WRONG" : "ALL OK");
    std::fflush(stdout);
    _exit(bad != 0);
}
