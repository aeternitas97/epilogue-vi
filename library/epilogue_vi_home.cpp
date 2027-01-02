// Epilogue VI, the optional library ("Extended Home Life" in the menu): lets the game's own home routine
// run in Key Lento, the Starlet Motel and Bayside after the story, so your partner lives there as they
// did in the story.
//
// A plugin for VISE, in one file. Windows, Linux and the PengVIn package are all built from this file, so
// it does the same everywhere. README.md next to it says how to build it.
// scripts/epilogue_vi.luau tells it when to work. Without that script it does one thing all the same: the first game loaded after the
// start still begins at the home that a savegame's note names, as the note is all there is to go by. So both are removed together.
// It writes one file, epilogue_vi_home.off, empty and in its own folder, as long as the mod is switched off (namespace mark).
//
// What it changes, only while you live in one of these homes, and puts back afterwards:
// - The game's record of each home's script says in which chapter it may start. It is given the
//   present chapter instead. The way was found by Bayside Safehouse (sjackp).
// - Seven bytes of the script all homes share, which would crash the game when your partner is asked
//   to head out from these homes, and seven more while you two set out, or the home would have your
//   partner back at once. Both were found by Keys to the Keys (fb6cujo).
// - Whom the game's own REST at Key Lento's bed asks for, and who lies down there: Lucia, while she is
//   played. She goes to bed, wakes and gets up with her own movements for this bed, from Chapter 1. The
//   prompt's place in the game's data was found by Keys to the Keys (fb6cujo).
// And when the script makes a second bed cover for Lucia to move, it gets the look of the house's own.
//
// Twenty-one of the game's calls it answers first, through VISE, and passes on whatever isn't about this:
// - While a savegame loads: where the player may wake up at one of the story's homes that is not theirs.
//   The answer is "nowhere", so the script can bring them home. That the game asks this way was learnt
//   from Load Where Saved (utachiwana); if that mod is there, it keeps the call.
// - Six for a conversation at home, from making it to stopping it: one that belongs to another home or to
//   the last missions is exchanged for everyday talk.
// - Where a movement takes place: for Lucia's own movements in the scene of Key Lento's bed.
// - Whether a chapter is on: only for the script that chooses the phone texts of the two, and only where it does.
//   It hears of the picked home, so they don't write from the Penthouse.
// - A phone text's data: for a few reminders of what this mod keeps off the map. They are not delivered.
//   How to tell which script calls, and from where, was learnt from Do Not Disturb.
// - Who holds a person: only where the game picks the place for the character you switch to. Whoever was put away is
//   put into the picked home there and called held, so the game starts them where they stand.
// - Two for the savegame: the list of homes is written as the story has it, so a savegame is right without this mod.
//   Only the copy that is written is changed, not the game.
// - Two for where a loaded game starts: a savegame made at a home that is not theirs any more begins in the picked
//   one. The place is changed only while the game takes it over, and once more in what its script is handed, never in
//   the savegame.
// - Six only for the option "True Canon Endings", taken once it is switched on. They are listed where the option begins,
//   below the SPOILERS mark.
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
#include <cstdlib>
#include <cstring>
#include <mutex>
#include <optional>
#include <string>
#include <string_view>
#include <thread>
#include <unordered_map>
#include <utility>
#include <vector>

#ifdef _WIN32
#    define WIN32_LEAN_AND_MEAN
#    define NOMINMAX
#    include <windows.h>
#    include <intrin.h>
#else
#    include <asm/prctl.h>
#    include <dlfcn.h>
#    include <fcntl.h>
#    include <sys/syscall.h>
#    include <unistd.h>
#endif

namespace {

using Address = std::uint64_t;
using Clock = std::chrono::steady_clock;

const vise_host_api_v1* host = nullptr;
Address game = 0; // where the game's program is loaded

void say(const std::string& text)
{
    const std::string line = "epilogue_vi: library: " + text;
    host->log(host->ctx, VISE_LOG_INFO, {line.data(), line.size()});
}

// ---- the mod's switch, kept for the next start of the game. The first savegame is read before the script has spoken. So a small file
// beside this library says that the mod was switched off when the script last spoke; no file: it was on. Nothing is in it.

namespace mark {
#ifdef _WIN32
using Path = std::wstring;
constexpr const wchar_t *NAME = L"epilogue_vi_home.off", *COPIES = L".vise-hot";
Path folder()
{
    HMODULE self = nullptr;
    std::wstring file(4096, L'\0');
    if (!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT, reinterpret_cast<const wchar_t*>(&folder), &self))
        return {};
    const DWORD length = GetModuleFileNameW(self, file.data(), static_cast<DWORD>(file.size()));
    const auto cut = file.substr(0, length).find_last_of(L"\\/");
    return length == 0 || length >= file.size() || cut == Path::npos ? Path{} : file.substr(0, cut);
}
bool is_there(const Path& file) { return GetFileAttributesW(file.c_str()) != INVALID_FILE_ATTRIBUTES; }
bool make(const Path& file)
{
    const HANDLE made = CreateFileW(file.c_str(), GENERIC_WRITE, FILE_SHARE_READ, nullptr, OPEN_ALWAYS, FILE_ATTRIBUTE_NORMAL, nullptr);
    return made != INVALID_HANDLE_VALUE && CloseHandle(made);
}
bool take_away(const Path& file) { return DeleteFileW(file.c_str()) != 0; }
#else
using Path = std::string;
constexpr const char *NAME = "epilogue_vi_home.off", *COPIES = ".vise-hot";
Path folder()
{
    Dl_info info{};
    if (!dladdr(reinterpret_cast<const void*>(&folder), &info) || !info.dli_fname)
        return {};
    const Path file = info.dli_fname; // PengVIn loads a copy beside the library, which is gone again by now: only its folder counts
    const auto cut = file.rfind('/');
    char whole[4096 + 1];
    return realpath(cut == Path::npos ? "." : file.substr(0, cut + 1).c_str(), whole) ? Path(whole) : Path{};
}
bool is_there(const Path& file) { return access(file.c_str(), F_OK) == 0; }
bool make(const Path& file)
{
    const int made = open(file.c_str(), O_WRONLY | O_CREAT | O_CLOEXEC | O_NOFOLLOW, 0644);
    return made >= 0 && close(made) == 0;
}
bool take_away(const Path& file) { return unlink(file.c_str()) == 0; }
#endif

Path file; // empty: its place is not known, nothing is kept
bool off = false; // what the file says
constexpr std::chrono::seconds PACE{60}; // a file that can't be made or taken away is tried again this often
Clock::time_point again{};
bool failed = false;

// At the library's start, before any savegame. True: the mod was switched off.
bool start()
{
    file = folder(), off = failed = false;
    if (file.empty())
        return false;
    // VISE can load a copy from a folder of its own inside the library's, which it clears.
    if (const auto cut = file.find_last_of(Path(1, '/') + Path(1, '\\')); cut != Path::npos && file.substr(cut + 1) == COPIES)
        file.resize(cut);
    file += Path(1, '/') + NAME;
    off = is_there(file);
    if (off)
        say("the mod was switched off when the game was last played: a loaded game starts where the title says");
    return off;
}

// What the script says, each second. Written only when it is another than the file says; what fails is said once and tried again later.
void keep(bool now)
{
    if (file.empty())
        return;
    if (now == off) {
        failed = false;
        return;
    }
    if (failed && Clock::now() < again)
        return;
    if ((now ? make(file) : take_away(file)) || is_there(file) == now) {
        off = now, failed = false;
        return;
    }
    again = Clock::now() + PACE;
    if (!std::exchange(failed, true))
        say("the switch could not be kept for the next start of the game, it is tried again each minute");
}
} // namespace mark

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
std::array<std::atomic<std::uint32_t>, HOMES.size()> wanted{}; // the chapter each home should run in; 0: as the story has it
std::array<std::atomic<bool>, HOMES.size()> failed{};
std::thread worker;

std::atomic<bool> playing{false}; // the game runs its scripts: a savegame is there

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

namespace talk {
void hear(std::string_view words);
}
namespace texts {
void hear(std::string_view words);
}
namespace start {
void hear(std::string_view words);
}
namespace canon {
void hear(std::string_view words);
}
namespace bed {
void search();
void exchange();
}

void VISE_CALL on_partner(void*, vise_str_view_t, vise_str_view_t payload)
{
    const std::string_view text(payload.data ? payload.data : "", payload.len);
    script_says = text.find("\"on\":true") != std::string_view::npos;
    bed_says = text.find("\"bed\":true") != std::string_view::npos;
    talk::hear(text);
    texts::hear(text);
    start::hear(text);
    canon::hear(text);
    if (heard > 5) // the script is new here: it hears of this one at once, and its homes are seen to at once
        told = looked = 1e9;
    heard = 0;
}

// Every library like this one says that it is there. What each version sends:
//   0.5.0 and 0.5.1:             {"house":true}
//   0.5.1's package for PengVIn: {"rev":1,"page":true, seven more switches, the last of them "house":true}
//   from 0.5.2 on:               {"house":true,"bed":false,"library":"NUMBER"}
// The number of who sent this, 0 for those without one; nothing: no library sends this, whoever did.
std::optional<std::uint64_t> sent_by_library(std::string_view text)
{
    constexpr std::string_view BLANK = " \t\r\n";
    const auto next = [&] { text.remove_prefix(std::min(text.find_first_not_of(BLANK), text.size())); return text.empty() ? '\0' : text.front(); };
    const auto one = [&](std::size_t length) { const auto was = text.substr(0, length); text.remove_prefix(was.size()); return was; };
    const auto words = [&]() -> std::optional<std::string_view> { // between quotes; none of ours has a backslash in it
        const auto end = next() == '"' ? text.find('"', 1) : text.npos;
        if (end == text.npos)
            return {};
        const auto all = one(end + 1).substr(1, end - 1);
        return all.find('\\') == all.npos ? std::optional(all) : std::nullopt;
    };
    if (text.size() > 1024 || next() != '{')
        return {};
    one(1);
    std::string_view house, rev, page, library;
    std::size_t fields = 0;
    for (char after = ','; after == ','; ++fields) {
        const auto name = words();
        if (!name || next() != ':')
            return {};
        one(1);
        std::string_view value;
        const bool quoted = next() == '"';
        if (quoted) {
            const auto inside = words();
            if (!inside)
                return {};
            value = *inside;
        } else
            value = one(std::min(text.find_first_of(" \t\r\n,}"), text.size()));
        if (quoted != (*name == "library") && (*name == "house" || *name == "rev" || *name == "page" || *name == "library"))
            return {};
        (*name == "house" ? house : *name == "rev" ? rev : *name == "page" ? page : *name == "library" ? library : value) = value;
        after = next();
        one(1);
        if (after != ',' && after != '}')
            return {};
    }
    if (next() || !text.empty() || (house != "true" && house != "false"))
        return {};
    const auto number_in = [](std::string_view digits) -> std::optional<std::uint64_t> {
        std::uint64_t n = 0;
        const auto read = std::from_chars(digits.data(), digits.data() + digits.size(), n);
        return !digits.empty() && read.ec == std::errc{} && read.ptr == digits.data() + digits.size() ? std::optional(n) : std::nullopt;
    };
    if (library.data()) {
        const auto theirs = number_in(library);
        return theirs && *theirs ? theirs : std::nullopt;
    }
    return fields == 1 || (page == "true" && number_in(rev)) ? std::optional<std::uint64_t>(0) : std::nullopt;
}

void VISE_CALL on_config(void*, vise_str_view_t, vise_str_view_t payload)
{
    if (other_library)
        return;
    if (const auto theirs = sent_by_library({payload.data ? payload.data : "", payload.data ? payload.len : 0}); theirs && *theirs < number) {
        other_library = true;
        say("another one is installed and does this already; this one rests");
    }
}

namespace start_place {
bool want_note();
std::uint64_t load_now();
}

void run()
{
    std::array<Work, HOMES.size()> work;
    while (!stopping) {
        head_out::search();
        bed::search();
        bed::exchange();
        for (std::size_t i = 0; i < work.size(); ++i)
            work[i].step(i);
        for (int i = 0; i < 25 && !stopping; ++i) { // half a second; in between VISE is asked for the note, until it has been
            start_place::want_note();
            std::this_thread::sleep_for(std::chrono::milliseconds(20));
        }
    }
    for (std::size_t i = 0; i < work.size(); ++i)
        work[i].back(HOMES[i]);
}

vise_str_view_t text(const char* s) { return {s, std::strlen(s)}; }

// Whether the game's version is the one this was made for. Its name may have more words, but no longer number.
bool made_for(std::string_view build)
{
    constexpr std::string_view OURS = "1.0.2.1";
    const auto part = [&](std::size_t at) { return at < build.size() && ((build[at] >= '0' && build[at] <= '9') || build[at] == '.'); };
    for (auto at = build.find(OURS); at != std::string_view::npos; at = build.find(OURS, at + 1))
        if ((at == 0 || !part(at - 1)) && !part(at + OURS.size()))
            return true;
    return false;
}

#ifdef _WIN32
#    define GAMES_OWN
#else
#    define GAMES_OWN __attribute__((ms_abi))
#endif

// What a native of the title is given.
struct Call {
    std::uint64_t* args;
    std::uint64_t* result;
    std::int32_t count, reserved;
};
using Native = void(GAMES_OWN*)(Call*);

