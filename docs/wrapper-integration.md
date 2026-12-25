# Wrapper integration

## 1. Define a host profile

Profiles are line-oriented data files. They are never sourced as shell code.
Both legacy state names should be listed during the cross-host transition.

```dotenv
SCV_HOST_PROFILE_API=1
SCV_HOST_ID=example-host
SCV_HOST_LABEL='Example Host'
SCV_ACTION_TEMPLATE='example:{action}'
SCV_ARGUMENT_STYLE=argv-array
SCV_STATE_INDEX=SCV.md
SCV_LEGACY_STATE_INDEXES='CLAUDE.md|CODEX.md'
SCV_ROOT_ENV=EXAMPLE_PLUGIN_ROOT
SCV_GRAPH_SKILL_PATHS (deprecated 0.51.0, ignored — see contracts/host-profile.md)='$HOME/.example/graph/SKILL.md'
SCV_UPDATE_OWNER=adapter
SCV_MODEL_POLICY_OWNER=adapter
SCV_PROMPTING_GUIDES=prompting
SCV_AUTO_PROMPT_TAGS=machine-event
SCV_CHOICE_TOOL=PickTool
SCV_CHOICE_OFF_WHEN=EXAMPLE_ATTENDED=0
SCV_SESSION_ENV=EXAMPLE_SESSION_ID
SCV_AUTO_PROMPT_PREFIX=Another example session sent a message:
SCV_AUTO_PROMPT_SUFFIX=This came from another example session
SCV_JUDGE_COMMAND=scripts/show-real-judge.sh
SCV_CHOICE_REJECTED_PREFIX=<example-rejected>
SCV_DECKUI_DIR=vendor/scv-core/core/DeckUI
```

`SCV_PROMPTING_GUIDES` is optional (v0.59.0+, §9); leave it out when the wrapper ships no
per-model prompting guides. Its value is relative to the Core root the help action runs from — see §9.

`SCV_AUTO_PROMPT_TAGS` is optional (v0.63.0+): the tag names (lowercase letters, digits, hyphens; space
separated) of the blocks the host sends on its own, such as a background-task notification. An input made
only of those blocks opens no new turn; leave the key out when the host's notification shape is unknown —
every input is then a person turn, exactly as before.

`SCV_CHOICE_TOOL` is optional (v0.64.0+): the name of the host's tool that shows the user selectable options.
When set, every decision SCV puts to the user goes through it (rule: `core/contracts/choices.md`), the per-turn
hook says so in one line, and the stop hook blocks a final message that asks in text. The same decision also picks
how the show-real guidance asks its confirmation (v0.66.0+, `core/contracts/show-real.md`) and which harmful-change
line the SCV principle adds at registration (v0.66.0+, `core/contracts/rewrite-principle.md`). Leave it out when the host
has no such tool — decisions are then asked as a numbered table answered by number, exactly as before.

`SCV_CHOICE_OFF_WHEN` is optional (v0.64.0+): one `NAME=VALUE` condition on the hook environment for runs in
which the host drops the choice tool — a headless run where no person can answer, for example. When the variable
holds that value, the run behaves as if no tool were named (no per-turn line, no block). Since v0.66.0 the show-real
guidance also reads such a run as one with no person to answer and does not ask (`core/contracts/show-real.md`), and the
SCV principle's harmful-change line tells the model to fix the real cause instead of asking (v0.66.0+,
`core/contracts/rewrite-principle.md`); a host
without a choice tool may set the key for that purpose alone. Leave it out when the tool is always present and the host
has no unattended runs.

