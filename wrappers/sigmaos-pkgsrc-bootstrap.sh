#!/usr/bin/env bash
# sigmaos-pkgsrc-bootstrap.sh – bootstrap NetBSD pkgsrc for SigmaOS
# This script is intended for advanced users who want a pkgsrc‑based
# package manager on a SigmaOS rootfs (e.g., on Alpine musl or a custom build).
# It downloads the pkgsrc.tar.xz snapshot, extracts it, and sets up the
# required environment variables.
set -euo pipefail

PKGSRC_URL="https://cdn.netbsd.org/pub/pkgsrc/current/pkgsrc.tar.xz"
PKGSRC_DIR="$HOME/pkgsrc"
TARBALL="/tmp/pkgsrc.tar.xz"

echo "=== PKGSRC bootstrap for SigmaOS ==="

# 1. Download the latest pkgsrc snapshot
echo "Downloading pkgsrc snapshot..."
curl -fsSL "$PKGSRC_URL" -o "$TARBALL" || {
    echo "ERROR: failed to download pkgsrc snapshot"
    exit 1
}

# 2. Extract to a permanent location
echo "Extracting pkgsrc..."
mkdir -p "$PKGSRC_DIR"
tar -xJf "$TARBALL" -C "$PKGSRC_DIR" --strip-components=1 || {
    echo "ERROR: failed to extract pkgsrc"
    exit 1
}

# 3. Set environment variables
echo "Configuring environment..."
export PKGSRC=$PKGSRC_DIR
export PATH="$PKGSRC_DIR/usr/bin:$PATH"
# add to make.conf wrapper if needed
echo "PKGSRC=$PKGSRC_DIR" >> "$PKGSRC_DIR/mk/bsd.pkg.mk" 2>/dev/null || true

# 4. Quick verification
echo "Running 'pkgin search' (if pkgin available)..."
if command -v pkgin &>/dev/null; then
    pkgin update || echo "pkgin update skipped"
else
    echo "pkgin not yet configured – run 'make -C $PKGSRD_DIR bootstrap' later."
fi

echo "=== PKGSRC bootstrap complete ==="
echo "You can now use pkgsrc commands, e.g.:"
echo "  pkgin install <package>"
echo "Or use 'make install' from the pkrsrc tree."