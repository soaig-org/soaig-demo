#!/bin/sh
# Puts the last catalog of the marketplace in the Dockerfile. Needs git and curl.
set -eu
cd "$(dirname "$0")/.."
file=$(mktemp)
trap 'rm -f "$file"' EXIT

commit=$(git ls-remote https://github.com/soaig-org/soaig-marketplace refs/heads/main | cut -f 1)
curl -fsSL --retry 3 --output "$file" "https://raw.githubusercontent.com/soaig-org/soaig-marketplace/$commit/marketplace.json"
sum=$(sha256sum "$file" | cut -d ' ' -f 1)
sed -e "s|--checksum=sha256:[0-9a-f]*|--checksum=sha256:$sum|" \
  -e "s|soaig-marketplace/[0-9a-f]*/|soaig-marketplace/$commit/|" Dockerfile > "$file"
cat "$file" > Dockerfile