// One of the title's own functions, answered by us first. Whoever cannot have it leaves the work to the script.
template <std::size_t N>
bool take_call(const std::string& what, Address place, const std::uint8_t (&starts)[N], void* ours, void** games, const char* without = "the script does it alone")
{
    if (host->abi_minor < 6 || !host->register_hook)
        return say(what + ": this VISE has no hooks, " + without), false;
    vise_hook_desc_v1 hook{};
    hook.size = sizeof hook;
    hook.target_rva = place;
    hook.detour = ours;
    hook.original = games;
    hook.expected = starts;
    hook.expected_len = N;
    vise_handle_t handle{};
    const auto s = host->register_hook(host->ctx, &hook, &handle);
    // Another mod that was first is either known to VISE, or has changed the first bytes, which then are not those expected.
    const bool other_mod = s == VISE_ERR_ALREADY_REGISTERED || s == VISE_ERR_NOT_FOUND;
    if (s != VISE_OK)
        say(what + (other_mod ? ": another mod seems to have this call already (" : ": not possible (") + std::to_string(s) + "), " + without);
    else
        say(what + ": ready");
    return s == VISE_OK;
}

// ---- waking up: the game's search for a prepared place, asked first near the save and then at the story's home

namespace wake {

constexpr std::uint64_t PLAYER_PED = 0x6471F11FF69D8A77, FIND_PLACE = 0x03C18F90;
constexpr std::uint8_t STARTS[]{0x41, 0x56, 0x56, 0x57, 0x55, 0x53, 0x48, 0x83, 0xEC, 0x70, 0xC5, 0xF8, 0x29, 0x74, 0x24, 0x60};
struct Middle {
    const char* key;
    float x, y;
};
constexpr std::array<Middle, 5> MIDDLES{{{"keylento", -2350, -5533}, {"motel", -5365, 3481}, {"bayside", -471, 1241}, {"hotel", 2000, 1592}, {"tower", 4, -951}}};

Native games = nullptr;
bool tried = false;
std::atomic<unsigned> shut{0}, open{0};       // the homes that are not theirs, by their place in MIDDLES; 0: nothing to do
std::atomic<std::uint64_t> low{0}, high{0};   // the player
std::atomic<bool> begun{false};               // the first question of this load was asked, there:
std::atomic<float> first_x{0}, first_y{0};
std::atomic<unsigned> turned_down{0};

GAMES_OWN void find(Call* call)
{
    const unsigned closed = shut, others = open;
    if ((closed | others) == 0 || !call || call->count != 10 || !call->args || !call->result || low == 0 || call->args[1] != low || call->args[2] != high)
        return games(call);
    float at[2];
    std::memcpy(at, &call->args[3], sizeof at);
    if (!begun.exchange(true))
        first_x = at[0], first_y = at[1];
    const bool elsewhere = std::hypot(at[0] - first_x, at[1] - first_y) > 300; // not where the game was saved any more
    for (std::size_t i = 0; i < MIDDLES.size(); ++i)
        if (((closed >> i & 1) || (elsewhere && (others >> i & 1))) && std::hypot(at[0] - MIDDLES[i].x, at[1] - MIDDLES[i].y) < 100) {
            *call->result = 0;
            ++turned_down;
            return;
        }
    games(call);
}

unsigned homes_in(std::string_view words, std::string_view name)
{
    const auto at = words.find(name);
    if (at == std::string_view::npos)
        return 0;
    const auto list = words.substr(at + name.size(), words.find('"', at + name.size()) - at - name.size());
    unsigned bits = 0;
    for (std::size_t i = 0; i < MIDDLES.size(); ++i)
        if (list.find(MIDDLES[i].key) != std::string_view::npos)
            bits |= 1u << i;
    return bits;
}

// Not before the first load, when every other mod has started: only one may have this call.
void take()
{
    tried = true;
    take_call("waking up", FIND_PLACE, STARTS, reinterpret_cast<void*>(find), reinterpret_cast<void**>(&games));
}

void look_for_player()
{
    const Answer ped = ask_both(PLAYER_PED, {});
    high = ped[1], low = ped[0];
}

void VISE_CALL on_wake(void*, vise_str_view_t, vise_str_view_t payload)
{
    const std::string_view words(payload.data ? payload.data : "", payload.len);
    if (other_library)
        return;
    const unsigned closed = homes_in(words, "\"shut\":\""), others = homes_in(words, "\"open\":\"");
    if ((closed | others) != 0) {
        if (!tried)
            take();
        look_for_player();
        begun = false;
    }
    shut = closed, open = others;
}

void frame()
{
    static unsigned told_of = 0;
    if ((shut | open) != 0)
        look_for_player();
    if (const unsigned now = turned_down; now != told_of) {
        told_of = now;
        const std::string_view name = "epilogue_vi:config", words = "{\"woke\":true}";
        host->emit_event(host->ctx, {name.data(), name.size()}, {words.data(), words.size()}, VISE_EVENT_EMIT_EXCLUDE_SELF);
    }
}

} // namespace wake

// ---- the savegame: the homes as the story has them

namespace saves {

// For every save, by hand, asleep or by itself, the game makes a copy of its list of homes, and only the copy is written
// (the first call, given the copy's block). There, and only there, the homes this mod closed or opened are put back as
// the story has them, so a savegame is right however the mod is taken out. The game itself goes on with the picked home.
// The second call is the way back, as a savegame is loaded: what is noted here belongs to the one before.
constexpr Address COLLECT = 0x2886960, APPLY = 0x2886AE0;
constexpr std::uint8_t COLLECT_STARTS[]{0x56, 0x57, 0x48, 0x83, 0xEC, 0x48, 0x48, 0x8B, 0x35, 0xBB, 0xCE, 0x25, 0x08};
constexpr std::uint8_t APPLY_STARTS[]{0x41, 0x57, 0x41, 0x56, 0x56, 0x57, 0x55, 0x53, 0x48, 0x83, 0xEC, 0x28};
constexpr std::array<std::uint32_t, 5> ESTATES{0x4FDF20E8, 0x25DAB739, 0x33D5374F, 0x23901020, 0xE8E19F36}; // in the order of wake::MIDDLES
constexpr std::uint8_t HOME = 1; // the kind of an entry; the others are garages and the like
constexpr std::size_t GROUP = 0x90, SLOTS = 16, SLOT = 8;

using Block = std::uint64_t(GAMES_OWN*)(void*);
Block games_collect = nullptr, games_apply = nullptr;
bool ready = false;                      // both calls are ours
std::atomic<std::uint32_t> notes{0};     // bits 0 to 4: written as open; 8 to 12: written as closed. One number, so nobody sees half of it
std::atomic<std::uint32_t> put_right{0}; // entries changed so far

// Both may run on the game's own worker threads: nothing here logs, and VISE is asked for no more than the load's number.
GAMES_OWN std::uint64_t collect(void* block)
{
    const std::uint64_t result = games_collect(block);
    const std::uint32_t now = notes;
    if (now == 0 || !block)
        return result;
    std::uint32_t groups;
    std::uint8_t* at;
    std::memcpy(&groups, static_cast<const std::uint8_t*>(block) + 8, sizeof groups);
    std::memcpy(&at, static_cast<const std::uint8_t*>(block) + 0x10, sizeof at);
    if (!at || groups > 0x1000)
        return result;
    std::uint32_t changed = 0;
    for (std::uint8_t *group = at, *end = at + groups * GROUP; group != end; group += GROUP)
        for (std::size_t i = 0; i < SLOTS; ++i) {
            std::uint8_t* const one = group + SLOTS + i * SLOT;
            if ((group[i] & 0x80) || one[5] != HOME)
                continue;
            std::uint32_t estate;
            std::memcpy(&estate, one, sizeof estate);
            for (std::size_t home = 0; home < ESTATES.size(); ++home) {
                if (estate != ESTATES[home])
                    continue;
                const std::uint8_t want = (now >> home & 1) ? one[4] | 1 : (now >> (8 + home) & 1) ? one[4] & 0xFE : one[4];
                changed += want != one[4], one[4] = want;
            }
        }
    put_right += changed;
    return result;
}
// The homes that are open in the savegame that was read, by their place in ESTATES, before this mod changes any.
constexpr unsigned KNOWN = 1u << 31;
std::atomic<unsigned> story{0};
std::atomic<std::uint64_t> story_load{0}; // and the load it was read in, by VISE's count; 0: not known
unsigned open_in(const void* block)
{
    std::uint32_t groups = 0;
    const std::uint8_t* at = nullptr;
    if (!block)
        return 0;
    std::memcpy(&groups, static_cast<const std::uint8_t*>(block) + 8, sizeof groups);
    std::memcpy(&at, static_cast<const std::uint8_t*>(block) + 0x10, sizeof at);
    if (!at || groups > 0x1000)
        return 0;
    unsigned open = KNOWN;
    for (const std::uint8_t *group = at, *end = at + groups * GROUP; group != end; group += GROUP)
        for (std::size_t i = 0; i < SLOTS; ++i) {
            const std::uint8_t* const one = group + SLOTS + i * SLOT;
            std::uint32_t estate;
            std::memcpy(&estate, one, sizeof estate);
            for (std::size_t home = 0; home < ESTATES.size(); ++home)
                if (!(group[i] & 0x80) && one[5] == HOME && estate == ESTATES[home] && (one[4] & 1))
                    open |= 1u << home;
        }
    return open;
}

GAMES_OWN std::uint64_t apply(void* block)
{
    story_load = 0, story = open_in(block), story_load = start_place::load_now();
    const std::uint64_t result = games_apply(block);
    notes = 0; // the script says anew what this savegame needs
    return result;
}

std::atomic<bool> playing{false}; // the script has spoken since a start place was decided: that load is over
std::atomic<bool> start_place_off{false}; // the mod is switched off, by the script or, before it has spoken, by namespace mark: for namespace start_place
bool asked = false; // the script waits to hear whether this is done here
double told = 1e9, silent = 1e9;

// Whether another one of these libraries rests or works doesn't matter here: the one that has the two calls does it.
void VISE_CALL on_saves(void*, vise_str_view_t, vise_str_view_t payload)
{
    playing = true;
    const std::string_view words(payload.data ? payload.data : "", payload.len);
    start_place_off = words.find("\"enabled\":false") != std::string_view::npos; // the start place has calls of its own: also when these here were refused
    mark::keep(start_place_off);
    if (!ready)
        return;
    asked = asked || silent > 5; // it is new here, or was loaded again
    silent = 0;
    if (words.find("\"on\":\"") == std::string_view::npos && words.find("\"off\":\"") == std::string_view::npos)
        return; // loaded again, it has not read the savegame yet: what the one before it said still holds
    const std::uint32_t now = wake::homes_in(words, "\"on\":\"") | wake::homes_in(words, "\"off\":\"") << 8;
    static std::uint32_t said = 0;
    if (now != said && now != 0) {
        std::string open, closed;
        for (std::size_t i = 0; i < ESTATES.size(); ++i) {
            if (now >> i & 1)
                open += std::string(" ") + wake::MIDDLES[i].key;
            if (now >> (8 + i) & 1)
                closed += std::string(" ") + wake::MIDDLES[i].key;
        }
        say("savegame: written as the story has them, open:" + (open.empty() ? " none" : open) + ", closed:" + (closed.empty() ? " none" : closed));
    }
    said = now, notes = now;
}

void start()
{
    const char* without = "the story's homes stay open";
    ready = take_call("savegame, writing", COLLECT, COLLECT_STARTS, reinterpret_cast<void*>(collect), reinterpret_cast<void**>(&games_collect), without)
         && take_call("savegame, reading", APPLY, APPLY_STARTS, reinterpret_cast<void*>(apply), reinterpret_cast<void**>(&games_apply), without);
}

void frame(double seconds)
{
    told += seconds, silent += seconds;
    if (!ready)
        return;
    if (asked || told >= 3) {
        asked = false, told = 0;
        const std::string_view name = "epilogue_vi:config", words = "{\"saves\":true}";
        host->emit_event(host->ctx, {name.data(), name.size()}, {words.data(), words.size()}, VISE_EVENT_EMIT_EXCLUDE_SELF);
    }
    if (const std::uint32_t now = put_right.exchange(0))
        say("savegame: " + std::to_string(now) + (now == 1 ? " home" : " homes") + " written as the story has them");
}

} // namespace saves

// ---- Key Lento's bed: the game's own REST there asks for Jason; while Lucia is played, for her

