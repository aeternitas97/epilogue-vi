// SPOILERS. Offline check of namespace canon: pretend scripts ask, a pretend title stands behind.
// From this folder: g++ -std=c++17 -O2 -Wall -Wextra test/canon_test.cpp -o /tmp/canon_test && /tmp/canon_test
#include "../library/epilogue_vi_home.cpp"

namespace {
namespace n = canon;
constexpr std::uint32_t JASON = start::JASON, LUCIA = start::LUCIA, SOMEBODY = 0x1234;
int bad = 0, behind = 0;
void check(const char* what, bool ok) { std::printf("%s %s\n", ok ? "ok    " : "WRONG ", what), bad += !ok; }

alignas(16) std::uint8_t code[8], program[0x100], thread_[0x100], block[0x1500], entry[0x40];
std::uint64_t values[4];
std::uint32_t record[6];
texts::Frame stack[8];
Address tls[1], teb[32];
template <class T> void put(std::uint8_t* at, std::size_t o, T v) { std::memcpy(at + o, &v, sizeof v); }
void script(std::uint32_t name, std::vector<Address> places)
{
    const Address begin = reinterpret_cast<Address>(code);
    put(program, 0x10, name), put(program, 0xE8, begin), put(program, 0xF8, std::uint32_t{0xF80000});
    for (std::size_t i = 0; i < places.size(); ++i)
        stack[i] = {begin + places[places.size() - 1 - i], reinterpret_cast<Address>(program), {reinterpret_cast<Address>(values)}};
    put(thread_, 0x40, reinterpret_cast<Address>(&stack[0])), put(thread_, 0x48, reinterpret_cast<Address>(&stack[places.size() - 1]));
}
std::uint32_t lead = LUCIA;
bool flying = false, title_says = false;
int sent = 0;
GAMES_OWN void title(Call* c) { ++behind, c->result[0] = title_says; }
GAMES_OWN void text_data(Call* c)
{
    const bool there = c->args[0] == 0x77;
    *reinterpret_cast<bool*>(c->args[1]) = there, c->result[0] = there ? reinterpret_cast<std::uint64_t>(record) : 0;
}
bool face(std::uint32_t goal = n::GREYS)
{
    std::uint64_t cell = goal;
    Call c{&cell, &cell, 1, 0};
    return n::goal(&c), (cell & 0xFF) != 0;
}
bool waits(std::uint32_t kind, std::uint32_t from, std::uint32_t number = 5, std::uint32_t sender = 0)
{
    std::memset(entry, 0xEE, sizeof entry), put(entry, 0x0C, kind), put(entry, 0x18, number), put(entry, 0x24, from), record[5] = sender;
    std::uint64_t cells[2]{42, 0};
    Call c{cells, cells, 2, 0};
    return n::in_view(&c), (cells[0] & 0xFF) != 0;
}
bool given(std::uint8_t how, bool takes, std::uint64_t who = 0)
{
    std::uint64_t cells[4]{who ? who : lead == LUCIA ? 101u : 102u, 9, takes ? 777u : 0xFFFFFF00u | how, 0xFFFFFF00u | how};
    Call c{cells, cells, takes ? 4 : 3, 0};
    title_says = true, takes ? n::claim<3>(&c) : n::claim<2>(&c), title_says = false;
    return (cells[0] & 0xFF) != 0;
}
std::uint64_t held()
{
    std::uint64_t cell = 0;
    Call c{&cell, &cell, 0, 0};
    return n::timer(&c), cell;
}
std::uint32_t phone[14];
bool rings(std::uint32_t whom)
{
    std::uint64_t cells[2]{0x38456F9A, 0};
    Call c{cells, cells, 2, 0};
    phone[10] = whom, values[1] = reinterpret_cast<std::uint64_t>(phone), title_says = true, n::by_number(&c), title_says = false;
    values[1] = reinterpret_cast<std::uint64_t>(entry);
    return (cells[0] & 0xFF) != 0;
}
void says(const char* who, bool heeded = true) { n::hear(std::string("{\"on\":false") + (*who ? std::string(",\"canon\":\"") + who + "\"" : "") + "}"), n::frame(heeded); }
} // namespace

