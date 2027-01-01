// Offline check of namespace wake: what is asked of the title and what is answered.
// g++ -std=c++17 -O2 -Wall -Wextra test/wake_test.cpp -o /tmp/wake_test && /tmp/wake_test
#include "../library/epilogue_vi_home.cpp"

namespace {
int bad = 0, asked = 0;
void check(const char* what, bool ok) { std::printf("%s %s\n", ok ? "ok    " : "WRONG ", what), bad += !ok; }
GAMES_OWN void behind(Call* c) { ++asked, *c->result = 1; }
bool found(float x, float y, std::uint64_t who = 7)
{
    std::uint64_t args[10]{0, who, 9}, result = 5;
    const float at[2]{x, y};
    std::memcpy(&args[3], at, sizeof at);
    Call c{args, &result, 10, 0};
    asked = 0;
    wake::find(&c);
    return result == 1;
}
} // namespace

int main()
{
    wake::games = behind;
    check("nothing closed: the title's answer", found(4, -951) && asked == 1);
    wake::low = 7, wake::high = 9, wake::shut = 1u << 4;
    check("near a closed home: no place, the title is not asked", !found(4, -951) && asked == 0);
    check("another person there: the title's answer", found(4, -951, 8) && asked == 1);
    check("far from it: the title's answer", found(-2350, -5533) && asked == 1);
    std::puts(bad ? "WRONG" : "ALL OK");
    std::fflush(stdout);
    _exit(bad != 0);
}
