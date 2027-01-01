// Offline check of namespace texts: a pretend script thread, laid out as the title has it, and pretend natives.
// g++ -std=c++17 -O2 -Wall -Wextra test/texts_test.cpp -o /tmp/texts_test && /tmp/texts_test
#include "../library/epilogue_vi_home.cpp"

namespace {
int bad = 0;
void check(const char* what, bool ok) { std::printf("%s %s\n", ok ? "ok    " : "WRONG ", what), bad += !ok; }

alignas(16) std::uint8_t code[8], program[0x100], thread[0x100], block[0x1500], other_program[0x100];
texts::Frame stack[40];
Address tls[1], teb[32];
bool truth = false;
std::uint64_t asked = 0;
int queries = 0;

GAMES_OWN void real_active(Call* c) { ++queries, c->result[0] = truth; }
GAMES_OWN void real_data(Call* c) { asked = c->args[0], *reinterpret_cast<bool*>(c->args[1]) = asked != 0; }
template <class T> void put(std::uint8_t* at, std::size_t o, T v) { std::memcpy(at + o, &v, sizeof v); }

void script(std::uint32_t name, std::vector<Address> places, std::size_t below = 3) // the innermost first
{
    const Address start = reinterpret_cast<Address>(code);
    put(program, 0x10, name), put(program, 0xE8, start), put(program, 0xF8, std::uint32_t{0xF80000});
    const std::size_t n = places.size() + below;
    for (std::size_t i = 0; i < n; ++i)
        stack[i] = {start + (i < below ? 0x1000 : places[n - 1 - i]), reinterpret_cast<Address>(program), {}};
    put(thread, 0x40, reinterpret_cast<Address>(&stack[0])), put(thread, 0x48, reinterpret_cast<Address>(&stack[n - 1]));
}
bool active(std::uint32_t chapter, bool is)
{
    truth = is;
    std::uint64_t cell = chapter; // the title puts the answer where the number was
    Call c{&cell, &cell, 1, 0};
    texts::is_active(&c);
    return cell != 0;
}
bool found(std::uint32_t text)
{
    bool yes = false;
    std::uint64_t args[2]{text, reinterpret_cast<std::uint64_t>(&yes)}, record = 0;
    Call c{args, &record, 2, 0};
    texts::message(&c);
    return yes && asked == text && args[0] == text;
}
void lives(const char* where, bool held = false)
{
    texts::hear(std::string("{\"on\":true,\"lives\":\"") + where + "\",\"held\":" + (held ? "true}" : "false}"));
}
} // namespace

