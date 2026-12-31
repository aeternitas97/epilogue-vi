// Epilogue VI, the optional library ("Extended Home Life" in the menu): lets the game's own home routine
// run in Key Lento, the Starlet Motel and Bayside after the story, so your partner lives there as they
// did in the story.
//
// A plugin for VISE, in one file. Windows, Linux and the PengVIn package are all built from this file, so
// it does the same everywhere. README.md next to it says how to build it.
// It does nothing without scripts/epilogue_vi.luau, which tells it when to work.
//
// What it changes, only while you live in one of these homes, and puts back afterwards:
// - The game's record of each home's script says in which chapter it may start. It is given the
//   present chapter instead. The way was found by Bayside Safehouse (sjackp).
// - Seven bytes of the script all homes share, which would crash the game when your partner is asked
//   to head out from these homes, and seven more while you two set out, or the home would have your
//   partner back at once. Both were found by Keys to the Keys (fb6cujo).
// - Whom the game's own REST at Key Lento's bed asks for, and who lies down there: Lucia, while she is
//   played. The way is from Keys to the Keys, too.
// Every place is found by what stands there. If it isn't exactly as expected, nothing is written.

#include "vise.h"

#include <algorithm>
#include <array>
#include <atomic>
#include <charconv>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <functional>
#include <iterator>
#include <mutex>
#include <optional>
#include <string>
#include <string_view>
#include <thread>
#include <vector>

#ifdef _WIN32
#    define WIN32_LEAN_AND_MEAN
#    define NOMINMAX
#    include <windows.h>
#else
#    include <fcntl.h>
#    include <unistd.h>
#endif

