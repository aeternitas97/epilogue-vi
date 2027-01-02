// Offline check of the search for the prompt of Key Lento's bed, with a prompt laid out as the game has it. Linux only, also for the way
// it is done on Windows. From this folder: g++ -std=c++17 -O2 -Wall -Wextra test/bed_test.cpp -o /tmp/bed_test && /tmp/bed_test
#include "../library/epilogue_vi_home.cpp"
#include <sys/mman.h>

namespace {
int bad = 0;
std::vector<std::string> lines;
void check(const char* what, bool ok) { std::printf("%s %s\n", ok ? "ok    " : "WRONG ", what), bad += !ok; }
bool said(const std::string& a, const std::string& b = "")
{
    return std::any_of(lines.begin(), lines.end(), [&](const auto& l) { const auto at = l.find(a); return at != l.npos && l.find(b, at) != l.npos; });
}
constexpr std::size_t MB = 1 << 20;
constexpr Address LOW = 0x150000000, HIGH = 0x500000000; // at 5 and 20 GB
std::uint8_t* memory(Address at, std::size_t size)
{
    void* const made = mmap(reinterpret_cast<void*>(at), size, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS | MAP_FIXED_NOREPLACE, -1, 0);
    if (made != reinterpret_cast<void*>(at))
        std::puts("WRONG  no memory there"), std::fflush(stdout), _exit(1);
    return static_cast<std::uint8_t*>(made);
}
std::uint32_t* prompt(std::uint8_t* at, std::uint32_t who)
{
    const auto put = [at](std::size_t to, auto v) { std::memcpy(at + to, &v, sizeof v); };
    const auto place = reinterpret_cast<Address>(at);
    put(0, bed::PROMPT), put(8, bed::RUNNING), put(0x28, place + 0x100);
    put(0x10C, std::uint32_t{1}), put(0x128, place + 0x200);
    put(0x208, place + 0x300);
    put(0x30C, who), put(0x310, bed::RUNNING_CHECK), put(0x314, std::uint8_t{1});
    return reinterpret_cast<std::uint32_t*>(at + 0x30C);
}
void anew(std::uint32_t who)
{
    lines.clear(), bed::known.clear();
    bed::there = bed::missed = bed::told_missing = false, bed::go_on = 0, bed::at_home = true, bed::asks_for = who;
}
} // namespace

int main()
{
    vise_host_api_v1 api{};
    api.log = [](void*, auto, vise_str_view_t text) { lines.emplace_back(text.data, text.len); };
    host = &api;
    using bed::ON_LINUX, bed::ON_WINDOWS;
    check("PengVIn: 4 to 12 GB, the card's memory too, no limit", ON_LINUX.where.from == 0x100000000 && ON_LINUX.where.to == 0x300000000 && ON_LINUX.shared && ON_LINUX.most == Clock::duration{} && !ON_LINUX.looks && &bed::HERE == &ON_LINUX);

    std::uint8_t* const high = memory(HIGH, 64 * MB);
    std::uint32_t* who = prompt(high + 50 * MB + 0x40, bed::JASON);
    anew(bed::LUCIA), bed::look();
    check("PengVIn's way: nothing above 12 GB, and the line says how much was read", !bed::there && said("not found, looked for ", " ms through 0 MB in 0 pieces"));
    anew(bed::LUCIA), bed::look(ON_WINDOWS);
    check("Windows: found at 20 GB, and the line says where", bed::there && said("found after ", " ms, at 20 GB, made for Jason"));
    check("... it was made for Jason: missed", bed::missed);
    who = prompt(high + 50 * MB + 0x40, bed::LUCIA);
    anew(bed::LUCIA), bed::look(ON_WINDOWS);
    check("... made for Lucia: not missed, left as it is", bed::there && !bed::missed && *who == bed::LUCIA && !said("made for Jason"));
    anew(bed::JASON), bed::look(ON_WINDOWS);
    check("... Jason is played: his again", bed::there && !bed::missed && *who == bed::JASON);

    constexpr bed::Search SHORT{ON_WINDOWS.where, false, std::chrono::nanoseconds(1), 0};
    anew(bed::LUCIA), bed::look(SHORT);
    check("a look stops at its limit and says nothing yet", !bed::there && bed::go_on == HIGH + MB && lines.empty());
    int looks = 1;
    for (; looks < 200 && !bed::there; ++looks)
        bed::look(SHORT);
    check("... the next ones go on from there, until it is found", bed::there && looks == 51 && bed::go_on == 0 && said("found after ", "at 20 GB"));
    std::memset(high + 50 * MB, 0, MB);
    anew(bed::LUCIA);
    for (looks = 0; looks < 200 && lines.empty(); ++looks)
        bed::look(SHORT);
    check("... not there: one line once all was read, and how much", looks == 64 && bed::go_on == 0 && said("not found, looked for ", "through 64 MB in 1 pieces"));
    for (int i = 0; i < 200; ++i)
        bed::look(SHORT);
    check("... said once", lines.size() == 1);

    constexpr bed::Search ONE{ON_WINDOWS.where, false, std::chrono::seconds(1), 1};
    anew(bed::LUCIA), ++bed::again, bed::search(ONE);
    prompt(high + 50 * MB + 0x40, bed::JASON);
    std::this_thread::sleep_for(std::chrono::milliseconds(2600));
    bed::search(ONE);
    check("as many looks as allowed, then no more", !bed::there);
    ++bed::again, bed::search(ONE);
    check("... until somebody comes home", bed::there);

    std::uint8_t* const low = memory(LOW, 2 * MB);
    who = prompt(low + MB + 0x80, bed::JASON);
    anew(bed::LUCIA), bed::look();
    check("PengVIn's way: found at 5 GB, missed as before", bed::there && bed::missed && *who == bed::LUCIA && said("found after ", "at 5 GB"));

    memory(HIGH + 0x40000000, 1024 * MB);
    std::memset(high + 50 * MB, 0, MB), std::memset(low, 0, 2 * MB);
    constexpr bed::Search WHOLE{ON_WINDOWS.where, false, {}, 0};
    const auto read_from = Clock::now();
    anew(bed::LUCIA), bed::look(WHOLE);
    std::printf("       1 GB read in %.2f s (untouched memory)\n", std::chrono::duration<double>(Clock::now() - read_from).count());
    std::puts(bad ? "WRONG" : "ALL OK");
    std::fflush(stdout);
    _exit(bad != 0);
}
