// Offline check of the start of the library (which game it works for) and of the record of Key Lento's bed, asked for from two threads.
// From this folder: g++ -std=c++17 -O2 -Wall -Wextra test/init_test.cpp -o /tmp/init_test && /tmp/init_test
#include "../library/epilogue_vi_home.cpp"

namespace {
int bad = 0, subscribed = 0, hooks = 0;
bool answers = true;
const char* build = "";
void check(const char* what, bool ok) { std::printf("%s %s\n", ok ? "ok    " : "WRONG ", what), bad += !ok; }
vise_host_api_v1 api{};
// The start only counts when it says no: with a yes the worker would begin to look through memory.
bool refused(bool there, const char* name)
{
    answers = there, build = name, subscribed = hooks = 0, game = 0;
    vise_plugin_info_v1 info{};
    return vise_plugin_init(&api, &info) == VISE_ERR_NOT_SUPPORTED && subscribed == 0 && hooks == 0 && game == 0 && !worker.joinable();
}
} // namespace

int main()
{
    api.abi_major = 1, api.abi_minor = 6;
    api.log = [](void*, auto, vise_str_view_t) {};
    api.target_image = [](void*, vise_target_image_info_v1* out) -> vise_status_t {
        if (!answers)
            return VISE_ERR_NOT_SUPPORTED;
        out->base_address = 0x140000000, out->build = {build, std::strlen(build)};
        return VISE_OK;
    };
    api.subscribe_event = [](auto...) -> vise_status_t { return ++subscribed, VISE_ERR_NOT_SUPPORTED; };
    api.register_hook = [](auto...) -> vise_status_t { return ++hooks, VISE_ERR_NOT_SUPPORTED; };
    host = &api;
    check("no answer about the game: left out, nothing is begun", refused(false, ""));
    check("another version: left out", refused(true, "1.0.3.0"));
    check("a longer number that begins the same: left out", refused(true, "1.0.2.10") && refused(true, "1.0.2.11") && refused(true, "1.0.2.1.5"));
    check("... or ends the same", refused(true, "11.0.2.1"));
    check("its own version, also among other words", made_for("1.0.2.1") && made_for("build 1.0.2.1 (x64)") && made_for("v1.0.2.1-release"));
    vise_plugin_info_v1 info{};
    answers = true, build = "1.0.2.1", hooks = subscribed = 0;
    mark::start(), mark::off = false, mark::keep(true); // as the game before left it: switched off
    check("the release does not say every start place", !start_place::TELL_ALL);
    check("... gets as far as its calls and events", vise_plugin_init(&api, &info) != VISE_OK && hooks == 2 && subscribed == 1);
    check("... and knows by then that the mod was switched off", saves::start_place_off);
    mark::keep(false);

    // The worker sets the record again and again while the player changes: in the end it always asks for Jason.
    static std::uint32_t what[2]{0, bed::JASON};
    static std::uint8_t entry[0x10]{}, one[0x38]{};
    const auto put = [](std::uint8_t* at, auto v) { std::memcpy(at, &v, sizeof v); };
    put(entry, reinterpret_cast<Address>(what)), put(entry + 8, bed::WHO_IS_PLAYED);
    put(one, bed::PROMPT), put(one + 0x10, std::uint32_t{1}), put(one + 0x18, reinterpret_cast<Address>(entry)), put(one + 0x30, bed::RECORD_ID);
    bed::record = reinterpret_cast<Address>(one);
    bed::hers = true;
    check("the record is found, and hers", bed::set_record() && what[1] == bed::LUCIA);
    bed::hers = false;
    check("... and his again", bed::set_record() && what[1] == bed::JASON);
    std::atomic<bool> over{false};
    std::thread other([&] { while (!over) bed::set_record(); });
    int stuck = 0;
    for (int i = 0; i < 40000; ++i) {
        bed::hers = true, bed::set_record();
        bed::hers = false, bed::set_record();
        bed::set_record(); // and once more, as the worker does every half second
        std::uint32_t is = 0;
        read(reinterpret_cast<Address>(&what[1]), &is, sizeof is);
        if (is != bed::JASON) {
            for (int j = 0; j < 5; ++j)
                std::this_thread::sleep_for(std::chrono::microseconds(200)), bed::set_record();
            read(reinterpret_cast<Address>(&what[1]), &is, sizeof is);
            stuck += is != bed::JASON;
        }
    }
    over = true, other.join();
    std::printf("       left at Lucia for good: %d times\n", stuck);
    check("two threads at the record: never left at Lucia", stuck == 0);
    std::puts(bad ? "WRONG" : "ALL OK");
    std::fflush(stdout);
    _exit(bad != 0);
}