namespace bed {
constexpr std::uint32_t JASON = 0x49A51058, LUCIA = 0xA7468DA4;
// The bed's prompt in a loaded house, and the check in it.
constexpr std::uint32_t PROMPT = 0xE2AD4E4C, RUNNING = 0xAB80B68E, RUNNING_CHECK = 0x8A6A62BF;
constexpr std::uint64_t PLAYER_PED = 0x6471F11FF69D8A77, PED_HERO = 0x6DEF2C9A2589560C, COORDS = 0x6C660BB25792A0F9;
constexpr std::uint32_t HERO_LUCIA = 0x3F959856;
constexpr float HOUSE[2]{-2350.0f, -5536.6f}, BY_HOUSE = 120.0f, IN_HOUSE = 25.0f;
constexpr std::size_t MOST_KNOWN = 32;

// How the prompt is looked for. With PengVIn it lies between 4 and 12 GB. With Tequila on Windows there is nothing at all
// there, but the game's memory stays below 1 TB, where "head out" is looked for too. That is more to read, and the
// thread has other work: a look ends after a second, the next goes on from there, and after so many it waits for somebody to come home.
struct Search {
    Range where;
    bool shared;          // also what is shared with the graphics card, last
    Clock::duration most; // for one look; 0: as long as it takes
    unsigned looks;       // for each time somebody comes home; 0: no end
};
[[maybe_unused]] constexpr Search ON_LINUX{{0x100000000, 0x300000000}, true, {}, 0}, ON_WINDOWS{{0x100000000, 0x10000000000}, false, std::chrono::seconds(1), 24};
#ifdef _WIN32
constexpr const Search& HERE = ON_WINDOWS;
#else
constexpr const Search& HERE = ON_LINUX;
#endif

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

// Has the record ask for the one it should. False: it is not where it was. The worker and the script thread both come here,
// the second when the player has just changed: one after the other, or the first could write what is no longer wanted.
std::mutex one_at_a_time;
bool set_record()
{
    const std::lock_guard hold(one_at_a_time);
    std::uint32_t is = 0;
    const std::uint32_t want = hers ? LUCIA : JASON;
    const Address who = record ? who_in_record(record) : 0;
    if (!who || !read(who, &is, sizeof is)) {
        for_her = false;
        return false;
    }
    static bool ours = false; // only what this library changed is put back
    if (is != want && (hers || ours) && write(who, &want, sizeof want))
        is = want, ours = want == LUCIA, say(std::string("the bed at Key Lento is made for ") + (want == LUCIA ? "Lucia" : "Jason"));
    for_her = is == LUCIA;
    return true;
}

Address go_on = 0;         // where the next look begins; 0: from the start, as the last one got through
Clock::duration before{};  // spent and read by the looks that did not get through
Address read_before = 0;
bool told_missing = false; // said once

// Off the script thread: looks through the game's memory once; what is found is put to use at once.
void look(const Search& how = HERE)
{
    const auto begin = Clock::now();
    const auto took = [&] { return std::to_string(std::chrono::duration_cast<std::chrono::milliseconds>(before + (Clock::now() - begin)).count()) + " ms"; };
    if (!go_on)
        before = {}, read_before = 0;
    Address seen = read_before;
    int steps = 0;
    std::vector<std::uint8_t> buffer(0x100000 + 0x10);
    std::vector<Range> all = ranges(how.where.from, how.where.to, false);
    const std::vector<Range> usual = all;
    for (const auto& r : how.shared ? ranges(how.where.from, how.where.to, true) : std::vector<Range>{}) // what is shared with the card comes last: slow to read
        if (std::none_of(usual.begin(), usual.end(), [&](const auto& u) { return u.from == r.from && u.to == r.to; }))
            all.push_back(r);
    for (const auto& r : all)
        for (Address p = std::max(r.from, go_on); p < r.to; p += 0x100000) {
            if (stopping || !at_home || there)
                return;
            if (how.most > Clock::duration{} && steps++ && Clock::now() - begin >= how.most) { // one step at least, or it would never get on
                go_on = p, before += Clock::now() - begin, read_before = seen;
                return;
            }
            const std::size_t len = static_cast<std::size_t>(std::min<Address>(buffer.size(), r.to - p));
            if (!read(p, buffer.data(), len))
                continue;
            seen += std::min<Address>(len, 0x100000);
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
                say("the bed at Key Lento: found after " + took() + ", at " + std::to_string((p + i) >> 30) + " GB" + (missed ? ", made for Jason" : ""));
                go_on = 0;
                apply();
            }
        }
    go_on = 0;
    if (!told_missing)
        told_missing = true, say("the bed at Key Lento: not found, looked for " + took() + " through " + std::to_string(seen >> 20) + " MB in " + std::to_string(all.size()) + " pieces");
}

// Off the script thread: until a prompt is known, and again whenever one of the two comes home.
void search(const Search& how)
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
    if (!at_home || there || Clock::now() < next || (how.looks && looks >= how.looks))
        return;
    const auto begin = Clock::now();
    look(how);
    // The house may still be loading; later only now and then, but a look that did not get through goes on soon.
    next = Clock::now() + std::max<Clock::duration>(std::chrono::seconds(++looks < 6 || go_on ? 2 : 30), (Clock::now() - begin) * 4);
}
void search() { search(HERE); }

// ---- the lying-down scene

// The scene the house loads is made for Jason to lie down. The game has the same one made for Lucia, on her own side and
// with her movements, but never loads it here. Its list of scenes says for each name which file that is; while she is
// played, the name of his leads to hers. The file is only named here: what the game loads stays as it is.
constexpr Address SCENE_LIST = 0xA9EC9E8; // in the game's program
constexpr std::uint32_t SCENE_JASON = 0xA3D28A62, SCENE_LUCIA = 0xBF75A474;

struct Row {
    std::uint32_t name, file, next;
};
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

bool able = false; // where her movements are placed is ours to say: without that they would be played on the porch

// On the script thread, every frame.
void frame(bool on)
{
    on = on && able;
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

// ---- her own movements in that scene

// The game's scene has her come and go on her side of the bed. At Key Lento there is the wall. The game also has her
// movements for this very bed, from Chapter 1, with the mattress and the pillows. In the loaded scene the names of the
// first lead to the second, before anything is played. It all stays the game's own: the prompt, the menu, the alarm.
// Only the shots of her waking up are left out: they are made for the other side and would film the empty bed.
constexpr std::uint32_t PACK_SCENE = 0xF39C77D1, PACK_HERS = 0x7983D395;
constexpr const char* SWAPS[][2]{
    {"stand_to_bed_rest_lf", "bed_sit_trans_bed_rest"}, {"bed_rest_to_stand", "bed_rest_trans_bed_sit"},
    {"wake_generic_01", "sleep_trans_bed_sit"},         {"wake_generic_02", "sleep_trans_bed_sit"},
    {"wake_groggy_01", "sleep_trans_bed_sit"},          {"wake_groggy_02", "sleep_trans_bed_sit"},
    {"wake_alarm_01_stand", "bed_rest_trans_bed_sit"},  {"wake_alarm_02_stand", "bed_rest_trans_bed_sit"},
};
constexpr const char* PARTS[][2]{{"_lucia", "_ped_00"}, {"_mattress", "_mattress"}, {"_bedframe", "_bed_frame"},
    {"_pillow_l_bot", "_pillow_l_bot"}, {"_pillow_l_top", "_pillow_l_top"}, {"_pillow_r_bot", "_pillow_r_bot"}, {"_pillow_r_top", "_pillow_r_top"}};

std::uint32_t number_of(const std::string& name)
{
    std::uint32_t h = 0;
    for (const unsigned char c : name)
        h += c, h += h << 10, h ^= h >> 6;
    h += h << 3, h ^= h >> 11;
    return h + (h << 15);
}

std::atomic<Address> scene_from{0}, scene_to{0}; // where her scene lies, once it is changed

struct Changed {
    Address at;
    std::array<std::uint32_t, 2> games, ours;
};
std::vector<Changed> changed; // in the scene that lies at scene_from

// Off the script thread. The list has a header for each loaded file: where it lies and how long it is. 0: not loaded.
Address loaded(Address& size)
{
    Address files = 0, head = 0, from = 0;
    const bool there_is = file_lucia && read(game + SCENE_LIST + 0x38, &files, sizeof files) && read(files + Address{16} * file_lucia, &head, sizeof head) &&
        head && read(head + 0x10, &from, sizeof from) && read(head + 0x28, &size, sizeof size) && size >= 0x1000 && size <= 0x1000000;
    return there_is ? from : 0;
}

// The game's own movements again, should the scene still be loaded.
void put_back()
{
    Address size = 0;
    if (const Address from = scene_from.exchange(0); from && from == loaded(size))
        for (const auto& c : changed) {
            std::array<std::uint32_t, 2> is{};
            if (read(c.at, &is, sizeof is) && is == c.ours)
                write(c.at, &c.games, sizeof c.games);
        }
    changed.clear();
}

// Only for Lucia, and only at the house at Key Lento.
void exchange()
{
    Address size = 0;
    const Address from = hers && at_home ? loaded(size) : 0;
    std::array<std::uint32_t, 2> is{};
    if (from && from == scene_from && !changed.empty() && read(changed[0].at, &is, sizeof is) && is == changed[0].ours)
        return;
    put_back(); // gone, away from the house, or loaded anew
    std::vector<std::uint8_t> all(from ? size : 0);
    if (!from || !read(from, all.data(), size))
        return;
    const auto lead = [&](std::size_t at, std::uint32_t pack, std::uint32_t clip) {
        const Changed c{from + at, {PACK_SCENE, value<std::uint32_t>(all.data(), at + 4)}, {pack, clip}};
        if (write(c.at, &c.ours, sizeof c.ours))
            changed.push_back(c);
    };
    for (std::size_t i = 0; i + 8 <= size; i += 4)
        if (value<std::uint32_t>(all.data(), i) == PACK_SCENE)
            for (const auto& [scenes, own] : SWAPS) {
                const auto clip = value<std::uint32_t>(all.data(), i + 4);
                for (const auto& [part, own_part] : PARTS)
                    if (clip == number_of(std::string(scenes) + part))
                        lead(i, PACK_HERS, number_of(std::string(own) + own_part));
                if (std::string_view(scenes).substr(0, 5) == "wake_" && clip == number_of(std::string(scenes) + "_cam"))
                    lead(i, PACK_SCENE, 0); // no shot: the usual camera stays, as it does when she gets up without sleeping
            }
    if (changed.empty())
        return;
    scene_to = from + size, scene_from = from;
    say("the bed at Key Lento: her own movements, " + std::to_string(changed.size()) + " places");
}

// Her movements are made around another point of the house than the scene, whose point is the bed: seen from there a
// quarter turn and a few metres away. The title can place a movement that way, but asks for it only when the scene is
// made. So it is told while it works out the place, for these movements in this scene alone.
struct alignas(16) Place {
    Address kind, parent = 0;
    float rows[16]{0, 1, 0, 0, -1, 0, 0, 0, 0, 0, 1, 0, 2.563f, -5.679f, 0.008f, 0};
};
Place place{};
struct {
    Address unused = 0;
    Place* at = &place;
} shift;
using Placing = void(GAMES_OWN*)(Address, void*, char);
Placing games = nullptr;
constexpr Address PLACING = 0x3818A0, PLACE_KIND = 0x671C9D0;
constexpr std::uint8_t STARTS[]{0x56, 0x57, 0x53, 0x48, 0x81, 0xEC, 0xC0, 0x00, 0x00, 0x00, 0xC5, 0x78, 0x29, 0x94, 0x24, 0xB0, 0x00, 0x00, 0x00};

GAMES_OWN void placing(Address player, void* out, char how)
{
    const Address from = at_home ? scene_from.load() : 0, part = from && player ? *reinterpret_cast<const Address*>(player + 8) : 0;
    auto* const shifted = reinterpret_cast<Address*>(player + 0x178);
    if (!part || part < from || part + 0x48 >= scene_to || *reinterpret_cast<const std::uint32_t*>(part + 0x40) != PACK_HERS || *shifted)
        return games(player, out, how);
    *shifted = reinterpret_cast<Address>(&shift);
    games(player, out, how);
    *shifted = 0;
}

void start()
{
    place.kind = game + PLACE_KIND;
    able = take_call("Lucia's bed at Key Lento", PLACING, STARTS, reinterpret_cast<void*>(placing), reinterpret_cast<void**>(&games));
}
} // namespace bed

// ---- what the two talk about at home. One script of the title starts all of it, and picks it by the story: in the
// ---- epilogue they speak of the Penthouse, wherever they live. Every conversation has a number, and the script hands it
// ---- to six natives. A number that does not belong at this home is exchanged there for one that does, so the title
// ---- keeps its own pace and never notices.

