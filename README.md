# SigmaOS-pm

Universal package manager dispatcher for SigmaOS.

## Purpose

`sigmaos-pm` provides a unified interface to the host system's native package manager while tracking installations in the SigmaOS solver database. It automatically detects the available package manager and delegates commands appropriately.

## Features

- **Auto-detection** — Detects pacman, apt-get, dnf, zypper, xbps-install, pkg_add, or emerge
- **Unified commands** — `install`, `remove`, `update`, `search`, `info`, `list`
- **Solver integration** — Tracks installs in SigmaOS package solver DB
- **Health check** — `doctor` command verifies package manager availability

## Usage

```bash
sigmaos-pm install firefox        # Install package
sigmaos-pm update                 # Update system
sigmaos-pm search kernel          # Search packages
sigmaos-pm info firefox           # Show package info
sigmaos-pm list                   # List installed packages
sigmaos-pm which                  # Show detected package manager
sigmaos-pm doctor                 # Check health
```

## Supported Package Managers

Priority order (inspired by Arch/SigmaOS):

1. **pacman** — Arch Linux
2. **apt-get** — Debian/Ubuntu
3. **dnf** — Fedora/RHEL
4. **zypper** — openSUSE
5. **xbps-install** — Void Linux
6. **pkg_add** — BSD systems
7. **emerge** — Gentoo

## Wrappers & Tests

`wrappers/` contains the profile-aware per-format entry points used by the
sigmaos-work toolchain (`sigmaos-apt`, `sigmaos-dnf`, `sigmaos-zypper`,
`sigmaos-xbps`, `sigmaos-emerge`, `sigmaos-pacman`, `sigmaos-pkgsrc`,
`sigmaos-pm` dispatcher, `sigmaos-update`, `sigmaos-pkg-diff`,
`sigmaos-timeshift-integration`, `sigmaos-profile-save/load`). They resolve
their base directory from the script location or `$SIGMAOS_WORK_DIR`.

`tests/` holds the hermetic bash suites (`test_pm.sh`, `test_profile.sh`,
`test_update.sh`) — stub binaries, no real package manager is invoked.

## Integration

- Tracks installs in `~/.local/share/sigmaos/pm/installed.json`
- Integrates with `sigmaos-pkg-solver` for dependency resolution
- Compatible with SigmaOS declarative system profile

## What's next

- Declared next milestone: Integration testing
- Regression-watch: keep parity audits green, respond to fleet issues, and document behavior changes in `wiki/`.
- Agent entry points: `AGENTS.md` (rules), `STATUS.md` (current state + fleet connections), `COMPONENT.toml` (contract), `wiki/` (full docs).

## See Also

- [SigmaOS-pkg-solver](https://github.com/AaryanSinghChauhan09/SigmaOS-pkg-solver) — Dependency solver
- [SigmaOS-pkg-core](https://github.com/AaryanSinghChauhan09/SigmaOS-pkg-core) — Package database
- [SigmaOS-system-profile](https://github.com/AaryanSinghChauhan09/SigmaOS-system-profile) — Declarative configuration
