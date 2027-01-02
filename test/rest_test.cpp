// Offline check of what counts as another library on the event "epilogue_vi:config", and of what is none of ours.
// From this folder: g++ -std=c++17 -O2 -Wall -Wextra test/rest_test.cpp -o /tmp/rest_test && /tmp/rest_test
#include "../library/epilogue_vi_home.cpp"

namespace {
int bad = 0, lines = 0;
void check(const char* what, bool ok) { std::printf("%s %s\n", ok ? "ok    " : "WRONG ", what), bad += !ok; }
// True: this library rests. It says so in one line, and nothing otherwise.
bool rests(const std::string& payload)
{
    other_library = false, lines = 0;
    on_config(nullptr, {}, {payload.data(), payload.size()});
    const bool now = other_library;
    other_library = false;
    return lines == now ? now : (std::puts("WRONG  lines"), ++bad, now);
}
std::string with(std::uint64_t n, const char* before = "{\"house\":true,\"bed\":false") { return std::string(before) + ",\"library\":\"" + std::to_string(n) + "\"}"; }
} // namespace

int main()
{
    vise_host_api_v1 api{};
    api.log = [](void*, auto, vise_str_view_t) { ++lines; };
    host = &api;
    check("0.5.0 and 0.5.1: no number, this one rests", rests("{\"house\":true}") && rests("{\"house\":false}"));
    check("0.5.1 for PengVIn: the same", rests("{\"rev\":1,\"page\":true,\"enabled\":true,\"early\":false,\"free\":true,\"all\":false,\"partner\":true,\"cars\":true,\"house\":true}")
        && rests("{\"rev\":12,\"page\":true,\"enabled\":false,\"early\":false,\"free\":false,\"all\":false,\"partner\":false,\"extended\":true,\"cars\":false,\"house\":false,\"home\":\"keylento\"}"));
    check("from 0.5.2: the lower number works", rests(with(number - 1)) && rests(with(1)) && rests(with(number - 1, "{\"house\":false,\"bed\":true")));
    check("... a higher one or its own: this one goes on", !rests(with(number + 1)) && !rests(with(number)) && !rests(with(~0ull)));
    check("... with fields of a later version, in another order, with blanks", rests(with(1, "{\"house\":true,\"bed\":false,\"more\":5")) && rests("{ \"library\" : \"1\" , \"bed\" : true ,\n \"house\" : true }"));
    const std::string page = "{\"rev\":3,\"page\":true,\"enabled\":true,\"early\":false,\"free\":true,\"all\":false,\"partner\":true,\"extended\":true,\"cars\":true,\"canon\":false}";
    check("the page's message today and the library's own others", !rests(page) && !rests("{\"saves\":true}") && !rests("{\"woke\":true}"));
    check("house is no yes or no", !rests("{\"house\":\"no\"}") && !rests("{\"house\":\"true\"}") && !rests("{\"house\":5}") && !rests("{\"house\":null}") && !rests("{\"house\":truest}") && !rests("{\"house\":}"));
    check("... the message that did it", !rests("{\"bed\":3,\"house\":\"no\",\"page\":\"true\",\"rev\":\"x\",\"saves\":1,\"woke\":\"true\"}"));
    check("... also with a number", !rests("{\"house\":5,\"library\":\"1\"}") && !rests("{\"house\":\"true\",\"library\":\"1\"}"));
    check("house in another word, in a string, further in", !rests("{\"lighthouse\":true}") && !rests("{\"note\":\"\\\"house\\\":true\"}") && !rests("{\"a\":{\"house\":true}}") && !rests("[{\"house\":true}]") && !rests("{\"a\":\"house\"}"));
    check("house among what no library sends", !rests("{\"house\":true,\"color\":\"red\"}") && !rests("{\"rev\":\"x\",\"page\":true,\"house\":true}") && !rests("{\"rev\":1,\"page\":false,\"house\":true}"));
    check("a number that is none", !rests("{\"house\":true,\"library\":\"\"}") && !rests("{\"house\":true,\"library\":\"x\"}") && !rests("{\"house\":true,\"library\":\"12x\"}") && !rests("{\"house\":true,\"library\":7}") && !rests("{\"house\":true,\"library\":\"0\"}") && !rests("{\"house\":true,\"library\":\"99999999999999999999999\"}"));
    bool none = !rests("") && !rests("7") && !rests("true") && !rests("\"house\":true") && !rests("{}") && !rests("{\"house\":true}x") && !rests("{\"house\":true,}");
    on_config(nullptr, {}, {nullptr, 0}), on_config(nullptr, {}, {nullptr, 9});
    check("nothing, or no object", none && !other_library);
    for (const std::string& real : {std::string("{\"house\":true}"), with(1), page})
        for (std::size_t i = 0; i < real.size(); ++i)
            none = none && !rests(real.substr(0, i));
    check("... or cut off anywhere", none);
    check("a huge one", !rests("{\"home\":\"" + std::string(4000000, 'x') + "\",\"house\":true}") && !rests(std::string(4000000, '{')) && !rests("{\"house\":true" + std::string(2000, ' ') + "}"));
    std::puts(bad ? "WRONG" : "ALL OK");
    std::fflush(stdout);
    _exit(bad != 0);
}
