#!/bin/bash
# join.sh [--check]: head.luau + tomas.luau = scripts/epilogue_vi_tomas.luau. For a later tomas.luau: copy it here and run this. --check only compares.
set -eu; cd "$(dirname "$(realpath "$0")")"; O=../scripts/epilogue_vi_tomas.luau
SOUND=true # the sounds of the two; the only line that is changed on the way
[ "$(grep -cE '^local SOUND = (true|false)' tomas.luau)" = 1 ] || { echo "tomas.luau has no line SOUND, or several"; exit 1; }
joined() { cat head.luau; sed -E "s#^local SOUND = (true|false).*#local SOUND = $SOUND -- set in tomas/join.sh#" tomas.luau; }
if [ "${1:-}" = --check ]; then joined | cmp - $O && echo "joined as it should be"; else joined > $O.new; mv $O.new $O; fi
