#!/bin/bash
# package.sh : builds dist/EpilogueVI-<version>.zip, the file players download; everything in it is in a folder with the version in its name.
# With "pengvin" as argument also the ready-made package for PengVIn. Stops if version numbers or the copies of the scripts differ.
set -eu; cd "$(dirname "$(realpath "$0")")"
v=$(sed -n 's/^local VERSION = "\(.*\)"/\1/p' scripts/epilogue_vi.luau)
[ -n "$v" ] && grep -q "\"version\": \"$v\"" mods.json && grep -q "^## $v" CHANGELOG.md || { echo "version $v is not the one in mods.json and CHANGELOG.md"; exit 1; }
grep -q "^version = \"$v\"" pengvin/mod.toml && grep -q "^version = \"$v\"" pengvin/Cargo.toml && grep -A1 '^name = "epilogue-vi"' pengvin/Cargo.lock | grep -q "\"$v\"" || { echo "version $v is not the one in pengvin/"; exit 1; }
for n in epilogue_vi epilogue_vi_tomas; do cmp scripts/$n.luau pengvin/scripts/$n.luau; done
pengvin/tomas/join.sh --check
for n in epilogue_vi_home.cpp talk.inc vise.h; do cmp library/$n pengvin/library/$n; done
grep -q "\"$v\"" library/epilogue_vi_home.cpp || { echo "version $v is not the one in the library"; exit 1; }
for n in so asi; do grep -aqF "$v" optional/epilogue_vi_home.$n || { echo "optional/epilogue_vi_home.$n is not version $v"; exit 1; }; done
f=dist/EpilogueVI-$v.zip; rm -f "$f"; mkdir -p dist
python3 - "$f" "EpilogueVI-$v" <<'P'
import sys,zipfile
with zipfile.ZipFile(sys.argv[1],'w',zipfile.ZIP_DEFLATED) as z:
    for n in ('mods.json','README.md','CHANGELOG.md','LICENSE','docs/INSTALL.md','docs/COMPATIBILITY.md','docs/HOW-IT-WORKS.md','docs/SPOILERS-True-Canon-Endings.md','images/menu.jpg','images/epilogue-starts.jpg','images/choose-your-safehouse.jpg','images/epilogue-vi.jpg','images/epilogue-vi-0.5.5.jpg','scripts/epilogue_vi.luau','scripts/epilogue_vi_tomas.luau','library/README.md','library/epilogue_vi_home.cpp','library/talk.inc','optional/epilogue_vi_home.asi','optional/epilogue_vi_home.so','optional/READ-ME-FIRST.txt'): z.write(n, sys.argv[2]+'/'+n)
P
cp scripts/epilogue_vi.luau "dist/epilogue_vi-$v.luau" # the single file, for mod sites; Tomas comes with the ZIP only
echo "$f"
if [ "${1:-}" = pengvin ]; then
    cd pengvin; t=$(mktemp -d); trap 'rm -rf -- "$t"' EXIT
    # No paths of the machine it is built on in the library.
    RUSTFLAGS="--remap-path-prefix=$PWD=epilogue-vi --remap-path-prefix=${CARGO_HOME:-$HOME/.cargo}=cargo --remap-path-prefix=$HOME=home" CARGO_TARGET_DIR="$t/target" cargo build --release --locked
    p="$t/epilogue-vi"; mkdir -p "$p/scripts"; cp mod.toml README.md LICENSE "$t/target/release/libepilogue_vi.so" "$p/"; cp scripts/*.luau "$p/scripts/"
    if strings "$p/libepilogue_vi.so" | grep -F -e "$HOME" -e "$(id -un)"; then echo "a path of this machine is in the library"; exit 1; fi
    g=../dist/epilogue-vi-$v-pengvin-linux-x86_64.tar.gz; tar --owner=0 --group=0 --numeric-owner -C "$t" -czf "$g" epilogue-vi; echo "${g#../}"
fi