namespace talk {

constexpr std::uint32_t HOME_TALK = 0x66ED5774, RUIN_TALK = 0x44B0B194; // the scripts
constexpr Address THIS_THREAD = 0x4F61E80, SCRIPT_OF = 0x4F61F30;      // what runs now, by number and as a thing
constexpr std::size_t NAME = 0x2B8;
enum { CREATE, PRELOAD, ADD_PED, PLAY, STATE, STOP, CALLS };
constexpr std::array<Address, CALLS> PLACES{0x4BF3360, 0x4BF7260, 0x4BF0B50, 0x4BF7140, 0x4BF4C90, 0x4BF06D0};
constexpr std::uint8_t STARTS[]{0x56, 0x57, 0x48, 0x83, 0xEC, 0x28, 0x83, 0x79, 0x10, 0x00, 0x48, 0x89, 0xCE};
constexpr std::uint8_t STARTS_ADD[]{0x56, 0x57, 0x48, 0x83, 0xEC, 0x38, 0x83, 0x79, 0x10, 0x00, 0x48, 0x89, 0xCE};
enum class Partner { None, Lucia, Jason };

#include "talk.inc"
using List = std::vector<std::uint32_t>;
template <std::size_t N>
void add(List& to, const std::array<std::uint32_t, N>& some) { to.insert(to.end(), some.begin(), some.end()); }

std::array<Native, CALLS> games{};
bool tried = false, taken = false;
std::atomic<Partner> partner{Partner::None}; // who is at home with the player; None: it is all left to the title
std::atomic<std::size_t> home{0};             // by its place in wake::MIDDLES
std::atomic<bool> came{false};               // the player has just come in
std::atomic<double> clock{0}, last_word{-1e9};
std::atomic<unsigned> turn{0}, exchanged{0};
std::atomic<std::uint64_t> latest{0};
std::array<std::atomic<std::uint64_t>, 4> pairs{}; // theirs << 32 | ours, as long as they are talked of

std::uint32_t script_now()
{
    std::uint32_t number = 0;
    reinterpret_cast<void(GAMES_OWN*)(std::uint32_t*)>(game + THIS_THREAD)(&number);
    const Address script = number ? reinterpret_cast<Address(GAMES_OWN*)(std::uint32_t)>(game + SCRIPT_OF)(number) : 0;
    return script ? *reinterpret_cast<const std::uint32_t*>(script + NAME) : 0;
}

template <std::size_t N>
bool has(const std::array<std::uint32_t, N>& list, std::uint32_t line)
{
    return std::binary_search(list.begin(), list.end(), line);
}

bool elsewhere(std::uint32_t line, std::string_view at)
{
    return has(STORY, line) || (at != "motel" && has(MOTEL_TALK, line)) || (at != "bayside" && has(BAYSIDE_TALK, line)) || (at != "hotel" && has(HOTEL_TALK, line));
}

// What is to be said in place of this line; the line itself, if it may stay.
std::uint32_t choose(std::uint32_t line)
{
    const Partner who = partner;
    if (who == Partner::None)
        return line;
    const std::string_view at = wake::MIDDLES[home].key;
    const std::uint32_t script = script_now();
    List list;
    if (script == HOME_TALK && elsewhere(line, at)) {
        const bool hers = who == Partner::Lucia;
        if (came)
            hers ? add(list, LUCIA_COMES) : add(list, JASON_COMES);
        else {
            hers ? add(list, LUCIA_ANY) : add(list, JASON_ANY);
            if (at == "motel")
                hers ? add(list, MOTEL_LUCIA) : add(list, MOTEL_JASON);
            else if (at == "hotel")
                hers ? add(list, HOTEL_LUCIA) : add(list, HOTEL_JASON);
            else if (at == "bayside" && hers)
                add(list, BAYSIDE_LUCIA);
        }
    } else if (script == RUIN_TALK && clock - last_word > 300) { // else the script cuts it off
        if (has(RUIN_LUCIA, line))
            add(list, LUCIA_ALONE);
        else if (has(RUIN_JASON, line))
            add(list, JASON_ALONE);
    }
    if (list.empty())
        return line;
    last_word = clock.load();
    // The one said longest ago; among those never said, not always the same one first.
    static std::unordered_map<std::uint32_t, unsigned> said; // only the title's script thread comes here
    static unsigned count = 0;
    std::rotate(list.begin(), list.begin() + turn++ % list.size(), list.end());
    const auto next = *std::min_element(list.begin(), list.end(), [](auto a, auto b) { return said[a] < said[b]; });
    said[next] = ++count;
    return next;
}

template <std::size_t I>
GAMES_OWN void pass(Call* call)
{
    std::array<std::uint64_t, 8> args{};
    if (!call || !call->args || call->count < 1 || static_cast<std::size_t>(call->count) > args.size())
        return games[I](call);
    const auto line = static_cast<std::uint32_t>(call->args[0]);
    std::uint32_t ours = line;
    if (I == CREATE) {
        ours = choose(line);
        for (auto& pair : pairs) // an old exchange of this line is over
            if (pair >> 32 == line)
                pair = 0;
        if (ours != line) {
            pairs[exchanged++ % pairs.size()] = std::uint64_t{line} << 32 | ours;
            latest = std::uint64_t{line} << 32 | ours;
        }
    } else
        for (const auto& pair : pairs)
            if (const std::uint64_t p = pair; p && p >> 32 == line)
                ours = static_cast<std::uint32_t>(p);
    if (ours == line)
        return games[I](call);
    std::copy_n(call->args, call->count, args.begin());
    args[0] = (args[0] & ~std::uint64_t{0xFFFFFFFF}) | ours;
    Call other{args.data(), call->result, call->count, call->reserved};
    games[I](&other);
}

template <std::size_t... I>
bool take(std::index_sequence<I...>)
{
    return (... & (I == ADD_PED ? take_call("talk at home " + std::to_string(I + 1), PLACES[I], STARTS_ADD, reinterpret_cast<void*>(pass<I>), reinterpret_cast<void**>(&games[I]))
                                : take_call("talk at home " + std::to_string(I + 1), PLACES[I], STARTS, reinterpret_cast<void*>(pass<I>), reinterpret_cast<void**>(&games[I]))));
}

// {"talks":"lucia","place":"motel","came":true}: the partner ("lucia", "jason" or "", when the player is not at home),
// said by the script once a second.
void hear(std::string_view words)
{
    const auto told = [&](std::string_view what) { return words.find(what) != std::string_view::npos; };
    const Partner who = other_library       ? Partner::None
        : told("\"talks\":\"lucia\"") ? Partner::Lucia
        : told("\"talks\":\"jason\"") ? Partner::Jason
                                      : Partner::None;
    for (std::size_t i = 0; i < wake::MIDDLES.size(); ++i)
        if (told(std::string("\"place\":\"") + wake::MIDDLES[i].key + "\""))
            home = i;
    came = told("\"came\":true");
    if (who != Partner::None && !std::exchange(tried, true)) {
        turn = static_cast<unsigned>(std::chrono::steady_clock::now().time_since_epoch().count() >> 20); // not always the same one first
        taken = take(std::make_index_sequence<CALLS>{});
    }
    partner = taken ? who : Partner::None;
}

void frame(double seconds, bool heeded)
{
    clock = clock + seconds;
    if (!heeded)
        partner = Partner::None;
    if (const std::uint64_t pair = latest.exchange(0)) {
        char line[64];
        std::snprintf(line, sizeof line, "talk at home: %08X for %08X", static_cast<unsigned>(pair), static_cast<unsigned>(pair >> 32));
        say(line);
    }
}

} // namespace talk

// ---- the phone texts of the two. One script of the title chooses them, and goes by the chapter of the story: more than
// ---- one can still be on after the ending, so they write from the Penthouse or the Y Hotel, wherever they live. Where that script asks for a chapter to
// ---- choose a text, and only there, it hears of the home that was picked; it then takes that home's own texts, in its
// ---- own rhythm. Nothing is written into the game. And a few reminders of an appointment that this mod keeps off the
// ---- map are not delivered. How to tell the script and the place in its code that call a native is from Do Not Disturb.

namespace texts {

constexpr Address IS_ACTIVE = 0x3CCF7C0, MESSAGE_DATA = 0x3CD34F0; // the two natives, both begin the same
constexpr std::uint8_t STARTS[]{0x56, 0x57, 0x48, 0x83, 0xEC, 0x28, 0x83, 0x79, 0x10, 0x00, 0x48, 0x89, 0xCE};
constexpr std::uint32_t CHOOSES = 0x0E8E47D1, DELIVERS = 0x08D17348; // the scripts

// Places in the code of the script that chooses. Its check of one rule serves much more than texts, such as what is on
// offer at home; so the functions that called it are looked at, too. A rule of rules has the check call itself.
constexpr Address RULE = 0x42C8D7;                           // where it asks for a chapter
// Once none fits it asks for each home's chapter (0x387131 to 0x38718B): with any of them it takes a goodnight for any
// home, without one it sends an empty text. So that is left to the title: this is where Key Lento's come from.
constexpr Address ALL_OF = 0x42D427, ANY_OF = 0x42D464, NOT = 0x42D494; // the check, called by itself
constexpr Address TEXT_FITS = 0x38658A;                      // called by: does this text fit?
constexpr Address GOODNIGHT = 0x38708F;                      // called by: which goodnight?
constexpr Address FIRST_SENDER = 0x386BD5, SECOND_SENDER = 0x386C13, EVERYDAY = 0x386D91; // called by: who sends it?, by: which everyday text?
constexpr Address DELIVERY = 0x6E5832;                       // in the other script: the first step of delivering one

constexpr std::uint32_t MOTEL_TOO = 0x0F5867BB, KEY_LENTO_OVER = 0xB09393B7;
constexpr std::array<std::uint32_t, 7> ABOUT{CHAPTERS[0], CHAPTERS[1], CHAPTERS[2], CHAPTERS[3], CHAPTERS[4], MOTEL_TOO, KEY_LENTO_OVER};
// Not delivered while the last missions are held. More can be added here.
constexpr std::array<std::uint32_t, 4> REMINDERS{0x22BB89A0, 0xA13BF71F, 0xBBBDE049, 0xDB3B9F44};

Native games_active = nullptr, games_data = nullptr;
std::uint32_t tls_index = ~std::uint32_t{0};
bool tried = false;
std::atomic<int> home{-1};         // the picked one, by its place in wake::MIDDLES; -1: every answer is the title's
std::atomic<bool> held_back{false}; // the last missions are off the map

// The first time each answer is given is told, outside of the title's call: three bits for each home, one for all.
enum Told : unsigned { NOT_ANOTHER = 1, OWN_CHAPTER = 2, NOT_OVER = 4, REMINDER = 1u << 31 };
std::atomic<unsigned> given{0};

// ---- who calls

struct Frame { // of a script's function: where it is, or where it goes on once what it called is done
    Address at, program, rest[5];
};
static_assert(sizeof(Frame) == 0x38);
constexpr std::size_t MOST = 16;

struct Calls {
    std::uint32_t script = 0;
    std::size_t count = 0;            // 0: could not be read
    std::array<Address, MOST> places; // by their place in the script's code, the innermost first
    Address values = 0;               // what the innermost function was given and keeps, 8 bytes each
};

Address thread_memory()
{
#ifdef _WIN32
    return __readgsqword(0x58);
#else
    // Asked from the system: a thread that isn't the title's has none.
    unsigned long block = 0;
    Address array = 0;
    return syscall(SYS_arch_prctl, ARCH_GET_GS, &block) == 0 && read(block + 0x58, &array, sizeof array) ? array : 0;
#endif
}

// What runs on this thread now, up to where another script or the last known caller begins.
Calls calls()
{
    constexpr Address THREAD = 0x1478, FRAMES = 0x40, PROGRAM_NAME = 0x10, PROGRAM_CODE = 0xE8;
    struct {
        Address code, unused;
        std::uint32_t size;
    } program{};
    Calls all;
    Address block = 0, thread = 0, frames[2]{}; // the outermost and the innermost
    const Address array = tls_index <= 0xFFFF ? thread_memory() : 0;
    if (!array || !read(array + 8 * Address{tls_index}, &block, sizeof block) || !read(block + THREAD, &thread, sizeof thread) ||
        !read(thread + FRAMES, frames, sizeof frames) || frames[1] < frames[0] || (frames[1] - frames[0]) % sizeof(Frame) != 0)
        return all;
    const auto count = static_cast<std::size_t>(std::min<Address>((frames[1] - frames[0]) / sizeof(Frame) + 1, MOST));
    std::array<Frame, MOST> frame;
    if (!read(frames[1] - (count - 1) * sizeof(Frame), frame.data(), count * sizeof(Frame)))
        return all;
    const Address runs = frame[count - 1].program;
    all.values = frame[count - 1].rest[0];
    if (!read(runs + PROGRAM_NAME, &all.script, sizeof all.script) || !read(runs + PROGRAM_CODE, &program, sizeof program))
        return all;
    for (std::size_t i = count; i-- > 0 && frame[i].program == runs && frame[i].at - program.code < program.size;)
        all.places[all.count++] = frame[i].at - program.code;
    return all;
}

enum class For { Other, Text, TextUnlessSo };

// What the script that chooses wants to know the chapter for.
For what_for(const Calls& c)
{
    if (c.script != CHOOSES || c.count == 0 || c.places[0] != RULE)
        return For::Other;
    const auto is = [&](std::size_t i, Address place) { return i < c.count && c.places[i] == place; };
    std::size_t i = 1;
    bool unless = false;
    for (; is(i, ALL_OF) || is(i, ANY_OF) || is(i, NOT); ++i)
        unless ^= is(i, NOT);
    const bool text = is(i, TEXT_FITS) && (is(i + 1, GOODNIGHT) || ((is(i + 1, FIRST_SENDER) || is(i + 1, SECOND_SENDER)) && is(i + 2, EVERYDAY)));
    return !text ? For::Other : unless ? For::TextUnlessSo : For::Text;
}

// ---- the answers

struct Other {
    bool active;
    Told told;
};

// What is said of this chapter with that home; nothing: as the title has it. The homes stand in the order of their
// chapters: the picked one's is on, no other is.
static_assert(wake::MIDDLES.size() == CHAPTERS.size());
std::optional<Other> other(std::uint32_t chapter, std::size_t at)
{
    constexpr std::size_t KEY_LENTO = 0, MOTEL = 1;
    if (chapter == KEY_LENTO_OVER)
        return at == KEY_LENTO ? std::optional(Other{false, NOT_OVER}) : std::nullopt;
    if (chapter == MOTEL_TOO)
        return at == MOTEL ? std::optional(Other{true, OWN_CHAPTER}) : std::nullopt;
    // Key Lento's own texts are about the first days there, so it gets those that fit any home.
    if (at != KEY_LENTO && chapter == CHAPTERS[at])
        return Other{true, OWN_CHAPTER};
    return Other{false, NOT_ANOTHER};
}

// Very many scripts ask this all the time: whom it is not about is let through before anything else is looked at.
GAMES_OWN void is_active(Call* call)
{
    const int at = home;
    if (at < 0 || !call || !call->args || !call->result || call->count < 1)
        return games_active(call);
    const auto chapter = static_cast<std::uint32_t>(call->args[0]); // now: the answer may be put in its place
    if (std::find(ABOUT.begin(), ABOUT.end(), chapter) == ABOUT.end())
        return games_active(call);
    const auto ours = other(chapter, static_cast<std::size_t>(at));
    games_active(call);
    if (!ours || ((call->result[0] & 0xFF) != 0) == ours->active)
        return;
    const For why = what_for(calls());
    // Key Lento's story is not over, but no text about the town being far away is wanted either.
    if (why == For::Other || (why == For::TextUnlessSo && chapter == KEY_LENTO_OVER))
        return;
    call->result[0] = ours->active;
    given |= unsigned{ours->told} << 3 * at;
}

// The title delivers a text in one place. It asks for its data first, and leaves it at that when there is none.
GAMES_OWN void message(Call* call)
{
    std::array<std::uint64_t, 2> args{};
    if (!call || !call->args || call->count != static_cast<std::int32_t>(args.size()))
        return games_data(call);
    std::copy_n(call->args, args.size(), args.begin());
    const auto text = static_cast<std::uint32_t>(args[0]);
    const bool reminder = held_back && std::find(REMINDERS.begin(), REMINDERS.end(), text) != REMINDERS.end();
    if (!reminder)
        return games_data(call);
    const Calls c = calls();
    if (c.script != DELIVERS || c.count == 0 || c.places[0] != DELIVERY)
        return games_data(call);
    args[0] = 0; // no text has this number, so the title itself says that there is none
    Call none{args.data(), call->result, call->count, call->reserved};
    games_data(&none);
    given |= REMINDER;
}

// ---- when

// Whether calls() can work: it needs the number of the title's own thread memory, from its program header.
bool can_tell()
{
    if (tls_index <= 0xFFFF)
        return true;
    std::uint32_t header = 0, directory = 0;
    Address index_at = 0;
    if (read(game + 0x3C, &header, sizeof header) && read(game + header + 24 + 112 + 9 * 8, &directory, sizeof directory) && directory &&
        read(game + directory + 16, &index_at, sizeof index_at) && read(index_at, &tls_index, sizeof tls_index) && tls_index <= 0xFFFF)
        return true;
    tls_index = ~std::uint32_t{0};
    return false;
}

void take()
{
    if (std::exchange(tried, true) || !game)
        return;
    if (!can_tell())
        return say("texts at home: the title's scripts can't be told apart, its texts stay as they are");
    constexpr const char* WITHOUT = "the texts stay as the title has them";
    take_call("texts at home 1", IS_ACTIVE, STARTS, reinterpret_cast<void*>(is_active), reinterpret_cast<void**>(&games_active), WITHOUT);
    take_call("texts at home 2", MESSAGE_DATA, STARTS, reinterpret_cast<void*>(message), reinterpret_cast<void**>(&games_data), WITHOUT);
}

void rest() { home = -1, held_back = false; }

// {"lives":"motel","held":true}: the picked home ("" when the epilogue is off), wherever the player is, and whether the
// last missions are off the map. Said by the script once a second.
void hear(std::string_view words)
{
    if (other_library)
        return rest();
    int picked = -1;
    for (std::size_t i = 0; i < wake::MIDDLES.size(); ++i)
        if (words.find(std::string("\"lives\":\"") + wake::MIDDLES[i].key + "\"") != std::string_view::npos)
            picked = static_cast<int>(i);
    const bool held = words.find("\"held\":true") != std::string_view::npos;
    if (picked >= 0 || held)
        take();
    home = picked, held_back = held;
}

// On the script thread, every frame.
void frame(bool heeded)
{
    if (!heeded)
        rest();
    static unsigned told = 0;
    if (const unsigned now = given & ~told) {
        told |= now;
        constexpr std::array<const char*, wake::MIDDLES.size()> NAMES{"Key Lento", "the Starlet Motel", "Bayside", "the Y Hotel", "the Penthouse"};
        for (std::size_t i = 0; i < NAMES.size(); ++i) {
            const unsigned here = now >> 3 * i;
            if (here & NOT_ANOTHER)
                say(std::string("texts at home: ") + NAMES[i] + ", and no other home");
            if (here & OWN_CHAPTER)
                say(std::string("texts at home: the chapter of ") + NAMES[i] + " counts as the present one");
            if (here & NOT_OVER)
                say(std::string("texts at home: ") + NAMES[i] + " is not their old home");
        }
        if (now & REMINDER)
            say("texts at home: a reminder of what is off the map is left out");
    }
}

} // namespace texts

