# Release and integrity

## Release checklist

1. Update `VERSION` using SemVer. Change `CORE_API` only for an incompatible
   wrapper contract and `TEMPLATE_VERSION` only for a template-schema change.
2. Update `CHANGELOG.md`.
3. Run:

   ```bash
   bash tests/run.sh
   bash core/tests/run-dry.sh
   bash core/tests/run-focused.sh   # every core/tests/test-*.sh, overlapped; timing tests run alone at the end
   pnpm -C core/DeckUI typecheck
   pnpm -C core/DeckUI build:deck
   tools/release-artifact.sh --output-dir dist
   ```

4. Merge the release-prep change into `main` through a pull request. Merging
   releases nothing.
5. Start the release workflow. It does the rest — checks, tag, release, and the
   wrapper notification:

   ```bash
   gh workflow run release.yml
   ```

**Do not tag by hand.** Steps 4 and 5 are the whole procedure, and the workflow
is what keeps them identical every time. In one run it reads `VERSION` on
`main`, runs every check, and only then creates the tag, publishes the release
with its files, and notifies both wrappers. It never pushes to `main`.

`workflow_dispatch` is its only trigger. Starting it is the human gate; nothing
releases on a schedule or on push. (A pull request that edits `release.yml`
rehearses the check shards only — it never tags or publishes.)

The tag is created after the checks, so a red check leaves no tag and no
release behind. A version that already has a tag is refused at the first job
with a notice — nothing is checked, tagged, or published. To release again,
change `VERSION` on `main` first. The decision is a pure step,
`core/scripts/release-tag-plan.sh`: the `VERSION` text and the existing tags
in, the tag to create or a refusal out.

The workflow refuses to run from any ref other than `main`.

## Artifacts

Version `X.Y.Z` publishes:

```text
scv-core-vX.Y.Z.tar.gz
scv-core-vX.Y.Z.tar.gz.sha256
```

The archive has one top-level directory named `scv-core-vX.Y.Z/`. File order,
mtime, owner, group, and gzip metadata are normalized so the same source commit
produces the same archive bytes.

Verify before extraction:

```bash
curl -fLO https://github.com/wookiya1364/scv-core/releases/download/vX.Y.Z/scv-core-vX.Y.Z.tar.gz
curl -fLO https://github.com/wookiya1364/scv-core/releases/download/vX.Y.Z/scv-core-vX.Y.Z.tar.gz.sha256
sha256sum -c scv-core-vX.Y.Z.tar.gz.sha256
```

On macOS, use `shasum -a 256 -c` for the sidecar.

## Integrity layers

The sidecar protects the downloaded archive. Inside the export:

- `SHA256SUMS` protects every distributable Core/tool file;
- `core-manifest.json` records the same files with byte sizes and hashes;
- `SOURCE_COMMIT`, `SOURCE_DATE`, and `SOURCE_INFO` identify provenance;
- wrapper `core.lock.json` records both canonical and materialized hashes.

Published exports and release archives contain only regular files and
directories. Source-checkout metadata links are materialized as regular files;
all remaining links and special files fail export. Dependency directories,
caches, build output, and temporary files are never released.

DeckUI runtime state is also never part of a release. At execution time Core
initializes a payload-keyed user cache atomically. Wrapper updates may migrate
the narrow legacy runtime inventory into that cache before replacing an old
payload. Cache mutation is anchored to verified open directory descriptors, so
replacing a visible cache ancestor, namespace, target, or lock during an
operation cannot redirect staging, installation, cleanup, or lock-owner
removal to an external path.

## Release workflow options

```bash
gh workflow run release.yml                       # checks, tag, release
gh workflow run release.yml \
  -f notes_file=docs/releases/<version>.md        # hand-written notes
```

Without `notes_file` the release notes are generated from the commits. A
`notes_file` that does not exist on `main` stops the run before anything is
tagged.

The workflow takes no version argument. The tag always comes from whatever
`VERSION` holds on `main`, so there is nothing to keep in sync by hand — bumping
`VERSION` in step 1 is what selects the release number.

Run it from the Actions tab if you prefer a button.

### When it fails

Read which job failed.

