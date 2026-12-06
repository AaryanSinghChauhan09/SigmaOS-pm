#!/usr/bin/env bash
# test_profile.sh – unit tests for sigmaos-profile-save / sigmaos-profile-load.
# Hermetic: runs against a throwaway SIGMAOS_WORK_DIR so the real
# sigmaos-work tree (system.toml, 1600+ component manifests) is untouched.
set -euo pipefail

BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SAVE="$BASE/wrappers/sigmaos-profile-save"
LOAD="$BASE/wrappers/sigmaos-profile-load"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
export SIGMAOS_WORK_DIR="$WORK"
PROFILE_DIR="$WORK/profiles"

# Minimal fixture: a system.toml and one component manifest.
cat > "$WORK/system.toml" <<'EOF'
[package_manager]
format = "arch-pkg"
EOF
mkdir -p "$WORK/SigmaOS-testcomp"
cat > "$WORK/SigmaOS-testcomp/COMPONENT.toml" <<'EOF'
[component]
name = "SigmaOS-testcomp"
version = "0.1.0"
EOF

TEST_PROFILE="testprofile-$$"

# ---- Test save ----
echo "=== Test: sigmaos-profile-save ==="
output=$("$SAVE" "$TEST_PROFILE" 2>&1) || true
echo "save output: $output"
if [[ -f "$PROFILE_DIR/${TEST_PROFILE}.tar.gz" ]] && tar tzf "$PROFILE_DIR/${TEST_PROFILE}.tar.gz" | grep -q 'system.toml'; then
    echo "PASS: profile tarball created with system.toml"
else
    echo "FAIL: profile tarball missing or invalid"
fi

# ---- Test invalid name rejected ----
echo "=== Test: profile name validation ==="
bad_out=$("$SAVE" "../escape" 2>&1 || true)
if echo "$bad_out" | grep -q "Invalid profile name"; then
    echo "PASS: path traversal rejected"
else
    echo "FAIL: invalid profile name accepted"
fi

# ---- Test load ----
echo "=== Test: sigmaos-profile-load ==="
# Mutate the fixture, then restore from the profile.
printf '[package_manager]\nformat = "zypper-pkg"\n' > "$WORK/system.toml"
cat > "$WORK/SigmaOS-testcomp/COMPONENT.toml" <<'EOF'
[component]
name = "SigmaOS-testcomp"
version = "9.9.9"
EOF
output=$("$LOAD" "$TEST_PROFILE" 2>&1) || true
echo "load output: $output"
if grep -q 'format = "arch-pkg"' "$WORK/system.toml" \
   && grep -q 'version = "0.1.0"' "$WORK/SigmaOS-testcomp/COMPONENT.toml" \
   && compgen -G "$WORK/system.toml.bak-*" >/dev/null; then
    echo "PASS: system.toml and manifest restored with backup"
else
    echo "FAIL: restore incomplete"
    cat "$WORK/system.toml"
fi

echo "=== Profile tests completed ==="
