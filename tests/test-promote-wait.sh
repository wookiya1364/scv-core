#!/usr/bin/env bash
# The merge gate (core/scripts/pr-await-merge.sh), replayed against recorded PR states.
#
# It was written for the promotion chain and now waits on the wrappers' Core-sync
# pull request. This block has been wrong twice, both times in CI only, and both times the
# symptom was a promotion that half-completed and needed a hand-merge. A text
# assertion would not have caught either one: the first version read plausibly
# ("wait for checks to pass") and the second read more plausibly still ("wait
# for checks to exist"). What was wrong was the behaviour on one specific input
# — a skipped matrix placeholder that arrives before the real jobs — so the
# behaviour is what this file tests.
#
# It extracts the live block from core/scripts/pr-await-merge.sh between the
# await-mergeable markers and runs it with `gh` and `sleep` stubbed. Editing the
# script changes what this test executes; deleting the markers fails it.

set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WF="$ROOT/core/scripts/pr-await-merge.sh"

PASS=0; FAIL=0
pass() { echo "  ✓ $1"; PASS=$((PASS+1)); }
fail() { echo "  ✗ $1"; [[ $# -gt 1 ]] && printf '%s\n' "$2" | sed 's/^/      /'; FAIL=$((FAIL+1)); }

command -v jq >/dev/null 2>&1 || { echo "  ✓ (skip) jq unavailable"; exit 0; }
[[ -f "$WF" ]] || { echo "missing $WF" >&2; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# ---- extract the live block ------------------------------------------------
# Text, sliced by the two markers. (While the block lived in a workflow file the
# first version loaded it with PyYAML, which is absent on the macOS runner — so
# the test died there while Linux stayed green.)
#
# The lines are taken verbatim, indentation and all. Shell does not care about
# leading whitespace, and not transforming the text at all is the version with
# nothing to get wrong.
awk '
  /# >>> await-mergeable/ { f = 1 }
  /# <<< await-mergeable/ { f = 0 }
  f
' "$WF" > "$TMP/block.sh"
lines="$(wc -l <"$TMP/block.sh" | tr -d ' ')"
if (( lines > 25 )); then
  pass "[0] sliced the live block from pr-await-merge.sh ($lines lines)"
else
  fail "[0] the sliced block is implausibly short ($lines lines) — markers likely moved"
fi

# ---- stubs -----------------------------------------------------------------
# Each `gh pr view` call consumes the next fixture line. That models a PR whose
# state advances while the loop watches it, which is the whole point: a fixture
# that never changes cannot distinguish "waited correctly" from "gave up".
mkdir -p "$TMP/bin"
cat >"$TMP/bin/gh" <<'STUB'
#!/usr/bin/env bash
case "$1 $2" in
  "pr view")
    # The script's own first question (which branches is this?) is not a state of the
    # PR: answer it without moving the cursor.
    case "$*" in *headRefName*) echo "${PR_REFS:-}"; exit 0 ;; esac
    # Whether the PR is merged — asked after a merge call that ended in an error.
    case "$*" in *"--json state"*) echo "{\"state\":\"$(cat "${PR_STATE_FILE:-/nonexistent}" 2>/dev/null || echo OPEN)\"}"; exit 0 ;; esac
    n=$(cat "$FIXTURE_CURSOR" 2>/dev/null || echo 1)
    total=$(wc -l <"$FIXTURE_FILE")
    [ "$n" -gt "$total" ] && n="$total"          # hold on the last state
    sed -n "${n}p" "$FIXTURE_FILE"
    echo $((n + 1)) >"$FIXTURE_CURSOR"
    ;;
  "pr update-branch") echo "update-branch" >>"$CALL_LOG" ;;
  "pr merge") echo "merge $3 $4" >>"$CALL_LOG"
    # MERGE_SAYS_FILE: what each merge call answers, one line a call, "exit code|what gh prints". The last line repeats.
    if [ -n "${MERGE_SAYS_FILE:-}" ]; then
      n="$(grep -c '^merge ' "$CALL_LOG")"
      line="$(sed -n "${n}p" "$MERGE_SAYS_FILE")"; [ -n "$line" ] || line="$(tail -n 1 "$MERGE_SAYS_FILE")"
      [ -z "${line#*|}" ] || echo "${line#*|}" >&2
      # MERGE_LANDS=1: GitHub answers with an error, but the merge went through.
      if [ "${line%%|*}" = 0 ] || [ "${MERGE_LANDS:-0}" = 1 ]; then echo MERGED >"$PR_STATE_FILE"; fi
      exit "${line%%|*}"
    fi
    exit "${MERGE_RC:-0}" ;;
  # check-run annotations: the job id → how many "not acquired" messages (the real call
  # filters with --jq; the stub answers with the filtered count)
  "api "*) j="${2%/annotations}"; j="${j##*/}"; sed -n "s/^$j //p" "$ANN_FILE" | head -n 1 ;;
  "run rerun") echo "rerun $3" >>"$CALL_LOG"; exit "${RERUN_RC:-0}" ;;
  *) : ;;
