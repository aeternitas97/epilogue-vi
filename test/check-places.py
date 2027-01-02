# Checks the places the draft gives in the game's program against the game file. Reads only, starts nothing.
#   python check-places.py <game program> <epilogue_vi.luau>
import mmap, re, struct, sys
exe, script = sys.argv[1:3]
f = open(exe, "rb")
b = mmap.mmap(f.fileno(), 0, access=mmap.ACCESS_READ)
t = open(script, encoding="utf-8").read()
pe = struct.unpack_from("<I", b, 0x3c)[0]
home = struct.unpack_from("<Q", b, pe + 48)[0]
count, opt = struct.unpack_from("<H", b, pe + 6)[0], struct.unpack_from("<H", b, pe + 20)[0]
secs = [struct.unpack_from("<IIII", b, pe + 24 + opt + i * 40 + 8) for i in range(count)]
def off(r):
    for vs, va, rs, ro in secs:
        if va <= r < va + rs: return r - va + ro
    raise SystemExit(f"{r:#x} is not in the file")
def inside(r): return any(va <= r < va + vs for vs, va, rs, ro in secs)
# every spot Windows rewrites when it puts the program elsewhere
at, size = struct.unpack_from("<II", b, pe + 24 + 112 + 5 * 8)
moved, o, end = set(), off(at), off(at) + size
while o < end:
    page, block = struct.unpack_from("<II", b, o)
    if block < 8: break
    for (e,) in struct.iter_unpack("<H", b[o + 8:o + block]):
        if e >> 12 == 10: moved.add(page + (e & 0xFFF))
    o += block
print(f"home address {home:#x}, {len(moved)} spots are rewritten when it is moved")
def still(r, n): return not any(x in moved for x in range(r - 7, r + n))
bad = 0
def say(ok, text):
    global bad
    bad += not ok
    print("ok  " if ok else "BAD ", text)
num = lambda s: int(s, 16)
for name in ("AWARD", "ADD"):
    a, lo, hi = map(num, re.search(name + r" = \{ at = (\w+), lo = (\w+), hi = (\w+) \}", t).groups())
    got = struct.unpack_from("<II", b, off(a + 0x10))
    say(got == (lo, hi), f"{name}: the number is at {a + 0x10:#x}")
    say(still(a + 0x10, 8), f"{name}: it stays the same when the program is moved")
code, starts = re.search(r'local CODE, STARTS, MOST = (\w+), "([^"]+)"', t).groups()
code, starts = num(code), bytes(num(x) for x in re.findall(r"\\x(\w\w)", starts))
behind = num(re.search(r"local LENGTH = CODE \+ #STARTS \+ (\w+)", t)[1])
say(b[off(code):off(code) + len(starts)] == starts, f"save list: the code is at {code:#x}")
say(still(code, len(starts)), "save list: it stays the same when the program is moved")
length = code + len(starts) + behind
say(struct.unpack_from("<i", starts, 2)[0] == behind and inside(length), f"save list: its length lies at {length:#x}")
for base in (home, 0x7FFE6F660000, 0x7FFE803C0000, 0x7FFE97E60000):
    a = base + 0x3EABFE1
    say((a // 2**32) * 2**32 + a % 2**32 == a and a < 2**53, f"base {base:#x}: the address goes through the two halves")
prompts = num(re.search(r"local PROMPTS = (\w+)", t)[1])
say(b[off(0x52E0D5A):off(0x52E0D5A) + 7] == b"\x48\x8B\x0D" + struct.pack("<i", prompts - 0x52E0D61), f"prompts: the code at 0x52e0d5a takes their manager from {prompts:#x}")
code_only = re.sub(r"--[^\n]*", "", t)
fixed = sorted({x for x in re.findall(r"0x1[0-9A-Fa-f]{8}\b", code_only) if 0x140000000 <= num(x) < 0x140000000 + 0xB100000} | {x for x in re.findall(r"0x4[3-9A][0-9A-Fa-f]{6}\b", code_only)})
print("long constants to look at by hand (in the draft all are name hashes):", fixed or "none")
print("RESULT", "all ok" if not bad else f"{bad} bad")
