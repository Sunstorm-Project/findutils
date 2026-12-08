#!/bin/sh
# findutils/test.sh — runs on the Solaris 7 VM after pkgadd of SSTfindu.
# Exit 0 = pass; non-zero = fail.

set -e
SST_PREFIX="${SST_PREFIX:-/opt/sst}"
FIND=${SST_PREFIX}/bin/find
XARGS=${SST_PREFIX}/bin/xargs

[ -x "$FIND"  ] || { echo "FAIL: $FIND not executable"; exit 1; }
[ -x "$XARGS" ] || { echo "FAIL: $XARGS not executable"; exit 1; }
file "$FIND" | grep -qi sparc \
    || { echo "FAIL: $FIND is not SPARC ELF: $(file $FIND)"; exit 1; }

$FIND --version | head -1

dir=/tmp/sst-find-test.$$
trap 'rm -rf "$dir"' EXIT
mkdir -p "$dir/sub/inner"
touch "$dir/one.txt" "$dir/sub/two.txt" "$dir/sub/inner/three.txt"
touch "$dir/skip.bin"

# Find by name pattern — should match exactly 3 .txt files.
count=$($FIND "$dir" -type f -name '*.txt' | wc -l | tr -d ' \t')
[ "$count" = "3" ] \
    || { echo "FAIL: find -name '*.txt' returned $count files (expected 3)"; exit 1; }

# xargs — count via wc -l.
xargs_count=$($FIND "$dir" -type f -name '*.txt' | $XARGS -n1 echo | wc -l | tr -d ' \t')
[ "$xargs_count" = "3" ] \
    || { echo "FAIL: xargs echo pipeline returned $xargs_count (expected 3)"; exit 1; }

# Prune — exclude sub/inner.
pruned=$($FIND "$dir" -type d -name inner -prune -o -type f -name '*.txt' -print | wc -l | tr -d ' \t')
[ "$pruned" = "2" ] \
    || { echo "FAIL: find -prune returned $pruned files (expected 2)"; exit 1; }

echo "PASS: findutils smoke test"