esac
exit 0
STUB
chmod +x "$TMP/bin/gh"
# The real block sleeps 10s per turn and waits up to 1800s. Replaying that
# honestly would take thirty minutes per scenario, so time is stubbed — the
# loop's arithmetic is unchanged, only its cost.
cat >"$TMP/bin/sleep" <<'STUB'
#!/usr/bin/env bash
echo "$1" >>"${NAP_LOG:-/dev/null}"
exit 0
STUB
chmod +x "$TMP/bin/sleep"
export PATH="$TMP/bin:$PATH"

# ---- harness ---------------------------------------------------------------
# Returns: "MERGE" when the block falls through to the merge, "STOP" when it
# returns non-zero. Both are correct outcomes; which one is correct depends on
# the fixture.
run_case() {
  local fixture="$1"
  printf '%s\n' "$fixture" >"$TMP/fixture.jsonl"
  echo 1 >"$TMP/cursor"
  : >"$TMP/calls"
  # The block is sourced inside a function so its `local` and `return` are legal.
  # `await` must NOT end in an explicit `return` — a `return` in a sourced file
  # ends the sourcing, not the caller, so a trailing `return 0` would swallow
  # every stop decision and report MERGE for all of them.
  #
  # Its stdout goes to stderr: the block narrates progress, and that narration
  # would otherwise be indistinguishable from the verdict.
  # 222 · 333: annotations that say "not acquired"; 444 · 555: the names of the steps that failed
  printf '222 1\n333 0\n444 Verdict\n555 Contracts, shared regression and focused suites (this shard)\n' >"$TMP/ann"
  FIXTURE_FILE="$TMP/fixture.jsonl" FIXTURE_CURSOR="$TMP/cursor" CALL_LOG="$TMP/calls" \
  ANN_FILE="$TMP/ann" GITHUB_REPOSITORY=o/r \
  bash -c '
    set -uo pipefail
    number=1 head=chore/core-v1.2.3 base=main
    await() { . "'"$TMP"'/block.sh"; }
    if await >&2; then echo MERGE; else echo STOP; fi
  ' 2>"$TMP/stderr"
}

check() {  # check <name> <expected> <fixture>
  local got; got="$(run_case "$3")"
  if [[ "$got" == "$2" ]]; then
    pass "$1"
  else
    fail "$1" "expected $2, got $got"
  fi
}

# Two-state fixtures are built as plain variables and joined with a newline. Written inline inside
# "$( printf … )", bash 3.2 (the macOS default) brace-expands the JSON — {"a":1,"b":2} splits at the
# comma — so the block read broken JSON, called the state unknown-but-not-blocked, and merged.
NL=$'\n'
SKIPPED_PLACEHOLDER='{"name":"Contract (${{ matrix.os }})","status":"COMPLETED","conclusion":"SKIPPED"}'
OK='{"name":"check-branch-flow","status":"COMPLETED","conclusion":"SUCCESS"}'
OK2='{"name":"Contract (ubuntu-latest)","status":"COMPLETED","conclusion":"SUCCESS"}'
RUNNING='{"name":"Contract (macos-latest)","status":"IN_PROGRESS","conclusion":null}'
BAD='{"name":"Contract (ubuntu-latest)","status":"COMPLETED","conclusion":"FAILURE"}'

