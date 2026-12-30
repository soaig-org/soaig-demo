#!/bin/sh
# Prints the version of Soaig that the image holds. The gateway and the control plane
# must have the same one.
set -eu
versions=$(sed -n 's/^FROM ltoinel\/soaig-[a-z-]*:\([^@]*\)@.*/\1/p' "$(dirname "$0")/../Dockerfile" | sort -u)
case $versions in
  "" | *"
"*) echo "The Dockerfile names no version of Soaig, or several ones" >&2; exit 1 ;;
esac
echo "$versions"
