# Dotfiles v2 Core Specification

## Upfront Technical Spike

The original exhaustive spike was a time-boxed, disposable experiment to determine safe Chezmoi lifecycle and confinement, unmanaged handover invariance, Git identity fail-safe mechanics, platform filtering, the core shell baseline, and host rollback/Stow coexistence. It used a separate disposable clone or worktree, temporary HOME plus all relevant temporary XDG configuration, cache, state, and data directories, explicit Chezmoi source/configuration/destination, isolated `ZDOTDIR`, sanitized environment, and fixtures only. It installed no packages, changed no live configuration, pushed nothing, and deleted the prototype after capturing findings. The pragmatic closure below permits isolated core implementation while the original exhaustive acceptance gates remain downstream.

The spike deliverable is reproducible commands, results, limitations, and decisions—not production code. It must discover or validate supported Chezmoi source, configuration, destination, and state controls; test the repository-controlled lifecycle rules; and establish the phase-one performance budget and integration evidence needed below.

**Spike status (2026-08-12): PRAGMATIC GO for tool selection and core
direction only.** Manual evidence supports selecting Chezmoi `2.72.0` and
proceeding to implementation of the confined, files-only core in an isolated
workspace. This is not satisfaction of the original exhaustive spike-go
criteria and does not certify live-host invariance, publication safety, or
real-host/Stow adoption. It supersedes the prior NO-GO only for tool selection
and core direction; the historical plan notes remain unchanged.

The following are deferred downstream implementation/integration acceptance
gates: the exhaustive Git system/global/ambiguous precedence matrix and
legacy-global handling; real interactive initialization/enrollment persistence;
detailed permission, symlink, and failure-rollback cases; precise Linux
timing; the orchestrator-owned live baseline/final invariance audit;
publication secret/history scanning; and real-host/Stow adoption preflight and
rollback. Implementation may begin in an isolated workspace, but publication
and host adoption remain blocked until their respective gates pass.

## Problem Statement

The existing public repository main branch uses Stow, zinit, Starship, and Brewfiles. It is a working legacy system and must remain untouched while this specification is developed. Dotfiles v2 needs a safer, portable foundation that can serve owned machines without exposing private, corporate, secret, or host-specific material in a public repository.

The design must support a work macOS workstation in a work realm, a personal macOS workstation in a personal realm, a home Raspberry Pi Linux server in a personal realm, a future owned Linux VM/server/devbox, and a future Omarchy Linux workstation in a personal realm. Foreign transient SSH hosts are unmanaged. The work Mac is the primary and highest-value design target and the current authoring machine, but its live setup must not be modified first. The first proving evidence is an isolated temporary HOME and then a personal Mac trial; successful work-Mac adoption is required for eventual completion.

The public v2 source and v2 history must never contain work specifics, private material, or credentials. Legacy public history remains historical state; the existing public history was checked without detected secrets. An orphan branch does not erase history. If any credential is found in public history, stop publication, privately triage, revoke or rotate it, and sanitize history as a separate incident before proceeding. Credential values must never appear in this specification, issues, prompts, templates, history, or logs. The current live `.zshrc` was reported to contain plaintext live-looking `NPM_TOKEN`, `GITHUB_TOKEN`, and another person's `DD_API_KEY`; their values are omitted. Rotation or revocation remains a strong recommendation and residual-risk warning, not an immediate specification blocker absent a finding in public history.

## Solution

Dotfiles v2 will later be developed as an orphan branch in the same repository. Legacy content will be preserved and tagged, and the default branch will not change until parity is established. The public main branch remains untouched during specification work.

The first specification scope is only the mechanism for a Chezmoi skeleton, a fast portable core, generic Git behavior, and their tests. It is a files-and-configuration scope: it does not install packages. Chezmoi is a manager only on persistent owned hosts. Foreign or transient hosts receive nothing. Core application manages files only and never installs packages.

The core is selected and applied using independently detected properties:

- OS is auto-detected.
- Role is workstation, server, or devbox.
- Realm is personal or work.
- Terminal emulator is a runtime capability, not a profile axis.
- Enrollment is persistent managed or transient unmanaged.
- Phase-one toggles are optional-layer selections, not another axis; there is no `full` selection in phase one.

Interactive first initialization stores local profile choices. The profile schema has valid values `os=macos|linux`, `role=workstation|server|devbox`, `realm=personal|work`, and `enrollment=persistent|transient`; OS is auto-detected, while the safe defaults are `role=workstation`, `realm=personal`, and `enrollment=transient`. Phase one has no `full` selection: it has only the core and its phase-one toggles. Initialization also has a documented noninteractive form for tests and automation, preserves existing choices on re-application, and supports explicit reconfiguration. A local `realm=work` (or equivalent generic boolean/profile choice) may enable generic handover points only; it must never encode or select employer-specific data.

