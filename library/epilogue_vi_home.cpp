// Epilogue VI, the optional library: lets the game's own home routine run in Key Lento, the Starlet
// Motel and Bayside after the story, so your partner lives there as they did in the story.
//
// A plugin for VISE, in one file, for Windows and Linux. README.md next to it says how to build it.
// It does nothing without scripts/epilogue_vi.luau, which tells it when to work.
//
// What it changes, only while you live in one of these homes, and puts back afterwards:
// - The game's record of each home's script says in which chapter it may start. It is given the
//   present chapter instead. The way was found by Bayside Safehouse (sjackp).
// - Seven bytes of the script all homes share, which would crash the game when your partner is asked
//   to head out from these homes. The way was found by Keys to the Keys (fb6cujo).
// Every place is found by what stands there. If it isn't exactly as expected, nothing is written.

#include "vise.h"

#include <algorithm>
#include <array>
#include <atomic>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <iterator>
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
            unsigned long long base = 0, end = 0;
            char how[8] = "", name[2048] = "";
            if (std::sscanf(line, "%llx-%llx %7s %*s %*s %*s %2047s", &base, &end, how, name) < 3 || base >= to)
                continue;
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
                        SCRIPT_IS_LOADED = 0xBB37C9E0E033A2A5;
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
std::array<std::atomic<std::uint32_t>, HOMES.size()> wanted{}; // the chapter each home should run in; 0: as the story has it
std::array<std::atomic<bool>, HOMES.size()> failed{};
std::thread worker;

// ---- calls of the game's functions, on its script thread only

std::uint64_t ask(std::uint64_t native, std::initializer_list<std::uint64_t> args)
{
    vise_native_ctx_v1 call{};
    call.size = sizeof call;
    call.arg_count = static_cast<std::uint32_t>(args.size());
    std::copy(args.begin(), args.end(), call.args);
    return host->invoke_native(host->ctx, native, &call) == VISE_OK ? call.returns[0] : 0;
}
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
} // namespace head_out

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
double heard = 1e9;         // seconds since the script last said so
double looked = 0, told = 1e9;
bool other_library = false; // PengVIn's own version of this library is there: that one does it

void VISE_CALL on_partner(void*, vise_str_view_t, vise_str_view_t payload)
{
    const std::string_view text(payload.data ? payload.data : "", payload.len);
    script_says = text.find("\"on\":true") != std::string_view::npos;
    heard = 0;
}

void VISE_CALL on_config(void*, vise_str_view_t, vise_str_view_t payload)
{
    const std::string_view text(payload.data ? payload.data : "", payload.len);
    if (!other_library && text.find("\"page\":true") != std::string_view::npos) {
        other_library = true;
        say("PengVIn's version of Epilogue VI is installed and does this already; this one rests");
    }
}

void run()
{
    std::array<Work, HOMES.size()> work;
    while (!stopping) {
        head_out::search();
        for (std::size_t i = 0; i < work.size(); ++i)
            work[i].step(i);
        std::this_thread::sleep_for(std::chrono::milliseconds(500));
    }
    for (std::size_t i = 0; i < work.size(); ++i)
        work[i].back(HOMES[i]);
}

void VISE_CALL tick(void*, double seconds)
{
    heard += seconds, looked += seconds, told += seconds;
    if (!other_library && told >= 3) {
        told = 0;
        const bool well = !head_out::lost && std::none_of(failed.begin(), failed.end(), [](const auto& f) { return f.load(); });
        const std::string_view name = "epilogue_vi:config", text = well ? "{\"house\":true}" : "{\"house\":false}";
        host->emit_event(host->ctx, {name.data(), name.size()}, {text.data(), text.size()}, VISE_EVENT_EMIT_EXCLUDE_SELF);
    }
    if (looked < 1)
        return;
    looked = 0;
    const bool on = script_says && heard < 5 && !other_library;
    std::optional<std::size_t> now; // the latest, should more than one count as the present one
    for (std::size_t i = 0; i < CHAPTERS.size(); ++i)
        if (yes(CONDITION_IS_ACTIVE, {CHAPTERS[i]}))
            now = i;
    std::array<bool, HOMES.size()> live{};
    for (std::size_t i = 0; i < HOMES.size(); ++i)
        live[i] = on && now && *now > HOMES[i].chapter && yes(HOME_IS_OPEN, {HOMES[i].estate, 1});
    const bool any = std::any_of(live.begin(), live.end(), [](bool l) { return l; });
    const bool safe = head_out::set(any);
    for (std::size_t i = 0; i < HOMES.size(); ++i) {
        const bool ready = !HOMES[i].furnished || !live[i] || cleared().value_or(wanted[i] != 0);
        wanted[i] = live[i] && safe && ready ? CHAPTERS[*now] : 0;
    }
    if (any && !worker.joinable())
        worker = std::thread(run);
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
    info->version = text("0.5.1");
    info->author = text("aeternitas97");

    vise_target_image_info_v1 image{};
    image.size = sizeof image;
    if (api->target_image(api->ctx, &image) == VISE_OK) {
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
    say("ready");
    return VISE_OK;
}

VISE_PLUGIN_SHUTDOWN(const vise_host_api_v1*)
{
    stopping = true;
    if (worker.joinable())
        worker.join();
    if (const Address at = head_out::place; at && head_out::look(at) == head_out::Step::Ours)
        write(at, head_out::GAMES, 7);
}
