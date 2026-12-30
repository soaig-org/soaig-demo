#!/bin/sh
# Fails when the image is larger than its limit, in MB to download for one platform.
# To raise the limit, change it in the pull request that needs it, and say why there.
#
#   tools/image-size.sh IMAGE    in a registry. Needs Docker and jq
set -eu
# 160 again with the version 0.12.0 of Soaig: until then, the image of the gateway also holds
# the plugins that come from the marketplace.
limit=165

# The attestations stand beside the image, with an unknown platform.
digest=$(docker buildx imagetools inspect --raw "$1" |
  jq -er '[.manifests[] | select(.platform.architecture != "unknown")][0].digest')
size=$(docker buildx imagetools inspect --raw "${1%:*}@$digest" | jq -er '[.layers[].size] | add')
echo "$((size / 1000000)) MB, $limit MB at most"
[ "$size" -le "$((limit * 1000000))" ]
