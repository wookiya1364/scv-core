# Branch flow

The only permanent branch is **`main`**. It is protected by repository rules
and the `branch-flow` workflow. Direct pushes, force pushes, and deletion
should remain disabled.

## Allowed merges

| Target | Allowed sources |
|---|---|
| `main` | `feat/*`, `fix/*`, `docs/*`, `chore/*`, `refactor/*`, `test/*` |

A pull request into `main` that changes code must also add the plan it came
from, at `scv/archive/<slug>/PLAN.md`, or declare `[no-plan: <reason>]` in the
title. An empty `[no-plan]` is refused — the reason is the point of the marker.
The `branch-flow` workflow runs this as `core/scripts/check-provenance.sh`. It
exempts the sync bot's `chore/core-*` branches and a diff touching nothing but
prose and the `scv/` workspace. No target branch is exempt.

Every pull request into `main` gets the whole check suite; a docs- or
version-only change skips the heavy shards.

## Normal flow

1. Create a work branch from `main`, such as `feat/<slug>`.
2. Open and merge a PR into `main`.

Merging releases nothing.

## Release

A release goes out only when a person starts the release workflow
(`gh workflow run release.yml`, or the Actions tab). It reads `VERSION` on
`main` and, only when that version has no tag yet, runs the checks, creates the
tag, publishes the release with its files, and notifies both wrappers — all in
one run. See [Release and integrity](../docs/release.md).

Core-sync PRs created in wrapper repositories use
`chore/core-v<version> → main` (the Codex wrapper names the branch
`chore/core-<version>`, without the `v`). They go through the same checks as any other
pull request.