# [1] The regression this file was written for, stated so that only correct
# behaviour passes. This is PR #115's rollup at the instant the old code merged:
# one skipped placeholder, no real jobs yet, GitHub still calling the PR BLOCKED.
#
# The fixture then turns red. A block that merges on the placeholder alone never
# sees that and reports MERGE; a block that waits sees the failure and stops. An
# "it eventually merges" fixture cannot tell the two apart — both end in MERGE —
# which is why the assertion is the negative one.
L1="{\"mergeStateStatus\":\"BLOCKED\",\"statusCheckRollup\":[$SKIPPED_PLACEHOLDER]}"
L2="{\"mergeStateStatus\":\"BLOCKED\",\"statusCheckRollup\":[$SKIPPED_PLACEHOLDER,$BAD]}"
check "[1] a lone skipped matrix placeholder does not count as a finished CI run" STOP "$L1$NL$L2"

# [1b] The same opening, resolving green: the merge must still go through.
L1="{\"mergeStateStatus\":\"BLOCKED\",\"statusCheckRollup\":[$SKIPPED_PLACEHOLDER]}"
L2="{\"mergeStateStatus\":\"CLEAN\",\"statusCheckRollup\":[$SKIPPED_PLACEHOLDER,$OK,$OK2]}"
check "[1b] once the real checks arrive and pass, it merges" MERGE "$L1$NL$L2"

# [2] The same opening state that never resolves. It must give up and leave the
# PR open, not merge.
check "[2] a PR that stays BLOCKED is never merged" STOP \
  "{\"mergeStateStatus\":\"BLOCKED\",\"statusCheckRollup\":[$SKIPPED_PLACEHOLDER]}"

# [3] The trap on the other side. Requiring CLEAN alone would deadlock here:
# the skipped placeholder holds the rollup at UNSTABLE forever even though
# every required check has passed.
check "[3] UNSTABLE with nothing pending still merges" MERGE \
  "{\"mergeStateStatus\":\"UNSTABLE\",\"statusCheckRollup\":[$SKIPPED_PLACEHOLDER,$OK]}"

# [4] A real failure stops the chain immediately — it does not wait out 1800s.
check "[4] a failed check stops the chain" STOP \
  "{\"mergeStateStatus\":\"BLOCKED\",\"statusCheckRollup\":[$BAD,$OK]}"

# [5] Still running: not ready, whatever the state says.
check "[5] a check still in progress is not ready" STOP \
  "{\"mergeStateStatus\":\"CLEAN\",\"statusCheckRollup\":[$RUNNING,$OK]}"

# [6] A commit status (the other rollup shape) carries `state`, not
# `status`/`conclusion`. Reading only check runs makes these invisible.
check "[6] a pending commit status is not ready" STOP \
  '{"mergeStateStatus":"CLEAN","statusCheckRollup":[{"context":"ci/legacy","state":"PENDING"}]}'
check "[7] a failed commit status stops the chain" STOP \
  '{"mergeStateStatus":"CLEAN","statusCheckRollup":[{"context":"ci/legacy","state":"FAILURE"}]}'

# [8] A repo with no CI at all must still merge.
check "[8] no checks configured merges" MERGE \
  '{"mergeStateStatus":"CLEAN","statusCheckRollup":[]}'

# [9] Conflicts and drafts are not worth 1800s of waiting.
check "[9] a conflicting PR stops immediately" STOP \
  "{\"mergeStateStatus\":\"DIRTY\",\"statusCheckRollup\":[$OK]}"

# [10] UNKNOWN is GitHub not having computed mergeability yet, not a verdict.
check "[10] UNKNOWN is not treated as ready" STOP \
  "{\"mergeStateStatus\":\"UNKNOWN\",\"statusCheckRollup\":[$OK]}"

# [11] BEHIND asks for an update and then proceeds.
L1="{\"mergeStateStatus\":\"BEHIND\",\"statusCheckRollup\":[$OK]}"
L2="{\"mergeStateStatus\":\"CLEAN\",\"statusCheckRollup\":[$OK]}"
run_case "$L1$NL$L2" >/dev/null
if grep -q update-branch "$TMP/calls"; then
  pass "[11] a BEHIND head is brought up to date rather than waited out"
else
  fail "[11] BEHIND did not trigger update-branch"
fi

