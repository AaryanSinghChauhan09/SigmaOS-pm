# SigmaOS-pm

Universal package manager dispatcher for SigmaOS. Delegates to the system's native package manager (apt, dnf, pacman, emerge, xbps, zypper) while tracking installs in the SigmaOS solver DB.

## Overview

`SigmaOS-pm` — Universal package manager dispatcher for SigmaOS. Delegates to the system's native package manager (apt, dnf, pacman, emerge, xbps, zypper) while tracking installs in the SigmaOS solver DB. It follows the fleet-wide
engineering principles: single responsibility, fail-fast errors, secure
defaults, AAA-tested code, and SigmaOS identity only.

## Component Contract

See `COMPONENT.toml` for the machine-readable contract (`provides`,
`depends_on`, maturity). See `AGENTS.md` for agent/contributor rules.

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

- [SigmaOS](https://github.com/AaryanSinghChauhan09/SigmaOS) — fleet connector and registry
