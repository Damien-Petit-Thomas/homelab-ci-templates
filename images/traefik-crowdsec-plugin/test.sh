#!/usr/bin/env bash
# Behaviour tests for the traefik-crowdsec-plugin image, run locally and in CI.
# Usage: test.sh <image> <expected plugin version, e.g. v1.8.5>
set -euo pipefail
IMAGE="$1"; WANT="$2"
MODULE="github.com/maxlerebourg/crowdsec-bouncer-traefik-plugin"

T="$(mktemp -d)"
# Files written by the image belong to its uid: remove them through it.
cleanup() {
  docker run --rm -v "$T/rw:/plugins-local" --entrypoint rm "$IMAGE" -rf /plugins-local/src >/dev/null 2>&1 || true
  rm -rf "$T"
}
trap cleanup EXIT
mkdir -p "$T/rw" "$T/ro" && chmod 777 "$T/rw" && chmod 555 "$T/ro"

fails=0
expect() {  # expect <exit code> <message fragment> [docker run args...]
  local want="$1" pattern="$2"; shift 2
  local out rc=0
  out="$(docker run --rm --read-only "$@" "$IMAGE" 2>&1)" || rc=$?
  if [[ "$rc" == "$want" && "$out" == *"$pattern"* ]]; then
    echo "PASS  exit=$rc  $pattern"
  else
    echo "FAIL  expected exit=$want '$pattern', got exit=$rc: $out"
    fails=$((fails + 1))
  fi
}

expect 0 "($WANT) installed" -v "$T/rw:/plugins-local"
expect 0 "($WANT) installed" -v "$T/rw:/plugins-local"   # idempotent rerun
expect 1 "not found"
expect 1 "not writable"      -v "$T/ro:/plugins-local"

dir="$T/rw/src/$MODULE"
for f in .traefik.yml go.mod bouncer.go vendor; do
  if [[ -e "$dir/$f" ]]; then echo "PASS  present: $f"; else echo "FAIL  missing: $f"; fails=$((fails + 1)); fi
done
# Traefik runs under another uid than the init container: an arbitrary uid
# must traverse the tree and read the plugin files.
if docker run --rm --read-only --user 65534:65534 -v "$T/rw:/plugins-local:ro" \
     --entrypoint sh "$IMAGE" -c 'test -x "$1" && test -x "$1/pkg" && test -r "$1/.traefik.yml" && test -r "$1/bouncer.go" && test -r "$1/vendor/modules.txt"' \
     sh "/plugins-local/src/$MODULE"; then
  echo "PASS  readable by an arbitrary consumer uid"
else
  echo "FAIL  not readable by an arbitrary consumer uid"; fails=$((fails + 1))
fi
if find "$dir" -name '*_test.go' | grep -q .; then echo "FAIL  test files shipped"; fails=$((fails + 1)); else echo "PASS  no test files"; fi

[[ "$fails" == 0 ]] || { echo "$fails test(s) failed"; exit 1; }
echo "all tests passed"