// ---- where the other one starts after the wheel. One function of the title's script picks the place. If somebody holds
// ---- them, it starts them where they stand; if not, it goes by the story, which means the Penthouse after the ending.
// ---- So at that one question the answer is "held", as a home holds them, and in the same moment they are put into the
// ---- picked home. The title does the rest its own way. Nothing of this is kept in the savegame but the place the title
// ---- itself notes for whoever is put away.

namespace start {

constexpr Address HELD_BY = 0x4BCB870; // _GET_OWNING_THREAD_OF_PERSCHAR
constexpr std::uint8_t STARTS[]{0x56, 0x57, 0x48, 0x83, 0xEC, 0x38, 0x83, 0x79, 0x10, 0x00, 0x48, 0x89, 0xCE};
constexpr Address ASKS = 0x42D7D4; // in the script that chooses: the question
constexpr Address WAY = 0x444EFC;  // the place it is come from when a face on the wheel was picked; seen in the game
constexpr std::uint32_t JASON = 0x072B3FF4, LUCIA = 0xD058819F;
constexpr std::uint64_t PLAYED = 0x6BB683FC651CCE47, SWITCHING = 0xAD6886E212DF34E0, PERSONS_PED = 0x9351E011CE38F58E,
                        GROUND_IS_THERE = 0xAD4630A3414E9FF6, ASK_FOR_GROUND = 0x9D5FCC36F5C8DF0E,
                        SET_PLACE = 0x53E25C7ADC65CCAE, SET_FROZEN = 0x294E68AB82610485, SET_NOTED = 0x15D53BB6A6385290;

struct Place {
    float x, y, z, heading;
};
// The places of Arrive in scripts/epilogue_vi.luau, in the order of wake::MIDDLES.
constexpr std::array<Place, wake::MIDDLES.size()> PLACES{{{-2350.6f, -5530.2f, 7.0f, 1.6f}, {-5367.0f, 3481.5f, 66.8f, -1.2f},
    {-469.35f, 1241.52f, 8.1f, -1.0f}, {2003.0f, 1594.0f, 25.9f, -2.3f}, {4.4f, -947.2f, 189.0f, -2.9f}}};
constexpr Place PARKED{4000, 4000, 2500, 0};      // where the title puts away the one who is not played
constexpr double AWAY_FOR = 120;                  // so long the title itself brings them back to where they were left
constexpr double WAITS = 10, AT_MOST = 60;        // for the switch to follow
constexpr double SETTLES = 1, NO_GROUND = 12;     // after it, until they may move
constexpr const char* WITHOUT = "after a switch the title chooses the place";

// What is done inside the title's own call: VISE runs its functions only on its own turn, so these are called directly.
enum Does { NOTE_PLACE, PUT, TURN, FREEZE, PED_OF, WHERE, NOTED, IS_FROZEN, DOES };
constexpr std::array<Address, DOES> FUNCTIONS{0x4BDAF40, 0x3C136D0, 0x3C13B80, 0x3C08A00, 0x4BCE040, 0x3C09D00, 0x4BCE0B0, 0x3C0DE10};

Native games = nullptr;
std::array<Native, DOES> titles{};
bool tried = false, taken = false;
std::uint32_t title_thread()
{
    std::uint32_t number = 0;
    reinterpret_cast<void(GAMES_OWN*)(std::uint32_t*)>(game + talk::THIS_THREAD)(&number);
    return number;
}
std::uint32_t (*thread_now)() = title_thread;

std::atomic<int> home{-1};                  // the picked one, by its place in wake::MIDDLES; -1: every answer is the title's
std::atomic<std::uint64_t> low{0}, high{0}; // the one of the two who is not played
std::atomic<const char*> not_home{nullptr}; // why the title's own place was left to them, until it is logged

std::recursive_mutex gate; // all below
double clock = 0;
std::uint32_t played = 0, other = 0;
std::uint32_t played_now = 0; // as the title said in this tick, also when it is nobody
std::array<double, 2> left{-1e9, -1e9}; // when Jason and Lucia were last played
struct Moved {
    std::uint32_t who = 0; // 0: nobody
    std::uint64_t person[2]{}, noted[2]{};
    std::size_t home = 0;
    double since = 0, began = 0;
    bool frozen = false, changed = false;
} moved;

double& left_of(std::uint32_t who) { return left[who == LUCIA]; }
const char* name_of(std::uint32_t who) { return who == LUCIA ? "Lucia" : who == JASON ? "Jason" : "nobody"; }

struct Cells {
    std::uint64_t xy, z;
};
Cells cells_of(const Place& p)
{
    Cells c{};
    std::memcpy(&c, &p, 12);
    return c;
}
std::uint64_t cell_of(float f)
{
    std::uint32_t bits;
    std::memcpy(&bits, &f, sizeof bits);
    return bits;
}
bool within(const Answer& at, const Place& p, float metres)
{
    float v[3];
    std::memcpy(v, at.data(), sizeof v);
    return std::hypot(std::hypot(v[0] - p.x, v[1] - p.y), v[2] - p.z) < metres;
}

Answer tell_title(Does what, std::initializer_list<std::uint64_t> cells)
{
    std::array<std::uint64_t, 8> args{};
    std::array<std::uint64_t, 4> result{};
    std::copy(cells.begin(), cells.end(), args.begin());
    Call call{args.data(), result.data(), static_cast<std::int32_t>(cells.size()), 0};
    titles[what](&call);
    return {result[0], result[1]};
}

// Inside the title's question. Whether they are at the home now.
bool bring(const std::uint64_t (&person)[2], std::size_t to)
{
    const Answer ped = tell_title(PED_OF, {person[0], person[1]});
    if (!ped[0] && !ped[1])
        return not_home = "there is nobody to move", false;
    const Place& place = PLACES[to];
    const Answer at = tell_title(WHERE, {ped[0], ped[1], 0});
    if (moved.who == other && !moved.changed && moved.home == to && within(at, place, 5))
        return true; // asked once more for the same switch
    if (clock - left_of(other) < AWAY_FOR)
        return not_home = "played less than two minutes ago", false;
    if (!within(at, PARKED, 50))
        return not_home = "they are somewhere in the world already", false;
    const Answer noted = tell_title(NOTED, {person[0], person[1]});
    const bool frozen = (tell_title(IS_FROZEN, {ped[0], ped[1]})[0] & 0xFF) != 0;
    const Cells c = cells_of(place);
    tell_title(NOTE_PLACE, {person[0], person[1], c.xy, c.z}); // the title may make them appear there anew
    tell_title(PUT, {ped[0], ped[1], c.xy, c.z, 0, 0, 0, 0});
    tell_title(TURN, {ped[0], ped[1], cell_of(place.heading)});
    tell_title(FREEZE, {ped[0], ped[1], 1}); // until there is a floor
    moved = {other, {person[0], person[1]}, {noted[0], noted[1]}, to, clock, clock, frozen, false};
    return true;
}

GAMES_OWN void held_by(Call* call)
{
    std::array<std::uint64_t, 4> args{};
    const bool whole = call && call->args && call->result && call->count >= static_cast<std::int32_t>(args.size());
    if (whole)
        std::copy_n(call->args, args.size(), args.begin()); // now: the answer may be put in their place
    games(call);
    const int to = home;
    if (to < 0)
        return;
    if (!whole || (!args[0] && !args[1]) || args[0] != low || args[1] != high)
        return;
    const texts::Calls c = texts::calls();
    if (c.script != texts::CHOOSES || c.count < 2 || c.places[0] != ASKS)
        return;
    const bool held = (call->result[0] & 0xFF) != 0;
    const std::lock_guard hold(gate);
    if (c.places[1] != WAY || !args[2] || !args[3])
        return;
    if (held) {
        not_home = "somebody else has them";
        return;
    }
    if (!bring({args[0], args[1]}, static_cast<std::size_t>(to)))
        return;
    *reinterpret_cast<std::uint32_t*>(args[2]) = thread_now();
    *reinterpret_cast<std::uint8_t*>(args[3]) = head_out::HOME_HOLDS;
    call->result[0] = 1;
}

// Every function has to begin as a native of the title does; some keep one register more.
bool as_expected()
{
    constexpr std::array<std::uint8_t, 7> CHECK{0x83, 0x79, 0x10, 0x00, 0x48, 0x89, 0xCE};
    for (const Address place : FUNCTIONS) {
        std::array<std::uint8_t, 14> b{};
        if (!read(game + place, b.data(), b.size()) || b[0] != 0x56 || b[1] != 0x57)
            return false;
        const std::size_t at = b[2] == 0x53 ? 3 : 2;
        if (b[at] != 0x48 || b[at + 1] != 0x83 || b[at + 2] != 0xEC || !std::equal(CHECK.begin(), CHECK.end(), b.begin() + at + 4))
            return false;
    }
    return true;
}

// Not before a home is picked, when every other mod has started: only one may have this call.
void take()
{
    if (std::exchange(tried, true) || !game)
        return;
    if (!texts::can_tell() || !as_expected())
        return say(std::string("the start after a switch: not as expected, ") + WITHOUT);
    for (std::size_t i = 0; i < DOES; ++i)
        titles[i] = reinterpret_cast<Native>(game + FUNCTIONS[i]);
    taken = take_call("the start after a switch", HELD_BY, STARTS, reinterpret_cast<void*>(held_by), reinterpret_cast<void**>(&games), WITHOUT);
}

// {"starts":"motel"}: the picked home while it is open, the story is over and no mission runs; else "". Said by the
// script once a second.
void hear(std::string_view words)
{
    int picked = -1;
    for (std::size_t i = 0; !other_library && i < wake::MIDDLES.size(); ++i)
        if (words.find(std::string("\"starts\":\"") + wake::MIDDLES[i].key + "\"") != std::string_view::npos)
            picked = static_cast<int>(i);
    if (picked >= 0)
        take();
    home = taken ? picked : -1;
}

void let_go(const Answer& ped, bool frozen, const std::string& why)
{
    if (ped[0] || ped[1])
        ask(SET_FROZEN, {ped[0], ped[1], frozen});
    say(std::string("the start after a switch: ") + name_of(moved.who) + why);
    moved = {};
}

// Who was brought home stands frozen until the player is them and there is a floor. If no switch follows, all is as before.
void look_after()
{
    const Place& place = PLACES[moved.home];
    const Cells c = cells_of(place);
    const Answer ped = ask_both(PERSONS_PED, {moved.person[0], moved.person[1]});
    const bool there = (ped[0] || ped[1]) && within(ask_both(bed::COORDS, {ped[0], ped[1], 0}), place, 5);
    if (!moved.changed && played == moved.who)
        moved.changed = true, moved.since = clock;
    const double waited = clock - moved.since;
    if (moved.changed) {
        if (!there)
            return let_go(ped, false, ": the title has another place for them");
        ask(ASK_FOR_GROUND, {c.xy, c.z});
        const bool ground = yes(GROUND_IS_THERE, {ped[0], ped[1]});
        if ((waited >= SETTLES && ground) || waited >= NO_GROUND)
            return let_go(ped, false, std::string(" is at home, ") + wake::MIDDLES[moved.home].key + (ground ? "" : ", no floor seen"));
        ask(SET_FROZEN, {ped[0], ped[1], 1});
        return;
    }
    std::uint32_t thread = 0, how = 0;
    const bool under_way = yes(SWITCHING, {}) || yes(HOLDER, {moved.person[0], moved.person[1], reinterpret_cast<std::uint64_t>(&thread), reinterpret_cast<std::uint64_t>(&how)});
    if (under_way && clock - moved.began < AT_MOST) {
        moved.since = clock;
        if (there)
            ask(SET_FROZEN, {ped[0], ped[1], 1});
        return;
    }
    if (under_way)
        return let_go(ped, false, " belongs to somebody else now");
    if (waited < WAITS)
        return;
    if (there) {
        const Cells away = cells_of(PARKED);
        ask(SET_PLACE, {ped[0], ped[1], away.xy, away.z, 0, 0, 0, 0});
        ask(SET_NOTED, {moved.person[0], moved.person[1], moved.noted[0], moved.noted[1]});
    }
    let_go(ped, moved.frozen, " is away again, no switch followed");
}

// On the script thread, every frame.
void frame(double seconds, bool heeded)
{
    if (!heeded)
        home = -1;
    if (!taken)
        return;
    const auto now = static_cast<std::uint32_t>(ask(PLAYED, {0}));
    played_now = now;
    const std::lock_guard hold(gate);
    clock += seconds;
    if (now && now != played) {
        if (played)
            left_of(played) = clock;
        played = now, other = now == LUCIA ? JASON : now == JASON ? LUCIA : 0;
    }
    const Answer person = other ? ask_both(PERSON, {other}) : Answer{};
    low = person[0], high = person[1];
    if (const char* const why = not_home.exchange(nullptr))
        say(std::string("the start after a switch: ") + name_of(other) + " starts where the title has them, " + why);
    if (moved.who)
        look_after();
}

} // namespace start