`SCV_SESSION_ENV` is optional (v0.65.0+): the name of the environment variable through which the host gives the
model's shell commands the current session id (the hook payload's `session_id`). Commands the model runs itself
(`register`, help's guide decision) then reach the session's own per-turn state when several person sessions share a
repository. Leave it out when the host has no such variable — such commands then go to the most recent person turn.

`SCV_AUTO_PROMPT_PREFIX` / `SCV_AUTO_PROMPT_SUFFIX` are optional (v0.65.0+): plain text the host puts before an
automatic input's tagged blocks and the start of the note it appends after them — a message from another session,
for example. Both are stripped before the `SCV_AUTO_PROMPT_TAGS` rule. Such an input may never reach the per-turn
hook; the stop hook then classifies the input that opened the turn from the transcript. Leave both out when the host
wraps nothing.

`SCV_JUDGE_COMMAND` is optional (v0.68.0+): the script the real-use report runs as its judge, relative to the Core
root or absolute. The report writes one question to its standard input and reads the answer from its standard output
(non-zero exit = no answer); only turns its rules cannot settle go there, 20 at most per call, as short excerpts. The
script picks the model and calls it without tools and with SCV off. Leave it out when the host cannot run a model from a
script — the report then shows those turns as not judged (`core/contracts/host-profile.md`). The script must bound its own
run time; the report waits for it, and runs it from the cache folder.

`SCV_CHOICE_REJECTED_PREFIX` is optional (v0.68.0+): the start of the tool result the host returns when it rejects a
choice-tool call before the person sees it. The real-use report then does not count that window as asking; a window the
person saw and dismissed still counts. Leave it out when the host never rejects such calls silently.

`SCV_DECKUI_DIR` is optional (v0.72.2+): the deck engine folder, relative to the Core root. The deck runtime reads it only
when the Core root has no `DeckUI/` of its own — for a wrapper whose skills run with the plugin top as the Core root (the
Claude wrapper points it at `vendor/scv-core/core/DeckUI`). Leave it out when the skills run the vendored Core directly.

Validate it before vendoring:

```bash
tools/validate-host-profile.sh --profile adapter/host-profile.env
```

The full field and safety contract is in
[`core/contracts/host-profile.md`](../core/contracts/host-profile.md).

## 2. Pin and materialize Core

For local development:

```bash
/path/to/scv-core/tools/vendor-core.sh \
  --source /path/to/scv-core \
  --target vendor/scv-core \
  --profile adapter/host-profile.env
```

For a release artifact, first verify its sidecar checksum, extract it to a
temporary directory, then pass the extracted top-level directory as `--source`
and the verified archive hash as `--artifact-sha256`.

Vendoring is staged and replaces the target only after verification succeeds.
The generated `core.lock.json` records:

| Field | Meaning |
|---|---|
| `core_version`, `core_api`, `template_version` | Pinned compatibility axes |
| `source_repository`, `source_commit` | Upstream identity |
| `source_manifest_sha256`, `source_payload_sha256` | Canonical release metadata |
| `manifest_sha256`, `payload_sha256` | Host-materialized projection metadata |
| `artifact_sha256` | Downloaded release archive hash, or `null` for local vendoring |
| `vendored_at` | Reproducible upstream source timestamp |

## 3. Generate the adapter projection

The wrapper exposes its runtime's native action-discovery files. Each generated
action delegates to the materialized Core protocol and entrypoint. Do not edit
vendored files manually; regenerate them from the pinned Core catalog.

Use the runtime's *current* discovery layout, not a legacy one it still
tolerates — the Claude wrapper projects each action to `skills/<action>/SKILL.md`
(0.47.0+; the flat `commands/*.md` form is legacy there), the Codex wrapper to
`skills/<action>/SKILL.md` as well. A skill file must carry `name: <action>` so
the invocation name never falls back to the install directory. Core ships a
layout check for the Claude wrapper (`core/tests/test-skill-descriptions.sh`,
runs only when the sibling checkout exists): `name` equals the directory,
each `description` stays within 1,536 characters (the listing truncation
point), all descriptions together within 8,000, and no `model:` line.

The adapter must implement the `update` and `set-models` entrypoints and
runtime plugin metadata. State-index inspection and migration are not
adapter-owned: a wrapper may expose a thin shim, but it must delegate to the
materialized `core/scripts/state-index.sh`. Keep adapter-owned files outside
`vendor/scv-core`.

**Branch files under `protocols/<action>/` are not actions.** A protocol may keep branch-only
text in `core/protocols/<action>/<branch>.md` (v0.48.0+: `help/`) and point at it with
`${SCV_CORE_ROOT}/protocols/<action>/<branch>.md`. The projection loop reads top-level
`protocols/*.md` only, so those files never become a second skill; they travel with the
`protocols/` tree and get the same placeholder substitution as the protocol body.

## 4. Migrate legacy Deck runtime

Before replacing a pre-0.20.2 Core payload, invoke the verified candidate
helper against the old DeckUI path:

```bash
SCV_DECK_CACHE_DIR=/optional/absolute/cache \
  /candidate/core/scripts/deck-runtime.sh migrate \
  --from /installed/legacy/DeckUI
```

Run this before the live Core swap. The operation is idempotent, leaves the
legacy tree intact, and fails on a destination collision. A failed wrapper
transaction may leave only the additive external cache; it must leave the
installed plugin unchanged.

Strict migration above is required when `/installed/legacy/DeckUI` belongs to
an existing vendor that may be removed after the swap. It verifies every
source/destination pair and prevents the wrapper from discarding that
ephemeral source's only runtime data.

Only a persistent legacy source may opt into authoritative cache reuse. The
accepted argument order is exact:

```bash
SCV_DECK_CACHE_DIR=/optional/absolute/cache \
  /candidate/core/scripts/deck-runtime.sh migrate \
  --from /persistent/legacy/DeckUI \
  --reuse-existing
```

Core preflights all eligible runtime entries. If any pre-existing destination
differs from its source, it treats the existing cache as authoritative and
skips the entire legacy source: no equal or missing destination is copied.
With no mismatch, the operation remains additive. Any collision that appears
after preflight fails closed rather than changing to reuse mode.

Claude's persistent live DeckUI and Codex's persistent plugin-root legacy
snapshot may use `--reuse-existing`. A Codex existing-vendor recovery snapshot
that can disappear after replacement must use the strict default.

## 5. Validate the wrapper

At minimum, wrapper CI should:

1. verify the pinned Core hashes and profile;
2. regenerate the projection and fail on a diff;
3. assert all 23 actions exist exactly once;
4. run Core's shared regression suite through the wrapper layout;
5. test adapter-owned update and model-policy behavior;
6. ensure installed runtime execution performs no Core network fetch;
7. run Core's two pull-request gates against the vendored copy.

### Pull-request gates

Both gates ship in the pinned payload and run from the wrapper's branch-flow
workflow, one step each. They read the same four environment variables:

```yaml
- name: Provenance gate
  env:
    BASE_REF: ${{ github.base_ref }}
    HEAD_REF: ${{ github.head_ref }}
    PR_TITLE: ${{ github.event.pull_request.title }}
    BASE_SHA: ${{ github.event.pull_request.base.sha }}
  run: bash vendor/scv-core/core/scripts/check-provenance.sh
```

`check-provenance.sh` refuses a pull request that changes code without adding
`scv/archive/<slug>/PLAN.md`. `check-vendor-provenance.sh` refuses a pull
request that rewrites `vendor/scv-core/` at any depth on a branch that is not
the sync bot's — hand-vendoring and the bot's vendoring look identical afterwards, but
only the bot resolves the published artifact and records both hashes.

Both exempt the sync branch — no target branch is exempt — and
both accept one declared exception in the title: `[no-plan: <reason>]` and
`[manual-vendor: <reason>]` respectively. An empty marker with no reason is
refused. Two optional knobs: `SCV_PROVENANCE_EXEMPT`, colon-separated extra
exempt path globs, and `SCV_VENDOR_SYNC_BRANCH`, the glob matching the bot's
branch (default `chore/core-*`).

The vendor gate matches by shape, not by a hardcoded path, so it works whether
the wrapper nests the tree at `vendor/scv-core/` or deeper.

## 6. Hook seam (journal capture, v0.22.0+)

Hook **registration is wrapper-owned**; Core ships only the executable
templates and this contract — the same ownership boundary as `update` and
`set-models`. The templates capture free conversation (turns that never invoke
an `action:*`) into the committed, author-attributed team journal
(`scv/journal/<YYYYMMDD>-<author>.md`).

| Template (materialized payload) | Host event | stdin contract |
|---|---|---|
| `core/template/hooks/on-user-prompt.sh` | Claude Code: `UserPromptSubmit` · Codex: the equivalent pre-turn / prompt-submitted hook | one JSON object with a `prompt` string field |
| `core/template/hooks/on-stop.sh` | Claude Code: `Stop` · Codex: the equivalent turn-end / session-end hook | one JSON object with a `transcript_path` field pointing at a JSONL transcript. **v0.51.0+:** if the host also passes `last_assistant_message` (Claude Code does — its docs say the transcript is written asynchronously and may lag), the answer-shape lint reads that field first; without it the template slices the transcript to the current turn (assistant text after the last human prompt entry, retrying briefly) and skips the lint for the turn when nothing has landed yet. Wrappers that can hand over the final message text should. The conversation record the hook writes each turn takes its answer text from the same field (same fallback); `session_id` picks the record file. |
| `core/template/hooks/on-session-start.sh` (v0.47.0+) | Claude Code: `SessionStart` with matcher `compact\|clear\|resume` · Codex: the equivalent context-reset hook, if one exists (none registered today) | one JSON object; an optional `source` string (what reset the context) is quoted in the header; since v0.65.0 an optional `session_id` picks the session whose per-turn state the reset clears; with `session_id`, an optional `transcript_path` lets the hook pair a session opened by a clear with the conversation record file of the session it continues |
| `core/template/hooks/on-choice-answer.sh` (v0.65.0+) | Claude Code: `PostToolUse` with matcher = the profile's `SCV_CHOICE_TOOL` · Codex: none (no choice tool) | one JSON object; `session_id`, `tool_input.questions` · `metadata.source` and `tool_response.answers` are read, and a payload carrying `agent_id` (a subagent) is ignored. `metadata.source` names the plans each answer goes to (`core/contracts/choices.md` 11); a host that hands the hook the answered call without that field passes `transcript_path` and `tool_use_id`, and the hook reads the original call from the transcript's tail. Prints nothing, never blocks |
| `core/template/hooks/on-agent-message.sh` (v0.130.0+) | Claude Code: `PostToolUse` with matcher `SendMessage` · Codex: none (no background agent tool) | one JSON object; `session_id`, `tool_input.to` · `summary` · `message` and `tool_response.success` · `resumedAgentId` · `pin.id` are read, and a payload carrying `agent_id` (a subagent's own message) is ignored. Writes one `resume` row into the lead ledger for an agent this session started. Prints nothing, never blocks |
| `core/template/hooks/on-lang-check.sh` (v0.79.0+) | Claude Code: `PostToolUse` with no matcher (every tool) · Codex: none (no post-tool hook) | one JSON object; `transcript_path` and `session_id` are read, and a payload carrying `agent_id` is ignored. When `SCV_LANG` is korean and text written since the last check has lines in another language, prints one `additionalContext` correction line. Never blocks |

Wrapper requirements:

1. **Register** the two scripts for the events above (e.g. Claude Code
   `settings.json` → `hooks.UserPromptSubmit[].hooks[].command` and
   `hooks.Stop[].hooks[].command`), executing with the **project root as
   cwd** — the templates resolve `scv/` relative to cwd and no-op elsewhere.
2. **Export `SCV_CORE_ROOT`** (absolute path of the materialized `core/`) so
   the templates can locate `scripts/journal-append.sh`. Without it they fall
   back to their in-payload relative location
   (`<hook dir>/../../scripts/journal-append.sh`) — valid when the wrapper
   registers the vendored files in place, broken when it copies them
   elsewhere.
3. **Preserve the non-blocking guarantee.** The templates exit `0` on every
   failure (invalid JSON, missing `prompt`, unreadable/unknown transcript,
   missing `jq`/`python3`, un-hydrated project) and write nothing. A wrapper
   that wraps or copies them must not turn hook failure into a session
   failure, and must not register them as blocking hooks.
   Besides the journal entries, the hooks write per-session marks in
   `scv/journal/` (ignored by default): the session-state marker
   (`.help-state`, v0.49.0+ — the turn count, the hash of the last diagnosis
   and the context fingerprint that the guide-read record is keyed to), a
   one-turn warning the stop hook reserves and the next prompt hook prints and
   deletes (`.help-warn`), and the per-turn drift log (`.help-drift`). The stop
   hook never rewrites an answer: on drift it only reserves that warning, and
   the turn that carries it gets the per-turn rules text in full again.
   (Until 0.109.0 the marker also held a `protocol` flag and a `.help-nonce`
   file, written by `help-state.sh mark` after the model read the full help
   protocol; that protocol file and the mark are gone.)
   The stop hook also writes the conversation record: one Turn block per turn,
   appended to the session's file under `scv/conversations/` through the same
   redaction filter (`scripts/turn-record.sh`, contract
   `core/contracts/recording.md`). It needs the answer text — the
   `last_assistant_message` field of the stop event's input, or a transcript
   it can read this turn's answer from. Its marks live in `scv/journal/` too
   (`.help-rec-sessions` — which session writes which file — and
   `.help-rec-*` in the turn folder). A turn it could not write never blocks:
   the next prompt hook prints one line once. The session-start hook pairs a
   session opened by a clear with the file of the session it continues.
4. **Never bypass redaction.** All journal writes route through
   `journal-append.sh`, whose redaction filter
   (password/token/secret/api-key values, `Bearer` tokens, `AKIA…` keys →
   `[REDACTED]`) runs before anything hits disk. Wrappers must not write to
   `scv/journal/` directly.
5. Author attribution comes from `core/scripts/lib/author.sh`
   (`git config user.name` → `GIT_AUTHOR_NAME` → `USER` → `unknown`,
   filename-slugged). Wrappers needing a different identity source should
   export `GIT_AUTHOR_NAME` rather than patch the templates.
6. **Expect stdout on the prompt-submitted event (v0.31.0+).**
   `on-user-prompt.sh` prints to stdout in hydrated projects, and hosts that
   add this event's stdout to the model context — Claude Code and Codex both
   do — therefore deliver it on **every** turn, commands or not. Register the
   hook for that reason even where journaling alone did not justify it. These
   blocks ship today, switched from `scv/scv_settings.json`
   (the project `.env` is not read, 0.32.0+):
   - the five-line plain-language *answer shape* reminder, unless
     `SCV_PLAIN_LANGUAGE=off` (absent / `on` / any other value = on); since
     0.96.0 it sets no sentence or length count (`SCV_PLAIN_MAX_SENTENCES` is
     no longer read);
   - the rewrite-and-register block (0.62.0+), unless `SCV_ALWAYS_ON=off` or
     the host ships no prompting guides: it tells the model to rewrite the
     turn's message by its prompting guide, register it, and quote it at the
     top of the answer. Until 0.109.0 a block before it told the model to call
     the help action first; that block and `SCV_FORCE_HELP` are gone — a
     person's turn needs one preparation step, the registration;
   - the preflight diagnosis (0.40.0+): off when `SCV_ALWAYS_ON=off`. It
     carries the project's current state, so the model need not call an action
     to look; a turn whose diagnosis equals the last one gets one line instead;
   - a one-time, one-line notice that names retired setting keys still present
     in the project's settings file (`SCV_FORCE_HELP`, `SCV_HELP_LOAD_ONCE`,
     `SCV_HELP_RELOAD_EVERY`, `SCV_HELP_ECHO`); the file is never changed;
   - the delegate block (0.46.0+), only when `SCV_DELEGATE_EFFORT=on` (off by
     default, independent of the other switches, printed right after the
     rewrite-and-register block and before the diagnosis): deep questions go to a
     background investigator agent when the host ships one
     (`agents/scv-investigator.md` in the Claude wrapper), the session's effort
     dial is never touched, and the full report lands in `scv/raw/`;
   - the show-real guidance (0.66.0+), unless `SCV_SHOW_REAL=off`: three lines
     printed right after the choice line, pointing the model at
     `core/contracts/show-real.md` — for work that changes a result, show the
     real result at its first running moment and ask briefly whether to
     continue or what to fix (through the choice tool with at least two
     options when one is in effect, otherwise one text question). Guidance
     only: no hook blocks on it, and `off` leaves the hook output
     byte-identical to a hook without it.
   None of these blocks enters the journal, and the non-blocking guarantee is
   unchanged.
7. **Register the resume recap on context resets only (v0.47.0+).**
   `on-session-start.sh` prints, in hydrated projects, what the project was in
   the middle of — active plans, the five most recent decisions and open items
   (assembled by `scripts/recap.sh`), plus the most recent *active*
   conversation file in full (other active ones by path only) — so the model
   continues after a `/clear`, an auto-compaction, or a resume instead of
   asking the user to repeat themselves. After a clear (`source` is `clear`)
   that conversation is printed as its last part only — 12,000 characters,
   starting at a turn heading — with one line naming the full record file;
   a clear is meant to empty the context, and the whole record would fill it
   again. After a clear the recap from `scripts/recap.sh` is left out as well:
   one line names the command that prints it. Compaction, resume and an
   unknown `source` keep the recap and the whole text. Register it for exactly those three
   session starts (Claude Code: `SessionStart` with matcher
   `compact|clear|resume`) and **not** for a fresh session start: there the
   first prompt's preflight already carries the project state, and printing
   both would pay twice for the same information. The template reads only
   `scv/scv_settings.json` `SCV_RESUME_RECAP` (absent / `on` / any other
   value = on; only `off` = off), writes nothing except the one-line session-state marker
   (`scv/journal/.help-state`, v0.49.0+ — the context reset that makes the next turn carry the rules and the guide notice again), exits `0` on every failure,
   and routes the conversation text through the redaction filter before it
   reaches stdout. No line cap — a long active conversation is delivered whole
   (a deliberate product decision; measure and revisit if it hurts).

Hosts without hook support cannot capture free conversation — the session-end
protocol summaries partially compensate; the gap is documented in the
project-side `scv/journal/README.md`.

### Stop hook time budget (0.91.0+)

The Stop hook also runs the pure-function check (`core/scripts/pure-bench.sh turn-end`). It starts
only on a turn that changed a file holding catalogued pure functions; every other turn pays one
cheap check (about 9 ms, two processes). When it does start, it compares the changed functions with
the code from before the work began and stops after 35 seconds of measuring, so keep the Stop
hook's timeout at **60 seconds or more**. Over a limit, the hook answers `{"decision":"block"}`
with the real before/after numbers; no wrapper change is needed. `SCV_PURE_BENCH=off` in the
project settings turns it off.

### The project switch (v0.138.0+)

A person can switch SCV off for one project. Every template looks at the switch first and, while it is
off, exits `0` with no output and writes nothing; the guard allows every call. No wrapper change is
needed. The value counts from the next message and is kept for the whole turn.

- **Read and write** it only through `core/scripts/power.sh`, run in the project or with
  `--project-dir <folder>`: no argument reads, `off` and `on` change. Each prints the same two lines —
  `SCV: on|off` and `SCV_FILE: <absolute path>` (the file exists = off, missing = on; a pane may watch
  it, its content means nothing). Exit `0` done, `1` could not (value unchanged, one line on stderr),
  `2` wrong use.
- **Where it is kept:** the repository's `.git/scv-off/`. It is never committed, stays on this computer,
  and worktrees of one repository share it. Without git it is kept in the journal folder.
- **What the model still gets:** one line on the first message after switching off, only in a conversation
  that had received SCV's texts, and the same line once after each compaction (hosts that register
  `on-session-start.sh` for `compact`). On the first message after switching on: one line, then the full rules.
