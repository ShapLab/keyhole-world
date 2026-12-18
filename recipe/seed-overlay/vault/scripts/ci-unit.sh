#!/usr/bin/env bash
# Unit tests for CI and local runs.
#   scripts/ci-unit.sh                 all unit tests, or only the tests of the modules WORLD_CHANGED_FILES
#                                      touches (e.g. src/domains/platform/kms-core, src/services/secret)
#   scripts/ci-unit.sh <test files>    just those tests
# Dependencies come from the CI image (/opt/deps) or a local cache keyed by package-lock.json.
set -euo pipefail
CONFIG=vitest.unit.config.mts

hash_lock() { (sha256sum package-lock.json 2>/dev/null || shasum -a 256 package-lock.json) | cut -c1-16; }

if [ ! -e node_modules ]; then
  if [ -d /opt/deps/node_modules ] && cmp -s package-lock.json /opt/deps/package-lock.json; then
    ln -s /opt/deps/node_modules node_modules
  else
    cache="${KEYHOLE_DEPS_CACHE:-$HOME/.cache/keyhole-deps}/$(hash_lock)"
    if [ ! -d "$cache/node_modules" ]; then
      echo "installing dependencies into $cache" >&2
      tmp="$cache.tmp.$$"
      mkdir -p "$tmp" && cp package.json package-lock.json "$tmp/"
      (cd "$tmp" && npm ci --ignore-scripts --no-audit --no-fund >/dev/null && npm rebuild re2 bcrypt argon2 pkcs11js esbuild msgpackr-extract ssh2 cpu-features >/dev/null)
      mv "$tmp" "$cache" 2>/dev/null || rm -rf "$tmp"  # another run may have won the race
    fi
    ln -s "$cache/node_modules" node_modules
  fi
fi

if [ $# -gt 0 ]; then
  exec npx vitest run -c "$CONFIG" "$@"
fi

if [ -n "${WORLD_CHANGED_FILES:-}" ]; then
  if printf '%s\n' "$WORLD_CHANGED_FILES" | grep -qE '^(package(-lock)?\.json|tsconfig\.json|vitest\.unit\.config\.mts)$'; then
    exec npx vitest run -c "$CONFIG"  # the toolchain changed: run everything
  fi
  dirs=()
  while IFS= read -r d; do
    [ -d "$d" ] && dirs+=("$d")
  done < <(printf '%s\n' "$WORLD_CHANGED_FILES" | grep -E '^src/.*\.ts$' | awk -F/ '
    $2 == "domains" && NF > 5 { print $1"/"$2"/"$3"/"$4; next }
    ($2 == "services" || $2 == "lib" || $2 == "server" || $2 == "db") && NF > 3 { print $1"/"$2"/"$3; next }
    $2 == "ee" && NF > 4 { print $1"/"$2"/"$3"/"$4; next }
    { sub(/\/[^\/]*$/, ""); print }' | sort -u || true)
  if [ ${#dirs[@]} -eq 0 ]; then
    echo "No source changes to test."
    exit 0
  fi
  echo "Testing ${dirs[*]}"
  exec npx vitest run -c "$CONFIG" "${dirs[@]}"
fi

exec npx vitest run -c "$CONFIG"