// ---- where a loaded game starts: saved in a home that is not theirs any more, it starts in the picked one

namespace start_place {

// A savegame's block "the player" has the place they were saved at. This is the title's own step after reading it: it
// puts the player there, loads the world there, and gives the character a copy of the place. Everything later goes by
// that: the homes' spawn points the title's script looks through are those of the loaded world, and the place it can
// ask for is the copy. So for a save made at a home that is closed since, the block has the picked home's place while
// this step runs, and the title does the rest its own way. That is before any script runs, so the script's note is
// read here, from the savegame: VISE has it as soon as the title has read the file.
// Load Where Saved (utachiwana) decides the place itself; while it has CALL nothing is answered here.
// Given back: the block has its own place again as soon as the step is over, so nothing of ours is left in it. For the
// next savegame the title fills it anew from where the player then stands (0x2882100), and drops the copy.
//
// The title's script has a record of its own in the savegame: place, character, clock and date. It is handed over a
// little later (HAND_OVER), and by its place the script looks for the opening scene of a home within 440 m, whose
// chapter is on, and takes the player there; a record older than three weeks counts as the first home's instead. So in
// the load that was answered this record has the picked home's place too, and no older date than AGED. What is changed
// is a copy for the script; what was read from the savegame stays, and for the next one the script takes the place,
// clock and date anew from the player. Every other record is handed over as it is.
constexpr Address AFTER_LOAD = 0x28822C0, CALL = 0x4461C00, HAND_OVER = 0x29DD7A0, CLOCK = 0x21469D0;
constexpr std::uint8_t STARTS_OVER[]{0x56, 0x57, 0x48, 0x83, 0xEC, 0x78, 0x4C, 0x8B, 0x02, 0x48, 0x8B, 0x11, 0x48, 0x8D, 0x7C, 0x24, 0x68};
constexpr std::uint8_t CLOCK_BEGINS[]{0x56, 0x48, 0x83, 0xEC, 0x30, 0x48, 0x8D, 0x74, 0x24, 0x28, 0x31, 0xD2, 0x48, 0x89, 0xF1}; // the date the script asks for, in seconds
constexpr std::uint32_t AGED = 20 * 86400; // the script's own limit is 21 days
constexpr std::size_t KIND_SIZE = 0x70;    // where the title keeps how long a record of a kind is
struct Record {
    float at[4];
    std::uint32_t who, others[3];
    std::uint64_t clock;
    std::uint32_t date, flag;
};
static_assert(sizeof(Record) == 0x30);
constexpr std::uint8_t STARTS[]{0x56, 0x57, 0x53, 0x48, 0x83, 0xEC, 0x60, 0x8A, 0x99, 0xA8, 0x00, 0x00, 0x00};
constexpr std::uint8_t BODY[]{0x56, 0x57, 0x53, 0x48, 0x83, 0xEC, 0x60, 0x8A, 0x99, 0xA8, 0x00, 0x00, 0x00, 0x48, 0x89, 0xCE, 0x84, 0xDB, 0x75, 0x30, 0x48, 0x8B, 0x05, 0x5D, 0x4B, 0x2D, 0x08,
    0x48, 0x85, 0xC0, 0x74, 0x24};
constexpr std::size_t PLACE = 0x10, HAS_PLACE = 0xA8; // in the block; the second is 1 if the player is to be put there
constexpr std::uint8_t CALL_BEGINS[]{0x56, 0x57, 0x53, 0x48, 0x83, 0xEC, 0x30, 0x83, 0x79, 0x10, 0x00, 0x48, 0x89, 0xCE};
constexpr const char* NOTE = "Epilogue VI"; // the script's name for it, SAVE_NAME
constexpr bool TELL_ALL = false;            // the test build says what was decided at every load

enum Rule { ANSWERED, OTHER_MOD, SWITCHED_OFF, NOT_ASKED, NO_NOTE, RUNNING, UNKNOWN_NOTE, EPILOGUE_OFF, UNDER_WAY, NO_HOME, AT_HOME, ELSEWHERE, RULES };
constexpr std::array<const char*, RULES> WORDS{"saved at a home that is closed now", "another mod decides where a loaded game starts", "the epilogue is switched off",
    "the note was not asked for in time", "no note in this savegame", "not a load, the game is running", "a note this library does not know", "the epilogue does not run in this savegame",
    "on the way back or on", "no home picked, or it is closed", "saved at the picked home", "not saved at a closed home"};

// VISE's table for a mod's own notes in a savegame: only what is needed of it, the rest keeps its place.
struct Table {
    std::uint32_t size, version, available, reserved;
    void* ctx;
    void* others[49];
    vise_status_t(VISE_CALL* save_data_get)(void*, const char*, std::uint64_t*, char*, std::uint32_t, std::uint32_t*, std::int32_t*);
};
using GetTable = int(VISE_CALL*)(void*, std::uint32_t);
constexpr std::uint32_t TABLE_VERSION = 1; // VISE_GAMEUI_API_VERSION; within it VISE only adds at the end
static_assert(offsetof(Table, save_data_get) == 416);
constexpr const char* WITHOUT = "a loaded game starts where the title says";

GetTable find_table()
{
    const void* const inside = reinterpret_cast<const void*>(host->log);
#ifdef _WIN32
    HMODULE vise = nullptr;
    if (!GetModuleHandleExA(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT, static_cast<const char*>(inside), &vise))
        return nullptr;
    return reinterpret_cast<GetTable>(reinterpret_cast<void*>(GetProcAddress(vise, "vise_core_get_gameui_api")));
#else
    Dl_info info{};
    if (!dladdr(inside, &info) || !info.dli_fname)
        return nullptr;
    void* const vise = dlopen(info.dli_fname, RTLD_NOW | RTLD_NOLOAD);
    if (!vise)
        return nullptr;
    void* const found = dlsym(vise, "vise_core_get_gameui_api");
    dlclose(vise); // it stays: this library came through it
    return reinterpret_cast<GetTable>(found);
#endif
}

void (GAMES_OWN* games)(void*) = nullptr;
GetTable (*find)() = find_table;
bool taken = false;
std::atomic<bool> asked{false}; // VISE knows the note's name, so it has the note as soon as the title has read a savegame
std::mutex asking; // the two below
Table table{};
constexpr int QUICK = 400; // this often one after the other, then once a second
int tries = 0;
bool no_table = false;
Clock::time_point again{};

// Only the test build says these.
void tell(const std::string& what)
{
    if (TELL_ALL)
        say("start place: " + what);
}

// Until VISE has been asked once. Before the first savegame, or VISE would read the note only when the script asks.
bool want_note()
{
    if (asked || !taken)
        return true;
    const std::lock_guard hold(asking);
    if (asked || no_table)
        return true;
    if (tries >= QUICK) {
        if (Clock::now() < again)
            return false;
        again = Clock::now() + std::chrono::seconds(1);
    }
    const GetTable get = find();
    if (!get) {
        no_table = true;
        tell("the note can't be asked for: this VISE has no such table");
        return true;
    }
    if (++tries == QUICK)
        tell("the note was asked for 400 times in vain, from now on once a second");
    if (!table.save_data_get) {
        Table now{};
        if (!get(&now, sizeof now)) // not there yet
            return false;
        if (now.version != TABLE_VERSION || now.size < sizeof now || !now.ctx || !now.save_data_get) {
            no_table = true;
            say("start place: VISE's table for notes is not the one this was made for (version " + std::to_string(now.version) + ", " + std::to_string(now.size) + " bytes), " + WITHOUT);
            return true;
        }
        table = now;
    }
    std::uint64_t load = 0;
    std::uint32_t length = 0;
    std::int32_t there = 0;
    const auto s = table.save_data_get(table.ctx, NOTE, &load, nullptr, 0, &length, &there);
    asked = s == VISE_OK || s == VISE_ERR_OUT_OF_MEMORY; // the second: it is there already, and longer than nothing
    if (asked)
        tell("VISE knows the note's name, asked " + std::to_string(tries) + " times; load " + std::to_string(load));
    return asked;
}

// The number of this load, by VISE's count: it goes up as the title reads a savegame, before the title has any of it. 0: not known.
std::uint64_t load_now()
{
    std::uint64_t load = 0;
    std::uint32_t length = 0;
    std::int32_t there = 0;
    if (!asked)
        return 0;
    const auto s = table.save_data_get(table.ctx, NOTE, &load, nullptr, 0, &length, &there);
    return s == VISE_OK || s == VISE_ERR_OUT_OF_MEMORY ? load : 0;
}

std::string_view entry(std::string_view note, std::string_view name)
{
    for (std::size_t at = 0; at < note.size();) {
        const auto end = std::min(note.find(';', at), note.size());
        const auto one = note.substr(at, end - at);
        if (one.size() > name.size() && one[name.size()] == '=' && one.substr(0, name.size()) == name)
            return one.substr(name.size() + 1);
        at = end + 1;
    }
    return {};
}

// story: the homes that are open in the savegame itself; empty: not known. home: the picked one, if the answer is ANSWERED.
Rule decide(std::string_view note, std::optional<unsigned> story, float x, float y, std::size_t& home)
{
    if (note.substr(0, 3) != "v1;")
        return UNKNOWN_NOTE;
    if (entry(note, "on") != "1")
        return EPILOGUE_OFF;
    if (const auto back = entry(note, "back"); back == "going" || back == "coming")
        return UNDER_WAY;
    unsigned shut = 0, open = 0;
    home = wake::MIDDLES.size();
    for (std::size_t i = 0; i < wake::MIDDLES.size(); ++i) {
        const std::string key = wake::MIDDLES[i].key;
        if (entry(note, "home") == key)
            home = i;
        shut |= unsigned{entry(note, "shut." + key) == "1"} << i, open |= unsigned{entry(note, "open." + key) == "1"} << i;
    }
    if (home == wake::MIDDLES.size() || (shut >> home & 1))
        return NO_HOME;
    // The note names only what was changed. A home it does not name is as the story has it: closed, if the savegame says so.
    // That list is believed if it has open what the note says was open and is shut now.
    if (shut && story && (*story & shut) == shut)
        shut |= ~(*story | open) & ((1u << wake::MIDDLES.size()) - 1);
    const auto at = [&](std::size_t i) { return std::hypot(x - wake::MIDDLES[i].x, y - wake::MIDDLES[i].y) < 100; };
    if (at(home))
        return AT_HOME;
    for (std::size_t i = 0; i < wake::MIDDLES.size(); ++i)
        if ((shut >> i & 1) && at(i))
            return ANSWERED;
    return ELSEWHERE;
}

std::mutex lock; // what is told in the next frame: the last answers
struct Told {
    Rule rule = RULES;
    float x = 0, y = 0, z = 0;
    std::size_t home = 0;
    bool list = false; // the savegame's own list of homes was known
};
std::array<Told, 8> last;
std::size_t told = 0;
std::uint64_t decided_load = 0;

// The place that was answered in this load, until the script has its record.
std::atomic<bool> waits{false};
float waits_for[2];
// The record comes under two seconds after the place, still behind the loading picture. One that comes this many seconds after the
// picture has gone is not this load's.
constexpr double RECORD_TIME = 10;
constexpr std::uint64_t LOADING_PICTURE = 0x6F9A64F38E2B40A7;
std::size_t waits_home = 0;
std::atomic<int> handed{0}; // for the test build: 1 the record was changed, 2 its date too

void (GAMES_OWN* games_over)(void**, void**) = nullptr;
GAMES_OWN void hand_over(void** taker, void** value)
{
    std::uint16_t size = 0;
    if (!waits || !taker || !taker[0] || !value || !value[0])
        return games_over(taker, value);
    std::memcpy(&size, static_cast<const std::uint8_t*>(taker[0]) + KIND_SIZE, sizeof size);
    if (size != sizeof(Record))
        return games_over(taker, value);
    Record one;
    std::memcpy(&one, value[0], sizeof one);
    // Known by its length, the character, and the place, which is the block's to about half a metre.
    if ((one.who != 0x072B3FF4 && one.who != 0xD058819F) || !(std::hypot(one.at[0] - waits_for[0], one.at[1] - waits_for[1]) < 5))
        return games_over(taker, value);
    waits = false;
    const auto& place = start::PLACES[waits_home];
    one.at[0] = place.x, one.at[1] = place.y, one.at[2] = place.z;
    int did = 1;
    std::uint8_t begins[sizeof CLOCK_BEGINS];
    if (read(game + CLOCK, begins, sizeof begins) && std::memcmp(begins, CLOCK_BEGINS, sizeof begins) == 0)
        if (const std::uint32_t now = reinterpret_cast<std::uint32_t(GAMES_OWN*)()>(game + CLOCK)(); now - one.date > AGED)
            one.date = now, did = 2;
    void* ours[2]{&one, value[1]};
    games_over(taker, ours);
    handed = did;
}

// In the title's own step: nothing here asks the title or logs, and the locks are held only for a moment.
GAMES_OWN void after_load(void* block)
{
    auto* const at = static_cast<std::uint8_t*>(block);
    waits = false;
    if (!at || at[HAS_PLACE] != 1) // the player stays where they are
        return games(block);
    float saved[3];
    std::memcpy(saved, at + PLACE, sizeof saved);
    Told one{RULES, saved[0], saved[1], saved[2], 0, false};
    std::uint8_t begins[sizeof CALL_BEGINS];
    char note[4096];
    std::uint64_t load = 0;
    std::uint32_t length = 0;
    std::int32_t there = 0;
    if (!read(game + CALL, begins, sizeof begins) || std::memcmp(begins, CALL_BEGINS, sizeof begins) != 0)
        one.rule = OTHER_MOD; // looked at each time: it may start after this library
    else if (saves::start_place_off)
        one.rule = SWITCHED_OFF;
    else if (!asked)
        one.rule = NOT_ASKED;
    else if (table.save_data_get(table.ctx, NOTE, &load, note, sizeof note, &length, &there) != VISE_OK || there != 1 || load == 0 || length > sizeof note)
        one.rule = NO_NOTE;
    else if (load == decided_load && saves::playing)
        one.rule = RUNNING; // the title takes this step for more than savegames: while it plays, the place is its own
    else {
        decided_load = load, saves::playing = false; // taken twice in one load, it is answered twice
        const unsigned list = saves::story;
        one.list = (list & saves::KNOWN) && saves::story_load == load; // one that was read for another savegame says nothing here
        one.rule = decide({note, length}, one.list ? std::optional<unsigned>(list & ~saves::KNOWN) : std::nullopt, saved[0], saved[1], one.home);
    }
    if (one.rule == ANSWERED) {
        const float picked[3]{start::PLACES[one.home].x, start::PLACES[one.home].y, start::PLACES[one.home].z};
        std::memcpy(at + PLACE, picked, sizeof picked);
        games(block);
        std::memcpy(at + PLACE, saved, sizeof saved);
        waits_for[0] = saved[0], waits_for[1] = saved[1], waits_home = one.home, waits = true;
    } else {
        games(block);
    }
    const std::lock_guard hold(lock);
    if (told < last.size())
        last[told++] = one;
}

void start()
{
    std::uint8_t is[sizeof BODY];
    if (!read(game + AFTER_LOAD, is, sizeof is))
        return tell("not placed: the title's function can't be read");
    if (const auto differ = std::mismatch(std::begin(is), std::end(is), std::begin(BODY)).first; differ != std::end(is))
        return say("start place: another mod seems to have changed this function already (at byte " + std::to_string(differ - is) + "), " + WITHOUT);
    // Only both together: with the first alone the script would take the player back to the old home.
    if (!take_call("start place, the script's record", HAND_OVER, STARTS_OVER, reinterpret_cast<void*>(hand_over), reinterpret_cast<void**>(&games_over), WITHOUT))
        return tell("not placed: VISE has no hooks, or refused the script's record");
    taken = take_call("start place", AFTER_LOAD, STARTS, reinterpret_cast<void*>(after_load), reinterpret_cast<void**>(&games), WITHOUT);
    if (!taken)
        return tell("not placed: VISE has no hooks, or refused this one");
    if (!want_note())
        tell("VISE has no table for notes yet, it is asked again");
}

void frame(double seconds)
{
    static bool told_other = false;
    static double seen = 0;
    seen = !waits || yes(LOADING_PICTURE, {}) ? 0 : seen + seconds;
    if (seen > RECORD_TIME)
        waits = false;
    if (const int did = handed.exchange(0))
        tell(std::string("the script's record has the picked home's place") + (did == 2 ? ", and today's date" : ""));
    std::array<Told, 8> all;
    std::size_t many = 0;
    {
        const std::lock_guard hold(lock);
        all = last, many = std::exchange(told, 0);
    }
    for (std::size_t i = 0; i < many; ++i) {
        const Told& one = all[i];
        if (one.rule != ANSWERED && !TELL_ALL && (one.rule != OTHER_MOD || told_other))
            continue;
        told_other = told_other || one.rule == OTHER_MOD;
        char saved[96];
        std::snprintf(saved, sizeof saved, "start place: saved at %.1f %.1f %.1f: ", one.x, one.y, one.z);
        say(saved + std::string(WORDS[one.rule]) + (one.rule == ANSWERED ? std::string("; it starts at ") + wake::MIDDLES[one.home].key : "; the title's own place")
            + (TELL_ALL ? one.list ? ", list of homes known" : ", list of homes not read yet" : ""));
    }
}

} // namespace start_place