- **An action the person calls still runs** and prints one line on stderr saying that SCV is off
  (`scv_power_tell` in `core/scripts/lib/power.sh`).
- **A wrapper hook with SCV work of its own** should stop as well: from the folder that holds `scv/`,
  source `lib/power.sh`, call `scv_power_gate turn`, and do nothing when `SCV_POWER` is `quiet`.

## 7. Register the workspace guard

`core/template/hooks/guard.sh` is a `PreToolUse` hook that denies writes no SCV
action accounts for: creating a plan file under `<scv_root>/promote/` without a
receipt (Rule A), and writing outside the workflow directory without a receipt
(Rule B). A receipt is minted when the host itself reports that an SCV action is
running — the model cannot fabricate a host event. The rules, the exempt set,
and the reasoning are in
[`core/contracts/guard.md`](../core/contracts/guard.md).

Registration is **wrapper-owned**, like the journal hooks above. The script
names no host and no tool — the only event name in it is the `PreToolUse` that
its denial JSON echoes back — and the wrapper tells it what kind of call this is
by setting `SCV_GUARD_MODE` on each hook entry.

| `SCV_GUARD_MODE` | Register on | Behavior |
|---|---|---|
| `mint` | the host event that reports an SCV action starting | records a receipt for this session and project; never denies |
| `gate-write` | editor-style write tools | reads the target path out of the payload; may deny |
| `gate-bash` | shell / command tools | mints when the command calls into `SCV_GUARD_SCRIPTS`; otherwise checks any patch target named inside the command; may deny |