# [12]–[15] A job GitHub never started (0.81.3). The arm64 macOS pool ran dry on
# 2026-11-04/05 and jobs ended CANCELLED with "The job was not acquired by Runner ...".
# That is not a test result: re-run it and keep waiting. Anything else still stops.
NEVER='{"name":"Shard (macos 1/5)","status":"COMPLETED","conclusion":"CANCELLED","detailsUrl":"https://github.com/o/r/actions/runs/111/job/222"}'
CANCELLED_RAN='{"name":"Shard (macos 2/5)","status":"COMPLETED","conclusion":"CANCELLED","detailsUrl":"https://github.com/o/r/actions/runs/111/job/333"}'
L1="{\"mergeStateStatus\":\"BLOCKED\",\"statusCheckRollup\":[$NEVER,$OK]}"
L2="{\"mergeStateStatus\":\"CLEAN\",\"statusCheckRollup\":[$OK,$OK2]}"
check "[12] a job no runner picked up is re-run and the wait goes on" MERGE "$L1$NL$L2"
if grep -qx 'rerun 111' "$TMP/calls"; then pass "[12b] the run that held it was re-run"; else fail "[12b] no re-run of run 111" "$(cat "$TMP/calls")"; fi
check "[13] a cancelled job that did start still stops the chain" STOP \
  "{\"mergeStateStatus\":\"BLOCKED\",\"statusCheckRollup\":[$CANCELLED_RAN,$OK]}"
check "[14] a never-started job next to a real failure stops — no re-run hides the failure" STOP \
  "{\"mergeStateStatus\":\"BLOCKED\",\"statusCheckRollup\":[$NEVER,$BAD]}"
if grep -q rerun "$TMP/calls"; then fail "[14b] re-ran despite a real failure" "$(cat "$TMP/calls")"; else pass "[14b] nothing was re-run"; fi
# [15]–[15f] The wait ends by time, not by a number of re-runs (0.127.0). GitHub refuses a re-run while the run is
# still going; counting those refusals made the wait give up after two minutes.
check "[15] a pool that never comes back still ends the wait" STOP \
  "{\"mergeStateStatus\":\"BLOCKED\",\"statusCheckRollup\":[$NEVER,$OK]}"
n="$(grep -c '^rerun ' "$TMP/calls")"
if [[ "$n" -gt 3 && "$n" -le 50 ]]; then pass "[15b] re-runs go on past three and stay under GitHub's limit of 50 ($n)"; else fail "[15b] re-runs: $n"; fi
if grep -q '^::error::.*no runner' "$TMP/stderr"; then pass "[15c] the reason says that no runner came"; else fail "[15c] the reason is missing" "$(tail -2 "$TMP/stderr")"; fi
STILL="{\"mergeStateStatus\":\"BLOCKED\",\"statusCheckRollup\":[$NEVER,$RUNNING]}"
check "[15d] a never-started job beside a running one waits for the run to end" MERGE "$STILL$NL$STILL$NL$STILL$NL$STILL$NL$STILL$NL$L2"
if grep -q rerun "$TMP/calls"; then fail "[15d] re-ran while the run was still going" "$(cat "$TMP/calls")"; else pass "[15d] nothing was re-run meanwhile"; fi
export RERUN_RC=1
check "[15e] re-runs GitHub refuses are not counted" MERGE "$L1$NL$L1$NL$L1$NL$L1$NL$L1$NL$L1$NL$L2"
unset RERUN_RC
QUEUED='{"name":"Shard (macos 1/5)","status":"QUEUED","conclusion":null}'
LONG=""
for _ in $(seq 1 200); do LONG="$LONG{\"mergeStateStatus\":\"BLOCKED\",\"statusCheckRollup\":[$QUEUED,$OK]}$NL"; done
check "[15f] a job queued for more than 30 minutes is still waited for" MERGE "$LONG$L2"
# [15g]–[15i] How core's own run ends when the pool is dry (run 49827137609, 2026-12-17): the shards no runner picked
# up, and beside them the result job that failed because of them — it did get a runner, so it looks like a real failure.
VERDICT='{"name":"Contracts (macos-latest)","status":"COMPLETED","conclusion":"FAILURE","detailsUrl":"https://github.com/o/r/actions/runs/111/job/444"}'
BROKEN='{"name":"Shard (macos 3/7)","status":"COMPLETED","conclusion":"FAILURE","detailsUrl":"https://github.com/o/r/actions/runs/111/job/555"}'
check "[15g] the result job of a run whose shards never started is not a failure of its own" MERGE \
  "{\"mergeStateStatus\":\"BLOCKED\",\"statusCheckRollup\":[$NEVER,$VERDICT,$OK]}$NL$L2"