namespace {

using Address = std::uint64_t;
using Clock = std::chrono::steady_clock;

const vise_host_api_v1* host = nullptr;

void say(const std::string& text)
{
    const std::string line = "epilogue_vi: library: " + text;
    host->log(host->ctx, VISE_LOG_INFO, {line.data(), line.size()});
}

// ---- memory: read and written through the system, which answers "no" where a plain access would crash

#ifndef _WIN32
// Also reads and writes the memory shared with the graphics card, where the game keeps its scripts.
int own_memory()
{
    static const int file = open("/proc/self/mem", O_RDWR | O_CLOEXEC);
    return file;
}
#endif

bool read(Address at, void* into, std::size_t len)
{
    if (at <= 0xFFFF)
        return false;
#ifdef _WIN32
    SIZE_T done = 0;
    return ReadProcessMemory(GetCurrentProcess(), reinterpret_cast<const void*>(at), into, len, &done) && done == len;
#else
    return pread(own_memory(), into, len, static_cast<off_t>(at)) == static_cast<ssize_t>(len);
#endif
}

bool write(Address at, const void* from, std::size_t len)
{
#ifdef _WIN32
    SIZE_T done = 0;
    return WriteProcessMemory(GetCurrentProcess(), reinterpret_cast<void*>(at), from, len, &done) && done == len;
#else
    return pwrite(own_memory(), from, len, static_cast<off_t>(at)) == static_cast<ssize_t>(len);
#endif
}

struct Range {
    Address from, to;
};

// The game's working memory between two addresses: for reading and writing, no program's own. Pieces
// next to each other are one. shared: also what it shares with the graphics card, slow to read.
std::vector<Range> ranges(Address from, Address to, bool shared)
{
    std::vector<Range> all;
    const auto add = [&](Address base, Address end) {
        base = std::max(base, from), end = std::min(end, to);
        if (!all.empty() && all.back().to == base)
            all.back().to = end;
        else if (base < end)
            all.push_back({base, end});
    };
#ifdef _WIN32
    MEMORY_BASIC_INFORMATION r{};
    for (Address at = from; at < to && VirtualQuery(reinterpret_cast<const void*>(at), &r, sizeof r) == sizeof r;) {
        const Address base = reinterpret_cast<Address>(r.BaseAddress), end = base + r.RegionSize;
        if (end <= at)
            break;
        const bool usual = r.Protect == PAGE_READWRITE;
        if (r.State == MEM_COMMIT && r.Type != MEM_IMAGE && (usual || (shared && (r.Protect & 0xFF) == PAGE_READWRITE && !(r.Protect & PAGE_GUARD))))
            add(base, end);
        at = end;
    }
#else
    if (std::FILE* maps = std::fopen("/proc/self/maps", "r")) {
        char line[4096];
        while (std::fgets(line, sizeof line, maps)) {
            // from-to rwxp offset device inode   name
            Address base = 0, end = 0;
            const char* const stop = line + std::strlen(line);
            const auto one = std::from_chars(line, stop, base, 16);
            if (one.ptr == stop || *one.ptr != '-' || base >= to)
                continue;
            const auto two = std::from_chars(one.ptr + 1, stop, end, 16);
            if (stop - two.ptr < 5 || *two.ptr != ' ')
                continue;
            const char *const how = two.ptr + 1, *name = how;
            for (int gap = 0; gap < 4; ++gap) // past the rights, the offset, the device and the inode
                name = name ? std::strchr(name + (*name == ' '), ' ') : nullptr;
            while (name && *name == ' ')
                ++name;
            if (!name || *name == '\n')
                name = "";
            const auto is = [&](const char* start) { return std::strncmp(name, start, std::strlen(start)) == 0; };
            const bool card = is("/dev/dri/") || is("/dev/nvidia") || is("/dmabuf");
            if (how[0] == 'r' && how[1] == 'w' && end > from && (card ? shared : name[0] != '/' || is("/memfd:") || is("/dev/shm")))
                add(base, end);
        }
        std::fclose(maps);
    }
#endif
    return all;
}

template <class T> T value(const std::uint8_t* b, std::size_t at)
{
    T v;
    std::memcpy(&v, b + at, sizeof v);
    return v;
}

// ---- what the game calls things

constexpr std::array<std::uint32_t, 5> CHAPTERS{0x01612DBB, 0x63F7F2EB, 0x35C1167E, 0x47B03A5C, 0x98175B29};
constexpr std::uint32_t CHAPTER_3_DONE = 0xCC9B51B9;
// Long over once the epilogue runs: put in the place of what would keep a script from starting.
constexpr std::uint32_t OVER = CHAPTERS[0];
constexpr std::uint32_t KIND = 0x81B1B9D0;
constexpr std::uint64_t CONDITION_IS_ACTIVE = 0xD0D3FDB70A5FEE95, HOME_IS_OPEN = 0x8E1A2837A38068D9,
                        INTERIOR_AT = 0xA3B96F8F322C9361, INTERIOR_IS_VALID = 0xA6086093FE83E4CE,
                        INTERIOR_IS_READY = 0x2BA240376BEA9F2D, HAS_FURNITURE = 0xEDA0A7BDCD7EF35D,
                        SCRIPT_IS_LOADED = 0xBB37C9E0E033A2A5, PARTNER = 0xD619914E19AA62DD,
                        PERSON = 0xCFF4391AEED220A9, HOLDER = 0xC50B713D7C403882;
// The script all homes share, by its name's hash (storyhubs).
constexpr std::uint32_t SHARED_SCRIPT = 0x074C5C69;
// A place in the flat at Bayside, and what Boobie has standing there.
constexpr float FLAT[3]{-475.0f, 1235.3f, 8.1f};
constexpr std::uint64_t BOOBIES_THINGS = 0xC309302B;

struct Home {
    const char* name;
    std::uint64_t estate;
    std::size_t chapter;  // its place in CHAPTERS
    std::uint32_t script; // its record begins with this number, one more, this number, KIND
    bool furnished;       // its script holds on to the furniture it starts with: Boobie's has to be out before
};
constexpr std::array<Home, 3> HOMES{{
    {"Key Lento", 0x4FDF20E8, 0, 0x457990F4, false},
    {"the Starlet Motel", 0x25DAB739, 1, 0x4D939C16, false},
    {"Bayside", 0x33D5374F, 2, 0x1BCF77B3, true},
}};

// Where such records were seen so far, looked through first; then everywhere.
constexpr Range NEAR_BY{0xD00000000, 0xE00000000}, FAR_OFF{0x100000000, 0x4000000000};

// ---- shared by the game's script thread and our own

std::atomic<bool> stopping{false};
std::atomic<bool> playing{false}; // the game runs its scripts: a savegame is there
std::array<std::atomic<std::uint32_t>, HOMES.size()> wanted{}; // the chapter each home should run in; 0: as the story has it
std::array<std::atomic<bool>, HOMES.size()> failed{};
std::thread worker;

// ---- calls of the game's functions, on its script thread only

using Answer = std::array<std::uint64_t, 2>;
Answer ask_both(std::uint64_t native, std::initializer_list<std::uint64_t> args)
{
    vise_native_ctx_v1 call{};
    call.size = sizeof call;
    call.arg_count = static_cast<std::uint32_t>(args.size());
    std::copy(args.begin(), args.end(), call.args);
    return host->invoke_native(host->ctx, native, &call) == VISE_OK ? Answer{call.returns[0], call.returns[1]} : Answer{};
}
std::uint64_t ask(std::uint64_t native, std::initializer_list<std::uint64_t> args) { return ask_both(native, args)[0]; }
bool yes(std::uint64_t native, std::initializer_list<std::uint64_t> args) { return (ask(native, args) & 0xFF) != 0; }

// ---- a home's record: the one condition it starts with, and those it does not start with

struct Conditions {
    Address when = 0, unless = 0;
    std::vector<std::uint32_t> kept;
};

bool is_record(const std::uint8_t* b, std::uint32_t script)
{
    return value<std::uint32_t>(b, 0) == script && value<std::uint32_t>(b, 8) == script && value<std::uint32_t>(b, 12) == KIND;
}

std::optional<Conditions> conditions(Address record, std::uint32_t script)
{
    std::uint8_t r[0x90], b[0x40];
    Address body = 0;
    if (!read(record, r, sizeof r) || !is_record(r, script) || (value<std::uint32_t>(r, 0x78) & 0xFFFF) != 2 ||
        !read(value<Address>(r, 0x70), &body, sizeof body) || !read(body, b, sizeof b))
        return {};
    Conditions c{value<Address>(b, 0x18), value<Address>(b, 0x38), {}};
    const auto count = value<std::uint32_t>(b, 0x30);
    std::uint32_t when = 0;
    if (value<std::uint32_t>(b, 8) != 3 || value<std::uint32_t>(b, 0x10) != 1 || value<std::uint32_t>(b, 0x20) != 0 ||
        (c.when & 3) || (c.unless & 3) || count > 8 || !read(c.when, &when, sizeof when) ||
        std::find(CHAPTERS.begin(), CHAPTERS.end(), when) == CHAPTERS.end())
        return {};
    c.kept.resize(count);
    if (count && !read(c.unless, c.kept.data(), count * sizeof(std::uint32_t)))
        return {};
    for (const auto n : c.kept)
        if (n != CHAPTER_3_DONE && std::find(CHAPTERS.begin(), CHAPTERS.end(), n) == CHAPTERS.end())
            return {};
    return c;
}

Address find_record(std::uint32_t script, Range where)
{
    std::vector<std::uint8_t> buffer(0x100000);
    for (const auto& r : ranges(where.from, where.to, false))
        for (Address p = r.from; p < r.to; p += buffer.size()) {
            if (stopping)
                return 0;
            const std::size_t len = static_cast<std::size_t>(std::min<Address>(buffer.size(), r.to - p));
            if (!read(p, buffer.data(), len))
                continue;
            for (std::size_t i = 0; i + 16 <= len; i += 8)
                if (value<std::uint32_t>(buffer.data(), i) == script && is_record(buffer.data() + i, script) && conditions(p + i, script))
                    return p + i;
        }
    return 0;
}

class Work {
public:
    void step(std::size_t which)
    {
        const Home& home = HOMES[which];
        const auto want = wanted[which].load();
        if (want == 0) {
            back(home);
            tries_ = 0;
            failed[which] = false;
            return;
        }
        // A load may put the record elsewhere.
        auto c = conditions(record_, home.script);
        if (!c && Clock::now() >= next_) {
            record_ = find_record(home.script, NEAR_BY);
            if (!record_ && tries_ >= 3)
                record_ = find_record(home.script, FAR_OFF);
            c = conditions(record_, home.script);
            next_ = Clock::now() + std::chrono::seconds(5);
            tries_ = c ? 0 : tries_ + 1;
            if (tries_ == 1 || tries_ == 5)
                say(std::string("the routine of ") + home.name + " isn't there, try " + std::to_string(tries_));
        }
        if (!c) {
            if (tries_ >= 5)
                failed[which] = true;
            return;
        }
        std::uint32_t is = 0;
        read(c->when, &is, sizeof is);
        const bool kept = std::any_of(c->kept.begin(), c->kept.end(), [](auto n) { return n != OVER; });
        if (is != want || kept) {
            ours_ = true;
            if (kept)
                kept_ = c->kept;
            const std::vector<std::uint32_t> over(c->kept.size(), OVER);
            const bool done = (over.empty() || write(c->unless, over.data(), over.size() * sizeof(std::uint32_t))) &&
                              write(c->when, &want, sizeof want);
            say(std::string("home life at ") + home.name + (done ? ": on" : ": could not be switched on"));
            if (!done) {
                failed[which] = true;
                return;
            }
        }
        failed[which] = false;
    }