`mint` takes the reported action id from `.tool_input.skill`, then
`.command_name`, then `.tool_input.command_name`, and mints when the id matches
the allowlist. A host may need more than one `mint` entry — scv-claude-code
registers one on `PreToolUse` with a `Skill` matcher and one on
`UserPromptExpansion`, since either can be the first event that names the
action. A host with no such event mints from `gate-bash` alone: scv-codex
registers no `mint` entry and relies on the action scripts being invoked through
its shell tool. On that arrangement, `SCV_GUARD_SCRIPTS` takes a colon-separated
list of directories, each matched as a fixed string — list both the vendored
Core scripts and the adapter's own script directory, or the adapter-owned
actions (`update`, `set-models`, and any Core action the adapter reroutes)
never mint. That is not hypothetical: scv-codex shipped with only the vendored
directory listed, and its four adapter-routed calls minted nothing — and still
do, until that wrapper's own follow-up release adopts the list form.
`core/contracts/guard.md` records the requirement. Entries must be absolute
paths with no ':' inside them and no surrounding whitespace; the guard drops
anything else instead of matching it.

Optional environment, all supplied by the wrapper:

| Variable | Meaning |
|---|---|
| `SCV_GUARD=off` | disable the guard entirely. Process environment only — never read from a file, or the agent could exempt itself in one line |
| `SCV_GUARD_STATE` | directory holding receipts; defaults to `${TMPDIR:-/tmp}/scv-guard` |
| `SCV_GUARD_ACTIONS` | regex of action ids the host may report in `mint` mode; defaults to the 15 shipped ids |
| `SCV_GUARD_SCRIPTS` | action-script directories, colon-separated absolute paths (no ':' in a path, no stray whitespace — invalid entries are dropped); a shell command containing any of them mints |
| `SCV_GUARD_EXEMPT` | colon-separated extra exempt paths, matched as globs relative to the project root. This is where the host's own config file goes — scv-claude-code passes `.claude/settings.json:.claude/settings.local.json`, scv-codex passes `.codex/config.toml` |
| `SCV_GUARD_RULE_B=off` | keep Rule A only |

