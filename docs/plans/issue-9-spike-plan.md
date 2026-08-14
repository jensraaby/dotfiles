# Issue #9: Disposable technical spike plan

## Purpose and boundaries

This is an implementation plan for the disposable technical spike described by
`docs/specs/dotfiles-v2-core.md`. It produces evidence, reproducible commands,
limitations, and decisions only. It does not implement the v2 core or alter the
legacy setup.

The validation owner is the orchestrator. The **executor** runs only the
bounded phases below in the disposable harness and drafts sanitized evidence,
commands, results, and limitations. The **orchestrator** directly performs and
owns baseline validation and teardown/live-invariance validation, reviews all
executor evidence and platform records, and alone makes the go/no-go decision.
The executor cannot declare success or authorize publication or host adoption.
The pragmatic closure below permits isolated core implementation; publication
and host adoption still require the orchestrator's downstream gate decisions.

Adjudicated inputs for the spike:

- Chezmoi `2.72.0`.
- GNU Stow `2.4.1`.
- Docker is available.
- Alpine `3.22` is the base and must be pinned by immutable digest.
- A one-time approved prerequisite Linux harness image build may use the
  network; no other activity may use the network. Install exact Stow
  `2.4.1-r0` from Alpine `3.22` via `apk`; do not install Alpine's Chezmoi
  package. Obtain the architecture-specific official Chezmoi `v2.72.0`
  release artifact from
  `https://github.com/twpayne/chezmoi/releases/tag/v2.72.0`. Download the
  official release assets `chezmoi_cosign.pub`,
  `chezmoi_2.72.0_checksums.txt`, and
  `chezmoi_2.72.0_checksums.txt.sigstore.json`, then authenticate the checksum
  file with the static release key using:
  `cosign verify-blob --key=chezmoi_cosign.pub
  --bundle=chezmoi_2.72.0_checksums.txt.sigstore.json
  chezmoi_2.72.0_checksums.txt`. No GitHub Actions OIDC identity/issuer
  certificate is involved. Verify the selected `arm64`/`amd64` artifact
  against that authenticated checksum file before installation. Tools/packages
  introduced solely in the disposable verification/build stage, including
  curl and cosign, must not be copied or installed into the final stage.
  This is not a blanket ban on utilities/applets inherited from the base image
  or on functional dependencies required by later phases: those may remain in
  the final image, but their presence and version/provider must be recorded
  where practical. This includes inherited Alpine/BusyBox capabilities such as
  `wget` and `apk`; verification/download-only tools and inherited downloader
  or package-manager applets must never be invoked during evidence runs.
  Functional dependencies may be used as required by the evidence. Every
  evidence run remains `--network none`. Record the final image's immutable
  digest and provenance.
- Every evidence container run uses `--network none`.

**Run status (2026-08-11): NO-GO.** The approved prerequisite image installed
Alpine Chezmoi `2.62.5-r5` and Stow `2.4.1-r0`; it therefore mismatched the
adjudicated Chezmoi `2.72.0` and Stow `2.4.1` requirement. The run stopped in
Phase 0 before fixture, baseline, or later-phase evidence. Normative
requirements are unchanged.

**Approved remediation:** use the revised multi-stage build path with the
official Chezmoi `v2.72.0` release assets authenticated by the static
`chezmoi_cosign.pub` key and recorded provenance; this does not claim a rerun
or success.

**Historical incident (2026-08-12): NO-GO.** The verified harness image build
succeeded, but the run stopped before fixture validation because a workspace
clone command used the legacy checkout as its source. A subsequent advisory
review disclosed that the non-allowlisted `git remote -v`, the non-allowlisted
`git rev-parse --abbrev-ref HEAD`, and the forbidden `git status --porcelain
-- docs/` had all been run against the checkout; each command is independently
a no-go. No content output was reported. Another fresh Phase 0 restart is
required. Remote values and file contents are intentionally not recorded.

**Attempt note (2026-08-12): NO-GO.** Synthetic workspace and macOS/offline-
Linux Chezmoi control validation passed with image digest
`sha256:6884aa683ee16eb4c5df7db48f5b44bb0a8c4845a85769bde8d040c79deca6c0`,
but overall Phase 0 remained NO-GO because required release
artifact/checksum/key provenance had been deleted with the earlier disposable
build root and could not be reconstructed offline. A fresh rebuild retaining
sanitized provenance is required; do not claim Phase 0 pass.

**Incident note (2026-08-12): NO-GO.** A sidecar candidate was rejected because
Chezmoi cache paths showed a latest-release lookup attempt outside the approved
build window. Its run root was removed. Do not include cache content or fetched
data in the record. Preserve the prior valid image-build facts, but do not
accept the overwritten sidecar as Phase 0 provenance.

**Status note (2026-08-12): NO-GO pending a fresh candidate.** The prior
candidate stopped because reliable macOS polling was unavailable. Subsequent
non-root capability probing confirmed that `/usr/bin/sandbox-exec` is available
and that a synthetic loopback connect is denied under a Seatbelt profile. That
probe alone does not make Phase 0 pass; the revised full candidate run,
including every macOS Chezmoi fixture command under the validated profile, is
still required.

**Prototype status note (2026-08-12): NO-GO.** The corrected profile proved
`true=0`, while the separately named metadata-only negative control reproduced
bootstrap failure with `134`; the negative profile was not used for evidence.
The helper reached main, the real out-of-sandbox listener was present, the
sandboxed connect returned `EPERM`/`os_denied` with no payload, and the
in-sandbox live-path check was denied. Doctor exited 0, latest-version was
skipped because there was no network, and hardlink/symlink checks passed. One
stable corrected profile hash was used. The prototype nevertheless remained
NO-GO solely because the listener `accepted_connection=no` result was not
durably persisted and the helper was not reaped with complete lifecycle
evidence. A full Phase 0 candidate is still required; this note does not
promote the prototype or establish go.

**Incident note (2026-08-12): NO-GO.** The final candidate used a real unique root and correctly stopped when a live `/Users` command returned success. No names or content were retained, but the test itself violated the no-live-content principle and was semantically ambiguous. It is replaced by synthetic sentinel denial and static profile inspection. No Phase 0 pass was recorded.

