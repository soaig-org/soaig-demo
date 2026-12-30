#!/bin/sh
# Writes THIRD_PARTY.md: the packages that the image adds to the ones of Soaig, with
# their licenses. Needs Docker.
#
#   tools/licenses.sh            write the file
#   tools/licenses.sh --check    say whether the file is up to date
set -eu
export LC_ALL=C
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

image=$(sed -n 's/^FROM \(postgres[^ ]*\).*/\1/p' Dockerfile)
docker run --rm --entrypoint cat "$image" /lib/apk/db/installed > "$work/installed"
awk -F: '$1 == "P" { name = $2 } $1 == "L" && $2 != "" { print "| " name " | " $2 " |" }' "$work/installed" |
  sort -u > "$work/packages"
[ -s "$work/packages" ]

{
  cat licenses/introduction.md
  printf '\n| Alpine package | License |\n| --- | --- |\n'
  cat "$work/packages"
} > "$work/list.md"

if [ "${1:-}" = --check ]; then
  diff -u THIRD_PARTY.md "$work/list.md" || { echo "THIRD_PARTY.md is out of date: run tools/licenses.sh" >&2; exit 1; }
else
  cp "$work/list.md" THIRD_PARTY.md
fi
