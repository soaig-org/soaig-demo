#!/bin/sh
# Builds the demonstration and starts it, or checks what a visitor can do with it.
#
#   ./demo.sh         http://localhost:8080
#   ./demo.sh test    needs Docker only
#
# SOAIG_DEMO_IMAGE    an image to use, rather than a new one
# SOAIG_CORE          folder of soaig-core: takes the gateway and the control plane from its sources
# SOAIG_DEMO_PORT     8080 by default
set -eu
cd "$(dirname "$0")"

# from_sources NAME: an image of soaig-core.
from_sources() {
  docker build --quiet --file "$SOAIG_CORE/docker/$1.Dockerfile" --tag "soaig-$1:sources" "$SOAIG_CORE" > /dev/null
}

build() {
  set -- --quiet --tag soaig-demo:local
  if [ -n "${SOAIG_CORE:-}" ]; then
    from_sources gateway
    from_sources control-plane
    set -- "$@" --build-context gateway=docker-image://soaig-gateway:sources \
      --build-context control-plane=docker-image://soaig-control-plane:sources
  fi
  docker build "$@" . > /dev/null
}

start() {
  [ -n "${SOAIG_DEMO_IMAGE:-}" ] || build
  docker rm --force soaig-demo > /dev/null 2>&1 || true
  # The limits of compose.yaml.
  docker run --detach --name soaig-demo --read-only --tmpfs /tmp --cap-drop ALL --security-opt no-new-privileges \
    --memory 768m --pids-limit 200 --publish "127.0.0.1:${SOAIG_DEMO_PORT:-8080}:8080" \
    "${SOAIG_DEMO_IMAGE:-soaig-demo:local}" > /dev/null
  attempts=60
  until [ "$(docker inspect --format '{{.State.Health.Status}}' soaig-demo)" = healthy ]; do
    attempts=$((attempts - 1))
    [ "$attempts" -gt 0 ] || { echo "The demonstration does not start. See docker logs soaig-demo" >&2; exit 1; }
    sleep 1
  done
}

case ${1:-} in
  "")
    start
    echo "The demonstration runs on http://localhost:${SOAIG_DEMO_PORT:-8080}. To stop it: docker rm --force soaig-demo"
    ;;
  test)
    start
    docker build --quiet --file tests/Dockerfile --tag soaig-demo-tests . > /dev/null
    docker run --rm --network container:soaig-demo soaig-demo-tests
    docker rm --force soaig-demo > /dev/null
    ;;
  *)
    sed -n '2,9s/^# \{0,1\}//p' "$0" >&2
    exit 2
    ;;
esac