Wrapper requirements:

1. **Point the command at a path the host actually provides.** This is the one
   failure that hides itself completely. If the root variable is wrong, the hook
   still fires, the shell finds no script, the host proceeds as it does for any
   missing hook, and nothing anywhere reports a problem — the guard is inert and
   the product looks healthy. scv-codex shipped that way in 0.25.0-codex.1: the
   entry named a plugin-root variable the host does not set. The fix was
   `${PLUGIN_ROOT:-${CLAUDE_PLUGIN_ROOT}}`. Confirm a real denial in a fresh
   session before believing the guard is on; a green build proves nothing here.
2. **Register it as a blocking hook** — the opposite of the journal templates. A
   denial is carried in the hook's own stdout
   (`hookSpecificOutput.permissionDecision = "deny"`), and the script exits `0`
   either way, so the host must be reading that output for the guard to have any
   effect at all.
3. **Keep the timeout short.** Both shipped wrappers use 5 seconds; the guard
   runs on every matched tool call.
4. **Do not turn failure into a denial.** The policy is fail **open**: an empty
   payload, or neither `jq` nor `python3` on the box, prints one line to stderr
   and allows. Only an explicit rule match denies.
   The hosts already proceed when a hook is missing or times out, so closing on
   internal error buys almost nothing against an adversary who simply deletes the
   script, while one guard bug would deny every write in every project at once.
   A wrapper that wraps the script must not convert its exit status into a block.
