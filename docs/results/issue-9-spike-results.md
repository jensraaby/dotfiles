# Issue #9 spike results

## Disposition

**Status: PRAGMATIC GO (tool selection and core direction only).** The
manually completed 2026-08-12 closure supports selecting Chezmoi and proceeding
to implementation of the confined, files-only core. It is not satisfaction of
the original exhaustive spike-go criteria. In particular, it does not certify
live-host invariance, publication safety, host adoption, or completion of every
planned acceptance boundary. The orchestrator owns validation and any
downstream acceptance decision.

This pragmatic GO supersedes the prior NO-GO disposition only for tool
selection and the core implementation direction. It does not rewrite the
historical failed-attempt or prior NO-GO records in the plan.

## Scope and run record

- Manual evidence date: 2026-08-12.
- Evidence used entirely synthetic disposable paths and an offline Linux image.
- Linux image: `issue-9-spike-20260812t113200z:phase0@sha256:60cd96166768656fec10b6bc7761a54bfc4bf7eb7efa93d2ad275b7f420057e5`.
- Linux invocations used `docker run/create --network none`.
- Tool versions: Chezmoi `2.72.0`, Stow `2.4.1`, Git `2.49.1`, and Zsh
  `5.9`. Curl and cosign were absent. The image check exited `0`.
- No live HOME/content, real handovers, credentials, or work data were used.
- The original orchestrator-owned live baseline/final invariance audit was not
  performed in this manual closure.

## Commands and categories exercised

The manual closure exercised these sanitized command categories against
synthetic fixtures only:

- Offline image and tool checks, including the pinned Chezmoi/Stow versions and
  `docker run/create --network none` Linux boundary.
- Explicit Chezmoi source, configuration, destination, cache, persistent-state,
  and working-tree controls on macOS and Linux.
- `doctor --no-network`, latest-version no-network handling, and hardlink,
  symlink, and Git controls.
- File-only apply, repeat apply, managed-output inspection, drift restoration,
  force restoration, and unmanaged handover checks.
- Profile rendering, defaults, explicit reconfiguration, and invalid-value
  validation.
- Darwin/Linux filtering, synthetic Git routing and precedence, shell modes and
  terminal-neutral cases, startup timing, and temporary-target Stow ownership,
  disengagement, and rollback.

Several manual-command or harness mistakes were corrected and rerun. The
failed or false attempts are not evidence: polluted `ROOT` from shell hooks,
unsupported Docker temporary bind handling, missing Linux `HOME` or ownership,
a false invalid-profile checksum pass, the missing-handover shell exit bug, and
Linux terminal command insertion were all corrected before the results below
were accepted.

## Evidence matrix

| Boundary | macOS | Offline Linux | Accepted finding |
| --- | --- | --- | --- |
| Explicit Chezmoi controls and doctor | Pass | Pass | Source/configuration/destination/cache/state/working-tree controls worked; doctor passed. Linux had only a non-blocking vimdiff warning. Latest-version was skipped because there was no network; hardlink/symlink/Git checks passed. |
| Apply and handover lifecycle | Pass | Pass | Apply was idempotent. A present unmanaged synthetic local shell handover kept its checksum; an absent handover stayed absent and silent. `managed` output was exactly `.profile` in the initial lifecycle fixture. Drift prompted normally and was explicitly restored; `--force` restored noninteractively. |
| Profiles | Pass | Pass | OS auto-detected as `darwin`/`linux`; defaults were workstation/personal/transient. Valid explicit reconfiguration passed. Invalid role failed without changing the prior rendered target. This proves rendering and validation, not interactive enrollment persistence. |
| Platform filtering | Pass | Pass | Only platform-compatible files were selected on each platform. |
| Git routing and precedence | Pass | Pass | Mapped routing selected the fixture identity. Unmapped routing failed closed with `user.useConfigOnly=true`. Repository-local identity overrode unmapped absence; environment identity overrode repository-local identity on both platforms. Linux synthetic ownership was corrected before the valid test. |
| Shell behavior | Pass | Pass | Login used core only; interactive used core plus optional local handover; noninteractive used neither. Missing handover was silent. Ghostty, Warp, SSH, and xterm cases were terminal-neutral on both platforms. |
| Shell timing | Pass | Deferred on Linux | macOS 30-sample core startup median was 16.72 ms (minimum 12.21 ms, maximum 22.51 ms). Linux was below the coarse 10 ms timer resolution; precise measurement is deferred. |
| Stow coexistence and rollback | Pass | Not separately recorded | Directory-folded ownership at `.config` detected an ancestor symlink. Selective disengagement and restow rollback restored the exact temporary target. |

## Selected controls and policy

The evidence supports the following implementation direction:

- Select Chezmoi `2.72.0` and Stow `2.4.1` for the confined files-only core.
- Keep source, configuration, destination, cache, persistent state, and
  working-tree paths explicit rather than relying on HOME defaults.
- Use file-only lifecycle operations with unmanaged handover targets outside
  source and target state. Missing handovers are silent and valid; lifecycle
  access and runtime shell sourcing remain separate concerns.
- Keep OS, role, realm, and enrollment distinct. Auto-detect OS, default to
  workstation/personal/transient, validate explicit values, and fail invalid
  configuration without modifying the previous rendered target.
- Keep Git routing local and generic: mapped routes select the intended local
  identity, while unmapped routes fail closed with `user.useConfigOnly=true`.
  Repository-local and environment precedence observed in the fixture is
  retained for downstream implementation acceptance.
- Keep the shell core limited to login/core and interactive/optional-handover
  behavior, with no dependency on a terminal emulator and no startup access to
  a missing handover.
- Treat Stow ownership as a target-level coexistence concern. Detect ancestor
  symlink overlap, selectively disengage only the affected ownership, and
  retain reversible restow rollback.

## Learned shell fix

The initial missing-handover guard used `[ -r ... ] && source ...`, which made
an interactive bare shell exit with status `1` when the handover was absent.
The guard was corrected to an explicit `if ...; then source ...; fi`; the
missing-handover case then passed silently and successfully.

## Deferred gates and limitations

The following remain downstream implementation or integration acceptance gates:

- Exhaustive Git system/global/ambiguous precedence matrix and legacy-global
  handling.
- Real interactive initialization and enrollment-persistence behavior.
- Detailed permission, symlink, and failure-rollback cases.
- Precise Linux startup timing.
- The orchestrator-owned live baseline/final invariance audit.
- Publication secret/history scan.
- Real-host and Stow adoption preflight/rollback.

Accordingly, this record does not claim the original exhaustive spike GO. It
records a pragmatic tool-selection/core-direction GO only. Implementation may
begin in an isolated workspace, while publication and host adoption remain
blocked until their respective deferred gates pass.
