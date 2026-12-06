#!/usr/bin/env bash
# test_pm.sh – unit tests for the universal package‑manager dispatcher.
# Hermetic: stub package-manager binaries are placed first on PATH so the
# wrappers' command construction is verified WITHOUT executing real
# pacman/dnf/apt/emerge/xbps/zypper/pkgin (which would mutate the host).
set -euo pipefail

BASEDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPT="$BASEDIR/wrappers/sigmaos-pm"

# ---- Stub all package-manager binaries the wrappers may invoke ----
STUB_DIR="$(mktemp -d)"
trap 'rm -rf "$STUB_DIR"' EXIT
for bin in pacman dnf emerge apt-get apt-cache apt-mark dpkg-query \
           xbps-install xbps-remove xbps-query zypper pkgin; do
    cat > "$STUB_DIR/$bin" <<'EOF'
#!/usr/bin/env bash
echo "STUB:$0 $*"
EOF
    chmod +x "$STUB_DIR/$bin"
done
export PATH="$STUB_DIR:$PATH"

# helper: write a minimal system.toml with given format
write_system_toml() {
    local fmt=$1
    cat > "$BASEDIR/system.toml" <<EOF
[package_manager]
format = "$fmt"
EOF
}

# helper: run sigmaos-pm and capture output
run_pm() {
    local action=$1
    local pkg=$2
    # ensure we have a system.toml
    if [[ ! -f "$BASEDIR/system.toml" ]]; then
        write_system_toml "arch-pkg"
    fi
    output=$("$SCRIPT" "$action" "$pkg" 2>&1) || true
    echo "$output"
}

# ---- Test 1: arch-pkg install command format ----
echo "=== Test 1: arch-pkg install format ==="
write_system_toml "arch-pkg"
result=$(run_pm install firefox)
# expected command line should contain "pacman -Syu --needed --noconfirm firefox"
if echo "$result" | grep -q "pacman -Syu --needed --noconfirm firefox"; then
    echo "PASS: correct pacman command generated"
else
    echo "FAIL: expected pacman command not found"
    echo "Got: $result"
fi

# ---- Test 2: dnf-pkg install format ----
echo "=== Test 2: dnf-pkg install format ==="
write_system_toml "dnf-pkg"
result=$(run_pm install firefox)
if echo "$result" | grep -q "dnf install -y firefox"; then
    echo "PASS: correct dnf command generated"
else
    echo "FAIL: expected dnf command not found"
    echo "Got: $result"
fi

# ---- Test 3: gentoo-ebuild install format ----
echo "=== Test 3: gentoo-ebuild install format ==="
write_system_toml "gentoo-ebuild"
result=$(run_pm install firefox)
if echo "$result" | grep -q "emerge --ask firefox"; then
    echo "PASS: correct emerge command generated"
else
    echo "FAIL: expected emerge command not found"
    echo "Got: $result"
fi

# ---- Test 4: apt-pkg install format ----
echo "=== Test 4: apt-pkg install format ==="
write_system_toml "apt-pkg"
result=$(run_pm install firefox)
if echo "$result" | grep -q "apt-get update && apt-get install -y --no-install-recommends firefox"; then
    echo "PASS: correct apt command generated"
else
    echo "FAIL: expected apt command not found"
    echo "Got: $result"
fi

# ---- Test 5: xbps-pkg install format ----
echo "=== Test 5: xbps-pkg install format ==="
write_system_toml "xbps-pkg"
result=$(run_pm install firefox)
if echo "$result" | grep -q "xbps-install -y firefox"; then
    echo "PASS: correct xbps command generated"
else
    echo "FAIL: expected xbps command not found"
    echo "Got: $result"
fi

# ---- Test 6: zypper-pkg install format ----
echo "=== Test 6: zypper-pkg install format ==="
write_system_toml "zypper-pkg"
result=$(run_pm install firefox)
if echo "$result" | grep -q "zypper install -y firefox"; then
    echo "PASS: correct zypper command generated"
else
    echo "FAIL: expected zypper command not found"
    echo "Got: $result"
fi

# ---- Test 7: pkgsrc install format ----
echo "=== Test 7: pkgsrc install format ==="
write_system_toml "pkgsrc"
result=$(run_pm install firefox)
if echo "$result" | grep -q "pkgin install firefox"; then
    echo "PASS: correct pkgin command generated"
else
    echo "FAIL: expected pkgin command not found"
    echo "Got: $result"
fi

# ---- Test 8: unknown format rejected ----
echo "=== Test 8: unsupported format ==="
write_system_toml "nix-pkg"
result=$(run_pm install firefox)
if echo "$result" | grep -q "Unsupported package manager format"; then
    echo "PASS: unsupported format rejected"
else
    echo "FAIL: expected rejection"
    echo "Got: $result"
fi

echo "=== All package‑manager tests completed ==="
