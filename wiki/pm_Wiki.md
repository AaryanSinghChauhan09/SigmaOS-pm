# SigmaOS-pm Component Wiki

Universal package manager dispatcher for SigmaOS — delegates to the system's native package manager (apt, dnf, pacman, emerge, xbps, zypper) while tracking installs in the SigmaOS solver DB

## Overview

SigmaOS-pm is a SigmaOS component. **Kind:** package_manager · **Category:** sigmaos

**Provides:** `package_manager`

**Depends on:** (none)

**License:** GPL-3.0-or-later · **Maturity:** Stable

**Test evidence:** Unit tests passing

## Engineering principles

SigmaOS components follow fleet-wide rules: single responsibility,
fail-fast errors, secure defaults, SOLID/GRASP, DRY/KISS/YAGNI,
AAA + FIRST testing, SigmaOS identity only, GPL-3.0-or-later, and
`#![forbid(unsafe_code)]` outside kernel/driver modules.

## Development & verification

Run the build/test/lint gates before committing:

```sh
cargo build
cargo test
cargo clippy -- -D warnings
cargo fmt --check
```

See `AGENTS.md` and `COMPONENT.toml` for the full contract and agent rules.

## Roadmap

**Next milestone:** Integration testing

## Debian-Track Readiness (Debian/Mint-style stability)

On the Debian track, `sigmaos-pm` must delegate to `apt`/`dpkg` (never pacman on Debian targets):

- [ ] Signed `.deb` publish into `trixie-sigmaos` via `SigmaOS-pkgs-deb/scripts/publish-deb.sh` (maintainer GPG key `SIGMAOS_DEB_SIGN_KEY` from CI secrets).
- [ ] Repo served over HTTPS at `SIGMAOS_DEB_REPO_URL`; referenced when building the Debian live image.
- [ ] Installed-system verification on clean trixie: `apt install sigmaos-pm`; `piuparts` install/upgrade and `autopkgtest` smoke (`--help`, exit codes) green in CI.
- [ ] Verify `sigmaos-pm` dispatches correctly to `apt`/`dpkg`/`apt-get` on Debian point releases; bump `COMPONENT.toml` `next_milestone` when a gate flips.

## Maintenance & R&D (Debian-like stability)

- Track Debian `apt`/`dpkg` stable releases and backport safe dispatch semantics compatible with SigmaOS identity.
- Maintain a compatibility matrix: every `sigmaos-pm` subcommand vs. Debian `apt` reference behavior, with exit-code fidelity notes.
- Regression watch: run dispatch tests on every Debian point release in CI; record results in `wiki/Regression-matrix.md`.
- Research: atomic dispatcher transactions (stage → verify → commit → rollback on failure).

## See Also

- [Home](Home.md)
- [SigmaOS connector](https://github.com/AaryanSinghChauhan09/SigmaOS) — fleet registry and hub

---

*This page summarizes registry metadata; implementation details are established from the component repository's source, CI, and release evidence.*
