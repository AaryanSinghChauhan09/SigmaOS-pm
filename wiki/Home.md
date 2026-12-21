# SigmaOS-pm

Universal package manager dispatcher for SigmaOS. Delegates to the system's native package manager (apt, dnf, pacman, emerge, xbps, zypper) while tracking installs in the SigmaOS solver DB.

## Overview

`SigmaOS-pm` — Universal package manager dispatcher for SigmaOS. Delegates to the system's native package manager (apt, dnf, pacman, emerge, xbps, zypper) while tracking installs in the SigmaOS solver DB. It follows the fleet-wide
engineering principles: single responsibility, fail-fast errors, secure
defaults, AAA-tested code, and SigmaOS identity only.

## Component Contract

See `COMPONENT.toml` for the machine-readable contract (`provides`,
`depends_on`, maturity). See `AGENTS.md` for agent/contributor rules.

## See Also

- [SigmaOS](https://github.com/AaryanSinghChauhan09/SigmaOS) — fleet connector and registry