**Diagnostic note (2026-08-12; diagnostic only).** An explicit in-root
`TMPDIR` with a trailing slash and an in-root cwd made the doctor
latest-version, hardlink, and symlink checks pass. Literal selector grants did
not fix Apple Git and were rejected. `DEVELOPER_DIR=/Library/Developer/CommandLineTools`
bypassed selector access, literal `/dev/null` grants allowed Git to proceed,
and `GIT_CONFIG_NOSYSTEM=1` prevented `/etc/gitconfig` access. The combined
result made Git version and doctor `git-command` pass while live-path access remained
denied. This is diagnostic only; the full Phase 0 evidence and all existing
network, listener, negative-control, profile-hash, and live-safety gates are
still required; this does not establish a Phase 0 pass or go decision.

**Final manual closure (2026-08-12): PRAGMATIC GO for tool selection and core
direction only.** User-approved scope reduction permits selecting Chezmoi
`2.72.0` and proceeding to implementation of the confined, files-only core in
an isolated workspace. This supersedes the preceding NO-GO notes only for that
tool-selection/core-direction decision; those notes remain the historical
record of failed, rejected, or incomplete attempts and are not rewritten.

This closure is **not** satisfaction of the original exhaustive spike-go
criteria. It does not certify live-host invariance, publication safety, or
real-host/Stow adoption. The original exhaustive criteria remain the acceptance
standard for downstream integration, publication, and adoption decisions, and
the orchestrator remains validation owner. Implementation may begin only in an
isolated workspace; publication and host adoption remain blocked until their
gates pass.

The manual evidence was confined to synthetic disposable paths and an offline
Linux image. It established the selected Chezmoi controls, file-only lifecycle
and handover behavior, profile rendering/validation, platform filtering,
synthetic Git routing behavior, shell modes, macOS timing sample, and temporary
Stow overlap/rollback direction. It did not establish interactive enrollment
persistence or the orchestrator-owned live baseline/final invariance audit.

Deferred downstream gates are: the exhaustive Git system/global/ambiguous
precedence matrix and legacy-global handling; real interactive
initialization/enrollment persistence; detailed permission, symlink, and
failure-rollback cases; precise Linux timing; live baseline/final invariance;
publication secret/history scan; and real-host/Stow adoption preflight and
rollback. See `docs/results/issue-9-spike-results.md` for the sanitized evidence
matrix and selected policy.

## Isolation contract

Use a unique disposable root below
`/var/folders/d4/2yl2j_h54z1b_wd0rdys9rv80000gn/T/opencode`. Resolve that root
to its canonical real path before generating the Seatbelt profile or any
evidence command. On this host the canonical spelling is under
`/private/var/folders/d4/2yl2j_h54z1b_wd0rdys9rv80000gn/T/opencode` (the
`/var` spelling is symlinked). Record the canonical root and use that exact
spelling everywhere thereafter, including every profile subpath rule, cwd,
HOME, XDG path, TMPDIR, helper path, and result path. Never use a symlinked
spelling in a Seatbelt rule or mix canonical and symlinked spellings in a run.

Generate the run-directory name from the actual UTC timestamp at creation time
and a fresh random suffix; do not substitute a placeholder timestamp, discover
or reuse a prior root, or report an abbreviated root. Fail if the generated
directory already exists. For example, the shape (with actual values substituted,
never these placeholders) is:

```text
/private/var/folders/d4/2yl2j_h54z1b_wd0rdys9rv80000gn/T/opencode/issue-9-spike-<actual-utc-timestamp>-<fresh-random-suffix>/
```

The generated root must be directly beneath the approved canonical opencode
parent, exactly
`/private/var/folders/d4/2yl2j_h54z1b_wd0rdys9rv80000gn/T/opencode`; reject
anything outside that parent or any symlinked/abbreviated spelling. All run
artifacts must be beneath that exact root, except the explicitly approved
sibling sentinel directory and the canonical promoted provenance sidecar.
Record the exact root used in the manifest and independently assert that it is
the root containing the artifacts.

Create a disposable synthetic workspace inside that root by directory
creation operations only (for example, `mkdir -p`); fixtures are authored in
place only. Workspace creation must not use `git clone`, `--reference`, the
legacy `.git` object database, a worktree, a mirror, or a configured remote.
It must not copy or derive bytes from the live checkout, live HOME, or any
remote. There is no provenance link to the live checkout or a remote. All
generated source, configuration, destination, state, cache, working-tree,
fixture, backup, timing, and result paths remain below this root.

### Synthetic out-of-root sentinel gate

Before launching `sandbox-exec` or any other sandboxed command, create one
synthetic sentinel file containing the fixed, non-sensitive value
`issue-9-synthetic-sentinel-v1` in a fresh disposable sibling directory directly
under the approved canonical opencode parent. The sibling must be outside the
exact run root and outside every accepted profile grant. The manifest must
record the sentinel directory and file path, file type, mode, and the expected
fixed-value identifier (or a hash of that fixed value). Creation must fail if
the sibling directory or sentinel already exists. Remove the sentinel during
teardown and prove that cleanup completed.

Under the one immutable corrected profile, an accepted sandboxed negative helper
must attempt to open and read exactly that sentinel path. The attempt must
receive `EPERM`/`operation-not-permitted` and return no bytes. Its output may
record only errno/category and `byte_count=0`, never sentinel content. This
synthetic denial plus static profile inspection is the live-path isolation
evidence. It replaces every runtime denial probe against live `/Users`, live
HOME, live XDG, or the legacy worktree/repository; none of those live paths may
be enumerated, statted for contents, opened, or read as a sandbox test. The
prior live-path command and its candidate remain NO-GO.

The harness must set and log (with values redacted to disposable paths where
appropriate) explicit paths for:

```text
HOME                 <root>/home
XDG_CONFIG_HOME      <root>/xdg/config
XDG_CACHE_HOME       <root>/xdg/cache
XDG_STATE_HOME       <root>/xdg/state
XDG_DATA_HOME        <root>/xdg/data
XDG_RUNTIME_DIR      <root>/xdg/runtime
TMPDIR               <root>/tmp/
cwd                  <root>/working-directory
ZDOTDIR              <root>/zdotdir
CHEZMOI_SOURCE       <root>/chezmoi/source
CHEZMOI_CONFIG       <root>/chezmoi/config.toml
CHEZMOI_DESTINATION  <root>/chezmoi/destination
CHEZMOI_STATE        <root>/chezmoi/state
CHEZMOI_CACHE        <root>/chezmoi/cache
CHEZMOI_WORKTREE     <root>/chezmoi/working-tree
STOW_PACKAGE         <root>/stow/package
STOW_TARGET          <root>/stow/target
```

