// Offline check of namespace start: a pretend script thread asks who holds the other one, with pretend natives behind it.
// From this folder: g++ -std=c++17 -O2 -Wall -Wextra test/start_test.cpp -o /tmp/start_test && /tmp/start_test
// With a dump of the title's script as an argument it also looks whether the places are where the library expects them.
#include "../library/epilogue_vi_home.cpp"

namespace {
namespace s = start;
int bad = 0;
void check(const char* what, bool ok) { std::printf("%s %s\n", ok ? "ok    " : "WRONG ", what), bad += !ok; }

alignas(16) std::uint8_t code[8], program[0x100], thread_[0x100], block[0x1500];
texts::Frame stack[40];
Address tls[1], teb[32];
template <class T> void put(std::uint8_t* at, std::size_t o, T v) { std::memcpy(at + o, &v, sizeof v); }
void script(std::uint32_t name, std::vector<Address> places)
{
    const Address begin = reinterpret_cast<Address>(code);
    put(program, 0x10, name), put(program, 0xE8, begin), put(program, 0xF8, std::uint32_t{0xF80000});
    for (std::size_t i = 0; i < places.size(); ++i)
        stack[i] = {begin + places[places.size() - 1 - i], reinterpret_cast<Address>(program), {}};
    put(thread_, 0x40, reinterpret_cast<Address>(&stack[0])), put(thread_, 0x48, reinterpret_cast<Address>(&stack[places.size() - 1]));
}

// The pretend title: Jason is person 1 with body 11, Lucia person 2 with body 12.
struct Body {
    float at[4], noted[4], heading;
    bool there, frozen;
} bodies[3];
std::uint32_t lead = s::JASON;
bool flying = false, ground = true, title_holds = false;
std::uint8_t strength = 0xFE;
int written = 0;
Body& of(std::uint64_t cell) { return bodies[cell % 10]; }
void away(int who) { bodies[who] = {{4000, 4000, 2500, 0}, {-13.6f, -947.3f, 184.3f, 0}, 0, true, true}; }

void act(std::uint64_t what, const std::uint64_t* a, std::uint64_t* r)
{
    switch (what) {
    case s::PLAYED: r[0] = lead; break;
    case PERSON: r[0] = r[1] = a[0] == s::JASON ? 1 : 2; break;
    case s::PERSONS_PED: r[0] = of(a[0]).there ? 10 + a[0] : 0, r[1] = 0; break;
    case s::SWITCHING: r[0] = flying; break;
    case HOLDER: r[0] = title_holds; break;
    case s::GROUND_IS_THERE: r[0] = ground; break;
    case bed::COORDS: std::memcpy(r, of(a[0]).at, 16); break;
    case s::SET_PLACE: std::memcpy(of(a[0]).at, &a[2], 12), ++written; break;
    case s::SET_FROZEN: of(a[0]).frozen = (a[2] & 0xFFFFFFFF) != 0; break;
    case s::SET_NOTED: std::memcpy(of(a[0]).noted, &a[2], 12), ++written; break;
    default: break;
    }
}
template <std::uint64_t WHAT> GAMES_OWN void native(Call* c)
{
    std::uint64_t a[8]{};
    std::copy_n(c->args, c->count, a);
    act(WHAT, a, c->result);
}
GAMES_OWN void turn(Call* c) { std::memcpy(&of(c->args[0]).heading, &c->args[2], 4); }
GAMES_OWN void noted(Call* c) { std::memcpy(c->result, of(c->args[0]).noted, 16); }
GAMES_OWN void is_frozen(Call* c) { c->result[0] = of(c->args[0]).frozen; }
GAMES_OWN void holder(Call* c)
{
    *reinterpret_cast<std::uint32_t*>(c->args[2]) = 0, *reinterpret_cast<std::uint8_t*>(c->args[3]) = strength;
    c->result[0] = title_holds;
}

struct Result {
    bool held;
    std::uint32_t thread, how;
};
Result ask_title(std::uint64_t who)
{
    std::uint32_t thread = 5, how = 0xAABBCCDD; // one byte of it is the title's to write
    std::uint64_t cells[4]{who, who, reinterpret_cast<std::uint64_t>(&thread), reinterpret_cast<std::uint64_t>(&how)};
    Call c{cells, cells, 4, 0}; // the title puts the answer where the numbers were
    s::held_by(&c);
    return {(cells[0] & 0xFF) != 0, thread, how};
}
bool left_alone(std::uint64_t who = 2)
{
    const Body before = bodies[who];
    const Result r = ask_title(who);
    return !r.held && r.thread == 0 && r.how == 0xAABBCC00u + strength && std::memcmp(&before, &bodies[who], sizeof before) == 0;
}
bool stands_at(int who, std::size_t home) { return std::memcmp(bodies[who].at, &s::PLACES[home], 12) == 0; }
void frames(double seconds, bool heeded = true)
{
    for (double t = 0; t < seconds; t += 0.05)
        s::frame(0.05, heeded);
}
void lives(const char* where) { s::hear(std::string("{\"on\":true,\"lives\":\"motel\",\"starts\":\"") + where + "\"}"); }
void anew() // Jason played for long, Lucia put away
{
    script(0x0E8E47D1, {s::ASKS, s::WAY, 0x1234});
    s::moved = {}, lead = s::JASON, flying = title_holds = false, ground = true, strength = 0xFE;
    away(1), away(2), lives("motel"), frames(0.1), s::left = {-1e9, -1e9};
}
} // namespace