The universal core consists of a tiny POSIX `.profile`, a minimal `.zprofile`, guarded modular native-Zsh interactive setup, portable generic Git behavior, and an optional unmanaged local loader. It has no startup output, networking, or dependency on Chezmoi, Homebrew, mise, SDKMAN, Starship, tmux, Ghostty, Warp, or plugin managers. It provides a POSIX profile plus enhanced Zsh, with no enhanced Bash. No Zsh plugins are introduced initially, and zinit is not migrated.

Public source and v2 history must never contain private, corporate, secret, or host-specific material, whether encrypted or ignored. Prohibited public content includes employer, company, or organization names; organization-directory mappings; repository URLs; Git identities or email addresses; certificates; proxies; VPN details; identifying internal package registries, sources, or package names; credentials; work aliases or functions; internal tool configuration or instructions; work-only OpenCode or MCP configuration; and host-specific work details. “Local/private” is not a repository layer. The framework defines clear, documented, optional handover points to unmanaged local configuration that may contain any work-specific content. Unmanaged local targets include `~/.config/shell/local.zsh`, `~/.config/shell/secrets.zsh` (or an implementation-selected equivalent that remains distinct from managed files), `~/.config/git/identity-personal.inc`, `~/.config/git/identity-work.inc`, and a local Git routing map.

The enforceable lifecycle guarantee is repository-controlled: handover targets never appear in source or target state; no exact ancestor directory that could delete them is managed; there is no recursive add, re-add, or import of HOME; and no phase-one script, template, or external enumerates or reads handovers. Supported apply and update commands are documented by the spike, with before/after fixture hashes. Shell or Git runtime sourcing is distinct from repository-controlled lifecycle operations. Those operations do not create, template, inspect, secret-scan, migrate, back up, or overwrite handover content. Managed configuration may only conditionally source, include, or call those paths. Missing handover files are silent and valid; contents, lifecycle, and permissions are locally or corporately owned.

Credential delivery is hybrid and runtime-scoped by default. Supported CLIs use 1Password Shell Plugins. Project files contain only `op://` references and are run explicitly with `op run`. `op inject` is reserved for software that requires a generated configuration file, and generated output is restrictive, temporary, and ignored. Shell startup never invokes `op`, sign-in, read, inject, or run. Exceptional ambient global exports require an explicit named allowlist and reside in an unmanaged plaintext file with mode 0600. Arbitrary personal or work secrets are never global. Personal and corporate 1Password vault boundaries remain separate, and CI service-account tokens never enter dotfiles.

Git retains organization-named clone directories. Public generic configuration exposes only a local Git routing-map include point. All organization directory mappings, including personal mappings where they reveal undesired details, live locally; the public repository contains absolutely no work organization names. The local map assigns directory globs to personal or work unmanaged identity includes. The spike must decide and test the Git identity policy: system/global, repository-local, and environment identity precedence; legacy global identity treatment during adoption; and mapped success plus unmapped fail-safe behavior for every supported precedence scenario. `user.useConfigOnly=true` is a required candidate/control to test, not by itself a pre-decided guarantee. The final implementation acceptance policy is set from those findings. The design must not require a personal/work literal directory structure.

Phase-one acceptance records a core-only baseline and uses a measurable budget selected and validated by the spike. The former full-developer median below 150 ms is a future target deferred to the developer/presentation specification, not a phase-one gate. Correctness, no output, and no networking are more important than micro-optimizing. SDKMAN and mise are outside this first specification.

## User Stories