    void back(const Home& home)
    {
        if (!ours_)
            return;
        ours_ = false;
        bool done = false;
        if (const auto c = conditions(record_, home.script)) {
            const bool same = c->kept.size() == kept_.size() && std::all_of(c->kept.begin(), c->kept.end(), [](auto n) { return n == OVER; });
            done = write(c->when, &CHAPTERS[home.chapter], sizeof(std::uint32_t)) &&
                   (!same || kept_.empty() || write(c->unless, kept_.data(), kept_.size() * sizeof(std::uint32_t)));
        }
        kept_.clear();
        say(std::string("home life at ") + home.name + (done ? ": left to the story again" : ": gone by itself"));
    }

private:
    Address record_ = 0;
    bool ours_ = false;
    std::vector<std::uint32_t> kept_; // what it does not start with, as the game has it
    int tries_ = 0;
    Clock::time_point next_{};
};

// ---- "head out": one step of the shared script relies on something only the later homes have

namespace head_out {
constexpr Address AT = 0x2EC1C, GRID = 0x10000, FROM = 0x100000000, TO = 0x10000000000;
constexpr std::uint8_t GAMES[7]{0x37, 0xAB, 0xD5, 0xDD, 0x0B, 0x8D, 0xE6}, OURS[7]{0x37, 0xAB, 0xD5, 0x1A, 0x90, 0x8D, 0xE6};
constexpr std::uint8_t AFTER[32]{0x37, 0xAB, 0xD5, 0x1A, 0x90, 0x8D, 0xE6, 0x37, 0xAB, 0x75, 0xF6, 0xC2, 0xF6, 0xD3, 0x69, 0xBA,
                                 0xB0, 0x17, 0xE0, 0x5E, 0xF5, 0xE9, 0xA0, 0x87, 0x85, 0x56, 0x3B, 0x67, 0x67, 0x85, 0x1A, 0x90};

std::atomic<bool> on{false};
std::atomic<Address> place{0};
std::atomic<int> passes{0}; // how often all was looked through without finding it
Clock::time_point next{};

enum class Step { Games, Ours, Unknown };

Step look(Address at)
{
    std::uint8_t b[39];
    if (!read(at, b, sizeof b) || std::memcmp(b + 7, AFTER, sizeof AFTER) != 0)
        return Step::Unknown;
    return std::memcmp(b, GAMES, 7) == 0 ? Step::Games : std::memcmp(b, OURS, 7) == 0 ? Step::Ours : Step::Unknown;
}

std::string took(Clock::time_point begin)
{
    return std::to_string(std::chrono::duration_cast<std::chrono::milliseconds>(Clock::now() - begin).count()) + " ms";
}

// Off the script thread.
void search()
{
    if (!on || place || Clock::now() < next)
        return;
    const auto begin = Clock::now();
    for (const auto& r : ranges(FROM, TO, true))
        for (Address p = (r.from + GRID - 1) / GRID * GRID; p + AT + 39 <= r.to; p += GRID) {
            if (stopping)
                return;
            if (look(p + AT) != Step::Unknown) {
                place = p + AT;
                say("\"head out\": found after " + took(begin));
                return;
            }
        }
    if (++passes == 1)
        say("\"head out\": its script isn't loaded yet, " + took(begin));
    next = Clock::now() + (Clock::now() - begin) * 4; // a fifth of one processor core at the most
}

// Twice looked through in vain while the script was there: then no home's routine may run any more.
std::atomic<bool> lost{false};
int since = -1; // the passes when the script was first there

// On the script thread, so that script isn't running. True: a home's routine may run, as the step is
// out of the way or the script isn't even there.
bool set(bool want)
{
    on = want && !lost;
    const Address at = place;
    if (!at) {
        if (!want || lost)
            return false;
        if (!yes(SCRIPT_IS_LOADED, {SHARED_SCRIPT}))
            since = -1;
        else if (since < 0)
            since = passes;
        else if (passes >= since + 2) {
            lost = true;
            say("\"head out\": its script is there but not as expected; left to the simpler version");
        }
        return passes > 0 && !lost;
    }
    const Step now = look(at);
    if (now == Step::Unknown) { // gone, or elsewhere by now
        place = 0;
        passes = 0;
        return false;
    }
    if (now == (want ? Step::Ours : Step::Games))
        return true;
    const bool done = write(at, want ? OURS : GAMES, 7);
    say(std::string("\"head out\": ") + (want ? "leads past the crash" : "as the game has it") + (done ? "" : ", failed"));
    return done;
}

// The shared script's question whether the home may take the two in, counted like AT. While they set
// out together it has to say no, or the home has your partner back within a moment.
constexpr Address TAKE_IN = 0x94B4B;
constexpr std::uint8_t ASKS[7]{0xD6, 0x96, 0x4F, 0x63, 0xA7, 0xB6, 0x03}, SAYS_NO[7]{0x37, 0xAB, 0x25, 0xDD, 0x0B, 0x8D, 0xE6};
constexpr std::uint8_t TAKE_IN_AFTER[32]{0x8B, 0x8D, 0x68, 0x40, 0xE0, 0x93, 0xF4, 0x9E, 0xD7, 0x32, 0x4D, 0xB7, 0x8C, 0xF6, 0xC2, 0x55,
                                         0x6E, 0x46, 0xCE, 0xB0, 0x17, 0xE0, 0x5E, 0xF5, 0xE9, 0xA0, 0x87, 0x85, 0x56, 0x3B, 0x67, 0x67};

// On the script thread, or when no script runs any more.
void keep_out(bool want)
{
    const Address step = place;
    if (!step)
        return;
    const Address at = step - AT + TAKE_IN;
    std::uint8_t b[39];
    if (!read(at, b, sizeof b) || std::memcmp(b, want ? ASKS : SAYS_NO, 7) != 0 || std::memcmp(b + 7, TAKE_IN_AFTER, sizeof TAKE_IN_AFTER) != 0)
        return;
    const bool done = write(at, want ? SAYS_NO : ASKS, 7);
    say(std::string("\"head out\": the home ") + (want ? "lets your partner go" : "may take you two in") + (done ? "" : ", failed"));
}

// How strongly your partner is held: a home's routine does it at 0x12, who goes along with you is at 0xF.
constexpr int HOME_HOLDS = 0x12;
int held()
{
    std::uint32_t thread = 0;
    std::int32_t how = 0;
    const auto who = ask(PARTNER, {}) & 0xFFFFFFFF;
    const auto person = ask_both(PERSON, {who});
    const bool any = yes(HOLDER, {person[0], person[1], reinterpret_cast<std::uint64_t>(&thread), reinterpret_cast<std::uint64_t>(&how)});
    return any ? how : -1;
}

// So long the home leaves you two alone after you set out.
constexpr auto OUT_FOR = std::chrono::seconds(60);
enum class Outing { Home, Out, Over };
Outing outing = Outing::Over;
Clock::time_point set_out{};

// On the script thread, about once a second. The question is answered at home already, before "head
// out" is picked: afterwards there would be no time for it.
void go_along(bool want)
{
    if (want && held() == HOME_HOLDS)
        outing = Outing::Home;
    else if (want && outing == Outing::Home)
        outing = Outing::Out, set_out = Clock::now();
    else if (!want || Clock::now() - set_out >= OUT_FOR)
        outing = Outing::Over;
    keep_out(outing != Outing::Over);
}
} // namespace head_out

// ---- Key Lento's bed: the game's own REST there asks for Jason; while Lucia is played, for her

namespace bed {
constexpr std::uint32_t JASON = 0x49A51058, LUCIA = 0xA7468DA4;
// The bed's prompt in a loaded house, and the check in it.
constexpr std::uint32_t PROMPT = 0xE2AD4E4C, RUNNING = 0xAB80B68E, RUNNING_CHECK = 0x8A6A62BF;
constexpr std::uint64_t PLAYER_PED = 0x6471F11FF69D8A77, PED_HERO = 0x6DEF2C9A2589560C, COORDS = 0x6C660BB25792A0F9;
constexpr std::uint32_t HERO_LUCIA = 0x3F959856;
constexpr float HOUSE[2]{-2350.0f, -5536.6f}, BY_HOUSE = 120.0f, IN_HOUSE = 25.0f;
constexpr Range WHERE{0x100000000, 0x300000000};
constexpr std::size_t MOST_KNOWN = 32;

// Every place the prompt was found at, also those of a house that is gone: one loaded anew often gets the same place.
std::mutex lock;
std::vector<Address> known;
std::atomic<std::uint32_t> asks_for{JASON};
std::atomic<bool> at_home{false}, there{false}; // there: a prompt stands in the house and asks for the played one
std::atomic<unsigned> again{0};
// The house was loaded with a prompt that asks for Jason: the game looks at it once and has closed it to Lucia, until
// the house is loaded anew. Until then the script's own bed is hers.
std::atomic<bool> missed{false};
std::atomic<int> metres{0};

// Where the prompt at this place keeps the one it asks for; 0: there is none.
Address who_is_asked(Address at)
{
    std::uint8_t head[0x30], part[0x30], check[0x18];
    Address list = 0;
    if (!read(at, head, sizeof head) || value<std::uint32_t>(head, 0) != PROMPT || value<std::uint32_t>(head, 8) != RUNNING ||
        !read(value<Address>(head, 0x28), part, sizeof part))
        return 0;
    const auto count = value<std::uint32_t>(part, 0xC);
    if (count < 1 || count > 8 || !read(value<Address>(part, 0x28) + 8, &list, sizeof list) || !read(list, check, sizeof check))
        return 0;
    const auto who = value<std::uint32_t>(check, 0xC);
    return value<std::uint32_t>(check, 0x10) == RUNNING_CHECK && check[0x14] == 1 && (who == JASON || who == LUCIA) ? list + 0xC : 0;
}

void apply()
{
    const std::uint32_t want = asks_for;
    bool any = false, changed = false;
    {
        const std::lock_guard hold(lock);
        for (const Address at : known) {
            std::uint32_t is = 0;
            const Address who = who_is_asked(at);
            if (!who || !read(who, &is, sizeof is))
                continue;
            if (is != want && (is == JASON || is == LUCIA))
                changed = write(who, &want, sizeof want) || changed;
            any = true;
        }
    }
    there = any;
    if (changed)
        say(std::string("the bed at Key Lento asks for ") + (want == LUCIA ? "Lucia" : "Jason"));
}

// The game keeps one lasting record of each prompt, and makes a new one from it with every load of the house. Keys to the
// Keys (fb6cujo) found that and how to tell it. Its first condition says who is asked for; exchanged there while she is
// still away, the prompt is Lucia's from the start.
constexpr std::uint64_t RECORD_ID = 0xDC93EC851305DD4E;
constexpr std::uint32_t WHO_IS_PLAYED = 0xAC1BD271;
constexpr Range RECORDS{0x100000000, 0x1000000000};
std::atomic<Address> record{0};
std::atomic<bool> at_work{false}, hers{false}, for_her{false}; // her bed is wanted at all; the record is to ask for Lucia; it does

// Where the record at this place keeps the one it asks for; 0: it is not the record.
Address who_in_record(Address at)
{
    std::uint8_t b[0x38], entry[0x10];
    if (!read(at, b, sizeof b) || value<std::uint32_t>(b, 0) != PROMPT || value<std::uint32_t>(b, 4) != 0 || value<std::uint64_t>(b, 0x30) != RECORD_ID)
        return 0;
    const auto count = value<std::uint32_t>(b, 0x10);
    if (count < 1 || count > 8 || !read(value<Address>(b, 0x18), entry, sizeof entry) || value<std::uint32_t>(entry, 8) != WHO_IS_PLAYED)
        return 0;
    std::uint32_t what[2];
    const auto place = value<Address>(entry, 0);
    return read(place, what, sizeof what) && what[0] == 0 && (what[1] == JASON || what[1] == LUCIA) ? place + 4 : 0;
}

void find_record()
{
    const auto begin = Clock::now();
    std::vector<std::uint8_t> buffer(0x100000);
    for (const bool shared : {false, true}) { // most likely in the game's own; what is shared with the card is slow to read
        if (shared && !playing)
            return;
        for (const auto& r : ranges(RECORDS.from, RECORDS.to, shared))
            for (Address p = r.from; p < r.to; p += buffer.size()) {
                if (stopping)
                    return;
                const std::size_t len = static_cast<std::size_t>(std::min<Address>(buffer.size(), r.to - p));
                if (!read(p, buffer.data(), len))
                    continue;
                for (std::size_t i = 0; i + 0x10 <= len; i += 16)
                    if (value<std::uint32_t>(buffer.data(), i) == PROMPT && who_in_record(p + i)) {
                        record = p + i;
                        say("the bed at Key Lento: its record found after " + std::to_string(std::chrono::duration_cast<std::chrono::milliseconds>(Clock::now() - begin).count()) + " ms" + (playing ? "" : ", before the savegame"));
                        return;
                    }
            }
    }
}

// Has the record ask for the one it should. False: it is not where it was.
bool set_record()
{
    std::uint32_t is = 0;
    const std::uint32_t want = hers ? LUCIA : JASON;
    const Address who = record ? who_in_record(record) : 0;
    if (!who || !read(who, &is, sizeof is)) {
        for_her = false;
        return false;
    }
    static std::atomic<bool> ours{false}; // only what this library changed is put back
    if (is != want && (hers || ours) && write(who, &want, sizeof want))
        is = want, ours = hers.load(), say(std::string("the bed at Key Lento is made for ") + (want == LUCIA ? "Lucia" : "Jason"));
    for_her = is == LUCIA;
    return true;
}

// Off the script thread: looks through the game's memory once; what is found is put to use at once.
void look()
{
    const auto begin = Clock::now();
    std::vector<std::uint8_t> buffer(0x100000 + 0x10);
    std::vector<Range> all = ranges(WHERE.from, WHERE.to, false);
    const std::vector<Range> usual = all;
    for (const auto& r : ranges(WHERE.from, WHERE.to, true)) // what is shared with the card comes last: slow to read
        if (std::none_of(usual.begin(), usual.end(), [&](const auto& u) { return u.from == r.from && u.to == r.to; }))
            all.push_back(r);
    for (const auto& r : all)
        for (Address p = r.from; p < r.to; p += 0x100000) {
            if (stopping || !at_home || there)
                return;
            const std::size_t len = static_cast<std::size_t>(std::min<Address>(buffer.size(), r.to - p));
            if (!read(p, buffer.data(), len))
                continue;
            for (std::size_t i = 0; i + 0x10 <= len; i += 4) {
                if (value<std::uint32_t>(buffer.data(), i) != PROMPT || value<std::uint32_t>(buffer.data(), i + 8) != RUNNING || !who_is_asked(p + i))
                    continue;
                {
                    const std::lock_guard hold(lock);
                    if (std::find(known.begin(), known.end(), p + i) != known.end())
                        continue;
                    if (known.size() >= MOST_KNOWN)
                        known.erase(known.begin());
                    known.push_back(p + i);
                }
                std::uint32_t is = 0;
                if (asks_for == LUCIA && read(who_is_asked(p + i), &is, sizeof is) && is == JASON)
                    missed = true;
                say("the bed at Key Lento: found after " + std::to_string(std::chrono::duration_cast<std::chrono::milliseconds>(Clock::now() - begin).count()) + " ms");
                apply();
            }
        }
    static bool told = false;
    if (!told)
        told = true, say("the bed at Key Lento: not found, looked for " + std::to_string(std::chrono::duration_cast<std::chrono::milliseconds>(Clock::now() - begin).count()) + " ms");
}

// Off the script thread: until a prompt is known, and again whenever one of the two comes home.
void search()
{
    static unsigned done = 0, looks = 0;
    static Clock::time_point next{}, find{};
    // Looked for from the game's start, not only once it is wanted: a savegame can begin in the house, and then the record
    // has to be hers before the house is there. It is only read until then.
    if (!set_record() && Clock::now() >= find) {
        const auto begin = Clock::now();
        find_record(), set_record();
        const auto pause = std::chrono::seconds(at_work ? 20 : playing ? 5 : 1);
        find = Clock::now() + std::max<Clock::duration>(pause, (Clock::now() - begin) * 4);
    }
    if (const unsigned now = again; now != done)
        done = now, looks = 0, next = Clock::time_point{};
    if (!at_home || there || Clock::now() < next)
        return;
    const auto begin = Clock::now();
    look();
    // The house may still be loading; later only now and then.
    next = Clock::now() + std::max<Clock::duration>(std::chrono::seconds(++looks < 6 ? 2 : 30), (Clock::now() - begin) * 4);
}

// ---- the lying-down scene

// The scene the house loads is made for Jason to lie down. The game has the same one made for Lucia, on her own side and
// with her movements, but never loads it here. Its list of scenes says for each name which file that is; while she is
// played, the name of his leads to hers. The file is only named here: what the game loads stays as it is.
constexpr Address SCENE_LIST = 0xA9EC9E8; // in the game's program
constexpr std::uint32_t SCENE_JASON = 0xA3D28A62, SCENE_LUCIA = 0xBF75A474;

struct Row {
    std::uint32_t name, file, next;
};
Address game = 0; // where the game's program is loaded
Address row_jason = 0;
std::uint32_t file_jason = 0, file_lucia = 0;

// The row for a name, found the way the game does it; 0: none.
Address row_of(std::uint32_t name, Row& row)
{
    Address rows = 0, heads = 0;
    std::uint32_t most = 0, count = 0, at = 0;
    if (!read(game + SCENE_LIST + 0x80, &rows, sizeof rows) || !read(game + SCENE_LIST + 0x88, &most, sizeof most) ||
        !read(game + SCENE_LIST + 0x90, &heads, sizeof heads) || !read(game + SCENE_LIST + 0x98, &count, sizeof count) || !count ||
        !read(heads + Address{name % count} * sizeof at, &at, sizeof at))
        return 0;
    for (int i = 0; i < 64 && at < most; ++i, at = row.next)
        if (const Address place = rows + Address{at} * sizeof row; !read(place, &row, sizeof row))
            return 0;
        else if (row.name == name)
            return place;
    return 0;
}

// Both are in the list, each with a file of its own.
bool find_scenes()
{
    if (row_jason || !game)
        return row_jason != 0;
    Row his{}, hers{};
    const Address at = row_of(SCENE_JASON, his);
    if (!at || !row_of(SCENE_LUCIA, hers) || his.file == hers.file)
        return false;
    file_jason = his.file, file_lucia = hers.file, row_jason = at;
    return true;
}

// True: it was changed.
bool lead_to(bool hers)
{
    Row now{};
    if (!find_scenes() || !read(row_jason, &now, sizeof now) || now.name != SCENE_JASON)
        return false;
    const std::uint32_t want = hers ? file_lucia : file_jason;
    if (now.file != (hers ? file_jason : file_lucia) || !write(row_jason + offsetof(Row, file), &want, sizeof want))
        return false;
    say(std::string("the bed at Key Lento: ") + (hers ? "Lucia's" : "Jason's") + " scene, " + std::to_string(metres) + " m away");
    return true;
}

// On the script thread, every frame.
void frame(bool on)
{
    static std::uint32_t hero_before = 0;
    static bool near_before = false, inside_before = false;
    static bool used = false;
    if (!on && !used)
        return;
    const auto ped = ask_both(PLAYER_PED, {});
    const auto hero = static_cast<std::uint32_t>(ask(PED_HERO, {ped[0], ped[1]}));
    const auto place = ask(COORDS, {ped[0], ped[1], 0});
    float x, y;
    const auto low = static_cast<std::uint32_t>(place), high = static_cast<std::uint32_t>(place >> 32);
    std::memcpy(&x, &low, 4), std::memcpy(&y, &high, 4);
    const float away = std::hypot(x - HOUSE[0], y - HOUSE[1]);
    const bool near_now = away < BY_HOUSE, inside = away < IN_HOUSE;
    // When this starts while she is there, the game has decided about the prompt: then the script's own bed is hers until
    // she has been away once. Whoever is switched to her at home finds it changed in time: the game then loads both anew.
    if (on && !used && hero == HERO_LUCIA) {
        apply(); // still for Jason: is it there?
        missed = there.load();
    }
    metres = static_cast<int>(away);
    const std::uint32_t want = on && hero == HERO_LUCIA && !missed ? LUCIA : JASON;
    at_work = on;
    if (const bool now = on && hero == HERO_LUCIA; hers.exchange(now) != now)
        set_record(), lead_to(now);
    if (asks_for.exchange(want) != want || near_now)
        apply();
    if (!there)
        missed = false;
    if (hero != hero_before || near_now != near_before || inside != inside_before) {
        hero_before = hero, near_before = near_now, inside_before = inside;
        at_home = on && near_now;
        ++again;
    }
    used = on;
}
} // namespace bed

// ---- the game's script thread

// Whether Boobie's things are out of the flat; nothing while the flat isn't there to be asked.
std::optional<bool> cleared()
{
    std::uint32_t x, y, z;
    std::memcpy(&x, &FLAT[0], 4), std::memcpy(&y, &FLAT[1], 4), std::memcpy(&z, &FLAT[2], 4);
    const std::uint64_t flat = ask(INTERIOR_AT, {x | static_cast<std::uint64_t>(y) << 32, z}) & 0xFFFFFFFF;
    if (!flat || !yes(INTERIOR_IS_VALID, {flat}) || !yes(INTERIOR_IS_READY, {flat}))
        return {};
    return !yes(HAS_FURNITURE, {flat, BOOBIES_THINGS});
}

bool script_says = false;   // the epilogue runs and the partner may be at home
bool bed_says = false;      // the same for Lucia's bed at Key Lento
double heard = 1e9;         // seconds since the script last said so
double looked = 0, told = 1e9;
bool other_library = false; // another one of these is there and does it
// Tells two of these libraries apart, should both be there: the lower number does the work.
const std::uint64_t number = reinterpret_cast<std::uint64_t>(&other_library);

void VISE_CALL on_partner(void*, vise_str_view_t, vise_str_view_t payload)
{
    const std::string_view text(payload.data ? payload.data : "", payload.len);
    script_says = text.find("\"on\":true") != std::string_view::npos;
    bed_says = text.find("\"bed\":true") != std::string_view::npos;
    if (heard > 5) // the script is new here: it hears of this one at once, and its homes are seen to at once
        told = looked = 1e9;
    heard = 0;
}

// Every library like this one says that it is there; up to 0.5.1 without a number.
void VISE_CALL on_config(void*, vise_str_view_t, vise_str_view_t payload)
{
    const std::string text(payload.data ? payload.data : "", payload.len);
    if (other_library || text.find("\"house\":") == std::string::npos)
        return;
    const auto at = text.find("\"library\":\"");
    std::uint64_t theirs = 0;
    if (at != std::string::npos)
        std::from_chars(text.data() + at + 11, text.data() + text.size(), theirs);
    if (theirs < number) {
        other_library = true;
        say("another one is installed and does this already; this one rests");
    }
}

void run()
{
    std::array<Work, HOMES.size()> work;
    while (!stopping) {
        head_out::search();
        bed::search();
        for (std::size_t i = 0; i < work.size(); ++i)
            work[i].step(i);
        std::this_thread::sleep_for(std::chrono::milliseconds(500));
    }
    for (std::size_t i = 0; i < work.size(); ++i)
        work[i].back(HOMES[i]);
}

void VISE_CALL tick(void*, double seconds)
{
    playing = true;
    heard += seconds, looked += seconds, told += seconds;
    static bool bed_before = false;
    const bool bed_now = bed::hers && bed::for_her && !bed::missed;
    if (!other_library && (told >= 3 || bed_now != bed_before)) {
        told = 0, bed_before = bed_now;
        const bool well = !head_out::lost && std::none_of(failed.begin(), failed.end(), [](const auto& f) { return f.load(); });
        const std::string_view name = "epilogue_vi:config";
        const std::string text = std::string("{\"house\":") + (well ? "true" : "false") + ",\"bed\":" + (bed_now ? "true" : "false") + ",\"library\":\"" + std::to_string(number) + "\"}";
        host->emit_event(host->ctx, {name.data(), name.size()}, {text.data(), text.size()}, VISE_EVENT_EMIT_EXCLUDE_SELF);
    }
    const bool heeded = heard < 5 && !other_library;
    const bool for_her = bed_says && heeded;
    bed::frame(for_her);
    if (looked < 1)
        return;
    looked = 0;
    const bool on = script_says && heeded;
    std::optional<std::size_t> now; // the latest, should more than one count as the present one
    for (std::size_t i = 0; i < CHAPTERS.size(); ++i)
        if (yes(CONDITION_IS_ACTIVE, {CHAPTERS[i]}))
            now = i;
    std::array<bool, HOMES.size()> live{};
    for (std::size_t i = 0; i < HOMES.size(); ++i)
        live[i] = on && now && *now > HOMES[i].chapter && yes(HOME_IS_OPEN, {HOMES[i].estate, 1});
    const bool any = std::any_of(live.begin(), live.end(), [](bool l) { return l; });
    const bool safe = head_out::set(any);
    head_out::go_along(any);
    for (std::size_t i = 0; i < HOMES.size(); ++i) {
        const bool ready = !HOMES[i].furnished || !live[i] || cleared().value_or(wanted[i] != 0);
        wanted[i] = live[i] && safe && ready ? CHAPTERS[*now] : 0;
    }
}

vise_str_view_t text(const char* s) { return {s, std::strlen(s)}; }

} // namespace