// ---- "True Canon Endings". SPOILERS from here to the end of namespace canon

namespace canon {

// One of the two is not to be had in free play. If they are still here when it begins, the script sends them off (Fate.apart, five times at most),
// to where the title keeps whoever is not played: a companion is asked for at 1, and the title splits the two up itself; anybody else at 9. Both are
// stronger than STORY, so the claims below let them through. Here only what would bring them back is answered.
// The six: whether a goal of the phone's list is on, whether a call or text has to wait, two that ask for a character, how long the character
// wheel was held, and the start of a phone call. How an entry of the wheel can be shut was learnt from The World Is Yours, the claims from Kerosene.
// Each needs a call of the title's of its own; one that cannot be had is left as it is.
// The first and the fifth only cover the second before the script has noticed. They stay unless we become aware of issues with other mods.
constexpr Address GOAL = 0x3C0D770;   // _IS_CONTEXT_GOAL_ACTIVE: the wheel greys a face while one goal is on
constexpr Address IN_VIEW = 0x4BD2310; // _IS_SUSPECT_VISIBLE: asked before any call or text goes out, "yes" lets it wait
constexpr Address MAY_HAVE = 0x4BC7490, TAKES = 0x4BDC750; // _CAN_ and _TRY_TO_CLAIM_PERSCHAR_OWNERSHIP
constexpr std::uint8_t STARTS_GOAL[]{0x56, 0x57, 0x48, 0x83, 0xEC, 0x28, 0x83, 0x79, 0x10, 0x00, 0x48, 0x89, 0xCE};
constexpr std::uint8_t STARTS_VIEW[]{0x56, 0x48, 0x83, 0xEC, 0x30, 0x83, 0x79, 0x10, 0x00, 0x48, 0x89, 0xCE};
constexpr std::uint8_t STARTS_CLAIM[]{0x56, 0x57, 0x48, 0x83, 0xEC, 0x38, 0x83, 0x79, 0x10, 0x00, 0x48, 0x89, 0xCE};
constexpr std::uint32_t GREYS = 0x325D0E9B;                       // the goal
constexpr Address FACE = 0x2D8E64, GOES_OUT = 0x4D6426;           // where each is asked, in texts::CHOOSES and texts::DELIVERS
constexpr Address TIMER = 0x3E857D0;                              // _GET_GAME_TIMER_NON_SCALED_CLIPPED
constexpr std::uint8_t STARTS_TIMER[]{0x56, 0x48, 0x83, 0xEC, 0x20, 0x83, 0x79, 0x10, 0x00, 0x48, 0x89, 0xCE};
constexpr Address LET_GO = 0x37B1D1;                              // in CHOOSES: how long the wheel was held. Over 10 seconds the title drops the switch itself
constexpr std::uint64_t HELD_LONG = 20000;                        // milliseconds
constexpr Address BY_NUMBER = 0x4BF3300;                          // _CREATE_NEW_SCRIPTED_CONVERSATION_WITH_HASH
constexpr std::uint32_t PHONE = 0x17CA1D94;
constexpr Address RINGS = 0x83D2A;                                // in PHONE: a call starts; "no" and the title ends the call
constexpr Address VISITS = 0x10F483;                              // in CHOOSES: a call's person is put into the world, asked for with 3
constexpr std::uint8_t STORY = 0xA;                               // whoever asks more strongly (a lower number) is the story: let through
constexpr std::size_t KIND = 0x0C, NUMBER = 0x18, FROM = 0x24, SENDER = 0x14; // of what waits to go out; of a text's data

Native games_goal = nullptr, games_view = nullptr, games_may = nullptr, games_takes = nullptr, games_timer = nullptr, games_by_number = nullptr;
bool tried = false;
std::atomic<std::int64_t> wheel_seen{-1000000}; // when the open wheel last asked, in milliseconds
std::uint32_t left = 0;                         // who is left, as the script says; 0: both
std::atomic<std::uint32_t> gone{0};             // the other one, while it counts; 0: every answer is the title's
std::atomic<std::uint64_t> low{0}, high{0};     // the person
enum Did : unsigned { GREYED = 1, WAITS = 2, KEPT = 4, STAYED = 8, RANG = 16 };
std::int64_t now_ms() { return std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::steady_clock::now().time_since_epoch()).count(); }
std::atomic<unsigned> did{0};

// A text's data by its number, from the title: through texts, if that has the call already.
bool data_of(std::uint32_t text, std::uint32_t (&data)[6])
{
    Native ask_title = texts::games_data;
    if (!ask_title) {
        std::uint8_t b[sizeof texts::STARTS]{};
        if (!game || !read(game + texts::MESSAGE_DATA, b, sizeof b) || std::memcmp(b, texts::STARTS, sizeof b) != 0)
            return false;
        ask_title = reinterpret_cast<Native>(game + texts::MESSAGE_DATA);
    }
    bool found = false;
    std::uint64_t args[2]{text, reinterpret_cast<std::uint64_t>(&found)}, record = 0;
    Call call{args, &record, 2, 0};
    ask_title(&call);
    return found && read(record, data, sizeof data);
}

struct Waiting {
    std::uint32_t kind = 0, number = 0, from = 0, sender = 0; // kind 0: a call, 1: a text
};
std::optional<Waiting> waiting(const texts::Calls& c)
{
    Address entry = 0;
    std::uint8_t bytes[FROM + 4]{};
    if (!c.values || !read(c.values + 8, &entry, sizeof entry) || !read(entry, bytes, sizeof bytes)) // the second it was given
        return {};
    Waiting w;
    std::memcpy(&w.kind, bytes + KIND, 4), std::memcpy(&w.number, bytes + NUMBER, 4), std::memcpy(&w.from, bytes + FROM, 4);
    if (std::uint32_t data[6]{}; w.kind == 1 && data_of(w.number, data))
        w.sender = data[SENDER / 4];
    return w;
}

GAMES_OWN void goal(Call* call)
{
    const bool ours = gone != 0 && call && call->args && call->result && call->count == 1 && static_cast<std::uint32_t>(call->args[0]) == GREYS;
    games_goal(call);
    if (!ours)
        return;
    const texts::Calls c = texts::calls();
    if (c.script != texts::CHOOSES || c.count == 0 || c.places[0] != FACE)
        return;
    wheel_seen = now_ms();
    if ((call->result[0] & 0xFF) != 0)
        return;
    call->result[0] = 1;
    did |= GREYED;
}