5. **Let it stay inert off-SCV.** The guard resolves the workflow root by walking
   up from the payload's `cwd` and allows immediately when there is none, so a
   globally registered entry does not affect projects that never adopted SCV.

Receipts are keyed by session and project together, so one earned in a checkout
does not unlock a different one. The session comes from `.session_id` in the
payload; a host that does not supply one shares a single `nosession` key.

## 8. Automated updates

Core releases send a `repository_dispatch` event named
`scv-core-released` with this payload:

```json
{
  "version": "0.24.0",
  "tag": "v0.24.0",
  "asset_url": "https://github.com/wookiya1364/scv-core/releases/download/v0.24.0/scv-core-v0.24.0.tar.gz",
  "checksum_url": "https://github.com/wookiya1364/scv-core/releases/download/v0.24.0/scv-core-v0.24.0.tar.gz.sha256"
}
```

The wrapper workflow downloads both immutable files, verifies SHA-256, vendors
with its profile, runs tests, then opens `chore/core-v<version>`
(`chore/core-<version>` in the Codex wrapper) against `main`. It must never update a permanent branch directly: when the pull
request's checks pass it merges that pull request
(`core/scripts/pr-await-merge.sh`) and goes on to the wrapper's own release.

Three scripts in the pinned Core carry the decisions of that path, so both
wrappers share one implementation:

| Script | Decides |
|---|---|
| `core/scripts/wrapper-release.sh version` | the wrapper's version for a Core version |
| `core/scripts/wrapper-release.sh notes` | the wrapper's release notes from Core's |
| `core/scripts/release-tag-plan.sh` | the tag to create, or a refusal |
| `core/scripts/pr-await-merge.sh` | when the sync pull request can merge |

`wrapper-release.sh version <core> [<suffix>]` prints the Core version itself
without a suffix and `<core>-<suffix>.<N>` with one, where `N` follows the
highest existing `v<core>-<suffix>.<n>` tag. The suffix is an argument because
Core does not know which wrapper is calling.

Optional second provider (v0.51.0+): when the user has installed Graft (`graft` on PATH and a
`graft/` graph), `core/scripts/graft.sh` reads `graft blast` / `graft ask` and the helpers print
`GRAFT_STATUS: ready` plus the extra blocks; otherwise `GRAFT_STATUS: absent` is the only
difference. Wrappers need no change; SCV never installs, initialises or hooks Graft.

## 9. Per-model prompting guides (v0.59.0+, optional)

Each model family publishes its own prompting guide. A wrapper may ship offline copies of the
official guides for the models its host runs, and the per-turn hook then makes the answering
model read the guide for itself (once per model per context) and rewrite each request against
it, asking one Socratic question only when a gap cannot be filled from the conversation or the
repository (`core/protocols/help/prompt-refine.md`). Core never carries a guide or a model name
— the guides stay in the wrapper, and Core reads them as data.

