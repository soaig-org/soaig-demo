#!/bin/sh
# Puts the last catalog of the marketplace in the Dockerfile, with the last version of the
# plugins that the demonstration uses and that the image of the gateway does not hold.
# Needs git, curl and jq.
set -eu
cd "$(dirname "$0")/.."
plugins='["ban", "geoip", "llm-proxy", "mcp", "token-budget", "waf"]'
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

commit=$(git ls-remote https://github.com/soaig-org/soaig-marketplace refs/heads/main | cut -f 1)
url=https://raw.githubusercontent.com/soaig-org/soaig-marketplace/$commit/marketplace.json
curl -fsSL --retry 3 --output "$work/catalog" "$url"

# packages PLATFORM: the lines of the Dockerfile that add them.
packages() {
  jq -er --argjson names "$plugins" --arg platform "$1" '
    .plugins as $all | $names[] as $name
    | ($all[] | select(.name == $name)) // error("\($name) is not in the catalog")
    | .versions[0].packages[] | select(.platform == $platform)
    | "ADD --unpack=true --checksum=sha256:\(.sha256) \\\n  \(.url) /"' "$work/catalog"
}

{
  sed '/^# Written by tools\/update-catalog.sh/q' Dockerfile
  echo "FROM scratch AS catalog"
  printf 'ADD --chmod=644 --checksum=sha256:%s \\\n  %s /\n' "$(sha256sum "$work/catalog" | cut -d ' ' -f 1)" "$url"
  echo "FROM scratch AS plugins-any"
  packages any
  for architecture in amd64 arm64; do
    echo "FROM plugins-any AS plugins-$architecture"
    packages "linux/$architecture"
  done
  sed -n '/^# End of what it writes/,$p' Dockerfile
} > "$work/Dockerfile"
cat "$work/Dockerfile" > Dockerfile
