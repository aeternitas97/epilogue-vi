// Offline check of namespace saves: a hand-made copy of the title's list of homes, before and after.
// From this folder: g++ -std=c++17 -O2 -Wall -Wextra test/saves_test.cpp -o /tmp/saves_test && /tmp/saves_test
#include "../library/epilogue_vi_home.cpp"

namespace {
namespace s = saves;
int bad = 0, collected = 0, applied = 0, hooks = 0, refuse = -1;
void check(const char* what, bool ok) { std::printf("%s %s\n", ok ? "ok    " : "WRONG ", what), bad += !ok; }
std::string sent, last_said;

struct Entry { std::uint32_t id; std::uint8_t on, kind, rest[2]; };
struct Group { std::uint8_t control[16]; Entry one[16]; };
static_assert(sizeof(Group) == 0x90 && sizeof(Entry) == 8);
Group list[2];
struct Copy { std::uint64_t head; std::uint32_t groups, count; Group* at; } block{0, 2, 9, list};
static_assert(offsetof(Copy, at) == 0x10);

GAMES_OWN std::uint64_t behind_collect(void*) { return ++collected, 0x1234; }
GAMES_OWN std::uint64_t behind_apply(void*) { return ++applied, 0x5678; }
void put(int group, int slot, std::uint32_t id, std::uint8_t on, std::uint8_t kind, std::uint8_t control = 0x11)
{
    list[group].control[slot] = control, list[group].one[slot] = {id, on, kind, {0xAB, 0xCD}};
}
void fill()
{
    std::memset(list, 0x80, sizeof list);
    put(0, 0, 0x4FDF20E8, 1, 1), put(0, 5, 0x25DAB739, 0, 1), put(0, 15, 0x33D5374F, 0, 1), put(1, 0, 0x23901020, 0, 1), put(1, 15, 0xE8E19F36, 0, 1);
    put(0, 1, 0x072B3FF4, 1, 2), put(1, 3, 0x15546557, 0, 1);
    put(1, 7, 0xE8E19F36, 0, 2);       // another kind under the same name
    put(1, 8, 0xE8E19F36, 0, 1, 0xFE); // an empty place with what was there before
}
void hear(const char* words) { s::on_saves(nullptr, {}, {words, std::strlen(words)}); }
bool only(std::uint8_t lento, std::uint8_t motel, std::uint8_t bayside, std::uint8_t hotel, std::uint8_t tower)
{
    Group want[2], got[2];
    std::memcpy(got, list, sizeof list), fill();
    list[0].one[0].on = lento, list[0].one[5].on = motel, list[0].one[15].on = bayside, list[1].one[0].on = hotel, list[1].one[15].on = tower;
    std::memcpy(want, list, sizeof list), std::memcpy(list, got, sizeof list);
    return std::memcmp(want, got, sizeof want) == 0;
}
} // namespace

