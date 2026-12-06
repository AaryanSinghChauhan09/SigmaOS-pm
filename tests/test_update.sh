#!/usr/bin/env bash
# test_update.sh – tests for sigmaos-update and extended sigmaos-apt actions
set -euo pipefail

BASEDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UPDATE="$BASEDIR/wrappers/sigmaos-update"
APT="$BASEDIR/wrappers/sigmaos-apt"
SYSTEM_TOML="$BASEDIR/system.toml"
ORIG_TOML=""
[[ -f "$SYSTEM_TOML" ]] && ORIG_TOML=$(cat "$SYSTEM_TOML")
restore() { [[ -n "$ORIG_TOML" ]] && printf '%s\n' "$ORIG_TOML" > "$SYSTEM_TOML" || rm -f "$SYSTEM_TOML"; }
trap restore EXIT

write_fmt() { printf '[package_manager]\nformat = "%s"\n' "$1" > "$SYSTEM_TOML"; }

pass=0; fail=0
check() { # check <desc> <haystack> <needle>
    if grep -qF "$3" <<<"$2"; then echo "PASS: $1"; pass=$((pass+1));
    else echo "FAIL: $1"; echo "  wanted: $3"; echo "  got: $2"; fail=$((fail+1)); fi
}

echo "=== Test 1: sigmaos-update --check on arch-pkg ==="
write_fmt arch-pkg
out=$("$UPDATE" --check --no-snapshot 2>&1 || true)
check "arch checkupdates/pacman -Qu" "$out" "pacman -Qu"

echo "=== Test 2: sigmaos-update --check on apt-pkg ==="
write_fmt apt-pkg
out=$("$UPDATE" --check --no-snapshot 2>&1 || true)
check "apt-get update" "$out" "apt-get update"
check "apt list --upgradable" "$out" "apt list --upgradable"

echo "=== Test 3: sigmaos-apt safe-upgrade default ==="
write_fmt apt-pkg
out=$("$APT" upgrade 2>&1 || true)
check "safe-upgrade line" "$out" "apt-get --with-new-pkgs upgrade -y"

echo "=== Test 4: sigmaos-apt hold/unhold ==="
out=$("$APT" hold linux-image 2>&1 || true)
check "apt-mark hold" "$out" "apt-mark hold linux-image"
out=$("$APT" unhold linux-image 2>&1 || true)
check "apt-mark unhold" "$out" "apt-mark unhold linux-image"

echo "=== Test 5: sigmaos-apt rejects wrong format ==="
write_fmt arch-pkg
out=$("$APT" install firefox 2>&1 || true)
check "format guard" "$out" "requires format=apt-pkg"

echo "=== Test 6: sigmaos-apt unknown action ==="
write_fmt apt-pkg
out=$("$APT" frobnicate 2>&1 || true)
check "unknown action" "$out" "Unknown action"

echo "=== Results: $pass passed, $fail failed ==="
[[ $fail -eq 0 ]]