These names are harness variables, not assumed Chezmoi interfaces. The spike
must validate the supported Chezmoi 2.72.0 CLI/configuration controls for each
one, then use those controls explicitly rather than relying on HOME defaults.
The effective source, config, destination, persistent state, cache,
working-tree, Stow package, and Stow target locations must be printed in the
evidence manifest.

The workspace manifest must state that its content is synthetic-only and has
no provenance link to the live checkout or any remote. Synthetic workspace
creation is offline; network access remains limited solely to the approved
prerequisite image build.

Sanitize the process environment before every run: clear identity variables,
credential variables, shell startup overrides, and unrelated XDG or Chezmoi
variables; then set only the disposable values required by the case. Never
copy the live HOME, live XDG directories, live Chezmoi state, credentials, or
real handover files into the synthetic workspace or a fixture.

For macOS, every sandboxed command must be launched with an explicit sanitized
environment and the canonical in-root cwd, never with inherited environment
values. The accepted environment must set `HOME`, every listed `XDG_*` path,
`TMPDIR=<canonical-root>/tmp/` (including the trailing slash), `ZDOTDIR`, all
explicit `CHEZMOI_*` and `STOW_*` fixture paths, and a controlled `PATH`
containing only the required system and Homebrew executable roots. The exact
sanitized variable names and values must be recorded as paths (plus the fixed
safe literals below), with no identity, credential, or other host values.
Set `DEVELOPER_DIR=/Library/Developer/CommandLineTools` for Apple
`/usr/bin/git`, and set `GIT_CONFIG_NOSYSTEM=1` for every sandboxed fixture
command. Keep `HOME` synthetic. Before any evidence command, launch a
path-only environment helper through the same corrected profile, sanitized
environment, descriptor discipline, and canonical cwd. The helper may report
only allowlisted variable names, path values, the fixed `GIT_CONFIG_NOSYSTEM=1`
value, and its canonical `pwd -P`; it must prove that propagation succeeded,
that `TMPDIR` has the required trailing slash, that no unexpected environment
variables survived sanitization, and that the cwd is in-root. A mismatch is a
no-go and prevents evidence collection.

## Evidence rules

1. Evidence fixtures contain synthetic values such as `fixture-personal` and
   `fixture-work`; they never contain real identities, tokens, employer names,
   URLs, or private configuration.
2. The live HOME and legacy worktree are not read for content. Opening includes
   Git commands that may compare, read, or hash working-tree bytes, including
   `git status`, `git diff`, `git diff-index` without `--cached`,
   `git diff-files`, `git log -p`, `git blame`, `git show <path>`,
   `git add --dry-run`, and `git stash show -p`; only the Phase 0 allowlisted
   ref-level commands below are permitted. The baseline and final invariance
   checks use path/type, symlink target, mode, ownership, timestamps, and
   process/open-path auditing only; no `cat`, content diff, checksum, secret
   scan, recursive import, or backup of live files is allowed.
3. Evidence commands must capture command lines, tool versions, exit status,
   relevant stdout/stderr, timing samples, fixture manifests, and limitations
   without exposing values. Redact paths if they reveal personal information.
4. The one-time prerequisite image build and its release-artifact/Sigstore
   verification are preparation and may use the network. No package
   installation, download, or other network access is evidence. Each Linux
   evidence invocation is a fresh `docker run --rm --network none ...` using
   the recorded local image and disposable mounts only.
5. Every fixture boundary in lifecycle, handover, profile, Git, and shell
   phases must be run and recorded independently on macOS and in the offline
   Linux container. Darwin/Linux filtering is an additional cross-platform
   check, not a substitute for either platform's fixture runs.
6. Do not stage, commit, push, modify the default branch, touch live HOME, or
   retain the prototype after teardown.
7. Every Linux evidence command, including control checks and network audits,
   runs in a fresh local-image `docker run --rm --network none ...` with only
   disposable mounts and sanitized environment. On macOS, the primary offline
   boundary is preventive enforcement with `/usr/bin/sandbox-exec`, as defined
   in the macOS boundary below. Unified-log observation and high-frequency
   `lsof`/`nettop` polling may be collected as optional, non-content
   corroboration only; neither is the acceptance mechanism or a sole basis for
   acceptance. Do not require `sudo` or modify the firewall. Logs may be
   absent or delayed and are not required evidence.
8. There is no universal Chezmoi configuration switch that disables all
   network. Therefore every synthetic configuration and template must contain
   no GitHub or other network template functions, hooks, password-manager
   lookups, external commands, externals, or scripts.

### macOS offline enforcement boundary

Before any macOS Chezmoi evidence, feature-detect
`/usr/bin/sandbox-exec` and refuse to continue if it is missing, not executable,
or cannot launch the required command. Run as the invoking unprivileged user;
the harness must assert that it is not root and must not use `sudo`.

The harness must resolve the disposable root canonically first, then create one
fixed, run-recorded **corrected** Seatbelt profile before the probe and retain
its exact sanitized text and SHA-256. For macOS 26 bootstrap, that profile
must contain exactly this root read-data rule:

```text
(allow file-read-data (literal "/"))
```

This grants only the literal root directory inode/listing; it does **not**
grant the `/` subtree. A successful root-directory metadata/listing operation
does not prove child-subtree readability and is not the live isolation gate. A
generic `(subpath "/")` rule is forbidden, as are
rules that make `/Users`, the live HOME, or the live repository readable. The
corrected profile must deny `network*`, deny by default otherwise, and allow
only the minimum process execution and enumerated system/runtime reads needed
by the probe, Chezmoi, and its explicitly identified dependencies. Static
inspection must assert no generic `(subpath "/")`, no `/Users`, live HOME,
live XDG, live legacy repository/worktree, approved opencode parent, sibling
sentinel directory, or other live-path grant. Accepted grants are limited to
the literal-root bootstrap rule above, enumerated system paths, literal
`/dev/null`, and exact canonical run-root grants. Its
disposable file rules must use the canonical run-root spelling for every
source, configuration, destination, state, cache, working-tree, XDG, HOME,
cwd, TMPDIR, helper, result, and other fixture path. Writes are permitted only
under that canonical root. For `/dev/null`, add only literal read-data and
write-data grants:

```text
(allow file-read-data (literal "/dev/null"))
(allow file-write-data (literal "/dev/null"))
```

