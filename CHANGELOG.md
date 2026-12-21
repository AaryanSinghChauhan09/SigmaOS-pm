# Changelog

## Unreleased

### Added

- vendor sigmaos-work pm/profile toolchain into wrappers/ + hermetic tests (2026-12-06, `b4cc1fd`)
- prefer sigmaos-pacman over system pacman (2026-12-03, `c61dfbb`)
- Add CONTRIBUTING.md (2026-12-02, `5e2a661`)
- Add SECURITY.md (2026-12-02, `0d490a1`)
- Add docs directory (2026-12-02, `06506d4`)
- Add CHANGELOG.md (2026-12-02, `cabb511`)
- Add shell CI workflow (2026-11-30, `fa010d6`)
- Add missing component files (2026-11-30, `c119e4a`)
- add tools-sigmaos.sh interconnect tool (2026-11-29, `8146b29`)
- Implement sigmaos-pm package manager dispatcher (2026-11-29, `8c4c5a6`)

### Fixed

- Fix track_install to use correct pkg-solver syntax (2026-11-29, `f5ceca9`)

### Changed

- quote package args before eval; DEBIAN_FRONTEND=noninteractive for apt-get (2026-12-06, `7f02e67`)