int main()
{
    vise_host_api_v1 api{};
    api.log = [](void*, auto, vise_str_view_t t) { std::printf("       %.*s\n", static_cast<int>(t.len), t.data); };
    api.emit_event = [](void*, vise_str_view_t, vise_str_view_t, auto) { ++sent; return decltype(host->emit_event(nullptr, {}, {}, VISE_EVENT_EMIT_EXCLUDE_SELF))(VISE_OK); };
    api.invoke_native = [](auto*, std::uint64_t what, vise_native_ctx_v1* c) {
        c->returns[0] = what == start::PLAYED ? lead : what == start::SWITCHING ? flying : what == PERSON ? (c->args[0] == JASON ? 101 : 102) : 0;
        c->returns[1] = what == PERSON ? 9 : 0;
        return decltype(host->invoke_native(nullptr, 0, nullptr))(VISE_OK);
    };
    host = &api;
    texts::tls_index = 0, texts::games_data = text_data;
    n::games_goal = n::games_view = n::games_may = n::games_takes = n::games_timer = n::games_by_number = title;
    put(block, 0x1478, reinterpret_cast<Address>(thread_)), tls[0] = reinterpret_cast<Address>(block), teb[11] = reinterpret_cast<Address>(tls);
    values[1] = reinterpret_cast<std::uint64_t>(entry);
    if (syscall(SYS_arch_prctl, ARCH_SET_GS, teb) != 0)
        return std::puts("no pretend thread possible"), 1;
    const auto wheel = [] { script(texts::CHOOSES, {n::FACE, 0x2D8F4E}); };
    const auto queue = [] { script(texts::DELIVERS, {n::GOES_OUT, 0x7D28FD}); };

    // Switched off: nothing is taken, nothing answered.
    says(""), check("switched off: no call of the title's is taken", !n::tried);
    wheel(), check("... the wheel is the title's", !face() && behind == 1);
    queue(), check("... calls and texts, too", !waits(0, JASON) && !waits(1, JASON));
    check("... and who may have whom", given(0x12, false) && given(0x12, true));

    n::tried = true, says("lucia");
    behind = 0, wheel(), check("the wheel: greyed, after the title was asked", face() && behind == 1);
    check("... another goal: the title's answer", !face(0x11111111));
    script(texts::CHOOSES, {0x2D8F25, 0x2D8F4E}), check("... another place", !face());
    script(texts::DELIVERS, {n::FACE}), check("... another script", !face());
    put(thread_, 0x48, Address{0x10}), check("... not readable", !face());

    const auto let_go = [] { script(texts::CHOOSES, {n::LET_GO, 0x31004D}); };
    wheel(), face(), let_go(), check("the wheel is let go of: held too long, for the title", held() == n::HELD_LONG);
    script(texts::CHOOSES, {0x30FC03}), check("... another place: the title's time", held() == 0);
    script(texts::DELIVERS, {n::LET_GO}), check("... another script", held() == 0);
    n::wheel_seen = n::now_ms() - 20000, let_go(), check("... no wheel was open", held() == 0);
    wheel(), title_says = true, face(), title_says = false, let_go(), check("... greyed by the title itself: refused, too", held() == n::HELD_LONG);
    const auto phones = [] { script(n::PHONE, {n::RINGS, 0x1EF06F}); };
    phones(), check("the one who is gone is called: no answer", !rings(JASON));
    check("... somebody else is called", rings(SOMEBODY) && rings(LUCIA));
    script(n::PHONE, {0x83C02}), check("... another place of the phone", rings(JASON));
    script(texts::CHOOSES, {n::RINGS}), check("... another script", rings(JASON));
    script(texts::CHOOSES, {n::VISITS, 0x41BC5B}), check("put into the world for a call: refused", !given(3, true));
    script(texts::CHOOSES, {0xFC96B}), check("... the story's with the same number: let through", given(3, true));

    queue(), check("a call from the one who is gone: waits", waits(0, JASON));
    check("a text of theirs", waits(1, JASON));
    check("a text with them as its sender", waits(1, 0, 0x77, JASON));
    check("a call with that number is no text", !waits(0, 0, 0x77, JASON));
    check("somebody else's: go out", !waits(0, SOMEBODY) && !waits(1, SOMEBODY, 0x77, SOMEBODY) && !waits(1, 0) && !waits(0, LUCIA));
    title_says = true, check("the title lets it wait itself", waits(0, SOMEBODY)), title_says = false;
    script(texts::DELIVERS, {0x4D6000}), check("another place", !waits(0, JASON));
    script(texts::CHOOSES, {n::GOES_OUT}), check("another script", !waits(0, JASON));
    queue(), values[1] = 0x10, check("an entry that can't be read: goes out", !waits(0, JASON)), values[1] = reinterpret_cast<std::uint64_t>(entry);

    for (const bool takes : {false, true}) {
        bool story = true, others = true;
        for (const std::uint8_t how : {0, 1, 3, 4, 9})
            story = story && given(how, takes);
        for (const std::uint8_t how : {0xA, 0xB, 0xC, 0x12, 0x16, 0xFE})
            others = others && !given(how, takes);
        check(takes ? "taken: by the story only" : "asked: by the story only", story && others);
        check("... anybody else: the title's answer", given(0x12, takes, 555));
    }

    // When it rests.
    wheel(), flying = true, n::frame(true), check("a switch: rests at once", !face() && given(0xC, true)), flying = false, n::frame(true), check("... and is back", face());
    lead = JASON, n::frame(true), check("the other one is played: rests", !face() && given(0x12, true)), queue(), check("... calls, too", !waits(0, LUCIA) && !waits(0, JASON));
    says("jason"), check("left is he: now she is meant", waits(0, LUCIA) && !waits(0, JASON) && !given(0x12, true) && given(0x12, true, 101)), wheel(), check("... the wheel, too", face());
    says(""), check("switched off again: the title's answers", !face() && given(0x12, true)), queue(), check("... and what waited goes out", !waits(0, LUCIA));
    says("jason"), n::frame(false), check("the script is silent: rests", !waits(0, LUCIA));
    other_library = true, says("jason"), check("another library does it", !waits(0, LUCIA)), other_library = false;
    // With the switch part at work, who is played and the other person are asked for once in a tick, there.
    start::taken = true, lead = JASON, says("jason"), start::frame(0.02, true), n::frame(true), check("asked for once, by the switch part", n::gone == LUCIA && n::low == 102u);
    lead = 0, start::frame(0.02, true), n::frame(true), check("... nobody is played for a moment: rests", n::gone == 0u);
    lead = LUCIA, start::frame(0.02, true), n::frame(true), check("... the other one is: rests", n::gone == 0u);
    lead = JASON, start::frame(0.02, true), n::frame(true), check("... and is back", n::gone == LUCIA && n::low == 102u), start::taken = false;
    check("the script is sent nothing", sent == 0);

    std::puts(bad ? "WRONG" : "ALL OK");
    std::fflush(stdout);
    _exit(bad != 0);
}