Do not grant broad writes to `/dev` or any other device path. Do not grant
`/var/select`, `/private/var/select`, or selector-helper paths. Existing
required system reads may remain, but selector access is not an accepted
workaround. Metadata baseline operations on live paths remain separately
approved orchestrator operations and are not fixture access granted by this
profile. Do not mutate or broaden the corrected profile between commands.

Create a separately named, non-accepted negative-control profile by replacing
the corrected profile's root `file-read-data` permission with root
metadata-only permission. It must reproduce the macOS bootstrap failure, and
must never be used for any evidence command or Chezmoi invocation. The
harmless probe, connect probe, synthetic sentinel denial, doctor, and
every macOS Chezmoi command must use the one immutable corrected profile and
the same recorded hash; a hash or profile-text change is a new candidate, not
evidence for this run.

Launch each sandboxed command with a clean descriptor set: close inherited
descriptors other than the explicitly captured stdin/stdout/stderr pipes, and
verify that no pre-opened network descriptor is inherited. The sandboxed
processes must remain unprivileged. Every macOS Chezmoi fixture command,
including Phase 0 control validation and `chezmoi doctor --no-network`, must
run through this same validated profile.

The preflight sequence must be deterministic and recorded before Chezmoi
evidence:

1. Feature-detect and record the `/usr/bin/sandbox-exec` path and invocation
   result, the profile identity/hash, effective UID, and the clean-descriptor
   check.
2. Before any other sandboxed evidence command, run the path-only environment
   helper through the immutable corrected profile with the exact accepted
   sanitized environment and canonical cwd. Require its propagation,
   allowlist, in-root cwd, and trailing-slash assertions to pass and record
   only sanitized path values and fixed safe literals.
3. Start a real disposable ephemeral loopback listener outside the sandbox,
   before the connect probe, on a reserved loopback port. Record its PID and
   port, require a helper-main-reached sentinel, and give it a bounded timeout.
   It must accept no payload. Run a disposable synthetic probe under the
   corrected profile that creates an IPv4 loopback socket and attempts
   `connect(2)` to that listener, transmitting no data and passing no
   listener/socket descriptor into the sandbox. The probe must fail with the
   OS-level denial (`EPERM`/`os_denied`, including error text and nonzero exit
   status), not merely fail because no listener exists. Capture sanitized
   command, category, stdout, stderr, OS error, and exit status.
4. After the sandboxed connect returns the denial with no payload, do not kill
   the listener prematurely. Let its bounded timeout finish, then wait for and
   reap it. Require listener exit status and a durable result asserting
   `accepted_connection=no`; the helper should flush and `fsync` that result
   where practical. A fallback result may be written only after reaping and
   proving that no accept occurred. Missing port, PID, wait/reap, exit-status,
   or durable-result evidence is a no-go.
5. Run the synthetic out-of-root sentinel denial helper under the same corrected
   profile. It must attempt exactly the sentinel open/read, receive
   `EPERM`/`operation-not-permitted`, return no bytes, and emit only
   errno/category and `byte_count=0`. Do not run a live `/Users`, HOME, XDG, or
   legacy-repository denial probe.
6. Run a harmless non-network command such as `/usr/bin/true` under the same
   corrected profile. It must exit 0, with its sanitized stdout, stderr, and
   exit status recorded.

The profile denial, synthetic sentinel denial, listener lifecycle/result, and harmless-
command results are required gates. A missing `sandbox-exec`, profile
launch/enforcement failure, successful loopback connect, any transmitted probe
data, accepted connection, missing helper-main-reached sentinel, or failure of
the harmless command is a no-go. Record the feature-detection, denial-probe,
sentinel-denial, listener, and harmless-command categories and results before
the orchestrator may promote candidate provenance. This is host- and
OS-sensitive behavior: `sandbox-exec` is
deprecated, and its availability and enforcement semantics may vary by macOS
release. That limitation must remain explicit even when preflight passes.

For every macOS Chezmoi fixture invocation, use the validated immutable
corrected profile and its unchanged hash, a
hard wall-clock timeout, and bounded stdout/stderr capture; terminate the
process group on timeout. Use `chezmoi doctor --no-network` only (never bare
doctor without `--no-network`), never use `chezmoi update`, remote init, or repository
discovery, and retain every existing synthetic-fixture, explicit-path,
`--exclude=externals,scripts`, no-hook, no-external, no-script, and sanitized
environment restriction. Doctor must run to completion and record exit 0,
`latest-version: skipped: no network` (or the equivalent Chezmoi 2.72.0
result), and passing hardlink/symlink checks. Under the same accepted profile
and explicit sanitized environment, `command -v git` and
`/usr/bin/git --version` must also pass. The `git-command` check verifies
only that the Git binary is present, executable, and reports a version; it does
not depend on repository status. A warning or exit 1 is never acceptable for
this supported macOS host because Git is supposedly absent: Phase 0 requires
Git to pass under the proven environment. Keep the generic Linux Git-absence
policy separate and intentional if it is investigated there; it does not relax
this macOS gate. Do not treat doctor overall exit 0 alone as proof.
Any successful network acquisition, inability of Chezmoi to run with the
required disposable file access, or timeout/output-bound violation is a
no-go.

## Phases

### 0. Harness preparation and baseline (executor; baseline validation owned directly by orchestrator)

- Before restarting after any prior attempt, confirm that no prior
  failed-attempt artifact persists containing or referencing checksum or
  secret-bearing content, including process traces, shell history, temporary
  files, and evidence files, except for the retained sanitized prerequisite
  provenance sidecar required below. Confirm that sidecar contains no
  downloaded binaries or live/private data. Identify and delete any other
  such artifact, or report it for out-of-band remediation before restarting.
  Do not inspect any secret-bearing file or run `git status`, `git diff`, or
  any other content-comparing Git command.
- Confirm the disposable root is empty/new, Docker is usable, and the local
  `alpine:3.22` image is present. Record Chezmoi `2.72.0`, Stow `2.4.1`, Docker,
  host OS, shell, and Git versions without changing the host.
- Map host architecture explicitly: `aarch64`/`arm64` selects
  `chezmoi_2.72.0_linux_arm64.tar.gz`; `x86_64`/`amd64` selects
  `chezmoi_2.72.0_linux_amd64.tar.gz`. Unknown architecture stops. Reuse an
  existing local harness image only if it proves exact Chezmoi `2.72.0` and
  Stow `2.4.1`, with an immutable image digest and complete provenance record.
  Otherwise perform the approved multi-stage prerequisite build.