1. As the maintainer of a public dotfiles repository, I want the existing main branch left untouched while v2 is specified, so the known-good legacy system remains available.
2. As a spike owner, I want a time-boxed disposable experiment before implementation, so Chezmoi lifecycle, confinement, shell, Git, platform, and rollback decisions are evidence-based.
3. As a maintainer, I want v2 to have an orphan-branch migration path with legacy preservation and tagging, so history and rollback remain clear.
4. As a release owner, I want the default branch unchanged until parity is demonstrated, so users are not switched prematurely.
5. As a work-Mac author, I want to author v2 safely without changing my live setup first, so experimentation cannot disrupt my highest-value machine.
6. As a work-Mac author, I want all HOME, XDG, ZDOTDIR, Chezmoi, and identity inputs isolated, so clean tests cannot affect live state.
7. As a maintainer, I want public source and v2 history scanned without exposing values, so publication stops if a credential is discovered.
8. As a personal-Mac user, I want to act as the safer proving ground after disposable testing, so defects can be found before work-Mac adoption.
9. As a work-Mac user, I want fixes and rollback exercised before adoption, so eventual rollout is reversible.
10. As an adoption owner, I want successful work-Mac adoption to be part of overall completion, while treating temporary HOME and personal Mac as the first evidence.
11. As an owner of a persistent workstation, server, or devbox, I want Chezmoi to manage the core only when the host is owned and persistently enrolled.
12. As a user on a foreign transient SSH host, I want no dotfile management or enrollment, so the host remains unaffected.
13. As a user, I want OS detected automatically, so the same mechanism can select compatible behavior on macOS and Linux.
14. As a user, I want role and realm represented independently, so workstation/server/devbox and personal/work choices do not become tangled.
15. As a terminal user, I want terminal emulators treated as runtime capabilities, so Ghostty, Warp, SSH, and xterm-256color do not require separate shell profiles.
16. As a first-time user, I want interactive and documented noninteractive initialization to store local profile choices, so later application is repeatable without exposing those choices publicly.
17. As a shell user, I want a tiny POSIX profile and minimal login Zsh profile, so basic environments work portably.
18. As a Zsh user, I want guarded modular interactive setup, so enhanced behavior is available without unsafe startup assumptions.
19. As a Bash user, I want no enhanced Bash layer introduced, so the core remains deliberately narrow.
20. As a user without optional tools, I want shell startup to remain error-free and quiet, so missing Homebrew, mise, SDKMAN, Starship, tmux, Ghostty, Warp, and plugin managers are harmless.
21. As a shell user, I want no repository-managed startup network activity or credential commands, so opening a shell is private and predictable regardless of separately observed system startup files.
22. As a public-repository maintainer, I want no Zsh plugins initially and no zinit migration, so plugin complexity is not part of the core.
23. As a public-repository maintainer, I want private, corporate, secret, and host-specific content excluded even when encrypted or ignored, so repository visibility cannot be mistaken for protection.
24. As a public-repository maintainer, I want employer-specific names, mappings, URLs, identities, infrastructure details, and work configuration categorically excluded, so `realm=work` cannot leak work specifics.
25. As a work user, I want a generic realm choice to enable only documented handover points, so local work configuration remains locally or corporately owned.
26. As a user with local customization, I want unmanaged local shell and Git targets preserved, so local values survive managed application.
27. As a user, I want repository-controlled lifecycle operations never to create, inspect, scan, migrate, back up, or overwrite unmanaged handover targets, so local work content cannot be exposed or destroyed.
28. As a user without handover files, I want their absence to be silent and valid, so the public core works without local customization.
29. As a credential owner, I want supported CLI credentials delivered through 1Password Shell Plugins at runtime, so they are not ambient dotfile secrets.
30. As a project user, I want explicit `op run` with files containing only `op://` references, so project execution is deliberate and reviewable.
31. As a tool that requires generated configuration, I want restrictive temporary or ignored output from `op inject`, so unavoidable material has a narrow lifetime and boundary.
32. As a security owner, I want named exceptions for ambient exports in a mode-0600 unmanaged file, so global credentials are rare, explicit, and reviewable.
33. As a user of separate personal and corporate vaults, I want those boundaries retained, so credentials are not cross-scoped.
34. As a CI owner, I want service-account tokens excluded from dotfiles, so automation credentials remain in CI controls.
35. As a Git user, I want organization-named clone directories preserved, so existing repositories do not need renaming.
36. As a Git user, I want the public config to expose only a local routing-map include point, so all organization mappings and identities remain local.
37. As a Git user outside a mapped root, I want Git to fail rather than choose a fallback identity, so an accidental commit cannot use the wrong identity.
38. As a maintainer, I want no required personal/work literal directory structure, so users can retain their own filesystem organization.
39. As a laptop user, I want a spike-validated core-only startup budget, so the phase-one system remains responsive without prematurely gating future developer layers.
40. As a maintainer, I want current aliases, functions, and configuration inventoried and classified before migration, so nothing organic is silently preserved.
41. As a maintainer, I want organic content migration deferred and selective, so only explicitly classified core or later-layer content is carried forward.
42. As a tester, I want behavior observed after applying into an isolated temporary HOME, so tests validate user-visible results rather than template internals.
43. As a tester, I want public-source absence, handover survival, and silent missing-handover behavior verified with fixtures only, so no real work data is required.
44. As a tester, I want repeated file-only application to be idempotent, so reruns do not create drift.
45. As a tester, I want unmanaged files to survive unchanged, so safety boundaries are demonstrable.
46. As a tester, I want interactive, login, and noninteractive shell behavior checked, so shell mode differences do not hide defects.
47. As a tester, I want POSIX profile safety and no-output/no-network guarantees checked, so startup remains portable and quiet.
48. As a tester, I want generic Git routing checked for every spike-selected precedence scenario, so mapped identities succeed and unmapped identity fails safely.
49. As a tester, I want macOS/Linux filtering checked, including that Linux receives no macOS configuration or Homebrew behavior.
50. As a terminal user, I want Ghostty, Warp, SSH, and xterm-256color behavior tested without terminal-specific shell configuration, so portability is real.
51. As a security reviewer, I want staged-diff and branch-history scans plus manual review before push, so both new and migrated material are covered.
52. As a rollout owner, I want rollback documented and exercised, so failure recovery is part of acceptance.