VISE_PLUGIN_ENTRY(const vise_host_api_v1* api, vise_plugin_info_v1* info)
{
    // Up to the native scripts of ABI 1.4; a newer VISE only adds to the end.
    if (!api || !info || api->abi_major != 1 || api->abi_minor < 4)
        return VISE_ERR_ABI_MISMATCH;
    host = api;
    info->size = sizeof *info;
    info->abi_major = api->abi_major;
    info->abi_minor = std::min<std::uint16_t>(api->abi_minor, VISE_ABI_MINOR);
    info->name = text("Epilogue VI home life");
    info->version = text("0.5.2");
    info->author = text("aeternitas97");

    vise_target_image_info_v1 image{};
    image.size = sizeof image;
    if (api->target_image(api->ctx, &image) == VISE_OK) {
        bed::game = image.base_address;
        const std::string build(image.build.data ? image.build.data : "", image.build.len);
        if (build.find("1.0.2.1") == std::string::npos) {
            say("made for game version 1.0.2.1, this is " + build + ": left out");
            return VISE_ERR_NOT_SUPPORTED;
        }
    }
    vise_handle_t handle{};
    if (const auto s = api->subscribe_event(api->ctx, text("epilogue_vi:partner"), on_partner, nullptr, &handle); s != VISE_OK)
        return s;
    if (const auto s = api->subscribe_event(api->ctx, text("epilogue_vi:config"), on_config, nullptr, &handle); s != VISE_OK)
        return s;
    if (const auto s = api->register_tick(api->ctx, tick, nullptr, &handle); s != VISE_OK)
        return s;
    worker = std::thread(run); // it only reads until the script has spoken
    say("ready");
    return VISE_OK;
}

VISE_PLUGIN_SHUTDOWN(const vise_host_api_v1*)
{
    stopping = true;
    if (worker.joinable())
        worker.join();
    bed::asks_for = bed::JASON, bed::hers = false;
    bed::apply();
    bed::set_record();
    bed::lead_to(false);
    head_out::keep_out(false);
    if (const Address at = head_out::place; at && head_out::look(at) == head_out::Step::Ours)
        write(at, head_out::GAMES, 7);
}