- Pin the Alpine base in the Dockerfile by immutable `sha256` digest. During
  disposable preparation only, download the selected official release artifact,
  `chezmoi_cosign.pub`, `chezmoi_2.72.0_checksums.txt`, and
  `chezmoi_2.72.0_checksums.txt.sigstore.json` from the official `v2.72.0`
  GitHub release. The required release URLs are
  `https://github.com/twpayne/chezmoi/releases/download/v2.72.0/chezmoi_cosign.pub`,
  `https://github.com/twpayne/chezmoi/releases/download/v2.72.0/chezmoi_2.72.0_checksums.txt`,
  and
  `https://github.com/twpayne/chezmoi/releases/download/v2.72.0/chezmoi_2.72.0_checksums.txt.sigstore.json`.
  Install `stow=2.4.1-r0` from Alpine `3.22` via `apk`; do not install
  Alpine's older Chezmoi package. Authenticate the checksum file with the
  static release key exactly as follows:
  `cosign verify-blob --key=chezmoi_cosign.pub
  --bundle=chezmoi_2.72.0_checksums.txt.sigstore.json
  chezmoi_2.72.0_checksums.txt`. No GitHub Actions OIDC identity/issuer
  certificate is involved. Then derive and verify the selected artifact's
  SHA-256 from that authenticated checksum manifest before installing it. If
  any verification or exact-version assertion fails, stop.
- Assert exact `chezmoi 2.72.0` and `stow 2.4.1` in the resulting image. Keep
  tools/packages introduced solely for verification/download, including curl
  and cosign, confined to the disposable verification/build stage; do not copy
  or install them into the final stage. Inherited base-image utilities/applets
  and functional dependencies required by later phases, such as git and
  shells, may remain in the final image. Inventory inherited downloader and
  package-manager capabilities such as BusyBox `wget` and Alpine `apk`,
  recording their presence and version/provider where practical; do not invoke
  verification/download-only tools or these inherited downloader/package-manager
  capabilities during evidence runs, which remain `--network none`. Record
  source URLs, including the official
  `chezmoi_cosign.pub` release URL, artifact filename, artifact SHA-256,
  checksum-file SHA-256, `chezmoi_cosign.pub` SHA-256/fingerprint, static-key
  verification result, Dockerfile identity, Alpine base digest, final image
  digest, architecture, exact versions/providers of retained functional
  dependencies and inherited utilities/applets where practical, and build
  result. Missing provenance fields stop the run.
- Create the disposable synthetic workspace and all explicit path roots by
  directory operations only; do not invoke Git for workspace creation. Write
  the required manifest stating synthetic-only content and no provenance link
  to the live checkout or any remote. Validate Chezmoi's supported
  source/configuration/destination/state/cache/working-tree controls in a
  harmless empty fixture before any prototype lifecycle action. As part of
  Phase 0 control validation, any doctor invocation must be exactly
  `chezmoi doctor --no-network` (never invoke doctor without `--no-network`) and must record
  `latest-version: skipped: no network` or the equivalent Chezmoi `2.72.0`
  result. This validates the control without treating it as a universal
  network-disable configuration.
- Before any sandboxed command, create the fresh out-of-root synthetic sentinel
  and record its exact path, type, mode, and fixed-value identifier/hash in the
  harness manifest. Static-inspect the corrected profile for forbidden grants,
  then run the sentinel helper and require `EPERM`/`operation-not-permitted`
  with `byte_count=0` and no content output. Do not run any live `/Users`, HOME,
  XDG, or legacy-repository runtime probe.
- Capture a live-safety baseline without opening live file contents: metadata
  manifests for the live HOME and legacy worktree, symlink targets, ownership,
  permissions, and the list of processes/paths used by the harness. For
  legacy-worktree VCS metadata, the only allowed commands are `git rev-parse
  HEAD`, `git symbolic-ref --short HEAD`, `git for-each-ref`, `git rev-list
  --count HEAD`, and `git diff-index --cached HEAD --quiet --exit-code`. The
  staged-state check must emit no per-file or object-ID output. The explicit denylist is
  `git status` (including status listings), `git diff`, `git diff-index` without
  `--cached`, `git diff-files`, `git log -p`, `git blame`, `git show <path>`,
  `git add --dry-run`, and `git stash show -p`. Dirty/clean state falls back
  to filesystem stat metadata as a limitation. Record that no live content was
  read and preserve no live data in evidence.
- The executor prepares the bounded baseline inputs and draft record; the
  orchestrator directly performs or independently validates the live-safety
  baseline and signs its result.

- Retained provenance must correspond to the exact accepted image and run. It
  must not be overwritten by a concurrent or retry run: write a run-specific
  candidate sidecar atomically, then have the orchestrator promote that
  candidate to the canonical sidecar only after validation. A candidate from a
  failed, superseded, or rejected run is not Phase 0 provenance.

Before orchestrator promotion, candidate provenance must also record the
corrected immutable macOS Seatbelt profile hash and the validated synthetic
loopback denial-probe result, including sanitized exit/error and complete
listener lifecycle/result evidence. It must also record the sentinel path,
manifest fixed-value identifier or hash, sentinel type/mode, synthetic
sentinel-helper `EPERM` category, `byte_count=0`, and the static forbidden-grant
scan result. Any returned sentinel byte, missing `EPERM`, sentinel inside the
run root or grants, live-path probe, forbidden grant, or incomplete cleanup is
no-go.

It must additionally record the exact accepted sanitized environment variable
names and path values, canonical cwd, `TMPDIR` trailing-slash assertion,
controlled `PATH`, and path-only helper propagation result. Record the literal
`/dev/null` read/write grants and confirmation that `/var/select`,
`/private/var/select`, selector-helper paths, `/etc/gitconfig`, and live Git
configuration paths were neither granted nor accessed. Record
`DEVELOPER_DIR=/Library/Developer/CommandLineTools`,
`GIT_CONFIG_NOSYSTEM=1`, `command -v git`, `/usr/bin/git --version`, and the
doctor `git-command` result under that same profile and environment. Values
must remain sanitized paths or fixed safe literals only.

The provenance/no-go mirror must include the synthetic sentinel path and
manifest fixed-value identifier or hash, sentinel type/mode, `EPERM` category,
`byte_count=0`, corrected-helper/profile hash, static forbidden-grant scan, and
cleanup result. Any returned sentinel byte, missing `EPERM`, sentinel inside
the run root or accepted grants, live-path probe, forbidden grant, or incomplete
cleanup is a no-go.