int main()
{
    vise_host_api_v1 api{};
    api.log = [](void*, auto, vise_str_view_t t) { std::printf("       %.*s\n", static_cast<int>(t.len), t.data); };
    host = &api;
    texts::games_active = real_active, texts::games_data = real_data, texts::tried = true, texts::tls_index = 0;
    constexpr std::uint32_t PH = 0x98175B29, MO = 0x63F7F2EB, MO2 = 0x0F5867BB, BA = 0x35C1167E, HO = 0x47B03A5C, KL = 0x01612DBB, KLO = 0xB09393B7, BAO = 0xCC9B51B9;
    const std::uint32_t C = 0x0E8E47D1, D = 0x08D17348;

    lives("motel");
    check("a thread that isn't the title's: the true answer", active(PH, true));
    put(block, 0x1478, reinterpret_cast<Address>(thread)), tls[0] = reinterpret_cast<Address>(block), teb[11] = reinterpret_cast<Address>(tls);
    if (syscall(SYS_arch_prctl, ARCH_SET_GS, teb) != 0)
        return std::puts("no pretend thread possible"), 1;

    const std::vector<Address> night{0x42C8D7, 0x38658A, 0x38708F}, day{0x42C8D7, 0x38658A, 0x386BD5, 0x386D91}, day2{0x42C8D7, 0x38658A, 0x386C13, 0x386D91};
    const std::vector<Address> deep{0x42C8D7, 0x42D427, 0x42D464, 0x38658A, 0x386BD5, 0x386D91}, unless{0x42C8D7, 0x42D494, 0x42D427, 0x38658A, 0x386BD5, 0x386D91},
        twice{0x42C8D7, 0x42D494, 0x42D494, 0x38658A, 0x38708F};
    for (const auto& way : {night, day, day2, deep}) {
        script(C, way);
        lives("motel"), check("motel", !active(PH, true) && !active(HO, true) && !active(BA, true) && !active(KL, true) && active(MO, false) && active(MO2, false) && !active(BA, false) && !active(HO, false) && !active(KL, false));
        lives("bayside"), check("Bayside", !active(PH, true) && !active(HO, true) && !active(MO, true) && active(BA, false) && !active(MO, false) && !active(MO2, false) && active(BAO, true));
        lives("hotel"), check("Y Hotel", !active(PH, true) && !active(BA, true) && active(HO, false) && !active(MO, false));
        lives("keylento"), check("Key Lento", !active(PH, true) && !active(HO, true) && !active(BA, true) && !active(KL, true) && !active(KLO, true) && !active(KL, false) && !active(MO, false));
        lives("tower"), check("Penthouse", active(PH, true) && active(PH, false) && active(KLO, true) && !active(HO, true) && !active(BA, true));
        lives(""), check("no home: all the title's", active(PH, true) && !active(MO, false) && active(KLO, true));
    }
    lives("keylento");
    script(C, unless), check("inside a not: Key Lento is over, as the title has it", active(KLO, true) && !active(PH, true));
    script(C, twice), check("a not in a not", !active(KLO, true));
    for (const Address place : {0x387131, 0x387142, 0x387153, 0x387164})
        script(C, {place}), check("no goodnight fits: the title's, for one that fits any home", active(PH, true) && active(HO, true) && active(BA, true) && !active(KL, false));
    lives("motel"), script(C, {0x38717A}), check("... at the motel, too", !active(MO, false) && active(PH, true));
    script(C, {0x387170}), check("a place beside them: the title's", active(HO, true));
    lives("motel");
    script(C, {0x42C8D7, 0x384CEC}), check("the same check for something else: the title's", active(PH, true) && !active(MO, false));
    script(C, {0x42C8D7, 0x38658A, 0x41D7FD}), check("... through the same helper", active(PH, true) && !active(MO, false));
    script(C, {0x42C8D7, 0x38658A, 0x38694C, 0x38409C}), check("... for the third list", active(PH, true));
    script(C, {0x42C8D7, 0x38658A, 0x386BD5, 0x1234}), check("... and another caller", active(PH, true));
    script(C, {0x42C8D7}, 0), check("nothing below: the title's", active(PH, true));
    script(C, {0x42C8D8, 0x38658A, 0x38708F}), check("another place", active(PH, true));
    script(D, night), check("another script", active(PH, true) && !active(MO, false));
    script(C, night), put(thread, 0x48, reinterpret_cast<Address>(&stack[1]) + 8), check("frames not as expected: the title's", active(PH, true));
    script(C, night, 20), check("many frames below", !active(PH, true));
    script(C, night), stack[4].program = reinterpret_cast<Address>(other_program), check("another program in between: the title's", active(PH, true));
    put(thread, 0x48, Address{0x10}), check("no frames: the title's", active(PH, true));

    script(D, {0x6E5832, 0x735410});
    lives("", true);
    check("held: the reminders are not found", !found(0x22BB89A0) && !found(0xA13BF71F) && !found(0xBBBDE049) && !found(0xDB3B9F44));
    check("held: any other text is", found(0x0F9BFBAA));
    lives("motel", false), check("not held: they are", found(0x22BB89A0) && found(0xDB3B9F44));
    lives("motel", true), script(D, {0x5678}), check("held, but the savegame is read: found", found(0x22BB89A0));
    script(C, {0x6E5832}), check("held, another script: found", found(0x22BB89A0));

    script(C, night), lives("motel", true), texts::frame(true), check("told once", !active(PH, true));
    texts::frame(true);
    texts::frame(false), check("the script is silent: the title's at once", active(PH, true) && !texts::held_back);
    lives("motel", true), check("and ours again", !active(PH, true));
    other_library = true, lives("motel", true), check("another library: the title's", active(PH, true) && !texts::held_back);
    other_library = false;

    const auto time = [&](std::uint32_t chapter) {
        const auto from = Clock::now();
        for (int i = 0; i < 200000; ++i)
            active(chapter, true);
        return std::chrono::duration<double, std::nano>(Clock::now() - from).count() / 200000;
    };
    lives("motel"), script(D, {0x1234, 0x2345});
    std::printf("       one call: %.0f ns when it is about another number, %.0f ns when the caller is looked up\n", time(0x12345678), time(PH));
    std::puts(bad ? "WRONG" : "ALL OK");
    std::fflush(stdout);
    _exit(bad != 0);
}
