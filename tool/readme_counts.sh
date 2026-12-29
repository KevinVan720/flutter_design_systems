#!/usr/bin/env bash
# Keeps the numbers in the repository's README true: how many looks there are, a row in its tables for each of them, and
# the version of ui_core it tells an author to take. Run from anywhere:
#   bash tool/readme_counts.sh
set -euo pipefail
# A checkout other than this one may be given: bash tool/readme_counts.sh <root>.
cd "${1:-$(dirname "$0")/..}"

wrong=0
say() {
  echo "README.md: $1"
  wrong=1
}

# Every package but the two the looks are built and tested with.
looks=$(for f in packages/*/pubspec.yaml; do basename "$(dirname "$f")"; done | grep -vxE 'ui_core|ui_core_test')
count=$(echo "$looks" | wc -l | tr -d ' ')
said=$(sed -nE 's/^([^ ]+) design systems are built on .*/\1/p' README.md)
[ "$said" = "$count" ] || say "it says \"$said design systems\"; packages/ holds $count"

for look in $looks; do
  rows=$(grep -cF "| [\`$look\`](packages/$look) |" README.md || true)
  [ "$rows" = 1 ] || say "$look has $rows rows in the tables, not one"
done

version=$(sed -nE 's/^version: ([0-9]+\.[0-9]+).*/\1/p' packages/ui_core/pubspec.yaml)
grep -qE "^  ui_core: \^${version//./\\.}\.[0-9]+$" README.md || say "ui_core is at $version; the sample takes another"

[ "$wrong" = 0 ] || exit 1
echo "The README's numbers are right."