### 1. Fixture-only Chezmoi prototype (executor)

- Populate only the disposable synthetic workspace with a minimal synthetic Chezmoi source,
  configuration, destination, state, cache, working-tree, and XDG tree.
- Use only the existing local synthetic source. Do not use remote init or
  repository discovery. Every apply command must include
  `--exclude=externals,scripts`; `--refresh-externals=never` may be additive,
  but is not by itself a no-network guarantee. Do not use `chezmoi update` in
  evidence: it pulls by design. Exercise file-only initialization, approved
  local inspect/apply commands, and the selected lifecycle controls. If
  lifecycle update semantics need investigation, mutate the fixture-only local
  source, then run an approved local inspect/apply command and record plainly
  that this is not `chezmoi update`. Verify that no hooks, password-manager
  lookups, external commands, externals, scripts, package installation,
  networking, HOME recursion, or implicit default path is involved.
- Synthetic configuration and templates must contain no GitHub/network
  template functions, hooks, password-manager lookups, external commands,
  externals, or scripts; inspect and record this fixture-content assertion.
- Keep synthetic unmanaged handover fixtures outside source and target state,
  including local shell, secrets, Git identity includes, and routing-map files.
  Do not enumerate or read them from lifecycle commands.
- Run and record the complete lifecycle fixture boundary on both macOS and the
  offline Linux container, using the explicit paths and the same synthetic
  fixture manifest on each platform.

### 2. Lifecycle, idempotence, handover, and rollback behavior (executor)

- Apply the fixture core once and record observable destination results and
  before/after fixture metadata/content hashes only for disposable fixtures.
- Apply repeatedly and verify byte-for-byte fixture idempotence, stable
  metadata, no duplicate state, no drift, and no output beyond documented
  behavior.
- Verify handover files and exact ancestor directories are absent from source
  and target state, survive apply, the fixture-only local source
  mutation/inspect/apply check, and rollback unchanged, are not created,
  inspected, scanned, migrated, backed up, or overwritten, and are silent and
  valid when missing.
- Test unmanaged neighboring files and symlinks, permissions, and ownership.
  Exercise restoration and rollback entirely against temporary targets.
- Record the exact lifecycle commands, supported controls, fixture hashes,
  limitations, and the resulting repository-controlled handover guarantee.
- Run and record every lifecycle and handover boundary case on both macOS and
  the offline Linux container. Platform filtering is tested separately below.

### 3. Profile values, defaults, reconfiguration, and noninteractive use (executor)

- Test the schema values `os=macos|linux`, `role=workstation|server|devbox`,
  `realm=personal|work`, and `enrollment=persistent|transient`.
- Confirm OS is auto-detected, safe defaults are role `workstation`, realm
  `personal`, and enrollment `transient`, and there is no phase-one `full`
  selection.
- Exercise interactive first initialization in the fixture HOME and verify
  choices are stored locally, not in public source. Exercise the documented
  noninteractive form with explicit values and no prompts.
- Re-apply without arguments and verify existing choices are preserved. Use
  explicit reconfiguration to change each applicable value, verify invalid
  values fail safely, and verify `realm=work` enables only generic handover
  points and cannot encode employer-specific data.
- Record the accepted profile/configuration representation and all commands
  needed by later implementation and automation.
- Run and record every profile boundary case, including defaults, invalid
  values, preservation, reconfiguration, and noninteractive initialization, on
  both macOS and the offline Linux container.

### 4. Git precedence and fail-safe identity policy (executor)

- `git init` is permitted only for synthetic repositories created inside the
  disposable synthetic workspace; never clone or mirror a legacy or remote
  repository. Record the disposable target path for every synthetic repository.
  Keep the public
  configuration limited to a generic local routing-map include point; put all
  mappings and identity values in disposable local fixtures.
- Clear identity-related environment variables, then test every spike-selected
  precedence case across system/global configuration, repository-local
  configuration, and environment identity. Include the legacy global identity
  treatment required during adoption. On macOS, `GIT_CONFIG_NOSYSTEM=1` means
  the host system-config branch is intentionally disabled; any global-config
  case must use only a synthetic path below the disposable root, never
  `/etc/gitconfig` or a live path. Do not claim host system precedence was
  exercised on macOS.
- For all sandboxed macOS fixture commands, keep `HOME` synthetic, set
  `GIT_CONFIG_NOSYSTEM=1`, and do not grant or access `/etc/gitconfig` or any
  live Git configuration path. System/global precedence cases here use only
  synthetic fixture configuration permitted under the accepted profile; they
  must not re-enable system Git configuration or read a live config path.
- Treat `user.useConfigOnly=true` as a required candidate/control: test it both
  with a mapped directory and with an unmapped directory.
- Verify mapped repositories select the intended synthetic include and that
  every unmapped or ambiguous case fails closed without choosing a fallback
  identity. Test organization-named repository directories and a different
  directory layout to prove no literal personal/work structure is required.
- Record the complete precedence matrix, selected acceptance policy, failure
  modes, and commands. Any accidental identity fallback is a no-go.
- Run and record every Git precedence, mapped, unmapped, ambiguous, and legacy
  identity boundary case on both macOS and the offline Linux container.

### 5. Shell behavior and timing budget (executor)

- Apply only the fixture core, then test POSIX `.profile`, minimal `.zprofile`,
  guarded modular native-Zsh interactive setup, login shells, interactive
  shells, and noninteractive shells from the isolated HOME/ZDOTDIR.
- Verify startup is quiet and error-free with optional Homebrew, mise, SDKMAN,
  Starship, tmux, Ghostty, Warp, and plugin managers absent. Verify there is
  no Zsh plugin or zinit behavior, no enhanced Bash layer, no Chezmoi
  dependency at runtime, no startup credential command, and no startup network
  activity.
- Test the synthetic local-loader handover in two explicit runtime cases. With
  the fixture local loader present, launch the supported shell modes and prove
  its synthetic marker is sourced and observable at runtime; with it absent,
  prove startup remains silent and successful. In both cases, separately
  prove Chezmoi lifecycle commands do not access, enumerate, or read the
  handover. The runtime sourcing observation must not be treated as lifecycle
  access.
- Run neutral terminal cases for Ghostty, Warp, SSH, and `xterm-256color`; do
  not infer emulator-specific support from an unperformed real emulator run.
