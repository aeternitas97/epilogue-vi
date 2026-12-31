#!/bin/bash
# package.sh : builds dist/EpilogueVI-<version>.zip, the file players download; everything in it is in a folder with the version in its name.
# With "pengvin" as argument also the ready-made package for PengVIn. Stops if version numbers or the two copies of the script differ.
set -eu; cd "$(dirname "$(realpath "$0")")"
v=$(sed -n 's/^local VERSION = "\(.*\)"/\1/p' scripts/epilogue_vi.luau)
[ -n "$v" ] && grep -q "\"version\": \"$v\"" mods.json && grep -q "^## $v" CHANGELOG.md || { echo "version $v is not the one in mods.json and CHANGELOG.md"; exit 1; }
grep -q "^version = \"$v\"" pengvin/mod.toml && grep -q "^version = \"$v\"" pengvin/Cargo.toml && grep -A1 '^name = "epilogue-vi"' pengvin/Cargo.lock | grep -q "\"$v\"" || { echo "version $v is not the one in pengvin/"; exit 1; }
cmp scripts/epilogue_vi.luau pengvin/scripts/epilogue_vi.luau
f=dist/EpilogueVI-$v.zip; rm -f "$f"; mkdir -p dist
python3 - "$f" "EpilogueVI-$v" <<'P'
import sys,zipfile
with zipfile.ZipFile(sys.argv[1],'w',zipfile.ZIP_DEFLATED) as z:
    for n in ('mods.json','README.md','CHANGELOG.md','LICENSE','docs/INSTALL.md','docs/COMPATIBILITY.md','docs/HOW-IT-WORKS.md','images/menu.jpg','images/epilogue-starts.jpg','images/choose-your-safehouse.jpg','images/epilogue-vi.jpg','scripts/epilogue_vi.luau','library/README.md','library/epilogue_vi_home.cpp','library/talk.inc','optional/epilogue_vi_home.asi','optional/epilogue_vi_home.so','optional/READ-ME-FIRST.txt'): z.write(n, sys.argv[2]+'/'+n)
P
cp scripts/epilogue_vi.luau "dist/epilogue_vi-$v.luau" # the single file, for mod sites
echo "$f"
if [ "${1:-}" = pengvin ]; then
    cd pengvin; t=$(mktemp -d); trap 'rm -rf -- "$t"' EXIT
    # No paths of the machine it is built on in the library.
    RUSTFLAGS="--remap-path-prefix=$PWD=epilogue-vi --remap-path-prefix=${CARGO_HOME:-$HOME/.cargo}=cargo --remap-path-prefix=$HOME=home" CARGO_TARGET_DIR="$t/target" cargo build --release --locked
    p="$t/epilogue-vi"; mkdir -p "$p/scripts"; cp mod.toml README.md LICENSE "$t/target/release/libepilogue_vi.so" "$p/"; cp scripts/epilogue_vi.luau "$p/scripts/"
    if strings "$p/libepilogue_vi.so" | grep -F -e "$HOME" -e "$(id -un)"; then echo "a path of this machine is in the library"; exit 1; fi
    g=../dist/epilogue-vi-$v-pengvin-linux-x86_64.tar.gz; tar --owner=0 --group=0 --numeric-owner -C "$t" -czf "$g" epilogue-vi; echo "${g#../}"
fi
