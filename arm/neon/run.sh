#!/bin/sh
# Build and test one exercise:  ./run.sh 7   (finds ex07-*.S)
set -e
cd "$(dirname "$0")"
n=$(printf "%02d" "$1")
src=$(ls ex${n}-*.S 2>/dev/null | head -1)
[ -n "$src" ] || { echo "no ex${n}-*.S here (copy template.S)"; exit 1; }
CC=${CC:-cc}
ARCH=""
[ "$(uname -s)" = Linux ] && ARCH="-march=armv8.2-a+dotprod"
$CC -O1 -g $ARCH -I.. -DEX="$1" neon-test.c "$src" -o "ex${n}" -lm
./"ex${n}"