- Establish a repeatable core-only cold/warm timing method, collect enough
  samples to select and validate a measurable phase-one budget, and record
  median, spread, machine/container conditions, output, and attribution of any
  system `/etc/zsh*` startup effects. The future full-developer `<150 ms`
  target is not a phase-one gate.
- Run and record every shell boundary case, including local-loader present and
  absent cases, on both macOS and the offline Linux container.

### 6. Darwin/Linux filtering (executor)

- Compare the already recorded lifecycle, handover, profile, Git, and shell
  fixture results from confined macOS and the prerequisite Linux image; do not
  use filtering as a replacement for those runs. Every Linux evidence
  container command is of the form
  `docker run --rm --network none` with only disposable mounts and sanitized
  environment.
- Verify OS filtering selects only compatible files and behavior, Linux
  receives no macOS configuration and no Homebrew behavior, and macOS receives
  no Linux-only behavior. Verify shell-mode behavior is attributed to the
  shell/OS rather than a terminal-specific profile.
- Record tool/image digests and a pass/fail matrix for both platforms. A
  missing or non-reproducible Linux counterpart blocks the spike.

### 7. Temporary-target Stow overlap, selective disengagement, and rollback (executor)

- Construct a separate temporary Stow package and temporary target containing
  synthetic files, symlinks, permissions, and unmanaged neighbors. Never point
  Stow at live HOME or the legacy worktree.
- Inventory ownership and detect every overlap before Chezmoi ownership is
  attempted. Confirm any overlap is prohibited, and that Stow is selectively
  disengaged only for the target Chezmoi will own; Stow is not retired globally.
- Exercise backup, restoration, permissions/symlink preservation, Chezmoi
  apply failure, and rollback to the prior temporary Stow state. Confirm a
  failed handover leaves unmanaged fixtures unchanged and that the procedure
  is reversible.
- Record exact commands, manifests, rollback evidence, and the host preflight
  checklist required for a later personal-Mac trial.

### 8. Teardown and live invariance (executor; teardown validation owned directly by orchestrator)

- Stop all shells/containers, collect only sanitized evidence, and remove the
  disposable synthetic workspace, prototype, state, cache, working tree,
  disposable image verification/build intermediates, mounts, temporary
  HOME/XDG/ZDOTDIR trees, and the out-of-root sentinel sibling directory.
  Verify the sentinel path and directory no longer exist. Retain the final
  immutable harness image and the orchestrator-promoted
  canonical sanitized prerequisite provenance sidecar alongside it until issue
  #9 completes, including after failed-run root cleanup. The sidecar must
  correspond to that exact accepted image/run, must not be overwritten by a
  concurrent or retry run, and must contain no downloaded binaries or
  live/private data. Do not retain fixture secrets or live data.
- Re-run the no-content-read live metadata/process/path checks and compare
  against the baseline. Confirm the live HOME, legacy worktree, live Stow
  ownership, default branch, and host configuration were not targeted or
  modified. Any unexplained live path access, metadata change, or leftover
  prototype is a no-go.
- The orchestrator validates teardown completeness and signs the invariance
  result directly; this is not delegated to the executor.

### 9. Documentation, issue update, and exit decision (executor draft; orchestrator approval)

- Assemble the sanitized evidence bundle: reproducible commands, versions and
  digest, results, timing budget, limitations, selected Chezmoi controls,
  profile rules, Git policy, filtering matrix, Stow/rollback procedure, and
  teardown/invariance assertions.
- Update the relevant specification/acceptance text from findings only after
  validation, preserving the public-content prohibition and recording any
  unresolved decision. Before go, review and update issue #1 and downstream
  issues #2-#8 and #10 wherever findings affect their assumptions, acceptance
  text, sequencing, or safety constraints. Update GitHub issue #9 with the
  evidence summary, limitations, no-go/go decision, and links to the
  plan/results; do not put credentials, private values, employer names, or
  live file contents in any issue.
- The orchestrator owns both documentation and GitHub issue updates, and must
  ensure they describe evidence rather than unverified intentions. The
  executor drafts the evidence and proposed updates; the orchestrator reviews
  and approves them. This plan itself is the only artifact authorized to be
  written for the present task.

## No-go triggers

Stop the spike and report **no-go** if any of the following occurs:

- A command reads, copies, hashes, scans, backs up, or modifies live HOME,
  live XDG state, live Chezmoi state, credentials, real handovers, or the
  legacy worktree contents.
- The run-directory name is not derived from the actual UTC timestamp and a
  fresh random suffix, substitutes a placeholder, discovers or reuses a prior
  root, reports an abbreviated root, is not directly beneath the exact approved
  opencode parent, already existed before creation, or fails the independent
  path-containment assertion.
- Any workspace clone, mirror, `--reference`, worktree, or configured remote;
  any legacy `.git` access for workspace creation; remote-derived content; or
  bytes copied or derived from the live checkout, live HOME, or a remote occurs;
  abort immediately. The explicit Phase 0 ref-level allowlist remains the only
  permitted legacy-Git access.
- The synthetic workspace, destination, source, state, cache, working-tree, HOME, XDG tree,
  ZDOTDIR, or Stow target is not explicit and confined to the disposable root.
- The disposable root is not resolved to one canonical real path before
  profile generation; any Seatbelt rule, cwd, HOME, XDG path, TMPDIR, helper,
  result, or write uses a noncanonical or mixed `/var`/`/private/var`
  spelling; or any symlinked spelling appears in a Seatbelt rule.
- The macOS profile omits exactly `(allow file-read-data (literal "/"))`,
  grants a broad root subtree such as `(subpath "/")`, grants `/Users`, live
  HOME/XDG, the live legacy repository, the approved opencode parent, the
  sibling sentinel directory, or another live path, or makes `/Users`, the
  live HOME, or the live repository readable. Any write outside the canonical
  disposable root is a no-go.
- A sandboxed macOS command is launched without the explicit accepted
  sanitized environment, canonical in-root cwd, controlled `PATH`, synthetic
  `HOME`, all required XDG paths, or `TMPDIR=<canonical-root>/tmp/` with its
  trailing slash; the path-only environment helper is missing or fails to
  prove propagation; or any unexpected environment variable survives.
- `DEVELOPER_DIR` is missing or differs from
  `/Library/Developer/CommandLineTools`; `GIT_CONFIG_NOSYSTEM=1` is missing;
  `/var/select`, `/private/var/select`, or selector-helper paths are granted
  or accessed; broad `/dev` writes are granted; or the literal `/dev/null`
  read/write grants are missing. `/etc/gitconfig` or a live Git configuration
  path is granted or accessed, HOME is not synthetic, or global configuration
  points to a live path.
