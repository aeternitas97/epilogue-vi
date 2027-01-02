#!/bin/bash
# run.sh [LUAU-CHECK]: every check of this folder. With the runner's path the script's, and always the library's (with g++). See docs/TESTING.md.
cd "$(dirname "$(realpath "$0")")/.." || exit 1
t=$(mktemp -d); trap 'rm -rf -- "$t"' EXIT; bad=0
say() { if tail -n 1 "$t/out" | grep -q '^ALL OK'; then echo "ok     $1 ($(grep -c '^ok' "$t/out"))"; else bad=1; echo "WRONG  $1"; grep -aE '^WRONG|rror' "$t/out" | head; fi; }
luau() { # the file, and the settings it is run with
    echo "$2" > "$t/with.luau"; "$L" "$t/with.luau" test/world.luau scripts/epilogue_vi.luau "test/$1.luau" > "$t/out" 2>&1; say "$1 $2"
}
if [ -n "${1:-}" ]; then
    L=$(realpath "$OLDPWD/$1" 2>/dev/null); [ -x "$L" ] || L=$(realpath "$1" 2>/dev/null); [ -x "$L" ] || { echo "not there: $1"; exit 1; }
    luau cases; luau cases-canon; luau cases-pages
    for w in list row nil many native; do luau cases-lento "FAULT = '$w'"; done
    for w in dark play twice library questions endless unload list wheel tower sent give-up; do luau cases-guard "CASE = '$w'"; done
    for w in 'LOOK = "home"' 'LOOK = "late"' 'LOOK = "never"' 'LOOK = "motel"' 'LOOK = "passing"' 'LOOK = "ruin"' 'LOOK = "story"' 'LOOK = "off"' 'LOOK = "another mod"' 'LOOK = "mission"' 'LOOK = "sent"' 'LOOK = "sent never"'; do luau cases-look "$w"; done
    for w in 'HOLD = "in time"' 'HOLD = "late"' 'HOLD = "very late"' 'HOLD = "not waited for"' 'HOLD = "not waited for, very late"' 'HOLD = "not taken"' 'HOLD = "unloaded"' 'HOLD = "elsewhere"' 'HOLD = "off"' 'HOLD = "left"' 'HOLD = "second load"'; do luau cases-hold "$w"; done
    sed 's/^local HOUSE_HOLD = [0-9.]*/local HOUSE_HOLD = 0/' scripts/epilogue_vi.luau > "$t/nohold.luau"; echo 'HOLD = "no hold"' > "$t/with.luau"
    "$L" "$t/with.luau" test/world.luau "$t/nohold.luau" test/cases-hold.luau > "$t/out" 2>&1; say 'cases-hold HOLD = "no hold"'
    luau cases-first
    "$L" test/world-tomas.luau scripts/epilogue_vi_tomas.luau test/cases-tomas.luau > "$t/out" 2>&1; say cases-tomas
    # picking up, the tie to her back, laying down and crouching, in Tomas' own pretend game
    for w in crouch tie carry crib feed; do
        echo 'LIMITWAY, LEAVEWAY = "deck", "back"' > "$t/with.luau"
        "$L" test/world-tomas.luau "$t/with.luau" scripts/epilogue_vi_tomas.luau test/tomas-switch.luau "test/cases-tomas-$w.luau" > "$t/out" 2>&1
        grep -q '^== wrong 0' "$t/out" && echo 'ALL OK' >> "$t/out"; say "cases-tomas-$w"
    done
    for w in crib teddy plant tomas bottle late arrived refused; do
        echo "PENDING = '$w'" > "$t/with.luau"
        "$L" test/world-tomas.luau "$t/with.luau" scripts/epilogue_vi_tomas.luau test/tomas-switch.luau test/cases-tomas-unload.luau > "$t/out" 2>&1; say "cases-tomas-unload $w"
    done
    for w in "" "ALONE = true"; do luau cases-tower "$w"; done
    for w in "" "LIB = true"; do luau cases-review "$w"; done
    luau cases-giveup; luau cases-keys
    for w in "" "ALONE = true"; do luau cases-stand "$w"; done
    for w in "" "SETS = 'full'" "SETS = 'late'" "SETS = 'none'"; do luau cases-third "$w"; done; luau cases-press
    for w in "" "LIB = true"; do luau cases-rows "$w"; done
    for w in "" "BASE = 0x7FFE6F660000" "BASE = false"; do luau cases-base "$w"; done
    luau cases "BASE = 0x7FFE6F660000"; luau cases-saves "SAVELIST, BASE = true, 0x7FFE6F660000"
    for w in "" "LIB = true" "SAVELIST = true"; do luau cases-saves "$w"; done
    "$L" test/world.luau scripts/epilogue_vi.luau test/cases-reload.luau scripts/epilogue_vi.luau test/cases-reload.luau > "$t/out" 2>&1; say cases-reload
    for w in 'START = nil' 'START = "near"' 'START = "street"' 'START = "inside"' 'START = "lobby"' \
        'START = "canon"' 'START = "canon" ALONE = true' 'START = "canon" EVERY = true' 'START = "canon" ALONE, EVERY = true, true' \
        'START = "story" HOW = "home"' 'START = "story" HOW = "street"' 'START = "story" HOW = "other"' \
        'START = "story" HOW, SENT = "street", true' 'START = "story" HOW, SENT = "far", true' \
        'START = "story" HOW, ALONE = "home", true' 'START = "story" HOW, ALONE = "street", true' 'START = "story" HOW, ALONE = "other", true' \
        'START = "story" HOW, ALONE, SENT = "street", true, true' 'START = "story" HOW, ALONE, SENT = "far", true, true'; do luau cases-start "$w"; done
fi
for f in test/*_test.cpp; do
    if g++ -std=c++17 -O2 -Wall -Wextra "$f" -o "$t/check" > "$t/out" 2>&1; then "$t/check" > "$t/out" 2>&1; fi; say "$f"
done
# the expected bytes against the game's own file, for who has it: GAME_EXE=/path/game_scarlett_master.exe test/run.sh ...
python3 test/check-bytes.py "${GAME_EXE:-}" > "$t/out" 2>&1 || bad=1; grep -v '^ok' "$t/out"
[ $bad = 0 ] && echo "ALL OK" || echo "SOMETHING IS WRONG"; exit $bad