1. **Put the guides in one folder** of the wrapper, verbatim, one file per guide. Head each file
   with its source URL, the date it was fetched, and the copyright holder.
2. **Index them** in `INDEX.tsv` in the same folder (tab-separated; `#` lines and blank lines are
   ignored):

   ```text
   @refresh   <script path, relative to the folder>        # optional: the stale notice shows it
   <model id> <key> <file> <source url> <fetched YYYY-MM-DD>
   *          <key> <file> <source url> <fetched YYYY-MM-DD>  # optional: a guide for every model
   ```

   Model ids match **exactly** after normalization (lowercase, trimmed, a trailing `[…]` marker
   removed) — never by prefix, because ids like `x-5` and `x-5-5` coexist.
3. **Point the profile at the folder**: `SCV_PROMPTING_GUIDES=<path>` — relative to the Core root the
   help action **runs from** (the directory whose `host-profile.env` the running `scripts/help.sh`
   reads), or absolute. Path characters only. That root differs by wrapper: the Claude wrapper runs its
   projected `<plugin>/scripts/help.sh`, so its value is `prompting`; the Codex wrapper runs the vendored
   `<plugin>/vendor/scv-core/core/scripts/help.sh`, so its value is `../../../prompting`. 0.59.0 shipped
   the Claude wrapper with the vendored-core form and every real turn answered `GUIDE: none` — test the
   resolution from the path the host actually executes, not from the vendored copy.
4. **Tell the model its id where the host does not.** The register command (and the help protocol) asks the model to pass the
   exact model id its system prompt names; a host whose system prompt does not name it should say,
   in its runtime reference, where the model can read it.

Without the key, or for a model the index does not list, help prints `GUIDE: none` and behaves
exactly as before. The Stop hook also tags each journaled answer with the answering model when
the transcript carries it (`### [HH:MM:SS] assistant · <model id>`), which `scripts/metrics.sh`
counts per model.

Since v0.60.0 the Stop hook also **judges the result** — no wrapper change is needed. On a turn where
help printed `GUIDE: load`, it gives the exact read-mark command (`GUIDE_MARK_CMD:`) and leaves a turn
record (`scv/journal/.help-guide-turn`); the Stop hook (`model-prompting.sh stop`) then warns on the next
turn, through the `.help-warn` channel, when the mark is missing (and the
next help prints `load` again), or when the turn's conversation block carries a rewritten-request
paragraph but the answer shows no `>` quote. Each verdict is one line in `.help-drift`. Since v0.60.1 the
unread warning carries the exact guide paths and read-mark command help printed that turn, and a context
reset (resume · compaction · clear) keeps the guide warning block while dropping the others. Since v0.61.0
the prompt hook also tells the model, on the first turn of a new context, to read the guides last
resolved (`scv/journal/.help-guide-last`) before answering — hook input carries no model id. Help is no
longer called every turn, so the register command keeps that record current: it stores the model id it was
given, and when that model's guide is unread in this context it prints the same `GUIDE:` lines after its
`REGISTERED:` / `REWRITE:` lines. The read mark (`model-prompting.sh mark`) creates the context fingerprint
when there is none.

**Registration (v0.62.0+; requirement checklists removed in 0.88.0).** When the guides folder has an
`INDEX.tsv` with at least one guide row, every user message — however short — is rewritten by the answering
model's guide and registered (`model-prompting.sh register`: one `scope` line saying what the turn changes
and one `rewrite` line); the guard refuses editor-style writes before the turn's registration, and the Stop
hook blocks the stop once (`{"decision":"block"}`) when the turn is unregistered or its rewrite is not
quoted. A model with no index row reads the common (`*`) guide alone. `checklist-<key>.tsv` files are no
longer read — delete them; an older submission that still carries item lines is accepted and those lines
are ignored. Without an index neither the write refusal nor this registration check runs.
The guides folder is searched from the Core root up to three levels, so one profile value serves both the
projected scripts and the vendored hooks.

**Recommended effort (0.89.0+, optional).** Ship `EFFORT.tsv` beside `INDEX.tsv` to have SCV ask once when the
session's effort differs from what the model's official guide recommends. One row per model, tab-separated:
`<model id>`, `<recommended: low|medium|high|xhigh|max>`, `<condition or ->`, `<the guide's sentence, verbatim>`,
`<source file>`; `#` lines are comments. Name the transcript key that holds a turn's effort in the host profile
(`SCV_EFFORT_LOG_KEY`). The prompt hook then carries one `[SCV effort]` line — current value, recommended value,
the quoted sentence, the condition — telling the model to ask through the choice tool; the user changes the
value, never SCV or the model. The same condition (model · current · recommended) is asked once per project — a new
session does not ask it again; a changed condition is asked again. Nothing is asked when the value is unknown (a session's first turn, no key),
the model has no row, the run is unattended, or `SCV_EFFORT_RECOMMEND=off`. Without the file nothing changes.

**One block per check per turn (v0.64.2+).** The Stop hook's checks — the registration check above, the
principle check and the choice check — share one rule, written once in `core/contracts/choices.md` rule 7. What
a wrapper needs to know: the hook applies that rule to continuing stops only when the Stop input carries
`session_id` (without it, continuing stops keep the earlier rule); it keeps its per-turn state in
`scv/journal/.help-turn-gates` (and `.help-turn-gates.*` while writing) — add both to any ignore list that names
journal markers one by one; and where the transcript cannot show the turn's earlier messages (a Codex-shaped
transcript), the registration check keeps the earlier rule while continuing.

