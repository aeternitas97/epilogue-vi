// Offline check of namespace start_place, the script's part. Linux only. From this folder:
// g++ -std=c++17 -O2 -Wall -Wextra test/mover_test.cpp -o /tmp/mover_test && /tmp/mover_test
// The title as it was read: 28822C0 places the player from the savegame's block; later 29DD7A0 hands the script its own
// record of the place; the script takes the chapter's spot within 440 m of it, and the home's opening scene by that spot takes the player there.
#include "../library/epilogue_vi_home.cpp"
#include <map>
#include <sys/mman.h>
#include <unistd.h>
namespace p = start_place;
struct alignas(16) Block { void* table = nullptr; std::uint32_t model = 1, pad = 0; float at[4]{}; std::uint8_t rest[0x88]{}; std::uint8_t placed = 1, own = 0; };
struct Record { float at[4]; std::uint32_t who, zeros[3]; std::uint64_t clock; std::uint32_t cloud, more; };
static_assert(sizeof(Record) == 0x30 && offsetof(Record, who) == 0x10 && offsetof(Record, clock) == 0x20 && offsetof(Record, cloud) == 0x28);
float player[3]; Record script{}; constexpr std::uint32_t NOW = 1798744000;
GAMES_OWN void title_places(void* b) { std::memcpy(player, static_cast<Block*>(b)->at, 12); }
GAMES_OWN void title_hands_over(void** taker, void** value) { if (*reinterpret_cast<std::uint16_t*>(static_cast<char*>(taker[0]) + 0x70) == sizeof script) std::memcpy(&script, value[0], sizeof script); }
struct Spot { float x, y; float scene[3]; };
constexpr Spot SPOTS[]{{-2342.47f, -5542.90f, {-2348, -5535, 7}}, {-5359.16f, 3481.39f, {-5365, 3482, 66.8f}}, {-461.35f, 1231.93f, {-468.3f, 1236.1f, 8.1f}}, {1965.97f, 1560.35f, {1995, 1590, 5}}, {12, -913, {4, -948, 189}}};
constexpr float ESTATE[2]{-471, 1241}; // the first one owned, in this model the closed one
void mover(int chapter)
{
    float x = script.at[0], y = script.at[1];
    if (NOW - script.cloud > 0x1BAF80u) x = ESTATE[0], y = ESTATE[1];
    for (int i = 0; i < 5; ++i)
        if (i == chapter && std::hypot(x - SPOTS[i].x, y - SPOTS[i].y) < 440) std::memcpy(player, SPOTS[i].scene, 12);
}
std::string note = "v1;on=1;home=keylento;back=stay;washome=bayside;open.keylento=1;shut.bayside=1";
std::uint64_t load = 0;
vise_status_t VISE_CALL get(void*, const char*, std::uint64_t* l, char* to, std::uint32_t room, std::uint32_t* n, std::int32_t* is)
{ *l = load, *n = note.size(), *is = 1; if (note.size() > room) return VISE_ERR_OUT_OF_MEMORY; if (to) std::memcpy(to, note.data(), note.size()); return VISE_OK; }
int VISE_CALL table(void* to, std::uint32_t size) { p::Table a{}; a.size = sizeof a, a.version = 1, a.ctx = &note, a.save_data_get = get; std::memcpy(to, &a, std::min<std::size_t>(size, sizeof a)); return 1; }
std::map<Address, void*> hooks; bool picture = false;
int main()
{
    constexpr Address LOW = 0x2140000, HIGH = 0x4470000;
    auto* exe = static_cast<std::uint8_t*>(mmap(nullptr, HIGH - LOW, PROT_READ | PROT_WRITE | PROT_EXEC, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0));
    game = reinterpret_cast<Address>(exe) - LOW;
    std::memcpy(exe + (p::AFTER_LOAD - LOW), p::BODY, sizeof p::BODY), std::memcpy(exe + (p::CALL - LOW), p::CALL_BEGINS, sizeof p::CALL_BEGINS);
    // the clock: its own first bytes, then the answer
    const std::uint8_t clock[]{0x56, 0x48, 0x83, 0xEC, 0x30, 0x48, 0x8D, 0x74, 0x24, 0x28, 0x31, 0xD2, 0x48, 0x89, 0xF1, 0xC7, 0x06, NOW & 0xFF, NOW >> 8 & 0xFF, NOW >> 16 & 0xFF, NOW >> 24, 0x8B, 0x06, 0x48, 0x83, 0xC4, 0x30, 0x5E, 0xC3};
    std::memcpy(exe + (0x21469D0 - LOW), clock, sizeof clock);
    vise_host_api_v1 api{}; api.abi_major = 1, api.abi_minor = 6; api.log = [](void*, auto, vise_str_view_t) {};
    api.register_hook = [](void*, const vise_hook_desc_v1* h, vise_handle_t*) -> vise_status_t { hooks[h->target_rva] = h->detour; *h->original = h->target_rva == 0x28822C0 ? (void*)title_places : (void*)title_hands_over; return VISE_OK; };
    api.invoke_native = [](void*, std::uint64_t native, vise_native_ctx_v1* call) -> vise_status_t { call->returns[0] = native == 0x6F9A64F38E2B40A7 && picture; return VISE_OK; };
    host = &api; p::find = [] { return p::GetTable(table); }; p::start();
    alignas(8) std::uint8_t kind[0x88]{}, other_kind[0x88]{}; kind[0x70] = 0x30, other_kind[0x70] = 0x10;
    int bad = 0; auto c = [&](const char* s, bool ok) { std::printf("%s %s\n", ok ? "ok    " : "WRONG ", s), bad += !ok; };
    Record kept{};
    const auto one_load = [&](float x, float y, float z, std::uint32_t who, std::uint32_t cloud, int chapter) {
        ++load; Block b; b.at[0] = x, b.at[1] = y, b.at[2] = z;
        reinterpret_cast<void (GAMES_OWN*)(void*)>(hooks.count(0x28822C0) ? hooks[0x28822C0] : (void*)title_places)(&b);
        Record saved{{x, y, z, 0}, who, {}, 1574952958, cloud, 0}; kept = saved; script = {};
        void* taker[2]{kind, nullptr}; void* value[2]{&saved, nullptr}; void* few[2]{other_kind, nullptr}; float four[4]{x, y, z, 0}; void* small[2]{four, nullptr};
        auto* const over = reinterpret_cast<void (GAMES_OWN*)(void**, void**)>(hooks.count(0x29DD7A0) ? hooks[0x29DD7A0] : (void*)title_hands_over);
        over(few, small), c("  a record of another kind is left alone", four[0] == x && four[1] == y);
        over(taker, value), c("  what was read from the savegame is as it was", std::memcmp(&saved, &kept, sizeof saved) == 0);
        mover(chapter);
    };
    const auto& w = start::PLACES[0];
    constexpr std::uint32_t JASON = 0x072B3FF4, LUCIA = 0xD058819F;
    const auto at_home = [&] { return std::hypot(player[0] - w.x, player[1] - w.y) < 20; };
    one_load(-469.35f, 1241.52f, 8.1f, JASON, 1798743699, 2);
    c("saved at Bayside (closed), its chapter on: starts at the picked home", at_home());
    c("the script has its character and clock", script.who == JASON && script.clock == 1574952958);
    one_load(-469.787231f, 1240.952271f, 8.036221f, LUCIA, 1798518156, 2);
    c("the same for Lucia", at_home());
    one_load(-469.35f, 1241.52f, 8.1f, JASON, NOW - 30 * 86400, 2);
    c("a savegame older than three weeks: starts at the picked home", at_home());
    one_load(-2348.6f, -5534.5f, 7.0f, JASON, 1797059877, 0);
    c("saved at the picked home: the script hears the saved place", script.at[0] == -2348.6f && script.cloud == 1797059877);
    one_load(-1208.2f, 82.6f, 0.9f, JASON, 1798272315, 2);
    c("saved out in the open: nothing changed", script.at[0] == -1208.2f && player[0] == -1208.2f);
    const auto placed = [&] { ++load; Block b; b.at[0] = -469.35f, b.at[1] = 1241.52f, b.at[2] = 8.1f; reinterpret_cast<void (GAMES_OWN*)(void*)>(hooks[0x28822C0])(&b); };
    const auto handed_over = [&] { Record late{{-469.35f, 1241.52f, 8.1f, 0}, JASON, {}, 1, NOW, 0}; script = {}; void* taker[2]{kind, nullptr}; void* value[2]{&late, nullptr}; reinterpret_cast<void (GAMES_OWN*)(void**, void**)>(hooks[0x29DD7A0])(taker, value); return script.at[0]; };
    picture = true, placed(); for (int i = 0; i < 600; ++i) p::frame(0.1);
    c("a minute behind the loading picture: the record is still waited for", handed_over() == w.x);
    picture = false, placed(); for (int i = 0; i < 50; ++i) p::frame(0.1);
    c("five seconds after it: too", handed_over() == w.x);
    placed(); for (int i = 0; i < 110; ++i) p::frame(0.1);
    c("the record did not come in this load: one like it later on is passed on as it is", handed_over() == -469.35f);
    note = ""; one_load(-469.35f, 1241.52f, 8.1f, JASON, 1798743699, 2);
    c("a savegame without the mod's note: the title's own way", script.at[0] == -469.35f && player[0] == -468.3f);
    note = "v1;on=1;home=keylento;back=stay;washome=bayside;open.keylento=1;shut.bayside=1";
    exe[p::CALL - LOW] = 0xE9, one_load(-469.35f, 1241.52f, 8.1f, JASON, 1798743699, 2), exe[p::CALL - LOW] = p::CALL_BEGINS[0];
    c("Load Where Saved is there: nothing changed", script.at[0] == -469.35f && player[0] == -468.3f);
    exe[0x21469D0 - LOW] = 0xE9, one_load(-469.35f, 1241.52f, 8.1f, JASON, 1798743699, 2), exe[0x21469D0 - LOW] = 0x56;
    c("another mod has the clock: it is not asked, the place is right", at_home() && script.cloud == 1798743699);
    std::puts(bad ? "WRONG" : "ALL OK"); std::fflush(stdout); _exit(bad != 0);
}
