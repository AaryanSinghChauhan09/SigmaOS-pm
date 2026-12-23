# SigmaOS-pm — Status, Connections & AI Agent Development Rules

> **Last Inspected:** 2026-12-08 | **Component ID:** `sigmaos-pm` | **License:** `GPL-3.0-or-later`

## 1. Current Working Status

- **Description:** Universal package manager dispatcher for SigmaOS. Delegates to the system's native package manager (apt, dnf, pacman, emerge, xbps, zypper) while tracking installs in the SigmaOS solver DB.
- **Working State:** **Implemented & Tested**
- **Component Metadata:** Name `sigmaos-pm` · Version `0.1.0` · Kind `package_manager` · Category `sigmaos`
- **Declared Maturity:** `Stable` | **Active Registry (`COMPONENTS-ACTIVE.toml`):** No
- **Test Evidence:** Unit tests passing
- **Next Milestone:** Integration testing
- **Primary Language & Build:** `Shell / Config` (no build manifest)
- **Codebase Footprint:** 5 source file(s), 338 non-empty LOC, 3 dedicated test file(s), Unit/Inline Tests: Yes
- **CI Workflows:** `ci.yml`
- **Git State:** Branch `main` · Remote `https://github.com/AaryanSinghChauhan09/SigmaOS-pm.git` · Last Commit: `e4072db (2026-12-07) ci: add least-privilege permissions, concurrency, timeout` · Dirty Paths: 2

## 2. Connection Status (SigmaOS Fleet Interconnectivity)

- **Provides:** package_manager
- **Consolidation / Suite Status:** Standalone (not part of a consolidated suite in `CONSOLIDATION.toml`)
- **Fleet Control Plane (`SigmaOS`):** `tools-sigmaos.sh` Present · `AGENTS.md` Present · `COMPONENTS.toml` Registered
- **GitHub Wiki Staging (`wiki/`):** Present & Clean
- **Reverse Dependents (0):** None
- **Declared Dependencies (1, 0 unresolved):**
- `SigmaOS-system` -> Resolved to sibling `SigmaOS-system` (Maturity: `Implemented`, LOC: 535)

## 3. AI Agent Rules for Future Development

### 3.1 Core SigmaOS Engineering Rules (Mandatory)

- **No Demo & No Stub:** Every scaffold or placeholder must be upgraded to real, tested, production-ready code. Never leave `todo!()`, `unimplemented!()`, or dummy outputs.
- **SigmaOS Identity Only:** Shipped code, comments, UI strings, and docs must carry SigmaOS identity only — never reference upstream/external project names in shipped code or UI.
- **Verification Gate:** Before marking any change done:
  - Run `bash -n` on every shell script and enforce `set -euo pipefail`.
- **Testing Standard (AAA + FIRST):** Write Fast, Isolated, Repeatable, Self-Validating, Timely tests using Arrange-Act-Assert, including deterministic failure-path tests.
- **Security & Git Hygiene:** Single `main` branch (feature branches only for tested work, merged after tests pass). Never commit secrets/keys/tokens; use env vars or SigmaOS secret manager. Maintain `GPL-3.0-or-later` licensing and SOLID/DRY/KISS/YAGNI principles.
- **Registry Sync:** Keep `COMPONENT.toml` truthful and run `make verify` in `SigmaOS` when changing `[contract]` `provides` or `depends_on`.

### 3.2 Domain-Specific Rules (Package Management, Build Systems & ISO/Installer)

Architectural and reliability patterns inspired by mature open-source components in this domain:

- **Comparable Open-Source Inspirations:** pacman & libalpm (atomic package transactions & lockfiles); Nix & Cargo (reproducible, content-addressed build graphs); archiso & Calamares (live-ISO pipelines & defensive installers).

- Guard all destructive disk/package operations behind explicit `--dry-run` / confirmation checks and transaction lockfiles.
- Verify cryptographic signatures/checksums before extracting or installing artifacts; fail closed on mismatch.
- Keep builds reproducible and chroot-clean without relying on host-mutable global state.
- Validate shell pipelines with `bash -n`, `set -euo pipefail`, and QEMU/container smoke tests where applicable.

## 4. Future Development Plan (Open-Source Inspired Roadmap)

### 4.1 Immediate Actions (Stabilize & Verify)

- [ ] Deliver declared next milestone: Integration testing.

### 4.2 Architecture & Feature Roadmap (Package Management, Build Systems & ISO/Installer)

1. Implement atomic, lockfile-guarded transactions with pre/post-transaction hooks and rollback snapshots (pacman/Nix pattern).
2. Enforce cryptographic signature + SHA-256/BLAKE3 manifest verification across all build and install pipelines.
3. Wire reproducible chroot/container builds and QEMU boot/install smoke tests into CI.

### 4.3 Debian-Track Readiness (Debian/Mint-style stability)

On the Debian track, `sigmaos-pm` must delegate to `apt`/`dpkg` (never pacman on Debian targets):

1. **Signed publish** — `.deb` packages built by `scripts/build-deb.sh` must be ingested into the `trixie-sigmaos` reprepro suite via `SigmaOS-pkgs-deb/scripts/publish-deb.sh`, signed with a maintainer-held GPG signing key (`SIGMAOS_DEB_SIGN_KEY` from CI secrets, never committed).
2. **Repo hosting** — the suite served over HTTPS and referenced via `SIGMAOS_DEB_REPO_URL` when building the Debian live image.
3. **Installed-system verification** — `apt install sigmaos-pm` on a clean trixie system; `piuparts` install/upgrade and `autopkgtest` smoke (`--help`, exit codes) green in CI.
4. **Parity upkeep** — verify `sigmaos-pm` dispatches correctly to `apt`/`dpkg`/`apt-get` on Debian point releases; bump `COMPONENT.toml` `next_milestone` when a gate flips.

### 4.4 Maintenance & R&D (Debian-like stability)

- Track Debian `apt`/`dpkg` stable releases and backport safe dispatch semantics compatible with SigmaOS identity.
- Maintain a compatibility matrix: every `sigmaos-pm` subcommand vs. Debian `apt` reference behavior, with exit-code fidelity notes.
- Regression watch: run dispatch tests on every Debian point release in CI; record results in `wiki/Regression-matrix.md`.
- Research: atomic dispatcher transactions (stage → verify → commit → rollback on failure).

<!-- sigmaos-whats-next:begin -->

## What's next

- **Declared maturity:** `Stable`
- **Next milestone:** Integration testing
- **Test evidence:** Unit tests passing
- Declared next milestone: Integration testing
- Regression-watch: keep parity audits green, respond to fleet issues, and document behavior changes in `wiki/`.
- Agent entry points: `AGENTS.md` (rules), `STATUS.md` (current state + fleet connections), `COMPONENT.toml` (contract), `wiki/` (full docs).

<!-- sigmaos-whats-next:end -->