int main(int count, char** given)
{
    vise_host_api_v1 api{};
    api.abi_minor = 6;
    api.log = [](void*, auto, vise_str_view_t t) { last_said.assign(t.data, t.len), std::printf("       %s\n", last_said.c_str()); };
    api.emit_event = [](void*, vise_str_view_t, vise_str_view_t t, auto) { sent.assign(t.data, t.len); return decltype(host->emit_event(nullptr, {}, {}, VISE_EVENT_EMIT_EXCLUDE_SELF))(VISE_OK); };
    api.register_hook = [](void*, const vise_hook_desc_v1* h, vise_handle_t*) {
        if (hooks++ == refuse)
            return decltype(host->register_hook(nullptr, nullptr, nullptr))(VISE_ERR_ALREADY_REGISTERED);
        *h->original = h->target_rva == s::COLLECT ? reinterpret_cast<void*>(behind_collect) : reinterpret_cast<void*>(behind_apply);
        return decltype(host->register_hook(nullptr, nullptr, nullptr))(VISE_OK);
    };
    host = &api;

    for (refuse = 0; refuse < 2; ++refuse) {
        hooks = 0, s::start(), hear("{\"on\":\"tower\",\"off\":\"keylento\"}"), s::frame(5);
        check("only one of the two calls to be had: nothing is done and nothing promised", !s::ready && s::notes == 0 && sent.empty());
    }
    refuse = -1, hooks = 0, s::told = 0, s::start();
    check("both calls", s::ready && hooks == 2);
    s::frame(0.02), check("nobody asked: silent", sent.empty());

    fill(), check("no notes: byte for byte the same, and the title's answer goes on", s::collect(&block) == 0x1234 && collected == 1 && only(1, 0, 0, 0, 0));
    hear("{\"on\":\"tower\",\"off\":\"keylento\"}");
    s::frame(0.02), check("the script is new: it is told at once", sent == "{\"saves\":true}");
    sent.clear(), hear("{\"off\":\"keylento\",\"on\":\"tower\"}"), s::frame(0.02), check("... once", sent.empty());
    s::frame(3), check("... and every three seconds", !sent.empty());
    fill(), s::collect(&block), check("the Penthouse open, Key Lento closed, all else the same", only(0, 0, 0, 0, 1));
    last_said.clear(), s::frame(0.02), check("said once: two homes", last_said.find("2 homes written") != std::string::npos);
    s::collect(&block), last_said.clear(), s::frame(0.02), check("written right already: nothing to say", last_said.empty() && only(0, 0, 0, 0, 1));
    hear("{\"on\":\"motel bayside hotel tower\",\"off\":\"keylento\"}"), fill(), s::collect(&block), check("four open, one closed", only(0, 1, 1, 1, 1));
    hear("{\"on\":\"\",\"off\":\"\"}"), fill(), s::collect(&block), check("nothing to put right: the same", only(1, 0, 0, 0, 0));
    hear("{\"on\":\"tower\",\"off\":\"keylento\"}"), hear("{\"enabled\":true}"), fill(), s::collect(&block);
    check("the script is loaded anew and has read nothing yet, a save at once: still put right", only(0, 0, 0, 0, 1));
    hear("{\"enabled\":false}"), check("... its switch is heard all the same", s::start_place_off && s::notes != 0), hear("{\"enabled\":true}");
    s::apply(&block), applied = 0, hear("{\"enabled\":true}"), fill(), s::collect(&block), check("... after another savegame was read: nothing of the one before", only(1, 0, 0, 0, 0));

    hear("{\"on\":\"tower\",\"off\":\"keylento\"}");
    check("no block", s::collect(nullptr) == 0x1234);
    Copy none{0, 2, 9, nullptr}, odd{0, 0x1001, 9, list}, empty{0, 0, 0, list};
    fill(), s::collect(&none), s::collect(&odd), s::collect(&empty), check("no list, a size that can't be, an empty one: nothing is touched", only(1, 0, 0, 0, 0));
    check("a savegame is read: the notes of the one before are gone", s::apply(&block) == 0x5678 && applied == 1 && s::notes == 0);
    fill(), s::collect(&block), check("... and nothing is put right with them", only(1, 0, 0, 0, 0));
    hear("{\"on\":\"tower\",\"off\":\"keylento\"}"), other_library = true, hear("{\"on\":\"tower\",\"off\":\"\"}");
    fill(), s::collect(&block), check("another library: the one with the calls goes on", only(1, 0, 0, 0, 1)), other_library = false;

    // Written and noted from several threads at once.
    s::notes = 0;
    std::atomic<bool> mixed{false}, over{false};
    std::thread writer([&] {
        for (int i = 0; i < 200000; ++i) {
            Group mine[2];
            std::memcpy(mine, list, sizeof mine);
            mine[0].one[0].on = 1, mine[1].one[15].on = 0;
            Copy c{0, 2, 9, mine};
            s::collect(&c);
            mixed = mixed || (mine[0].one[0].on == 1) != (mine[1].one[15].on == 0);
        }
        over = true;
    });
    while (!over)
        s::notes = 1u << 4 | 1u << 8, s::notes = 0;
    writer.join(), check("two threads: all of the notes or none", !mixed);

    if (count > 1) { // the title's program: both functions begin as expected, and each is there once
        std::FILE* f = std::fopen(given[1], "rb");
        std::array<std::uint8_t, 13> a{};
        const auto is = [&](Address rva, const std::uint8_t* want, std::size_t n) { return f && std::fseek(f, static_cast<long>(rva - std::strtoull(given[2], nullptr, 0)), SEEK_SET) == 0 && std::fread(a.data(), 1, n, f) == n && std::memcmp(a.data(), want, n) == 0; };
        check("the program: writing", is(s::COLLECT, s::COLLECT_STARTS, sizeof s::COLLECT_STARTS));
        check("the program: reading", is(s::APPLY, s::APPLY_STARTS, sizeof s::APPLY_STARTS));
    }
    std::puts(bad ? "WRONG" : "ALL OK");
    std::fflush(stdout);
    _exit(bad != 0);
}