if grep -qx 'rerun 111' "$TMP/calls"; then pass "[15g] the run was re-run"; else fail "[15g] no re-run" "$(cat "$TMP/calls")"; fi
check "[15h] a shard that ran and failed still stops, whatever stands beside it" STOP \
  "{\"mergeStateStatus\":\"BLOCKED\",\"statusCheckRollup\":[$NEVER,$VERDICT,$BROKEN]}"
check "[15i] a failed result job alone still stops" STOP \
  "{\"mergeStateStatus\":\"BLOCKED\",\"statusCheckRollup\":[$VERDICT,$OK]}"

# [20]–[25] The script as the wrappers call it: wait, then merge — or only wait.
REFS='{"headRefName":"chore/core-v1.2.3","baseRefName":"main"}'
CLEAN="{\"mergeStateStatus\":\"CLEAN\",\"statusCheckRollup\":[$OK,$OK2]}"
RED="{\"mergeStateStatus\":\"BLOCKED\",\"statusCheckRollup\":[$BAD,$OK]}"
script_case() {  # script_case <fixture> <refs json> <merge exit> <args...> → the script's exit code
  local fixture="$1" refs="$2" mrc="$3"; shift 3
  printf '%s\n' "$fixture" >"$TMP/fixture.jsonl"; echo 1 >"$TMP/cursor"; : >"$TMP/calls"
  FIXTURE_FILE="$TMP/fixture.jsonl" FIXTURE_CURSOR="$TMP/cursor" CALL_LOG="$TMP/calls" ANN_FILE="$TMP/ann" \
  PR_REFS="$refs" MERGE_RC="$mrc" GITHUB_REPOSITORY=o/r bash "$WF" "$@" >"$TMP/stdout" 2>&1
  echo $?
}
rc="$(script_case "$L1$NL$CLEAN" "$REFS" 0 7)"
if [[ "$rc" == 0 ]] && grep -qx 'merge 7 --merge' "$TMP/calls"; then pass "[20] a green PR is merged (exit 0, one merge commit)"; else fail "[20] exit $rc" "$(cat "$TMP/calls" "$TMP/stdout")"; fi
rc="$(script_case "$CLEAN" "$REFS" 0 7 --no-merge)"
if [[ "$rc" == 0 ]] && ! grep -q '^merge' "$TMP/calls"; then pass "[21] --no-merge waits and leaves the PR open"; else fail "[21] exit $rc" "$(cat "$TMP/calls")"; fi
rc="$(script_case "$RED" "$REFS" 0 7)"
if [[ "$rc" == 1 ]] && ! grep -q '^merge' "$TMP/calls"; then pass "[22] a red check ends in exit 1 and nothing is merged"; else fail "[22] exit $rc" "$(cat "$TMP/calls")"; fi
rc="$(script_case "$CLEAN" "$REFS" 1 7)"
[[ "$rc" == 1 ]] && pass "[23] a merge GitHub refuses ends in exit 1" || fail "[23] exit $rc"
rc="$(script_case "$CLEAN" "" 0 7)"
if [[ "$rc" == 1 ]] && ! grep -q '^merge' "$TMP/calls"; then pass "[24] a PR that cannot be read is not waited on"; else fail "[24] exit $rc"; fi

