#!/bin/bash
# package.sh : builds dist/EpilogueVI-<version>.zip, the file players download; everything in it is in a folder with the version in its name. Stops if the version numbers differ.
set -eu; cd "$(dirname "$(realpath "$0")")"
v=$(sed -n 's/^local VERSION = "\(.*\)"/\1/p' scripts/epilogue_vi.luau)
[ -n "$v" ] && grep -q "\"version\": \"$v\"" mods.json && grep -q "^## $v" CHANGELOG.md || { echo "version $v is not the one in mods.json and CHANGELOG.md"; exit 1; }
f=dist/EpilogueVI-$v.zip; rm -f "$f"; mkdir -p dist
python3 - "$f" "EpilogueVI-$v" <<'P'
import sys,zipfile
with zipfile.ZipFile(sys.argv[1],'w',zipfile.ZIP_DEFLATED) as z:
    for n in ('mods.json','README.md','CHANGELOG.md','LICENSE','docs/INSTALL.md','docs/COMPATIBILITY.md','docs/HOW-IT-WORKS.md','images/menu.jpg','images/epilogue-vi.jpg','scripts/epilogue_vi.luau','library/README.md','library/epilogue_vi_home.cpp'): z.write(n, sys.argv[2]+'/'+n)
P
cp scripts/epilogue_vi.luau "dist/epilogue_vi-$v.luau" # the single file, for mod sites
echo "$f"