// Letting go of the wheel on the one who is gone: the title takes it for a wheel held too long, and nothing begins.
// Asked for very often, so it only looks closer while a wheel was open just now.
GAMES_OWN void timer(Call* call)
{
    games_timer(call);
    if (!gone || !call || !call->result || now_ms() - wheel_seen > 15000)
        return;
    const texts::Calls c = texts::calls();
    if (c.script != texts::CHOOSES || c.count == 0 || c.places[0] != LET_GO)
        return;
    call->result[0] = static_cast<std::uint32_t>(call->result[0] + HELD_LONG);
    did |= STAYED;
}

// The phone starts a call; the record it was given names the person. Theirs is not answered.
GAMES_OWN void by_number(Call* call)
{
    const std::uint32_t who = gone;
    if (who && call && call->result) {
        const texts::Calls c = texts::calls();
        Address record = 0;
        std::uint32_t cells[11]{};
        if (c.script == PHONE && c.count != 0 && c.places[0] == RINGS && c.values && read(c.values + 8, &record, sizeof record) &&
            read(record, cells, sizeof cells) && cells[10] == who) {
            call->result[0] = 0;
            did |= RANG;
            return;
        }
    }
    games_by_number(call);
}

GAMES_OWN void in_view(Call* call)
{
    games_view(call);
    const std::uint32_t who = gone;
    if (!who)
        return;
    if (!call || !call->result || call->count != 2 || (call->result[0] & 0xFF) != 0)
        return;
    const texts::Calls c = texts::calls();
    if (c.script != texts::DELIVERS || c.count == 0 || c.places[0] != GOES_OUT)
        return;
    const auto w = waiting(c);
    const bool theirs = w && (w->from == who || w->sender == who);
    if (!theirs)
        return;
    call->result[0] = 1;
    did |= WAITS;
}

// The person takes two cells, how strongly comes last: at 2 when it is only asked, at 3 after the script's number.
template <std::size_t HOW>
GAMES_OWN void claim(Call* call)
{
    const Native games = HOW == 2 ? games_may : games_takes;
    if (!gone || !call || !call->args || !call->result || call->count != static_cast<std::int32_t>(HOW + 1) || (!low && !high) ||
        call->args[0] != low || call->args[1] != high)
        return games(call);
    const auto how = static_cast<std::uint8_t>(call->args[HOW]);
    bool visits = false;
    if (HOW == 3 && how < STORY) {
        const texts::Calls c = texts::calls();
        visits = c.script == texts::CHOOSES && c.count != 0 && c.places[0] == VISITS;
    }
    if (how < STORY && !visits)
        return games(call);
    call->result[0] = 0;
    did |= KEPT;
}

// Not before it is switched on, when every other mod has started: only one may have each call.
void take()
{
    if (std::exchange(tried, true) || !game)
        return;
    if (!texts::can_tell())
        return say("endings option: the title's scripts can't be told apart, the script does it alone");
    take_call("endings option 1", GOAL, STARTS_GOAL, reinterpret_cast<void*>(goal), reinterpret_cast<void**>(&games_goal));
    take_call("endings option 2", IN_VIEW, STARTS_VIEW, reinterpret_cast<void*>(in_view), reinterpret_cast<void**>(&games_view), "that part is left out");
    take_call("endings option 3", MAY_HAVE, STARTS_CLAIM, reinterpret_cast<void*>(claim<2>), reinterpret_cast<void**>(&games_may), "that part is left out");
    take_call("endings option 4", TAKES, STARTS_CLAIM, reinterpret_cast<void*>(claim<3>), reinterpret_cast<void**>(&games_takes), "that part is left out");
    take_call("endings option 5", TIMER, STARTS_TIMER, reinterpret_cast<void*>(timer), reinterpret_cast<void**>(&games_timer), "the script sees to the wheel");
    take_call("endings option 6", BY_NUMBER, STARTS_GOAL, reinterpret_cast<void*>(by_number), reinterpret_cast<void**>(&games_by_number), "that part is left out");
}

// {"canon":"lucia"}: who is left, while the player is them, in free play and no switch is under way. Else it isn't there.
void hear(std::string_view words)
{
    left = other_library                                               ? 0
        : words.find("\"canon\":\"lucia\"") != std::string_view::npos ? start::LUCIA
        : words.find("\"canon\":\"jason\"") != std::string_view::npos ? start::JASON
                                                                       : 0;
    if (left)
        take();
    else
        gone = 0;
}

// On the script thread, every frame. The script speaks once a second; a switch and who is played are looked at here.
void frame(bool heeded)
{
    if (!heeded)
        left = 0;
    if (!left || !tried) {
        gone = 0;
        return;
    }
    const bool asked = start::taken; // start::frame has asked who is played, and for the other person, in this same tick
    if (yes(start::SWITCHING, {}) || (asked ? start::played_now : static_cast<std::uint32_t>(ask(start::PLAYED, {0}))) != left)
        gone = 0;
    else {
        const std::uint32_t other = left == start::LUCIA ? start::JASON : start::LUCIA;
        const Answer person = asked ? Answer{start::low, start::high} : ask_both(PERSON, {other});
        low = person[0], high = person[1];
        gone = other;
    }
    static unsigned said = 0;
    if (const unsigned now = did & ~said) {
        said |= now;
        if (now & GREYED)
            say("endings option: part 1 is at work");
        if (now & WAITS)
            say("endings option: part 2 is at work");
        if (now & KEPT)
            say("endings option: parts 3 and 4 are at work");
        if (now & STAYED)
            say("endings option: part 5 is at work");
        if (now & RANG)
            say("endings option: part 6 is at work");
    }
}

} // namespace canon

// ---- the look of a thing: what the house gave this one, such as the red cover of the bed at Key Lento. A second one
// of the same model comes without it.

namespace look {

using Bytes = std::uint8_t*;
struct Place {
    Address at;
    std::array<std::uint8_t, 12> starts;
};
constexpr Place THING{0x350170, {0x56, 0x48, 0x83, 0xEC, 0x20, 0xE8, 0x56, 0x71, 0x0E, 0x00, 0x48, 0x85}};
constexpr Place BLANK{0x376B2E0, {0x56, 0x48, 0x83, 0xEC, 0x20, 0x48, 0x8B, 0x49, 0x08, 0x49, 0xB8, 0x00}};
constexpr Place LOADED{0xBAD30, {0x56, 0x57, 0x53, 0x48, 0x81, 0xEC, 0xD0, 0x00, 0x00, 0x00, 0x48, 0x89}};
constexpr Place ADD{0x5290D80, {0x56, 0x57, 0x53, 0x48, 0x83, 0xEC, 0x20, 0x48, 0x89, 0xCE, 0x48, 0x8B}};
constexpr Place UNDRAW{0x501D330, {0x56, 0x53, 0x48, 0x83, 0xEC, 0x28, 0x89, 0xD3, 0x48, 0x89, 0xCE, 0xE8}};
constexpr Place DRAW{0xF5EEC0, {0x41, 0x57, 0x41, 0x56, 0x56, 0x57, 0x55, 0x53, 0x48, 0x83, 0xEC, 0x58}};
constexpr Address KIND = 0x6504E80, STORE = 0x8FE0FC0; // what a look begins with; where blank ones come from
// Inside a thing: the list of what it was given, and how it is drawn. A look is known by its middle.
constexpr std::size_t GIVEN = 0x10, DRAWN = 0x28, MIDDLE = 0x60, HEAD = 8, IS_LOADED = 8;

template <typename Result, typename... Args>
Result ask(const Place& place, Args... args)
{
    return reinterpret_cast<Result(GAMES_OWN*)(Args...)>(game + place.at)(args...);
}

bool as_expected()
{
    if (!game)
        return false;
    for (const Place* p : {&THING, &BLANK, &LOADED, &ADD, &UNDRAW, &DRAW})
        if (std::memcmp(reinterpret_cast<const void*>(game + p->at), p->starts.data(), p->starts.size()) != 0)
            return false;
    return true;
}

Bytes of(Bytes thing)
{
    for (auto* node = *reinterpret_cast<Bytes**>(thing + GIVEN); node; node = reinterpret_cast<Bytes*>(node[1]))
        if (*reinterpret_cast<const Address*>(node[0]) == game + KIND)
            return node[0];
    return nullptr;
}

std::optional<std::array<std::uint64_t, 2>> named(std::string_view words, std::string_view name)
{
    const auto at = words.find(name);
    if (at == std::string_view::npos || words.size() < at + name.size() + 32)
        return {};
    const char* const p = words.data() + at + name.size();
    std::array<std::uint64_t, 2> id{};
    if (std::from_chars(p, p + 16, id[0], 16).ptr != p + 16 || std::from_chars(p + 16, p + 32, id[1], 16).ptr != p + 32)
        return {};
    return id;
}

// {"from":"32 hex digits","to":"32 hex digits"}: the second is to look like the first.
void VISE_CALL on_look(void*, vise_str_view_t, vise_str_view_t payload)
{
    const std::string_view words(payload.data ? payload.data : "", payload.len);
    static const bool can = as_expected();
    const auto from = named(words, "\"from\":\""), to = named(words, "\"to\":\"");
    if (other_library || !can || !from || !to)
        return;
    const Bytes model = ask<Bytes>(THING, from->data()), thing = ask<Bytes>(THING, to->data());
    const Bytes theirs = model ? of(model) : nullptr;
    if (!theirs || !thing || of(thing))
        return;
    const std::array<Address, 2> store{0, *reinterpret_cast<const Address*>(game + STORE)};
    if (!store[1])
        return;
    const Bytes ours = ask<Bytes>(BLANK, store.data());
    if (!ours)
        return;
    std::memcpy(ours - MIDDLE + HEAD, theirs - MIDDLE + HEAD, MIDDLE - HEAD);
    ours[IS_LOADED] = static_cast<std::uint8_t>(ask<std::uint64_t>(LOADED, ours - MIDDLE));
    ask<void>(ADD, thing + GIVEN, ours);
    // It is drawn already, without: once more from the start.
    ask<void>(UNDRAW, thing, std::uint64_t{1});
    if (!*reinterpret_cast<void**>(thing + DRAWN))
        ask<std::uint32_t>(DRAW, thing, std::uint32_t{0});
}

} // namespace look

void VISE_CALL tick(void*, double seconds)
{
    playing = true;
    heard += seconds, looked += seconds, told += seconds;
    const bool heeded = heard < 5 && !other_library;
    static bool bed_before = false;
    const bool bed_now = bed::hers && bed::for_her && !bed::missed;
    if (!other_library && (told >= 3 || bed_now != bed_before)) {
        told = 0, bed_before = bed_now;
        const bool well = !head_out::lost && std::none_of(failed.begin(), failed.end(), [](const auto& f) { return f.load(); });
        const std::string_view name = "epilogue_vi:config";
        const std::string text = std::string("{\"house\":") + (well ? "true" : "false") + ",\"bed\":" + (bed_now ? "true" : "false") + ",\"library\":\"" + std::to_string(number) + "\"}";
        host->emit_event(host->ctx, {name.data(), name.size()}, {text.data(), text.size()}, VISE_EVENT_EMIT_EXCLUDE_SELF);
    }
    wake::frame();
    start_place::want_note();
    start_place::frame(seconds);
    saves::frame(seconds);
    bed::frame(bed_says && heeded);
    talk::frame(seconds, heeded);
    texts::frame(heeded);
    start::frame(seconds, heeded);
    canon::frame(heeded);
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
    info->version = text("0.5.5+hotfix1");
    info->author = text("aeternitas97");

    vise_target_image_info_v1 image{};
    image.size = sizeof image;
    if (api->target_image(api->ctx, &image) != VISE_OK) {
        say("VISE can't tell the game's version: left out, the script works alone");
        return VISE_ERR_NOT_SUPPORTED;
    }
    const std::string build(image.build.data ? image.build.data : "", image.build.len);
    if (!made_for(build)) {
        say("made for game version 1.0.2.1, this is " + build + ": left out, the script works alone");
        return VISE_ERR_NOT_SUPPORTED;
    }
    game = image.base_address;
    saves::start_place_off = mark::start();
    bed::start();
    saves::start();
    start_place::start();
    vise_handle_t handle{};
    if (const auto s = api->subscribe_event(api->ctx, text("epilogue_vi:partner"), on_partner, nullptr, &handle); s != VISE_OK)
        return s;
    if (const auto s = api->subscribe_event(api->ctx, text("epilogue_vi:config"), on_config, nullptr, &handle); s != VISE_OK)
        return s;
    if (const auto s = api->subscribe_event(api->ctx, text("epilogue_vi:wake"), wake::on_wake, nullptr, &handle); s != VISE_OK)
        return s;
    if (const auto s = api->subscribe_event(api->ctx, text("epilogue_vi:saves"), saves::on_saves, nullptr, &handle); s != VISE_OK)
        return s;
    if (const auto s = api->subscribe_event(api->ctx, text("epilogue_vi:look"), look::on_look, nullptr, &handle); s != VISE_OK)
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
    texts::rest();
    start::home = -1;
    canon::left = 0, canon::gone = 0;
    saves::notes = 0;
    if (worker.joinable())
        worker.join();
    bed::asks_for = bed::JASON, bed::hers = false;
    bed::put_back();
    bed::apply();
    bed::set_record();
    bed::lead_to(false);
    head_out::keep_out(false);
    if (const Address at = head_out::place; at && head_out::look(at) == head_out::Step::Ours)
        write(at, head_out::GAMES, 7);
}
