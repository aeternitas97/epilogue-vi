# Testing

For contributors. These checks run on Linux without the game: the script runs against a pretend version of it (`test/world.luau`), and the library's tests call
its parts with made-up data. They show that the mod decides as it should, not that the game goes along, so a change still needs a try in the game.

> **Spoilers:** `cases-canon.luau`, `cases-first.luau`, `cases-guard.luau`, `cases-review.luau`, `cases-stand.luau`, `cases-tower.luau` and `canon_test.cpp` tell how the story can end. Each says `SPOILERS` in its first line.

## The library's tests

You need `g++`. From the main folder:

```
test/run.sh
```

It builds and runs every `test/*_test.cpp`, for example `place_test.cpp`: where a loaded game starts, or `bed_test.cpp`: the search for the prompt of Key Lento's bed,
also the way it is done on Windows. `rest_test.cpp`: which messages the library takes for a second copy of itself. One alone:

```
g++ -std=c++17 -O2 -Wall -Wextra test/wake_test.cpp -o /tmp/wake_test && /tmp/wake_test
```

These tests use a pretend game made of the same byte patterns the library looks for, so a wrong byte passes them. If you have the game, compare the patterns with its
program `game_scarlett_master.exe`. Nothing is written:

```
python3 test/check-bytes.py /path/to/game_scarlett_master.exe
```

`test/check-places.py` does the same for the places the script uses:

```
python3 test/check-places.py /path/to/game_scarlett_master.exe scripts/epilogue_vi.luau
```

`GAME_EXE=/path/to/game_scarlett_master.exe test/run.sh` does it with the rest. Without the file it says `SKIPPED`.

## The script's tests

They need a small program that runs Luau files, `test/luau-check.cpp`. It is built with the source of [Luau](https://github.com/luau-lang/luau). Put that next to
this folder, or use the copy VISE brings in `third_party/luau`, and build once:

```
LUAU=../luau
g++ -std=c++17 -O2 -I$LUAU/Common/include -I$LUAU/Bytecode/include -I$LUAU/Ast/include -I$LUAU/Compiler/include -I$LUAU/VM/include -I$LUAU/VM/src \
    test/luau-check.cpp $(find $LUAU/Common $LUAU/Bytecode $LUAU/Ast $LUAU/Compiler $LUAU/VM -name '*.cpp') -o /tmp/luau-check
```

Then everything, the library's tests included:

```
test/run.sh /tmp/luau-check
```

One file alone, always in this order: the pretend game, the script, the checks.

```
/tmp/luau-check test/world.luau scripts/epilogue_vi.luau test/cases.luau
```

Some files are run several times with different settings, for example with and without the library. `test/run.sh` lists them. `cases-reload.luau` is about the script loaded anew while the game runs.

<details>
<summary>⚠️ <b>Spoiler: how the experimental feature's script is tested</b> (click to show)</summary>

Tomas' script has a pretend game of its own, and is made of two parts. `pengvin/tomas` has both: `head.luau` takes the word from `epilogue_vi.luau`, `tomas.luau` is the rest, and `join.sh` puts them together.

```
/tmp/luau-check test/world-tomas.luau scripts/epilogue_vi_tomas.luau test/cases-tomas.luau
/tmp/luau-check test/world-tomas.luau scripts/epilogue_vi_tomas.luau test/tomas-switch.luau test/cases-tomas-crouch.luau
```

`cases-tomas-unload.luau` is about requests still on their way when the script is unloaded.

</details>

## Reading the result

Each check is a line that begins with `ok` or `WRONG`, and a file ends with `ALL OK` if all went well. To add one, put a `check("what it shows", condition)` into the file
it belongs to, and see it fail without your change first.