# [26]–[32] The merge call itself (0.130.0). On 2026-12-17 every check of a wrapper's sync PR had passed and the one
# merge call got GitHub's server error; the run failed and nothing was released. A short server error is tried again;
# a real refusal still fails at the first answer.
SERVER_ERROR='GraphQL: Something went wrong while executing your query on 2026-12-17T16:03:49Z. Please include `AAAA:BBBBB:1111111:2222222:33333333` when reporting this issue.'
merge_case() {  # merge_case <what each merge call answers, a line a call> [MERGE_LANDS] → the script's exit code
  printf '%s\n' "$1" >"$TMP/merge-says"; echo OPEN >"$TMP/pr-state"
  MERGE_SAYS_FILE="$TMP/merge-says" PR_STATE_FILE="$TMP/pr-state" MERGE_LANDS="${2:-0}" script_case "$CLEAN" "$REFS" 0 7
}
merges() { grep -c '^merge ' "$TMP/calls"; }
rc="$(merge_case "1|$SERVER_ERROR${NL}0|")"
if [[ "$rc" == 0 && "$(merges)" == 2 ]]; then pass "[26] one server error at the merge is tried again and the PR is merged"; else fail "[26] exit $rc, merge calls $(merges)" "$(cat "$TMP/stdout")"; fi
if grep -q '^Merged #7' "$TMP/stdout"; then pass "[26b] it says the PR was merged"; else fail "[26b] no merged line" "$(cat "$TMP/stdout")"; fi
rc="$(merge_case "1|HTTP 502: Bad Gateway (https://api.github.com/graphql)${NL}1|$SERVER_ERROR${NL}0|")"
if [[ "$rc" == 0 && "$(merges)" == 3 ]]; then pass "[27] two server errors in a row are still tried again"; else fail "[27] exit $rc, merge calls $(merges)" "$(cat "$TMP/stdout")"; fi
rc="$(merge_case "1|$SERVER_ERROR")"
n="$(merges)"
if [[ "$rc" == 1 && "$n" -ge 3 && "$n" -le 6 ]]; then pass "[28] a server error that stays ends in exit 1 after a few tries ($n)"; else fail "[28] exit $rc, merge calls $n" "$(cat "$TMP/stdout")"; fi
if grep -q "^::error::Could not merge #7.*$n" "$TMP/stdout"; then pass "[28b] the reason says how many times it tried"; else fail "[28b] the reason does not say the tries" "$(tail -2 "$TMP/stdout")"; fi
rc="$(merge_case "1|GraphQL: Pull request is not mergeable: the merge commit cannot be cleanly created. (mergePullRequest)${NL}0|")"
if [[ "$rc" == 1 && "$(merges)" == 1 ]]; then pass "[29] a conflict GitHub reports at the merge fails at once"; else fail "[29] exit $rc, merge calls $(merges)" "$(cat "$TMP/stdout")"; fi
rc="$(merge_case "1|GraphQL: Required status check \"Contract (macos-latest)\" is failing. (mergePullRequest)${NL}0|")"
if [[ "$rc" == 1 && "$(merges)" == 1 ]]; then pass "[30] a failed required check reported at the merge fails at once"; else fail "[30] exit $rc, merge calls $(merges)" "$(cat "$TMP/stdout")"; fi
rc="$(merge_case "1|GraphQL: Pull request is in draft state and cannot be merged. Something went wrong? No. (mergePullRequest)${NL}0|")"
if [[ "$rc" == 1 && "$(merges)" == 1 ]]; then pass "[31] a draft reported at the merge fails at once"; else fail "[31] exit $rc, merge calls $(merges)" "$(cat "$TMP/stdout")"; fi
rc="$(merge_case "1|$SERVER_ERROR" 1)"
if [[ "$rc" == 0 && "$(merges)" == 1 ]]; then pass "[32] an error answer to a merge that went through is not merged again"; else fail "[32] exit $rc, merge calls $(merges)" "$(cat "$TMP/stdout")"; fi
rc="$(merge_case "1|some answer nobody has seen before${NL}0|")"
if [[ "$rc" == 1 && "$(merges)" == 1 ]]; then pass "[33] an answer it does not know fails at once"; else fail "[33] exit $rc, merge calls $(merges)" "$(cat "$TMP/stdout")"; fi
rc="$(script_case "$CLEAN" "$REFS" 0 not-a-number)"
[[ "$rc" == 2 ]] && pass "[25] a bad PR number is a usage error (exit 2)" || fail "[25] exit $rc"