int main(int count, char** given)
{
    vise_host_api_v1 api{};
    api.log = [](void*, auto, vise_str_view_t t) { std::printf("       %.*s\n", static_cast<int>(t.len), t.data); };
    api.invoke_native = [](auto*, std::uint64_t what, vise_native_ctx_v1* c) {
        act(what, c->args, c->returns);
        return decltype(host->invoke_native(nullptr, 0, nullptr))(VISE_OK);
    };
    host = &api;
    texts::tls_index = 0, s::tried = s::taken = true, s::games = holder, s::thread_now = [] { return std::uint32_t{77}; };
    s::titles = {native<s::SET_NOTED>, native<s::SET_PLACE>, turn, native<s::SET_FROZEN>, native<s::PERSONS_PED>, native<bed::COORDS>, noted, is_frozen};
    put(block, 0x1478, reinterpret_cast<Address>(thread_)), tls[0] = reinterpret_cast<Address>(block), teb[11] = reinterpret_cast<Address>(tls);
    if (syscall(SYS_arch_prctl, ARCH_SET_GS, teb) != 0)
        return std::puts("no pretend thread possible"), 1;

    for (std::size_t i = 0; i < wake::MIDDLES.size(); ++i) {
        anew(), lives(wake::MIDDLES[i].key);
        const Result r = ask_title(2);
        check(wake::MIDDLES[i].key, r.held && r.thread == 77 && r.how == 0xAABBCC12 && stands_at(2, i) && bodies[2].frozen && bodies[2].heading == s::PLACES[i].heading && std::memcmp(bodies[2].noted, &s::PLACES[i], 12) == 0);
        check("... and asked again at once: the same", ask_title(2).held && stands_at(2, i));
    }
    anew(), script(0x0E8E47D1, {s::ASKS, 0x4455B7}), check("the other caller in the title's script: not the wheel", left_alone());
    anew(), lead = s::LUCIA, frames(0.1), s::left = {-1e9, -1e9}, check("Jason, while Lucia is played", ask_title(1).held && stands_at(1, 1));

    // One condition less each time: the title's answer, and nobody is moved.
    anew(), lives(""), check("no home, a mission, or the epilogue off", left_alone());
    anew(), frames(0.1, false), check("the script is silent", left_alone());
    anew(), script(0x08D17348, {s::ASKS, s::WAY}), check("another script", left_alone());
    anew(), script(0x0E8E47D1, {s::ASKS + 1, s::WAY}), check("another place", left_alone());
    anew(), script(0x0E8E47D1, {s::ASKS, 0x4455B0}), check("another caller", left_alone());
    anew(), script(0x0E8E47D1, {s::ASKS}), check("no caller", left_alone());
    anew(), put(thread_, 0x48, Address{0x10}), check("frames not readable", left_alone());
    anew(), check("the one who is played", left_alone(1));
    anew(), title_holds = true, strength = 0x12;
    {
        const Result r = ask_title(2);
        check("held already, as by a home: the title's answer", r.held && r.thread == 0 && r.how == 0xAABBCC12 && !stands_at(2, 1));
    }
    anew(), bodies[2].there = false, check("no body", left_alone());
    anew(), bodies[2].at[0] = -500, bodies[2].at[1] = 1200, bodies[2].at[2] = 8, check("out in the world", left_alone());
    anew(), lead = s::LUCIA, frames(1), lead = s::JASON, frames(119), check("119 s after they were left", left_alone());
    frames(2), check("121 s after", ask_title(2).held);
    anew(), other_library = true, lives("motel"), check("another library", left_alone()), other_library = false;

    // Why not, once in the log.
    static std::vector<std::string> said;
    const auto plain = api.log;
    api.log = [](void*, auto, vise_str_view_t t) {
        if (std::string line(t.data, t.len); line.find("starts where the title has them") != std::string::npos)
            said.push_back(line);
    };
    const auto why = [](const char* words) {
        said.clear(), ask_title(2), frames(0.2);
        return said.size() == 1 && said[0].find(words) != std::string::npos;
    };
    anew(), s::left[1] = s::clock, check("why: played a moment ago", why("two minutes"));
    anew(), bodies[2].at[2] = 8, check("why: out in the world", why("in the world"));
    anew(), bodies[2].there = false, check("why: no body", why("nobody to move"));
    anew(), title_holds = true, check("why: held", why("somebody else"));
    anew(), lives(""), said.clear(), ask_title(2), frames(0.2), check("no home: no word", said.empty());
    anew(), said.clear(), ask_title(2), frames(0.2), check("brought home: no reason given", said.empty());
    api.log = plain;

    // What follows.
    anew(), ask_title(2), frames(9), check("no switch yet: still there", stands_at(2, 1) && bodies[2].frozen);
    frames(2), check("no switch in 10 s: away again, noted where they were", bodies[2].at[2] == 2500 && bodies[2].frozen && bodies[2].noted[0] == -13.6f && !s::moved.who);
    check("... and the next time it works again", ask_title(2).held);
    anew(), ask_title(2), lives(""), frames(11), check("a mission begins, no switch: away again, too", bodies[2].at[2] == 2500 && !s::moved.who);
    anew(), ask_title(2), flying = title_holds = true, bodies[2].frozen = false, frames(20), check("a long flight: they stay, frozen", stands_at(2, 1) && bodies[2].frozen && s::moved.who);
    ground = false, lead = s::LUCIA, frames(5), check("played now, no floor yet: frozen", bodies[2].frozen && s::moved.who);
    ground = true, frames(0.2), check("a floor: they may move", !bodies[2].frozen && !s::moved.who && stands_at(2, 1));
    flying = title_holds = false, written = 0, frames(30), check("nothing more is done to anybody", written == 0 && !bodies[2].frozen);
    away(1), check("back at once: the title's own place", left_alone(1));
    frames(100), check("back after two minutes: at home, too", ask_title(1).held && stands_at(1, 1));
    anew(), ask_title(2), lead = s::LUCIA, ground = false, frames(11.5), check("no floor for 11 s: frozen", bodies[2].frozen);
    frames(1), check("... at the latest after 12 s they may move", !bodies[2].frozen && !s::moved.who);
    anew(), ask_title(2), lead = s::LUCIA, bodies[2].at[0] = 100, frames(0.2), check("the title puts them elsewhere: left there, not frozen", bodies[2].at[0] == 100 && !bodies[2].frozen && !s::moved.who);
    anew(), ask_title(2), title_holds = true, frames(61), check("somebody else took them and no switch: not moved, not frozen", stands_at(2, 1) && !bodies[2].frozen && !s::moved.who);
    anew(), ask_title(2), bodies[2].there = false, frames(11), check("the body goes: given up", !s::moved.who);

    // The same places as in the script.
    if (std::FILE* f = std::fopen("scripts/epilogue_vi.luau", "rb")) {
        std::string all(400000, 0);
        all.resize(std::fread(all.data(), 1, all.size(), f)), std::fclose(f);
        const auto arrive = all.find("local Arrive = {}");
        bool same = arrive != std::string::npos;
        for (std::size_t i = 0; same && i < wake::MIDDLES.size(); ++i) {
            const auto at = all.find(", to = {", all.find(std::string("        ") + wake::MIDDLES[i].key + " = {", arrive));
            s::Place p{};
            same = at != std::string::npos && std::sscanf(all.c_str() + at, ", to = { %f, %f, %f, %f", &p.x, &p.y, &p.z, &p.heading) == 4 && std::memcmp(&p, &s::PLACES[i], sizeof p) == 0;
        }
        check("the places are those of the script", same);
    } else
        check("scripts/epilogue_vi.luau is there", false);

    if (count > 1) {
        std::vector<std::uint8_t> dump(0x480000);
        std::FILE* f = std::fopen(given[1], "rb");
        const bool there = f && std::fread(dump.data(), 1, dump.size(), f) == dump.size();
        const auto is = [&](Address at, std::vector<std::uint8_t> b) { return there && std::equal(b.begin(), b.end(), dump.begin() + static_cast<std::ptrdiff_t>(at)); };
        check("the dump: the question", is(s::ASKS, {0x1f, 0xcd, 0xb5, 0x0c, 0x8b, 0x22, 0x55, 0xb5, 0x20, 0xa6, 0xd9, 0x7a, 0x08, 0xfb, 0x3c, 0x25, 0xf1, 0xc5, 0x2d, 0xa0, 0x87, 0x0e, 0xa0, 0xc4}));
        check("the dump: the function", is(0x42D6A1, {0xd6, 0x96, 0x7c, 0x13, 0xa7, 0xd3, 0xfb, 0xff, 0x23, 0x00, 0xa7, 0xb6, 0xa4, 0x80, 0x1e, 0xa0, 0x87, 0x85, 0x7a, 0x08, 0x8b, 0x34, 0xad, 0x7a}));
        check("the dump: the start made of it", is(0x99574, {0x74, 0x2f, 0x3f, 0xf1, 0x7a, 0x08, 0xe8, 0x21, 0xe0, 0x5e, 0x68, 0x40, 0xaa, 0xcd, 0x43, 0x03, 0x7a, 0x08, 0x7a, 0x08, 0x68, 0x40, 0xe0, 0xcd}));
    }
    std::puts(bad ? "WRONG" : "ALL OK");
    std::fflush(stdout);
    _exit(bad != 0);
}