## Implementation Decisions

The first implementation phase is limited to the Chezmoi skeleton, portable core, generic Git behavior, and tests. Package manifests and installation are not included. The OS, role, realm, terminal capability, and enrollment axes remain distinct. Phase one has only the core and explicitly documented phase-one toggles; it has no inactive `full` concept.

The public repository contains no work specifics. A generic realm choice may enable only documented, optional handover points. Supported repository-controlled lifecycle operations must enforce the handover guarantee stated in the Solution: handover targets are absent from source and target state, no exact ancestor is managed, HOME is never recursively added, re-added, or imported, and no phase-one script, template, or external enumerates or reads them. Managed files may conditionally source, include, or call those unmanaged paths. Runtime shell or Git sourcing is distinct from Chezmoi inspection. Missing handover files are silent and valid, and their contents, lifecycle, and permissions are locally or corporately owned. The local routing map and identity includes are never public repository content. Public generic Git configuration exposes only the local routing-map include point; all organization mappings, including personal mappings when appropriate, live locally. Work organization names are not published.

Phase one is file-only: deterministic target files and templates only. Run scripts and externals are explicitly prohibited, as are package, network, or other provisioning mechanisms. For future context only, Homebrew is machine software; mise owns project runtimes and may provide an optional developer profile, project configuration, and minimal globals; SDKMAN may coexist and lazy-load for legacy JVM use but must never jointly own the same tool; wrappers are preferred. Starship, tmux, Ghostty, and Warp are optional presentation concerns, with Warp shell-neutral. OpenCode configuration is entirely deferred and later imported selectively, never wholesale.

Adoption uses a separate clone or worktree so switching to an orphan branch cannot break Stow symlink targets. Host preflight inventories managed files, backups, permissions, symlinks, ownership overlap, and legacy global Git identity. Any overlapping Stow ownership is prohibited; Stow is selectively disengaged before Chezmoi owns a target, and restoration and rollback are exercised. Stow is not retired globally. The spike decides the detailed Git identity policy, including whether and how legacy global identity is handled during adoption; implementation follows those findings rather than assuming a fallback or precedence.

Existing aliases, functions, and configuration must be inventoried before any later migration and classified as core, optional, private, or obsolete. None is preserved automatically. Organic content migration is a later phase. Any work-specific aliases, functions, internal instructions, tool configuration, or future work-only OpenCode/MCP configuration must use local handover rather than this repository.

The reported live-looking token lines are omitted without reproducing their values. Delivery planning is separate from this core specification. Rotation or revocation is a strong recommendation and residual-risk warning, not an agreed immediate blocker to specification completion.

## Testing Decisions

The highest-value testing seam is observable behavior: apply Chezmoi into an isolated temporary HOME, all relevant temporary XDG configuration/cache/state/data directories, and an isolated `ZDOTDIR`, then launch shells and run Git commands against the resulting home. Chezmoi source, configuration, destination, and state are explicit or spike-discovered supported controls; identity-related environment is sanitized. System `/etc/zsh*` startup effects are measured and observed separately from repository-managed behavior. Assertions prove the real HOME and live legacy worktree remain unchanged. Tests target external behavior, not template internals.

Acceptance gates are:

- Repeated file-only apply is idempotent.
- Unmanaged files survive unchanged.
- Public-source scans find no work-specific content; handover survival and silent behavior when handover files are absent are verified with fixtures only, never real work data.
- The spike and integration gate record reproducible commands, results, limitations, lifecycle controls, and a core-only startup baseline with a measurable budget selected and validated by the spike.
- The spike has an objective go/no-go exit: reproducible pass/fail evidence exists for every investigated boundary; Chezmoi controls, profile toggles/defaults, core budget, Git precedence policy, and rollback controls are selected; parent and downstream acceptance text is updated from findings; unresolved safety behavior blocks implementation; the disposable prototype and state are removed; and assertions prove live HOME and the legacy worktree are unchanged.
- Interactive, login, and noninteractive shell behavior is correct.
- POSIX profile behavior is safe.
- Optional tools being absent produces no errors or output.
- Repository-managed startup performs no network activity or output; system startup behavior is separately observed and attributed.
- The final Git acceptance policy comes from the spike and covers `user.useConfigOnly=true` as a required candidate/control, cleared identity environment in fixtures, system/global, repository-local, and environment precedence, legacy global identity adoption treatment, and mapped success plus unmapped fail-safe behavior for every supported precedence scenario.
- macOS/Linux filtering is correct, and Linux receives no macOS configuration or Homebrew behavior.
- Ghostty, Warp, SSH, and xterm-256color environments are neutral unless real emulator testing is explicitly performed; behavior does not depend on terminal-specific shell configuration.
- A disposable Linux CI/container or equivalent Linux environment provides phase-one integration evidence alongside confined macOS evidence.
- Secret scans pass for staged diffs and branch history, followed by manual review.
- Host preflight, Stow overlap checks, selective disengagement, backups, permissions/symlinks, and restoration rollback are documented and exercised.
- Evidence progresses from temporary HOME to personal Mac, followed eventually by work-Mac adoption; successful work-Mac adoption is required for overall completion.

## Out of Scope

- Package manifests, installers, and Brew cleanup.
- mise and SDKMAN implementation.
- Starship, tmux, Ghostty, and Warp configuration.
- Pi, VM, and Omarchy enrollment beyond architectural compatibility.
- Zsh plugins and zinit migration.
- Alias migration.
- OpenCode configuration.
- Work-specific configuration of any kind, including future work-only OpenCode or MCP configuration; these use local handover points instead.
- Secret rotation execution.
- Corporate configuration.
- Changing the default branch.
- Retiring Stow.
- Actual implementation of this specification.
- Chezmoi run scripts and externals in phase one.

## Further Notes

The staged future sequence is nine tickets or equivalent stages: (1) the disposable technical spike; (2) a safe separate clone/worktree that verifies and tags preserved legacy state; (3) Chezmoi lifecycle, confinement, and profile core; (4) shell slice; (5) Git slice; (6) OS and terminal-behavior slice, with OS shell behavior depending on the shell; (7) dedicated confined macOS/Linux integration and public-publication gate; (8) personal Mac adoption with host preflight and rollback; and (9) work Mac adoption last. Legacy preservation/tag verification belongs after the spike, in the safe workspace, before production orphan authoring. Later phases can add package/developer layers, presentation, selective OpenCode imports, and carefully classified organic content, while retaining the core boundaries.

Legacy rollback means retaining the tagged legacy state and the ability to restore the legacy branch/configuration and Stow ownership on a host if v2 adoption fails. Separate worktrees prevent orphan-branch switching from breaking Stow symlink targets. Parity means the agreed observable legacy capabilities required for the supported user workflows are reproduced or intentionally superseded by documented v2 behavior, while safety, portability, and the stated acceptance gates also pass; parity is not an excuse to copy private, obsolete, or unclassified organic content.

1Password research is justified because the credential architecture depends on choosing current, supported behavior for Shell Plugins, explicit `op run`, and the limited `op inject` case. That research belongs to credential-delivery planning and must preserve separate personal/corporate vault boundaries, avoid startup invocation, and keep CI service-account tokens out of dotfiles. It does not expand this first files-only core scope.

### Non-normative shell references

- Alex Shepherd, [“ZSH, Oh My ZSH and Starship”](https://alexshepherd.me/posts/zsh-ohmyzsh-starship-rust/), is an illustrative community setup and a reference for later shell/presentation exploration, not a v2 dependency or prescribed procedure. Its Oh My Zsh framework and plugins, networked installers, package installation, Nerd Font assumption, and unconditional Starship initialization remain outside phase one. Transferable ideas include keeping presentation concerns in interactive Zsh, guarding optional tools, and treating fonts and terminal rendering as separate runtime capabilities; any later adoption still requires project-specific portability and startup measurements.
- LazyVim remains a later editor-layer reference, not part of the confined phase-one core or its acceptance gate.

The pragmatic core direction is agent-ready for isolated implementation, while
the original exhaustive spike gates still govern integration, publication, and
host adoption. Live personal-Mac and work-Mac adoption requires human
execution. No issue identifiers are part of this specification.
