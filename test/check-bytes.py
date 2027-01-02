#!/usr/bin/env python3
"""check-bytes.py GAME-EXE [LIBRARY-SOURCE]: compares every byte pattern the library expects in the game's program with the game's own file.

The offline tests use a pretend game that is made of the same patterns, so a wrong byte passes there. This finds it. Nothing is written.
The patterns and their places are read from the source; one that cannot be placed counts as an error, so none is left out in silence."""
import os, re, struct, sys

if len(sys.argv) < 2 or not os.path.isfile(sys.argv[1]):
    print("SKIPPED: the library's byte patterns were NOT compared with the game: no game file given (game_scarlett_master.exe)")
    sys.exit(0)
source = sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "../library/epilogue_vi_home.cpp")
text = re.sub(r"//[^\n]*", "", open(source, encoding="utf-8").read())
exe = open(sys.argv[1], "rb")
head = exe.read(0x1000)
pe = struct.unpack_from("<I", head, 0x3C)[0]
count, first = struct.unpack_from("<H", head, pe + 6)[0], pe + 24 + struct.unpack_from("<H", head, pe + 20)[0]
sections = [struct.unpack_from("<IIII", head, first + 40 * i + 8) for i in range(count)]

def game(rva, length):
    for size, at, raw_size, raw in sections:
        if at <= rva and rva + length <= at + raw_size:
            exe.seek(raw + rva - at)
            return exe.read(length)
    return b""

# Patterns in the bytecode of the game's scripts: those are found while the game runs and are not in its program.
IN_SCRIPTS = {("head_out", n) for n in ("GAMES", "OURS", "AFTER", "ASKS", "SAYS_NO", "TAKE_IN_AFTER")}
bad = done = 0
seen = set()

def compare(space, name, rva, want):
    global bad, done
    done += 1
    seen.add((space, name))
    have = game(rva, len(want))
    wrong = [i for i in range(len(want)) if i >= len(have) or have[i] != want[i]]
    for i in wrong:
        print(f"WRONG  {space}::{name} at {rva:X}: byte {i} is {want[i]:02X} here, {f'{have[i]:02X}' if i < len(have) else 'nothing'} in the game ({rva + i:X})")
    bad += bool(wrong)
    if not wrong:
        print(f"ok     {space}::{name} at {rva:X}, {len(want)} bytes")

numbers = lambda s: [int(x, 16) for x in re.findall(r"0x[0-9A-Fa-f]+", s)]
spaces = {}
raw = open(source, encoding="utf-8").read()
for m in re.finditer(r"^namespace (\w+) \{\n((?:(?!namespace )[^\n]*\n)*?)\} // namespace \1$", raw, re.M):
    spaces[m[1]] = spaces.get(m[1], "") + re.sub(r"//[^\n]*", "", m[2])
patterns, places = {}, {}
for space, body in spaces.items():
    for m in re.finditer(r"constexpr std::uint8_t ((?:\w+\[\d*\]\{[^}]*\}(?:, )?)+);", body):
        for one in re.finditer(r"(\w+)\[\d*\]\{([^}]*)\}", m[1]):
            patterns[space, one[1]] = bytes(numbers(one[2]))
    for m in re.finditer(r"constexpr (?:Address|std::uint64_t) ([^;]*);", body):
        for one in re.finditer(r"(\w+) = (0x[0-9A-Fa-f]+)", m[1]):
            places[space, one[1]] = int(one[2], 16)
    for m in re.finditer(r"constexpr std::array<Address, \w+> (\w+)\{([^}]*)\}", body):
        places[space, m[1]] = numbers(m[2])
# What the script reads there, and the functions that show it: list count +AC, rows +B0 (36D2FE0); in a row name +24 (BC3240, 36D4BA0),
# place +30 (4FA06A0), entity +58 (36D4BA0), flags +8C with the bit 20 (36D9460), id +248 (4513E70).
# The script's one place of data, the prompt manager's pointer: the code at 52E0D5A (mov rcx, [there]; in 52E0C20, which fills its list) must name it.
script = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../scripts/epilogue_vi.luau"), encoding="utf-8").read()
prompts = int(re.search(r"local PROMPTS = (0x[0-9A-Fa-f]+)", script)[1], 16)
compare("script", "PROMPTS", 0x52E0D5A, b"\x48\x8B\x0D" + struct.pack("<i", prompts - 0x52E0D61))
calls = 0
for space, body in spaces.items():
    for m in re.finditer(r'''take_call\((?:"[^"]*"|[^,;"]*(?:"[^"]*"[^,;"]*)*), (\w+)(\[I\])?, (\w+), ''', body):
        calls += 1
        where, name = places[space, m[1]], m[3]
        if not m[2]:
            compare(space, name, where, patterns[space, name])
    if space == "talk":  # one of the six begins otherwise
        order = re.search(r"enum \{ (CREATE[^}]*), CALLS \}", body)[1].split(", ")
        for i, rva in enumerate(places[space, "PLACES"]):
            name = "STARTS_ADD" if order[i] == "ADD_PED" else "STARTS"
            compare(space, name, rva, patterns[space, name])
    for m in re.finditer(r"constexpr Place (\w+)\{(0x[0-9A-Fa-f]+), \{([^}]*)\}\}", body):
        patterns[space, m[1]] = bytes(numbers(m[3]))
        compare(space, m[1], int(m[2], 16), patterns[space, m[1]])
compare("start_place", "BODY", places["start_place", "AFTER_LOAD"], patterns["start_place", "BODY"])
compare("start_place", "CALL_BEGINS", places["start_place", "CALL"], patterns["start_place", "CALL_BEGINS"])
compare("start_place", "CLOCK_BEGINS", places["start_place", "CLOCK"], patterns["start_place", "CLOCK_BEGINS"])
# The functions of namespace start are checked by a rule instead: as_expected().
for rva in places["start", "FUNCTIONS"]:
    b, done = game(rva, 14), done + 1
    at = 3 if b[2:3] == b"\x53" else 2
    fits = b[:2] == b"\x56\x57" and b[at:at + 3] == b"\x48\x83\xEC" and b[at + 4:at + 11] == bytes((0x83, 0x79, 0x10, 0, 0x48, 0x89, 0xCE))
    bad += not fits
    print(f"{'ok    ' if fits else 'WRONG '} start::as_expected at {rva:X}")
for space, name in patterns:
    if (space, name) not in seen and (space, name) not in IN_SCRIPTS:
        bad += 1
        print(f"WRONG  {space}::{name}: this check does not know its place")
written = len(re.findall(r"take_call\(", text)) - 1
if written != calls:
    bad += 1
    print(f"WRONG  {written} calls are taken, {calls} were understood here")
print(f"{len(IN_SCRIPTS)} patterns of the game's scripts are not in its program: not compared")
print(f"{bad} WRONG of {done}" if bad else f"ALL OK, {done} places")
sys.exit(bad > 0)