# [34]–[38] A PR somebody else merged. A Mac that runs the checks no runner came for merges the sync PR itself
# (tools/mac-gap.sh wrapper); the wrapper's sync run, waiting on the same PR, then has to go on to the release.
# pr632-merged.json is what GitHub answers for such a PR: scv-codex #632 after its merge — state MERGED, and
# mergeStateStatus UNKNOWN for good. Before the change this read as "not yet" 180 times and ended in exit 1.
MERGED_PR="$(cat "$ROOT/tests/fixtures/mac-checks/pr632-merged.json")"
export NAP_LOG="$TMP/naps"
: >"$NAP_LOG"; rc="$(script_case "$MERGED_PR" "$REFS" 0 632)"
if [[ "$rc" == 0 && "$(cat "$TMP/cursor")" == 2 && ! -s "$NAP_LOG" && "$(merges)" == 0 ]]; then pass "[34] a merged PR ends the wait at the first read: exit 0, one read, no wait, no merge call"
else fail "[34] exit $rc, reads $(( $(cat "$TMP/cursor") - 1 )), waited $(awk '{ s += $1 } END { print s + 0 }' "$NAP_LOG")s, merge calls $(merges)" "$(cat "$TMP/stdout")"; fi
if grep -q '^#632 is already merged' "$TMP/stdout" && grep -q '^Merged #632' "$TMP/stdout"; then pass "[35] it says the PR was merged already"; else fail "[35] no such line" "$(cat "$TMP/stdout")"; fi
rc="$(script_case "$L1$NL$L1$NL$MERGED_PR" "$REFS" 0 632)"
if [[ "$rc" == 0 && "$(merges)" == 0 ]]; then pass "[36] a PR merged during the wait ends it too"; else fail "[36] exit $rc, merge calls $(merges)" "$(cat "$TMP/stdout")"; fi
rc="$(script_case "$MERGED_PR" "$REFS" 0 632 --no-merge)"
if [[ "$rc" == 0 && "$(merges)" == 0 ]]; then pass "[37] --no-merge answers the same for a merged PR"; else fail "[37] exit $rc" "$(cat "$TMP/stdout")"; fi
unset NAP_LOG
rc="$(merge_case "1|GraphQL: Pull request is not mergeable: the head commit was already merged. (mergePullRequest)" 1)"
if [[ "$rc" == 0 && "$(merges)" == 1 ]]; then pass "[38] a merge GitHub refuses because the PR is merged already is a success"; else fail "[38] exit $rc, merge calls $(merges)" "$(cat "$TMP/stdout")"; fi

# [16]–[19] The PR-side twin: .github/workflows/rerun-not-acquired.yml, sliced the same way.
RW="$ROOT/.github/workflows/rerun-not-acquired.yml"
awk '/# >>> rerun-never-started/ { f = 1 } /# <<< rerun-never-started/ { f = 0 } f' "$RW" > "$TMP/rerun.sh"
mkdir -p "$TMP/bin2"
cat >"$TMP/bin2/gh" <<'STUB'
#!/usr/bin/env bash
case "$1 $2" in
  "api repos/o/r/branches/"*) echo "$TIP" ;;
  "api repos/o/r/actions/runs/"*) printf '%s\n' $JOBS ;;
  "api repos/o/r/check-runs/"*) j="${2%/annotations}"; j="${j##*/}"; sed -n "s/^$j //p" "$ANN_FILE" | head -n 1 ;;
  "run rerun") echo "rerun $3" >>"$CALL_LOG" ;;
esac
exit 0
STUB
chmod +x "$TMP/bin2/gh"
rerun_case() {  # rerun_case <attempt> <tip> <failed job ids> → prints what was re-run (or nothing)
  : >"$TMP/calls"
  PATH="$TMP/bin2:$PATH" REPO=o/r RUN_ID=111 ATTEMPT="$1" HEAD_SHA=abc HEAD_BRANCH=b TIP="$2" JOBS="$3" \
    ANN_FILE="$TMP/ann" CALL_LOG="$TMP/calls" bash "$TMP/rerun.sh" >/dev/null 2>&1
  cat "$TMP/calls"
}
printf '222 1\n333 0\n' >"$TMP/ann"
[[ "$(wc -l <"$TMP/rerun.sh" | tr -d ' ')" -gt 15 ]] && pass "[16a] sliced the live re-run block" || fail "[16a] re-run block missing — markers moved?"
[[ "$(rerun_case 1 abc "222 333")" == "rerun 111" ]] && pass "[16] a never-started job gets its run re-run" || fail "[16] expected a re-run"
[[ -z "$(rerun_case 1 abc "333")" ]] && pass "[17] jobs that ran and failed are not re-run" || fail "[17] re-ran a real failure"
[[ -z "$(rerun_case 4 abc "222")" ]] && pass "[18] no fourth re-run" || fail "[18] re-ran past three"
[[ -z "$(rerun_case 1 def "222")" ]] && pass "[19] a run a newer commit replaced is left alone" || fail "[19] re-ran a superseded run"

echo
echo "  passed: $PASS  failed: $FAIL"
[[ $FAIL -eq 0 ]] || exit 1