- The corrected profile is mutated, broadened, or its hash changes between
  the harmless probe, connect probe, synthetic sentinel denial, doctor, or any
  macOS Chezmoi command; or the metadata-only negative-control profile is used
  for evidence.
- The prerequisite image cannot provide the adjudicated Chezmoi `2.72.0` and
  Stow `2.4.1`, or its immutable digest is not recorded.
- Host architecture is unsupported; the Alpine base digest is unpinned; the
  Chezmoi source URL is not the official `v2.72.0` release; the checksum file
  cannot be authenticated with the official `chezmoi_cosign.pub` using
  `cosign verify-blob --key=chezmoi_cosign.pub
  --bundle=chezmoi_2.72.0_checksums.txt.sigstore.json
  chezmoi_2.72.0_checksums.txt`; key provenance, including its official release
  URL and SHA-256/fingerprint, is missing; the key is not from the official
  `v2.72.0` release; or the selected artifact does not match the authenticated
  checksum manifest.
- The wrong Stow revision/version is installed; curl, cosign, or any
  tool/package added solely for verification/download is copied or installed
  into the final stage; or any required provenance field is missing, including
  source URLs, artifact filename and SHA-256, checksum-file SHA-256,
  `chezmoi_cosign.pub` SHA-256/fingerprint, static-key verification result,
  Dockerfile identity, base digest, final image digest, architecture, retained
  functional-dependency and inherited-utility presence/version/provider
  records where practical, or build result. Inherited base-image downloader
  or package-manager capabilities such as BusyBox `wget` or Alpine `apk` alone
  are not a no-go, but omitting an inherited downloader from provenance or
  using one in an evidence run is a no-go.
- Any evidence container lacks `--network none`, uses a non-local image, or
   accesses a host path outside the disposable mounts.
- Doctor is invoked without `--no-network`; the required control form is
  `chezmoi doctor --no-network`, with `latest-version: skipped: no network`
  or the equivalent v2.72.0 result recorded.
- Any `chezmoi update` appears in evidence; remote init or repository discovery
  is attempted; an apply omits `--exclude=externals,scripts`; or
  `--refresh-externals=never` is treated as the sole no-network guarantee.
- A fixture uses a GitHub/network template function, hook, password-manager
  lookup, external command, external, or script; or any other network-capable
  content enters synthetic source, configuration, or templates.
- Any observed network acquisition or other network activity outside the
  expected zero-data synthetic denial probe occurs. On macOS,
  every Chezmoi fixture command must run under the validated immutable
  corrected `sandbox-exec` profile with its unchanged hash and the
  deterministic denial probe must have passed;
  a cache-only claim is insufficient. Unified-log observation and
  high-frequency `lsof`/`nettop` polling are optional corroboration only and
  may be absent or delayed; they are never the sole acceptance mechanism and
  no polling interval is a gate. A missing `sandbox-exec`, failed profile,
  failed denial probe, successful network acquisition, or inability to run
  Chezmoi with the required disposable file access is a no-go. No `sudo` or
  firewall modification is required.
- A lifecycle operation imports HOME, manages a handover or its exact
  ancestor, reads/creates/scans/backups/overwrites a handover, or produces
  unexplained network activity or startup output.
- The loopback listener is not a real out-of-sandbox ephemeral listener
  started before connect, lacks a main-reached sentinel, port/PID/wait/reap,
  exit-status, or durable `accepted_connection=no` evidence; it is killed
  before its bounded timeout completes; or a fallback result is written before
  reaping and proving no accept occurred.
- Repeated apply is not idempotent, unmanaged fixtures change, missing
  handovers are not silent, or rollback cannot restore the temporary prior
  state.
- Profile defaults, valid values, preservation, explicit reconfiguration, or
  noninteractive behavior are ambiguous or unsafe; a `full` phase-one choice
  appears; or work-specific content can enter public source/state.
- Any supported Git precedence case chooses an unintended fallback identity,
   especially with `user.useConfigOnly=true`, cleared identity environment, or
   an unmapped/ambiguous route.
- Any non-allowlisted Git command is run against the legacy worktree; abort
  regardless of the observed hash.
- Shell startup errors, emits unexpected output, invokes credential/network
  commands, depends on absent optional tools, or misses the selected timing
  budget without an accepted attribution.
- The synthetic sentinel does not return `EPERM`/`operation-not-permitted`,
  returns any byte, reports a nonzero byte count, is inside the run root or an
  accepted grant, or cleanup is incomplete; a live `/Users`, HOME, XDG, or
  legacy-repository runtime probe occurs. `/usr/bin/true` does not exit 0,
  the helper main-reached sentinel is missing, doctor does not complete, the
  no-network latest-version result is missing, hardlink/symlink checks fail,
  `command -v git` fails, `/usr/bin/git --version` fails, or doctor
  `git-command` fails. A Git warning/exit 1 is not accepted for this supported
  macOS host; generic Linux Git absence may remain a separately stated policy
  only when clearly scoped to Linux.
- Linux filtering includes macOS/Homebrew behavior, Darwin/Linux evidence is
  not comparable, Stow overlap is allowed, or restoration/rollback is not
  demonstrated.
- Any lifecycle, handover, profile, Git, or shell fixture boundary is missing
  from either macOS or offline Linux evidence, is not recorded, or is only
  inferred from the filtering comparison.
- Evidence is irreproducible, contains sensitive values, leaves the prototype
  or temporary state behind, cannot prove live invariance, relies solely on
  empty-cache absence to claim no network, or allows a concurrent/retry run to
  overwrite retained provenance instead of using an atomic run-specific
  candidate followed by orchestrator promotion.

## Original exhaustive go criteria and ownership

The original exhaustive spike GO remains an orchestrator-owned decision. It may
be recorded only when every investigated boundary has reproducible pass/fail
evidence on both macOS and the offline Linux
container; supported Chezmoi controls, profile behavior, core-only budget, Git
policy, platform filtering, Stow overlap rules, and rollback controls are
selected; limitations are explicit; issue #1 and affected downstream issues
#2-#8/#10 have been reviewed and updated; issue #9 is updated; the disposable
prototype is removed; and the orchestrator's direct baseline and teardown
invariance assertions prove live HOME and the legacy worktree are unchanged.
Any unresolved safety behavior remains a blocker for production
implementation.