**"Decide the tag" failed** — the run was started from a ref other than `main`,
`VERSION` does not hold one SemVer number, or `notes_file` does not exist.
Nothing was created. Fix it and start the workflow again.

**A "Verify Core" shard failed** — nothing was tagged or published. If the
failure is a flaky runner, `gh run rerun <id> --failed` re-runs only the failed
shards and the release job then follows. If it is a real failure, fix it on
`main` through a pull request and start the workflow again.

**The release job failed before "Create the tag"** (DeckUI or the artifact
build) — still nothing was created. Same two choices as above.

**The release job failed after "Create the tag"** — the tag exists, and a new
run would refuse the version as already released. Re-run the failed job
instead (`gh run rerun <id> --failed`): it keeps the tag when it is on the
same commit, publishes or re-uploads the files, and sends the wrapper
notification.

### Waiting for a pull request to become mergeable

`core/scripts/pr-await-merge.sh <number>` waits until GitHub itself calls a
pull request mergeable and then merges it; the wrappers call it from their
pinned Core to land the Core-sync pull request without a person. It waits on
GitHub's own `mergeStateStatus`, not on a count of checks. Counting was wrong
twice: a matrix job skipped by a path filter is reported under its unexpanded
name before the real jobs exist, so the count reached one immediately and the
merge was attempted against required checks that had not started.
`tests/test-promote-wait.sh` replays that exact rollup against the live block.

A check that ran and failed stops the wait at once. A job no machine picked up
is not a failure: the script re-runs it when its run has ended and keeps
waiting. Checks that run get 30 minutes; time spent waiting for a machine does
not count toward that, and the whole wait ends after 90 minutes.

The merge call itself is tried up to four times (15, 30 and 60 seconds apart)
when GitHub answers with a short server error: a 5xx answer, a dropped
connection, or "Something went wrong while executing your query". Before each
new try the script reads the pull request's state, so a merge that went through
is not started twice. A refusal — a conflict, a draft, a required check — and
an answer the script does not know fail at the first call
(`scv_pr_merge_fail_kind` in `core/scripts/lib/pr-flow.sh`).

## Wrapper dispatch

The repository secret `SCV_WRAPPER_SYNC_TOKEN` sends an immediate
`repository_dispatch` event to both wrapper repositories. Each wrapper gets its
own attempt with three backoff retries, so one unreachable wrapper never costs
the other its notification.

Dispatch never blocks publishing: the release assets are uploaded by an earlier
step and stay intact. It does, however, **fail the release run** when either
wrapper was not notified — including when the secret is missing entirely. A
release that published cleanly but reached nobody is otherwise
indistinguishable from a healthy one, and that state persisted here unnoticed
until 2026-08-11. The job summary carries the exact re-send command.

Wrapper scheduled polling is the baseline fallback and does not require this
cross-repository secret. Both wrappers poll daily, resolve the latest immutable
Core release, and open the same update PR when the pinned version is behind — so
a red dispatch step delays propagation by up to a day rather than losing it.

Each wrapper owns the resulting update PR and its adapter tests. A failed
wrapper update does not mutate its pinned release.

## Do not vendor Core by hand

The bot's pull request is how a new pin lands, and it carries the wrapper
version and release notes with it: when its checks pass the same run merges it
and publishes the wrapper release. When the checks fail, fix the bot's branch,
merge, and press the wrapper's own release button — do not open a second pull
request that vendors the tree again.

Vendoring by hand is tempting during a release, because the version bump is
already open in front of you and copying the tree into that same branch looks
like it saves a round trip. It does not save anything. The bot's pull request
then arrives already satisfied and gets closed as redundant — 0.25.0 and 0.26.0
both ended that way — and the two paths are not equivalent: the bot resolves the
published release artifact and records the canonical and materialized hashes,
while a hand copy records whatever the working tree held at the time. Afterwards
nothing distinguishes them.

`check-vendor-provenance.sh` enforces this at merge time. It denies any pull
request that touches `*/vendor/scv-core/` unless the branch is the bot's or the
title carries `[manual-vendor: <reason>]` — the same shape as
`[no-plan: <reason>]`.

Hand-vendoring stays available, because a Core contract change can genuinely
outrun the bot. It just has to be declared.
