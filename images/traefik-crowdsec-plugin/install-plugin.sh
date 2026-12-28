#!/bin/sh
# Copies the vendored plugin source into the Traefik local plugins volume
# (<dir>/src/<module>), and exits non-zero (so Kubernetes retries instead of
# starting Traefik without its middleware) if anything is off.
set -eu

PLUGINS_DIR="${PLUGINS_DIR:-/plugins-local}"
SOURCE="/plugin/src"

fail() { echo "install-plugin: $*" >&2; exit 1; }

[ -d "$PLUGINS_DIR" ] || fail "'$PLUGINS_DIR' not found (volume not mounted?)"
[ -w "$PLUGINS_DIR" ] || fail "'$PLUGINS_DIR' is not writable by uid $(id -u)"

manifest="$(find "$SOURCE" -name .traefik.yml | head -n 1)"
[ -n "$manifest" ] || fail "no .traefik.yml under $SOURCE (broken image)"
module="$(sed -n 's/^import: //p' "$manifest")"

rm -rf "${PLUGINS_DIR:?}/src/$module"
mkdir -p "$PLUGINS_DIR/src/$(dirname "$module")"
cp -R "$SOURCE/$module" "$PLUGINS_DIR/src/$module"
# Traefik reads the plugin under its own uid (65532 in the official image).
chmod -R a+rX "$PLUGINS_DIR/src"
[ -f "$PLUGINS_DIR/src/$module/.traefik.yml" ] || fail "copy to $PLUGINS_DIR failed"

echo "install-plugin: $module ($(sed -n 's/.*pluginVersion = "\(v[^"]*\)".*/\1/p' "$SOURCE/$module/version.go")) installed in $PLUGINS_DIR/src"