**The rewrite stays current (v0.65.0+).** What a wrapper should know:

- *Per-session turn state.* The turn token, registration, per-turn gate record, next-turn warnings and
  the turn's guide record live per session under `scv/journal/.help-turns/<session_id>/` (the shared
  `scv/journal/` places stay in use for hosts whose prompt hook carries no `session_id`). Add
  `scv/journal/.help-turns/` to any ignore list that names journal markers one by one — the template's
  `scv/journal/.help-*` line already covers it. A session that never received a person's message (a
  teammate or other sub-session working for a lead) is not gated and leaves the lead's state alone; a
  tool call inside a subagent (payload `agent_id`) gets no opinion from the write gate.
- *Re-register after a choice answer.* Register `on-choice-answer.sh` for the event that fires after
  the host's choice tool returns the user's answer (Claude Code: `PostToolUse`, matcher = the
  `SCV_CHOICE_TOOL` name). The next editor write is refused until the model registers again —
  `register --keep` when the scope is unchanged. A host without a choice tool registers nothing.
- *The guide counts as read only when its text reached the model (v0.111.0+).* Where the session's transcript
  is a JSONL file of `assistant` / `user` lines (results carry a `tool_use_id`), "read" is decided from it: the
  guide's own lines found in the tool results the model received must cover 90% of the guide's text. Since v0.129.0
  the text is matched line by line, so it counts whatever file it was read from (a saved long output too), and a
  compaction boundary drops only the messages it does not list in `compactMetadata.preservedMessages.uuids` (a
  boundary without that list drops all). A mark command alone no longer makes a guide read. With no such record, `mark`
  and `register` are refused — the last line of the refusal names the files to read — and the next turn's text
  carries the guide notice again. A host whose transcript has another shape keeps the earlier rule (the mark
  decides); nothing changes for it and no wrapper change is needed.
- *Every-tool rules (v0.80.0+).* Register `guard.sh` with `SCV_GUARD_MODE=gate-any` on every tool the host can
  gate (Claude Code: `PreToolUse` with no matcher; Codex: the shell and patch matchers it already gates). The mode
  carries the rules that look at a tool call itself (`core/contracts/guard.md` Rules S, Q and W). It was introduced
  for "help first" (Rule H), which is removed: no tool is refused for a missing help call any more, and
  `SCV_HELP_FIRST_ALLOW` — the regex of tool names that rule let through — may stay in a hook entry but is ignored.
- *Language correction (v0.79.0+).* Register `on-lang-check.sh` for the event that fires after every
  tool call and accepts extra context for the model (Claude Code: `PostToolUse`, no matcher). With
  `SCV_LANG=korean`, progress text that drifts into another language is corrected inside the turn;
  the stop hook blocks a final answer that drifted (once per turn). A host without such an event
  registers nothing — the per-turn language line and the stop-hook check still apply.
- *Scope check.* A registration whose `scope` cell opens with a whole-turn no-change phrase — `변경 없음 — …`
  (the form the per-turn block asks for), and a short list of equivalents such as `읽기만`, `파일 · 코드는 바꾸지 않는다`,
  `No changes —`, `read-only:`, `変更なし` — refuses project-file writes outside the workflow tree until the model
  registers a new scope. The phrase must end there (a dash, colon, comma, full stop, bracket or the end follows), and a
  cell that names an exception (`except`, `other than`, `말고`, `외에`, `빼고`, `제외`, `以外`) is never refused. A write from
  inside a subagent is not refused for a missing registration, but it does follow this check and the choice-answer
  check of the session that delegated it (the reason tells the subagent to hand the edit back).
- *Guide reads from the transcript.* With a readable transcript (the prompt hook's `transcript_path`),
  help decides `GUIDE: load` only when the session's transcript shows no read-mark command for the
  current model after the last compaction boundary — reconnects and resumes no longer re-read the
  guide. Without a transcript the earlier fingerprint rule applies.
- *Visible first.* The answer's first line is the full rewrite as a `>` quote (`> **다시 쓴 요청**: …`,
  0.76.0+ — before, a top line plus a quote after the conclusion); the Stop hook checks it is there and on top. For a long final
  message it reads the last 64KB for the choice check (a code block cut at the window's start is closed first) and
  the table and fence lines of the whole message (up to 128KB of them) for the principle check.
- *Sub-sessions stay out of the journal.* A session that never received a person's message writes no journal entry
  on stop — the lead records the result in its own answer.
- *Automatic inputs that skip the per-turn hook.* With `SCV_AUTO_PROMPT_PREFIX`/`SCV_AUTO_PROMPT_SUFFIX` and the
  tag in `SCV_AUTO_PROMPT_TAGS`, a turn opened by a message from another session (Claude Code delivers these without
  `UserPromptSubmit`) is treated as an automatic turn once the person turn before it has ended.
- *After `/clear`.* `/clear` starts a new session id, so next-turn warnings scheduled in the old session stay with
  it. The new context gets the guide instruction from the first-turn guide block instead (its transcript shows no read).
