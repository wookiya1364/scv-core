#!/usr/bin/env bash
# chain.sh — 릴리스를 처음부터 끝까지 이어 간다: 본체 · 창(scv-dashboard) · Claude 래퍼 · 이 맥 · Codex 래퍼.
# 사람이 시킨 지휘 세션만 시작한다 — 올리고, PR 을 열고, 합치고, 릴리스 단추를 누르고, 이 맥을 업데이트한다.
# 관리자 권한으로 합치지 않고, 강제로 올리지 않고, 필수 검사를 건드리지 않는다.
#
# 맥 자리를 못 받은 검사는 본체 · Claude 래퍼 · Codex 래퍼 모두 이 맥에서 돌리고, 통과하면 그 커밋일 때만 합친다(tools/mac-gap.sh
# merge · wrapper). 실패한 검사는 막는다. 도구가 "여기서 돌릴 수 없음"(끝 코드 3)이라고 하면 예전처럼 GitHub 을 기다린다.
# Claude 래퍼는 PR 하나로 나간다: 새 본체와 창 고정이 함께 있어 맥 검사를 한 번만 기다린다. 그 가지(chore/core-v<판>)는 본체 릴리스
# 전에 먼저 올린다 — 래퍼의 따라가기 실행은 사람이 올린 가지를 건드리지 않으므로, 이 프로그램이 마무리한다.
# Codex 래퍼는 제 따라가기 실행이 PR 을 열고 릴리스한다. 이 맥이 먼저 합치면 그 실행이 "이미 합쳐짐"을 알아보고 릴리스를 낸다.
#
#   chain.sh <실행 폴더>             시작하거나 이어 간다 — 결과가 이미 있는 단계는 지나간다
#   chain.sh <실행 폴더> <단계>      그 단계부터 시작한다
#   DRY=1 chain.sh <실행 폴더>       연습 — ready 는 진짜로 보고(읽기만), 나머지 단계는 무엇을 할지만 말한다
#
# 실행 폴더(저장소 밖)에 둘 것: release.env(값 — 견본 release.env.example) · core-pr.md/.title · claude-pr.md/.title ·
#   mods-pr.md/.title(창을 낼 때) · private-terms.txt(공개되면 안 되는 낱말) · wrappers.sh 와 dash-part.sh 의 결과
#
#   ready         본체 가지가 오늘의 main 위에 있고(움직였으면 합침), 빠른 검사와 창의 바뀐 부분 시험이 이 커밋에서 통과했고, 공개될 글에
#                 숨길 말이 없고, 두 래퍼가 앞 판까지 나와 있으며 이 본체로 미리 돌려 봤고, PR 글과 [no-plan: …] 제목이 맞는지 본다
#   push          본체와 창의 가지를 올리고 PR 을 연다
#   linux         본체 PR 의 맥 아닌 검사가 모두 통과할 때까지 기다린다. 하나라도 실패하면 아무것도 공개하지 않은 채 멈춘다
#   dashboard     창 PR 을 합치고 릴리스 단추를 누른다 (창을 내지 않는 릴리스면 지나간다)
#   hold          Claude 래퍼의 가지를 먼저 올린다. PR 은 아직 열지 않는다
#   merge         본체 PR 을 합친다 — 자리를 못 받은 맥 조각은 이 맥에서
#   core-release  본체의 릴리스 단추를 누르고 릴리스 · 파일 · 태그를 확인한다
#   claude        래퍼 가지에 릴리스된 본체를 싣고 PR 을 열어 합치고 릴리스한다 — 자리를 못 받은 맥 검사는 이 맥에서
#   install       이 맥의 SCV 를 업데이트한다. Codex 를 기다리지 않는다
#   verify        깔린 것을 임시 저장소에서 돌려 본다 (verify-installed.sh)
#   codex         Codex 래퍼가 나올 때까지 본다 — 자리를 못 받은 맥 검사는 이 맥에서
#
# 실행 폴더에 남는 것: chain.log(단계마다 한 줄, 한국 시각) · chain-out.log(명령의 출력) · chain.stages(끝난 단계) ·
#   chain.done(끝나거나 멈췄을 때만: "rc=<0|1> <때> <단계> <글>"). 연습은 chain-dry.* 에 적는다.
set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/conf.sh" "${1:-}"
AWAIT="$W/core/scripts/pr-await-merge.sh"; TERMS="$R/private-terms.txt"
FOLLOW_MAX=240        # Codex 래퍼의 릴리스를 기다리는 한도(분)
DRY="${DRY:-0}"; pre=chain; [[ "$DRY" == 1 ]] && pre=chain-dry
LOG="$R/$pre.log"; OUT="$R/$pre-out.log"; DONE="$R/$pre.done"; MARKS="$R/$pre.stages"
STAGES="ready push linux dashboard hold merge core-release claude install verify codex"; STAGE=start; WATCH=""; TOOL=""; TOUT=""; SHOWN=0

say()  { printf '[%s KST] %s\n' "$(date '+%m-%d %H:%M:%S')" "$*" | tee -a "$LOG"; }
finish() { # finish <끝 코드> <글>
  [[ -z "$WATCH" ]] || kill "$WATCH" 2>/dev/null
  [[ -z "$TOOL" ]] || kill "$TOOL" 2>/dev/null     # 멈춘 뒤에 맥 도구만 혼자 가다 합치면 안 된다
  say "CHAIN-END rc=$1 $2"; printf 'rc=%s %s KST %s %s\n' "$1" "$(date '+%m-%d %H:%M:%S')" "$STAGE" "$2" > "$DONE"; exit "$1"; }
stop() { finish 1 "[${STAGE}] $* — 고친 뒤 같은 명령으로 다시 시작하면 여기서부터 이어진다"; }
dry()  { [[ "$DRY" == 1 ]] && { say "(연습) $*"; return 0; }; return 1; }
trap 'finish 1 "[${STAGE}] 밖에서 끝냄(신호)"' INT TERM HUP

qgrep() { grep "$@" >/dev/null; }     # 끝까지 읽는다: grep -q 는 앞 명령을 끊는다(pipefail → 141)
published() { [[ "$(gh release view "$2" -R "$1" --json isDraft,isPrerelease --jq '"\(.isDraft) \(.isPrerelease)"' 2>/dev/null)" == "false false" ]] && echo yes; }
tag_commit() { gh api "repos/$1/commits/$2" --jq .sha 2>/dev/null; }
on_ref() { gh api "repos/$1/contents/$2?ref=${3:-main}" -H 'Accept: application/vnd.github.raw' 2>/dev/null; }
pr_field() { gh pr view "$2" -R "$1" --json "$3" --jq "$4" 2>/dev/null; }
any_pr() { gh pr list -R "$1" --base main --head "$2" --state all --json number,state --jq '[.[] | select(.state != "CLOSED")][0].number // ""' 2>/dev/null; }
core_pr() { any_pr "$CORE" "$BRANCH"; }
installed() { claude plugin list --json 2>/dev/null | jq -r --arg p "$1" '[.[] | select(.id == $p)][0].version // ""'; }
where() { claude plugin list --json 2>/dev/null | jq -r --arg p "$1" '[.[] | select(.id == $p)][0].installPath // ""'; }
# PR 의 검사를 한 줄로. 맥 작업은 따로 센다(줄에 선 것은 아직 자리가 없다)
checks_line() {
  gh pr view "$2" -R "$1" --json statusCheckRollup,mergeStateStatus 2>/dev/null | jq -r '
    [.statusCheckRollup[]? | {n: (.name // .context // ""), s: (.status // "COMPLETED"), c: (.conclusion // .state // "")}] as $a
    | def t($l): "통과 \([$l[] | select(.c == "SUCCESS" or .c == "SKIPPED" or .c == "NEUTRAL")] | length) · 도는 중 \([$l[] | select(.s == "IN_PROGRESS")] | length) · 자리 기다림 \([$l[] | select(.s == "QUEUED" or .s == "WAITING" or .s == "PENDING")] | length) · 취소 \([$l[] | select(.c == "CANCELLED")] | length) · 실패 \([$l[] | select(.c == "FAILURE" or .c == "TIMED_OUT")] | length)";
      "\(.mergeStateStatus) · 맥 [\(t([$a[] | select(.n | test("mac"; "i"))]))] · 나머지 [\(t([$a[] | select(.n | test("mac"; "i") | not)]))]"'; }
# 통과하지 못한 검사의 이름과 까닭. 자리를 못 받은 맥 작업은 그렇게 적는다
bad_checks() { local repo="$1" n="$2" name url id why
  gh pr view "$n" -R "$repo" --json statusCheckRollup --jq '.statusCheckRollup[]? | select(.conclusion == "FAILURE" or .conclusion == "CANCELLED" or .conclusion == "TIMED_OUT") | [(.name // "-"), (.detailsUrl // "-"), .conclusion] | @tsv' 2>/dev/null \
  | while IFS=$'\t' read -r name url why; do id="${url##*/job/}"; case "$why" in CANCELLED) why="취소" ;; TIMED_OUT) why="시간 초과" ;; *) why="실패" ;; esac
      [[ "$(gh api "repos/$repo/check-runs/$id/annotations" --jq '[.[]?.message // "" | select(test("not acquired by Runner"))] | length' 2>/dev/null)" =~ ^[1-9] ]] && why="맥 자리를 못 받음"
      printf '%s(%s) ' "$name" "$why"; done; }
# <저장소> <워크플로> <값…> → 단추의 실행 번호. 이미 도는 것이 있으면 그것, 없으면 새로 누른다
press() { local repo="$1" wf="$2" cur before run="" n=0; shift 2
  cur="$(gh run list -R "$repo" --workflow "$wf" --event workflow_dispatch -L 1 --json databaseId,status --jq '.[0] | select(.status != "completed") | .databaseId' 2>/dev/null)"
  [[ "$cur" =~ ^[0-9]+$ ]] && { echo "$cur"; return 0; }
  before="$(gh run list -R "$repo" --workflow "$wf" --event workflow_dispatch -L 1 --json databaseId --jq '.[0].databaseId // 0' 2>/dev/null)"
  [[ "$before" =~ ^[0-9]+$ ]] || return 1
  gh workflow run "$wf" -R "$repo" --ref main "$@" >> "$OUT" 2>&1 || return 1
  while [[ -z "$run" ]]; do
    sleep 10; n=$((n + 1)); [[ $n -gt 30 ]] && return 1
    run="$(gh run list -R "$repo" --workflow "$wf" --event workflow_dispatch -L 1 --json databaseId --jq '.[0].databaseId // 0' 2>/dev/null)"
    [[ "$run" =~ ^[0-9]+$ && "$run" -gt "$before" ]] || run=""
  done
  echo "$run"; }
run_ok() { local repo="$1" run="$2" max=$(( $3 * 2 )) n=0 st=""
  while [[ "$st" != completed* ]]; do
    sleep 30; n=$((n + 1)); [[ $n -gt $max ]] && { say "   실행 ${run} 이 $3분 안에 끝나지 않음"; return 1; }
    st="$(gh run view "$run" -R "$repo" --json status,conclusion --jq '"\(.status) \(.conclusion)"' 2>/dev/null)"
    (( n % 10 == 0 )) && say "   기다리는 중 $((n / 2))분 — 실행 ${run}: ${st}"
  done
  [[ "$st" == "completed success" ]] || { say "   실행 ${run} 이 실패함 (${st})"; return 1; }; }

# ------------------------------------------------------------------ 이 맥의 맥 검사 도구 (tools/mac-gap.sh)
# 뒤에서 켠다: <기록 이름> <도구 인자…> → TOOL(번호) · TOUT(출력). 로그와 복사본은 실행 폴더의 <기록 이름> 폴더에 둔다
tool_on() { local name="$1"; shift; TOUT="$R/$name.out"; SHOWN=0
  ( cd "$W" && exec env GITHUB_REPOSITORY="$CORE" MAC_GAP_DIR="$R/$name" bash tools/mac-gap.sh "$@" ) > "$TOUT" 2>&1 & TOOL=$!; }
# 도구가 새로 쓴 줄을 일지로 옮긴다
tool_lines() { local total l; total="$(wc -l < "$TOUT" | tr -d ' ')"
  (( total > SHOWN )) || return 0
  while IFS= read -r l; do say "   도구: ${l:0:240}"; done <<< "$(sed -n "$((SHOWN + 1)),${total}p" "$TOUT")"; SHOWN=$total; }
# 끝난 도구를 거둔다 → 도구의 끝 코드
tool_end() { local rc; wait "$TOOL"; rc=$?; TOOL=""; tool_lines; cat "$TOUT" >> "$OUT"; return "$rc"; }
# <저장소> <PR> <이름> → 도구가 끝날 때까지 기다린다. 10분마다 검사 상태를 한 줄 적는다
tool_wait() { local n=0
  while kill -0 "$TOOL" 2>/dev/null; do sleep 15; tool_lines; n=$((n + 1)); (( n % 40 == 0 )) && say "   $3 PR $2: $(checks_line "$1" "$2")"; done
  tool_end; }
# 도구가 말한 까닭: 마지막 ::error:: 줄(그 뒤에 실패한 시험의 로그가 이어질 수 있다), 없으면 마지막 줄
tool_said() { local l; l="$(grep -F '::error::' "$TOUT" | tail -1)"; echo "${l:-$(tail -1 "$TOUT")}" | cut -c1-200; }

# <저장소> <PR> <따라가기 실행> <이름> → 0 = 실패한 따라가기 실행을 다시 켰다. 이 맥에서 돌릴 수 없을 때만 쓴다(도구의 끝 코드 3).
# GitHub 이 맥 자리를 안 줘서 끝난 실행만이다: 못 돈 검사를 다시 돌리고(pr-await-merge.sh) 실행을 잇는다. 한 번에 세 번까지. 1 = 한 것 없음
RESCUED=0
running() { gh pr view "$2" -R "$1" --json statusCheckRollup --jq '[.statusCheckRollup[]? | select((.status // "COMPLETED") != "COMPLETED")] | length' 2>/dev/null; }
rescue() { local repo="$1" pr="$2" run="$3" label="$4" out="$R/rescue.out" round=0 bad
  [[ "$pr" =~ ^[0-9]+$ && $RESCUED -lt 3 && "$(pr_field "$repo" "$pr" state .state)" == OPEN ]] || return 1
  bad="$(bad_checks "$repo" "$pr")"
  if [[ -n "$bad" ]]; then qgrep '맥 자리를 못 받음' <<<"$bad" || return 1
  else [[ "$(running "$repo" "$pr")" =~ ^[1-9] ]] || return 1; bad="아직 도는 검사가 있음"; fi
  RESCUED=$((RESCUED + 1)); say "   ${label}: 맥 자리를 못 받은 검사만 다시 돌린다 (${RESCUED}/3) — ${bad}"
  while :; do round=$((round + 1))
    GH_REPO="$repo" GITHUB_REPOSITORY="$repo" bash "$AWAIT" "$pr" --no-merge > "$out" 2>&1 && break
    cat "$out" >> "$OUT"
    if tail -1 "$out" | qgrep 'no runner came' && [[ $round -lt 2 ]]; then say "   ${label}: 90분 동안 맥 자리가 없음 — 한 번 더 기다린다"; continue; fi
    say "   ${label}: 다시 돌려도 통과하지 못함 — $(tail -1 "$out" | cut -c1-200)"; return 1
  done
  cat "$out" >> "$OUT"
  gh run rerun "$run" -R "$repo" --failed >> "$OUT" 2>&1 || { say "   ${label}: 따라가기 실행 ${run} 을 다시 돌리지 못함"; return 1; }
  say "   ${label}: 못 돈 검사가 통과함 — 따라가기 실행 ${run} 을 다시 돌림"; }
# <저장소> <PR> <이름> → GitHub 의 검사를 기다렸다 합친다. 맥 자리를 못 받은 검사는 GitHub 에서 다시 돌린다(3 × 90분까지)
merge_pr() { local repo="$1" pr="$2" label="$3" out="$R/merge-pr.out" round=0
  until [[ "$(pr_field "$repo" "$pr" state .state)" == MERGED ]]; do round=$((round + 1))
    ( while sleep 600; do say "   ${label} PR ${pr}: $(checks_line "$repo" "$pr")"; done ) & WATCH=$!
    GH_REPO="$repo" GITHUB_REPOSITORY="$repo" bash "$AWAIT" "$pr" > "$out" 2>&1; kill "$WATCH" 2>/dev/null; WATCH=""
    cat "$out" >> "$OUT"
    [[ "$(pr_field "$repo" "$pr" state .state)" == MERGED ]] && break
    if tail -1 "$out" | qgrep 'no runner came' && [[ $round -lt 3 ]]; then say "   ${label} PR ${pr}: 맥 자리가 오래 없음 — 더 기다린다"; continue; fi
    stop "${label} PR ${pr} 을 합치지 못함 — $(tail -1 "$out" | cut -c1-200) · 안 된 검사: $(bad_checks "$repo" "$pr")"
  done; }
# <저장소> <PR> <이름> → 래퍼의 PR 을 합친다. 자리를 못 받은 맥 검사는 이 맥에서 돌리고, 돌릴 수 없으면 GitHub 을 기다린다
wrapper_pr() { local rc
  tool_on "gap-$2" wrapper "$1" "$2"; tool_wait "$1" "$2" "$3"; rc=$?
  case "$rc" in
    0) ;;
    3) say "   $3 PR $2: 이 맥에서 돌릴 수 없음 — GitHub 을 기다린다"; merge_pr "$1" "$2" "$3" ;;
    *) stop "$3 PR $2 을 합치지 못함 — $(tool_said) · 안 된 검사: $(bad_checks "$1" "$2") · $TOUT" ;;
  esac; }

pin_ref() { on_ref "$CLAUDE" .claude-plugin/marketplace.json "${1:-main}" | jq -r '.plugins[] | select(.name=="scv-dashboard") | .source.ref' 2>/dev/null; }
# <증거 줄들> <읽는 명령…> → 없는 첫 줄(모두 있으면 빈 값). 줄은 <파일>|<글> 이고, 읽는 명령 뒤에 파일 이름을 붙여 부른다
missing_proof() { local rows="$1" f want; shift
  while IFS='|' read -r f want; do [[ -z "$f" ]] || "$@" "$f" < /dev/null | qgrep -F -- "$want" || { echo "$f · $want"; return 0; }; done <<< "$rows"; }
claude_core_file()  { on_ref "$CLAUDE" "vendor/scv-core/$1" "v$VER"; }
claude_file()       { on_ref "$CLAUDE" "$1" "v$VER"; }
codex_core_file()   { on_ref "$CODEX" "plugins/scv/vendor/scv-core/$1" "$CODEX_TAG"; }
installed_file()    { cat "$IPATH/$1" 2>/dev/null; }
public_text() { # public_text <이름> → PR 의 글과 제목에 숨길 말이나 빈 자리가 없고, 끝줄이 약속대로다
  local f="$R/$1.md" t="$R/$1.title"
  [[ -s "$f" && -s "$t" ]] || stop "PR 글이 없음: $1"
  if qgrep -E '/Users/|claude-50[1]|/private/tmp|session_[0-9A-Za-z]{8,}|[A-Za-z0-9.]@[A-Za-z0-9-]+\.(com|net)|CORE_TESTS|PRE_WRAPPERS|DASH_TESTS' "$f" "$t" || qgrep -iF -f <(grep -v '^[[:space:]]*$' "$TERMS") "$f" "$t"; then stop "PR 글 $1 에 공개되면 안 되는 글이나 빈 자리가 있음"; fi
  tail -1 "$f" | qgrep -F 'Generated with [Claude Code](https://claude.com/claude-code)' || stop "PR 본문 $1 끝줄이 약속과 다름"; }
sweep() { bash "$KIT/sweep.sh" "$1" origin/main "$TERMS" >> "$OUT" 2>&1 || stop "$2 에 공개되면 안 되는 글이 있음 · ${OUT}"; }
side_branch() { # side_branch <폴더> <가지> <이름> → 그 가지에 있고, 깨끗하고, 오늘의 main 위에 있다
  git -C "$1" fetch -q origin || stop "$3: origin 을 받지 못함"
  [[ "$(git -C "$1" branch --show-current)" == "$2" ]] || stop "$3: 작업 폴더의 가지가 $2 가 아님"
  [[ -z "$(git -C "$1" status --porcelain --untracked-files=no)" ]] || stop "$3: 커밋하지 않은 것이 있음 · $1"
  git -C "$1" merge-base --is-ancestor origin/main HEAD || stop "$3: main 이 움직임 — 가지를 오늘의 main 위로 옮기고 시험을 다시 돌려야 함"; }

# <저장소> <태그> <이름> → 래퍼의 따라가기 실행이 그 태그를 낼 때까지 본다.
# PR 이 열리면 맥 도구를 곁에서 켠다: 자리를 못 받은 맥 검사를 이 맥에서 돌려 먼저 합치고, 릴리스는 같은 따라가기 실행이 낸다.
# 그 실행이 합치기 전에 이미 끝나 있었으면(그때는 아무도 릴리스하지 않는다) 릴리스 단추를 누른다 — 이미 나간 판은 단추가 다시 내지 않는다.
follow() { local repo="$1" tag="$2" label="$3" since st="" last="" n=0 pr="" here=wait rc run pressed=""
  since="$(gh release view "v$VER" -R "$CORE" --json publishedAt --jq .publishedAt 2>/dev/null)"
  [[ "$since" == 20* ]] || stop "본체 v${VER} 릴리스가 없음"
  until [[ "$(published "$repo" "$tag")" == yes ]]; do
    st="$(gh run list -R "$repo" --workflow core-sync.yml -L 5 --json databaseId,status,conclusion,createdAt 2>/dev/null \
      | jq -r --arg s "$since" '[.[] | select(.createdAt >= $s)] | (([.[] | select(.status != "completed")][0]) // .[0]) // empty | "\(.status) \(.conclusion) \(.databaseId)"')"
    [[ -n "$pr" ]] || pr="$(gh pr list -R "$repo" --base main --state all -L 20 --json number,headRefName --jq "[.[] | select(.headRefName == \"chore/core-v$VER\" or .headRefName == \"chore/core-$VER\")][0].number // \"\"" 2>/dev/null)"
    if [[ "$here" == wait && "$pr" =~ ^[0-9]+$ && "$(pr_field "$repo" "$pr" state .state)" == OPEN ]]; then
      say "   ${label} PR ${pr}: 자리를 못 받은 맥 검사는 이 맥에서 돌린다"; tool_on "gap-$pr" wrapper "$repo" "$pr"; here=on; fi
    if [[ "$here" == on ]]; then
      if kill -0 "$TOOL" 2>/dev/null; then tool_lines
      else tool_end; rc=$?; here=done
        case "$rc" in
          0) say "   ${label} PR ${pr} 합침 — 따라가기 실행이 릴리스를 낸다" ;;
          3) say "   ${label} PR ${pr}: 이 맥에서 돌릴 수 없음 — GitHub 을 기다린다" ;;
          *) stop "${label} PR ${pr} 을 합치지 못함 — $(tool_said) · 안 된 검사: $(bad_checks "$repo" "$pr") · $TOUT" ;;
        esac
      fi
    fi
    if [[ "${st% *}" != "$last" ]] || (( n > 0 && n % 10 == 0 )); then
      last="${st% *}"; say "   ${label} ${n}분째 — 따라가기 실행: ${st:-아직 없음}${pr:+ · PR ${pr}: $(checks_line "$repo" "$pr")}"
    fi
    case "$here:$st" in on:*) ;;     # 이 맥의 도구가 아직 돈다 — 합친 뒤에 릴리스를 본다
      *":completed failure"*|*":completed cancelled"*|*":completed timed_out"*)
      if [[ "$pr" =~ ^[0-9]+$ && "$(pr_field "$repo" "$pr" state .state)" == MERGED ]]; then
        if [[ -z "$pressed" ]]; then     # 한 번만 누른다. 그 실행이 성공했으면 릴리스가 보일 때까지 기다린다
          pressed=1; run="$(press "$repo" release.yml)" || stop "${label} 릴리스 단추가 눌리지 않았거나 실행이 5분 안에 보이지 않음 · ${OUT}"
          say "   ${label}: 따라가기 실행 ${st##* } 이 합치기 전에 끝나 있었음 — 릴리스 단추를 누름 (실행 ${run})"
          run_ok "$repo" "$run" 20 || stop "${label} 릴리스 실행 ${run} 이 성공하지 못함"; continue; fi
      elif rescue "$repo" "$pr" "${st##* }" "$label"; then last=""
      else stop "${label} 의 따라가기 실행 ${st##* } 이 실패함${pr:+ · PR ${pr} 의 안 된 검사: $(bad_checks "$repo" "$pr")} · 맥 자리를 못 받은 것뿐이면: PR 의 못 돈 검사를 다시 돌리고 gh run rerun ${st##* } -R ${repo} --failed"; fi ;; esac
    sleep 60; n=$((n + 1)); [[ $n -gt $FOLLOW_MAX ]] && stop "${label} ${tag} 이 ${FOLLOW_MAX}분 안에 나오지 않음 (실행: ${st:-없음})"
  done
  if [[ "$here" == on ]]; then kill "$TOOL" 2>/dev/null; wait "$TOOL" 2>/dev/null; TOOL=""; fi; }     # 릴리스가 먼저 나왔다 — 더 돌릴 것이 없다
claude_gates() { local g; for g in check-provenance check-vendor-provenance; do ( cd "$CW" && BASE_REF=main HEAD_REF="$CLAUDE_BRANCH" PR_TITLE="$(cat "$R/claude-pr.title")" bash "vendor/scv-core/core/scripts/$g.sh" ) >> "$OUT" 2>&1 || return 1; done; }
clean() { [[ -z "$(git -C "$W" status --porcelain --untracked-files=no)" ]] || stop "본체 작업 폴더에 커밋하지 않은 것이 있음 · $W"; }

# ------------------------------------------------------------------ 단계
ready_dashboard() { local m dl="$R/dash-part.log" vd
  public_text mods-pr
  m="$(any_pr "$MODS" "$MODS_BRANCH")"
  [[ -z "$m" || "$(pr_field "$MODS" "$m" state .state)" != MERGED ]] || return 0
  side_branch "$MW" "$MODS_BRANCH" 창
  [[ "$(jq -r .version "$MW/marketplace/mods/scv-dashboard/.claude-plugin/plugin.json")" == "$PREV_DASH" ]] || stop "창의 plugin.json 버전이 ${PREV_DASH} 이 아님(버전은 릴리스 단추가 쓴다)"
  [[ -s "$MW/docs/releases/scv-dashboard/$DASH.md" ]] || stop "창 ${DASH} 의 릴리스 글이 없음"
  qgrep '^DASH-END rc=0' "$dl" 2>/dev/null || stop "창의 바뀐 부분 시험이 깨끗하지 않음 — bash $KIT/dash-part.sh $R · $dl"
  [[ "$(git -C "$MW" rev-parse --short=10 HEAD)" == "$(sed -n 's/^DASH-AT //p' "$dl" | head -1)" ]] || stop "창 시험이 돈 커밋과 지금 커밋이 다름 — bash $KIT/dash-part.sh $R · $dl"
  # 릴리스 단추도 태그를 달기 전에 같은 형식 검사를 한다
  for vd in . marketplace/mods/scv-dashboard; do ( cd "$MW" && claude plugin validate "$vd" ) >> "$OUT" 2>&1 || stop "창 형식 검사(claude plugin validate ${vd})가 거절함 · ${OUT}"; done
  sweep "$MW" "창 가지"
}

st_ready() {
  say "1/8 올리기 전 확인"
  local n; n="$(core_pr)"
  if [[ -n "$n" && "$(pr_field "$CORE" "$n" state .state)" == MERGED ]]; then say "1/8 끝 — 본체 PR ${n} 이 이미 합쳐짐, 볼 것 없음"; return 0; fi
  [[ "$(published "$CLAUDE" "v$PREV")" == yes && "$(published "$CODEX" "$PREV_CODEX_TAG")" == yes ]] || stop "두 래퍼의 앞 판(${PREV})이 다 나와 있지 않음"
  [[ "$(published "$CORE" "v$VER")" != yes && "$(published "$CLAUDE" "v$VER")" != yes && "$(published "$CODEX" "$CODEX_TAG")" != yes ]] || stop "이 판의 릴리스가 이미 나와 있음"
  [[ "$(on_ref "$CORE" VERSION | tr -d '[:space:]')" == "$PREV" ]] || stop "본체 main 의 VERSION 이 ${PREV} 이 아님"
  [[ "$(git -C "$W" branch --show-current)" == "$BRANCH" ]] || stop "작업 폴더의 가지가 ${BRANCH} 가 아님"
  [[ -f "$TERMS" ]] || stop "공개되면 안 되는 낱말 목록이 없음: $TERMS (한 줄에 하나)"
  clean
  git -C "$W" fetch -q origin || stop "origin 을 받지 못함"
  if ! git -C "$W" merge-base --is-ancestor origin/main HEAD; then
    if ! dry "main 이 움직임 — 여기서 origin/main 을 가지에 합친다(로컬)"; then
      git -C "$W" merge -q --no-ff origin/main -m "Merge branch 'main' into $BRANCH" -m "Co-Authored-By: Claude Code <noreply@anthropic.com>" >> "$OUT" 2>&1 \
        || { git -C "$W" merge --abort >> "$OUT" 2>&1; stop "main 을 합치다 겹침 — 사람이 봐야 함 · ${OUT}"; }
      say "   main 이 움직여 가지에 합침 → $(git -C "$W" log -1 --format=%h)"
    fi
  fi
  [[ "$(tr -d '[:space:]' < "$W/VERSION")" == "$VER" ]] || stop "본체의 VERSION 이 ${VER} 이 아님"
  qgrep "^## \[$VER\]" "$W/CHANGELOG.md" || stop "CHANGELOG 에 ${VER} 이 없음"
  [[ -s "$W/docs/releases/$VER.md" ]] || stop "릴리스 글이 없음"
  [[ -z "$(git -C "$W" diff --name-only origin/main...HEAD -- scv/promote scv/archive scv/DECISIONS.md scv/INDEX.tsv)" ]] || stop "본체 PR 에 계획 기록이 들어 있음"
  if [[ "$DRY" == 1 && ! -f "$R/quick-$(git -C "$W" rev-parse --short=10 HEAD).ok" ]]; then say "(연습) 이 커밋의 빠른 검사가 없음 — 실제 시작 때 quick.sh 를 돌린다"
  else say "   빠른 검사와 관련 시험(quick.sh) — 이 커밋이 이미 통과했으면 바로 지나간다"
    bash "$KIT/quick.sh" "$R" >> "$OUT" 2>&1 || stop "빠른 검사에 실패가 있음 — $(tail -1 "$R/quick.log") · $R/quick.log"; fi
  tail -1 "$R/wrappers.log" 2>/dev/null | qgrep 'WRAPPERS-END rc=0' || stop "두 래퍼에 이 본체를 실은 사전 검사가 깨끗이 끝나지 않음 — bash $KIT/wrappers.sh $R · $R/wrappers.log"
  n="$(tail -1 "$R/wrappers.log" | sed -n 's/.*WRAPPERS-END rc=0 \([0-9a-f]*\).*/\1/p')"
  n="$(git -C "$W" diff --name-only "$n" HEAD -- core tools tests VERSION 2>&1 | tr '\n' ' ')"
  [[ -z "$n" ]] || say "   알림: 래퍼 사전 검사 뒤에 바뀐 파일 — ${n}(래퍼의 검사가 다시 본다)"
  sweep "$W" "본체 가지"
  public_text core-pr; public_text claude-pr
  [[ -z "$DASH" ]] || ready_dashboard
  [[ "$(pin_ref)" == "$PREV_PIN_TAG" ]] || stop "래퍼 main 의 창 고정이 ${PREV_PIN_TAG} 이 아님"
  side_branch "$CW" "$CLAUDE_BRANCH" "Claude 래퍼"
  [[ "$(jq -r '.plugins[] | select(.name=="scv-dashboard") | "\(.version) \(.source.ref)"' "$CW/.claude-plugin/marketplace.json")" == "$PIN $PIN_TAG" ]] || stop "래퍼 가지가 ${PIN_TAG} 을 가리키지 않음"
  ( cd "$CW" && bash tests/test-dashboard-move.sh ) > "$R/pin-test.log" 2>&1 || stop "래퍼의 창 시험이 깨끗하지 않음 · $R/pin-test.log"
  claude_gates || stop "Claude 래퍼 PR 의 계획 출처 검사가 통과하지 못함 · ${OUT}"
  sweep "$CW" "래퍼 가지"
  ( cd "$W" && BASE_REF=main HEAD_REF="$BRANCH" PR_TITLE="$(cat "$R/core-pr.title")" bash core/scripts/check-provenance.sh ) >> "$OUT" 2>&1 || stop "계획 출처 검사([no-plan: …])가 통과하지 못함 · ${OUT}"
  say "1/8 끝 — $(git -C "$W" log -1 --format=%h) · 오늘의 main 위 · 본체 검사 통과 · 공개되면 안 되는 글 없음"
}

push_dashboard() { local m; m="$(any_pr "$MODS" "$MODS_BRANCH")"
  if [[ -z "$m" || "$(pr_field "$MODS" "$m" state .state)" != MERGED ]]; then
    git -C "$MW" push -u origin "$MODS_BRANCH" >> "$OUT" 2>&1 || stop "창 가지를 올리지 못함 · ${OUT}"
    if [[ -z "$m" ]]; then
      gh pr create -R "$MODS" --base main --head "$MODS_BRANCH" --title "$(cat "$R/mods-pr.title")" --body-file "$R/mods-pr.md" >> "$OUT" 2>&1 || stop "창 PR 을 열지 못함 · ${OUT}"
      sleep 5; m="$(any_pr "$MODS" "$MODS_BRANCH")"
    fi
    [[ "$m" =~ ^[0-9]+$ ]] || stop "창 PR 번호를 읽지 못함"
  fi
  say "   창 PR ${m} · https://github.com/${MODS}/pull/${m}"
}
st_push() {
  say "2/8 가지를 올리고 PR 을 연다 (본체${DASH:+ · 창})"
  dry "git push -u origin $BRANCH · gh pr create (제목: $(cat "$R/core-pr.title"))${DASH:+ · 창: $MODS_BRANCH (제목: $(cat "$R/mods-pr.title" 2>/dev/null))}" && return 0
  local n; clean
  [[ -z "$DASH" ]] || push_dashboard
  n="$(core_pr)"
  if [[ -n "$n" && "$(pr_field "$CORE" "$n" state .state)" == MERGED ]]; then say "2/8 끝 — PR ${n} 이 이미 합쳐짐"; return 0; fi
  git -C "$W" push -u origin "$BRANCH" >> "$OUT" 2>&1 || stop "가지를 올리지 못함 · ${OUT}"
  if [[ -z "$n" ]]; then
    gh pr create -R "$CORE" --base main --head "$BRANCH" --title "$(cat "$R/core-pr.title")" --body-file "$R/core-pr.md" >> "$OUT" 2>&1 || stop "본체 PR 을 열지 못함 · ${OUT}"
    sleep 5; n="$(core_pr)"
  fi
  [[ "$n" =~ ^[0-9]+$ ]] || stop "본체 PR 번호를 읽지 못함"
  say "2/8 끝 — 본체 PR ${n} · https://github.com/${CORE}/pull/${n}"
}

# 표준 입력: PR 의 검사(JSON) → ok | wait <수> | fail <이름들>. 맥 검사는 뺀다(merge 단계가 기다린다). 필수인 "Contracts (ubuntu-latest)" 가
# 통과했을 때만 ok 라서, 아직 다 차지 않은 목록은 wait 로 읽힌다
linux_state() { jq -r '[.statusCheckRollup[]? | {n: (.name // .context // ""), s: (.status // "COMPLETED"), c: (.conclusion // .state // "")} | select(.n | test("mac"; "i") | not)] as $a
  | [$a[] | select(.s == "COMPLETED" and (.c | IN("SUCCESS", "SKIPPED", "NEUTRAL", "PENDING", "EXPECTED", "") | not)) | .n] as $bad
  | [$a[] | select(.s != "COMPLETED" or (.c | IN("PENDING", "EXPECTED", "")))] as $going
  | if ($bad | length) > 0 then "fail " + ($bad | join(", "))
    elif ($going | length) > 0 or all($a[]; .n != "Contracts (ubuntu-latest)" or .c != "SUCCESS") then "wait \($going | length)"
    else "ok" end'; }
st_linux() {
  say "2/8 본체 PR 의 Linux 검사를 기다린다 — 통과하기 전에는 아무것도 공개하지 않는다"
  dry "맥을 뺀 검사가 모두 통과할 때까지(한도 90분) · 하나라도 실패하면 여기서 멈춤 — 창도 본체도 공개되지 않은 채" && return 0
  local n want st="" i=0; n="$(core_pr)"; [[ "$n" =~ ^[0-9]+$ ]] || stop "본체 PR 이 없음 — push 단계부터"
  [[ "$(pr_field "$CORE" "$n" state .state)" != MERGED ]] || { say "2/8 끝 — 본체 PR ${n} 이 이미 합쳐짐"; return 0; }
  want="$(git -C "$W" rev-parse HEAD)"
  until [[ "$st" == ok ]]; do
    st="wait"; [[ "$(pr_field "$CORE" "$n" headRefOid .headRefOid)" != "$want" ]] || st="$(gh pr view "$n" -R "$CORE" --json statusCheckRollup 2>/dev/null | linux_state)"
    case "$st" in ok) break ;; fail*) stop "본체 PR ${n} 의 Linux 검사가 실패함: ${st#fail } — 이번 실행에서 공개한 것 없음" ;; esac
    i=$((i + 1)); (( i <= 180 )) || stop "본체 PR ${n} 의 Linux 검사가 90분 안에 끝나지 않음"
    (( i % 10 == 0 )) && say "   PR ${n}: $(checks_line "$CORE" "$n")"
    sleep 30
  done
  say "2/8 끝 — 본체 PR ${n} 의 Linux 검사가 모두 통과 (${want:0:7})"
}

st_dashboard() {
  [[ -n "$DASH" ]] || { say "2/8 창은 이번에 내지 않음 — 래퍼는 ${PIN} 을 그대로 가리킨다"; return 0; }
  say "2/8 창 PR 을 합치고 릴리스"
  dry "창 PR 을 합치고(이 저장소는 PR 검사가 없음) cut-release.yml mod=scv-dashboard version=$DASH → 공개된 ${PIN_TAG} 와 plugin.json 버전 확인" && return 0
  local m run want v
  if [[ "$(published "$MODS" "$PIN_TAG")" != yes ]]; then
    m="$(any_pr "$MODS" "$MODS_BRANCH")"; [[ "$m" =~ ^[0-9]+$ ]] || stop "창 PR 이 없음 — push 단계부터"
    if [[ "$(pr_field "$MODS" "$m" state .state)" != MERGED ]]; then
      want="$(git -C "$MW" rev-parse HEAD)"
      [[ "$(pr_field "$MODS" "$m" headRefOid .headRefOid)" == "$want" ]] || stop "창 PR 의 커밋이 로컬 커밋(${want:0:7})과 다름"
      merge_pr "$MODS" "$m" "창"; sleep 5
    fi
    [[ -n "$(on_ref "$MODS" "docs/releases/scv-dashboard/$DASH.md")" ]] || stop "main 에 창 ${DASH} 의 릴리스 글이 없음"
    run="$(press "$MODS" cut-release.yml -f mod=scv-dashboard -f version="$DASH")" || stop "창 릴리스 단추가 눌리지 않았거나 실행이 5분 안에 보이지 않음 · ${OUT}"
    say "   창 릴리스 실행 ${run}"
    run_ok "$MODS" "$run" 30 || stop "창 릴리스 실행 ${run} 이 성공하지 못함"
  fi
  [[ "$(published "$MODS" "$PIN_TAG")" == yes ]] || stop "${PIN_TAG} 이 공개되지 않음"
  v="$(on_ref "$MODS" marketplace/mods/scv-dashboard/.claude-plugin/plugin.json "$PIN_TAG" | jq -r .version)"
  [[ "$v" == "$DASH" ]] || stop "태그 ${PIN_TAG} 의 버전이 ${DASH} 이 아님 (${v:-읽지 못함})"
  say "2/8 끝 — scv-dashboard ${DASH} 릴리스"
}

st_hold() {
  say "2/8 Claude 래퍼 가지를 먼저 올린다${DASH:+ (창 고정 ${PIN_TAG} 을 실어)} — PR 은 본체 릴리스 뒤에 하나만 연다"
  dry "git push -u origin $CLAUDE_BRANCH (래퍼의 따라가기 실행이 이 가지를 건드리지 않고 비켜 간다)" && return 0
  [[ -z "$DASH" || "$(published "$MODS" "$PIN_TAG")" == yes ]] || stop "${PIN_TAG} 이 아직 없음 — dashboard 단계부터"
  git -C "$CW" push -u origin "$CLAUDE_BRANCH" >> "$OUT" 2>&1 || stop "래퍼 가지를 올리지 못함 · ${OUT}"
  say "2/8 끝 — Claude 래퍼 가지 $(git -C "$CW" log -1 --format=%h) 올림"
}

st_merge() {
  say "3/8 본체 PR 의 검사를 기다렸다 합친다 (맥 자리를 못 받은 조각은 이 맥에서 돌림)"
  dry "GITHUB_REPOSITORY=$CORE bash tools/mac-gap.sh merge <PR> → main 의 VERSION = ${VER}" && return 0
  local n merged round=0 want; n="$(core_pr)"; [[ "$n" =~ ^[0-9]+$ ]] || stop "본체 PR 이 없음 — push 단계부터"
  while [[ "$(pr_field "$CORE" "$n" state .state)" != MERGED ]]; do
    round=$((round + 1)); clean; want="$(git -C "$W" rev-parse HEAD)"
    # 막 올린 커밋이 PR 에 보일 때까지 잠깐 기다린다
    for _ in 1 2 3 4 5 6 7 8 9 10 11 12; do [[ "$(pr_field "$CORE" "$n" headRefOid .headRefOid)" == "$want" ]] && break; sleep 5; done
    [[ "$(pr_field "$CORE" "$n" headRefOid .headRefOid)" == "$want" ]] || stop "PR 의 커밋이 로컬 커밋(${want:0:7})과 다름"
    tool_on gap merge "$n"; tool_wait "$CORE" "$n" "본체"
    [[ "$(pr_field "$CORE" "$n" state .state)" == MERGED ]] && break
    if tail -1 "$TOUT" | qgrep '3시간 안에' && [[ $round -lt 2 ]]; then say "   3시간을 넘김 — 한 번 더 기다린다"; continue; fi
    if tail -1 "$TOUT" | qgrep '뒤처졌다'; then stop "main 이 움직여 PR 이 뒤처짐 — 다시 시작하면 main 을 받아 다시 올린다"; fi
    stop "본체 PR ${n} 을 합치지 못함 — $(tool_said) · 안 된 검사: $(bad_checks "$CORE" "$n") · $TOUT"
  done
  merged="$(pr_field "$CORE" "$n" mergeCommit '.mergeCommit.oid // ""')"
  [[ "$merged" =~ ^[0-9a-f]{40}$ ]] || stop "합친 커밋을 읽지 못함"
  [[ "$(on_ref "$CORE" VERSION "$merged" | tr -d '[:space:]')" == "$VER" ]] || stop "합친 커밋의 VERSION 이 ${VER} 이 아님"
  say "3/8 끝 — 본체 PR ${n} 합침 (${merged:0:7})"
}

st_core_release() {
  say "4/8 본체 릴리스"
  dry "release.yml notes_file=docs/releases/${VER}.md 를 누르고 공개된 v${VER} · 파일 · 태그 = 합친 커밋을 확인" && return 0
  local n merged run files; n="$(core_pr)"; merged="$(pr_field "$CORE" "$n" mergeCommit '.mergeCommit.oid // ""')"
  [[ "$merged" =~ ^[0-9a-f]{40}$ ]] || stop "본체 PR 이 아직 합쳐지지 않음"
  if [[ "$(published "$CORE" "v$VER")" != yes ]]; then
    [[ "$(gh api "repos/$CORE/commits/main" --jq .sha)" == "$merged" ]] || stop "main 이 이 PR 뒤로 더 나아감 — 무엇이 함께 나가는지 먼저 봐야 함"
    run="$(press "$CORE" release.yml -f notes_file="docs/releases/${VER}.md")" || stop "릴리스 단추가 눌리지 않았거나 실행이 5분 안에 보이지 않음 · ${OUT}"
    say "   릴리스 실행 ${run}"
    run_ok "$CORE" "$run" 75 || stop "본체 릴리스 실행 ${run} 이 성공하지 못함"
  fi
  [[ "$(published "$CORE" "v$VER")" == yes ]] || stop "본체 v${VER} 이 공개되지 않음"
  files="$(gh release view "v$VER" -R "$CORE" --json assets --jq '.assets | length')"
  [[ "$files" =~ ^[1-9] ]] || stop "본체 릴리스에 파일이 없음"
  [[ "$(tag_commit "$CORE" "v$VER")" == "$merged" ]] || stop "태그가 합친 커밋을 가리키지 않음"
  say "4/8 끝 — 본체 v${VER} 릴리스 (파일 ${files}개 · 태그 = 합친 커밋)"
}

# 래퍼 가지에 릴리스된 본체를 싣고, 확인하고, 커밋하고, 올리고, PR 을 연다
claude_open() { local t bad="" v="$R/claude-check"
  # 중간에 멈췄으면 싣다 만 파일이 커밋되지 않은 채 남는다: 치워 두고 가지의 커밋에서 다시 만든다
  [[ -z "$(git -C "$CW" status --porcelain)" ]] || git -C "$CW" stash push -q -u -m "chain ${VER}: put aside" >> "$OUT" 2>&1 || stop "래퍼 작업 폴더를 비우지 못함 · ${OUT}"
  if [[ "$(jq -r .core_version "$CW/core.lock")" != "$VER" ]]; then
    side_branch "$CW" "$CLAUDE_BRANCH" "Claude 래퍼"
    ( cd "$CW" && bash scripts/sync-core.sh --version "$VER" ) > "$v-sync.log" 2>&1 || stop "Claude 래퍼에 본체를 싣지 못함 · $v-sync.log"
    gh release view "v$VER" -R "$CORE" --json body --jq '.body // ""' > "$R/core-release-body.md" || stop "본체 릴리스 글을 읽지 못함"
    ( cd "$CW" && bash .github/scripts/prepare-wrapper-release.sh "$VER" --core-notes-file "$R/core-release-body.md" ) > "$v-prepare.log" 2>&1 || stop "래퍼 버전 · 릴리스 글 준비 실패 · $v-prepare.log"
    for t in tests/test-core-contract.sh tests/test-dashboard-move.sh .github/scripts/test-ci-fast-lanes.sh .github/scripts/test-release-flow.sh; do
      ( cd "$CW" && bash "$t" ) > "$v-$(basename "$t").log" 2>&1 || bad="$bad $(basename "$t")"; done
    ( cd "$CW" && find scripts tests adapter .github/scripts -type f -name '*.sh' -print0 | xargs -0 -n1 bash -n ) >> "$OUT" 2>&1 || bad="$bad 문법"
    [[ -z "$bad" ]] || stop "래퍼 확인 실패:${bad} · $v-*.log"
    # 래퍼의 따라가기 실행이 커밋하는 것과 같은 목록이다. 이 밖의 것이 바뀌었으면 뜻밖의 일이다
    git -C "$CW" add vendor/scv-core core.lock TEMPLATE_VERSION host-profile.env scripts template assets protocols contracts skills tests \
      ralph-template-scv.md VERSION .claude-plugin/plugin.json .claude-plugin/marketplace.json "docs/releases/$VER.md" >> "$OUT" 2>&1 || stop "래퍼 파일을 담지 못함 · ${OUT}"
    [[ -z "$(git -C "$CW" status --porcelain | grep -v '^[MADRT]  ')" ]] || stop "래퍼에 뜻밖에 바뀐 파일이 있음 — git -C $CW status"
    git -C "$CW" diff --cached --check >> "$OUT" 2>&1 || stop "래퍼의 줄 끝 공백 검사 실패 · ${OUT}"
    git -C "$CW" commit -q -m "chore(core): sync scv-core v${VER}" -m "Wrapper release ${VER}: version files and docs/releases/${VER}.md." -m "Co-Authored-By: Claude Code <noreply@anthropic.com>" >> "$OUT" 2>&1 || stop "래퍼 커밋 실패 · ${OUT}"
    say "   본체를 싣고 확인 4가지와 문법 검사 통과 → $(git -C "$CW" log -1 --format=%h)"
  fi
  [[ "$(tr -d '[:space:]' < "$CW/VERSION")" == "$VER" ]] || stop "래퍼 가지의 VERSION 이 ${VER} 이 아님"
  claude_gates || stop "Claude 래퍼 PR 의 출처 검사가 통과하지 못함 · ${OUT}"
  sweep "$CW" "래퍼 가지"
  git -C "$CW" push -u origin "$CLAUDE_BRANCH" >> "$OUT" 2>&1 || stop "래퍼 가지를 올리지 못함 · ${OUT}"
  gh pr create -R "$CLAUDE" --base main --head "$CLAUDE_BRANCH" --title "$(cat "$R/claude-pr.title")" --body-file "$R/claude-pr.md" >> "$OUT" 2>&1 || stop "Claude 래퍼 PR 을 열지 못함 · ${OUT}"
  sleep 5
}
st_claude() {
  say "5/8 Claude 래퍼 — 본체 ${VER}${DASH:+ 과 창 고정}을 PR 하나로 내고 릴리스"
  dry "sync-core.sh --version ${VER} · prepare-wrapper-release.sh · 래퍼 확인 → 커밋 · git push · gh pr create (제목: $(cat "$R/claude-pr.title")) → tools/mac-gap.sh wrapper ${CLAUDE} <PR> (자리를 못 받은 맥 검사는 이 맥에서) → release.yml → 실은 본체 · 이번 고침 · 창 고정 확인" && return 0
  local n want run miss
  if [[ "$(published "$CLAUDE" "v$VER")" != yes ]]; then
    [[ "$(published "$CORE" "v$VER")" == yes ]] || stop "본체 v${VER} 릴리스가 없음"
    [[ "$(git -C "$CW" branch --show-current)" == "$CLAUDE_BRANCH" ]] || stop "Claude 래퍼 작업 폴더의 가지가 ${CLAUDE_BRANCH} 가 아님"
    n="$(any_pr "$CLAUDE" "$CLAUDE_BRANCH")"
    if [[ -z "$n" ]]; then claude_open; n="$(any_pr "$CLAUDE" "$CLAUDE_BRANCH")"; fi
    [[ "$n" =~ ^[0-9]+$ ]] || stop "Claude 래퍼 PR 번호를 읽지 못함"
    say "   Claude 래퍼 PR ${n} · https://github.com/${CLAUDE}/pull/${n} — 검사를 기다렸다 합친다"
    if [[ "$(pr_field "$CLAUDE" "$n" state .state)" != MERGED ]]; then
      want="$(git -C "$CW" rev-parse HEAD)"
      for _ in 1 2 3 4 5 6 7 8 9 10 11 12; do [[ "$(pr_field "$CLAUDE" "$n" headRefOid .headRefOid)" == "$want" ]] && break; sleep 5; done
      [[ "$(pr_field "$CLAUDE" "$n" headRefOid .headRefOid)" == "$want" ]] || stop "Claude 래퍼 PR 의 커밋이 로컬 커밋(${want:0:7})과 다름"
      wrapper_pr "$CLAUDE" "$n" "Claude 래퍼"; sleep 5
    fi
    [[ "$(on_ref "$CLAUDE" VERSION | tr -d '[:space:]')" == "$VER" ]] || stop "Claude 래퍼 main 의 VERSION 이 ${VER} 이 아님"
    run="$(press "$CLAUDE" release.yml -f notes_file="docs/releases/${VER}.md")" || stop "Claude 래퍼 릴리스 단추가 눌리지 않았거나 실행이 5분 안에 보이지 않음 · ${OUT}"
    say "   Claude 래퍼 릴리스 실행 ${run}"
    run_ok "$CLAUDE" "$run" 30 || stop "Claude 래퍼 릴리스 실행 ${run} 이 성공하지 못함"
  fi
  [[ "$(published "$CLAUDE" "v$VER")" == yes ]] || stop "Claude 래퍼 v${VER} 이 공개되지 않음"
  [[ "$(on_ref "$CLAUDE" core.lock "v$VER" | jq -r .core_version)" == "$VER" ]] || stop "Claude 래퍼가 실은 본체가 ${VER} 이 아님"
  miss="$(missing_proof "$CORE_PROOF" claude_core_file)$(missing_proof "$CLAUDE_PROOF" claude_file)"
  [[ -z "$miss" ]] || stop "Claude 래퍼에 이번 고침이 없음: ${miss}"
  [[ "$(pin_ref "v$VER")" == "$PIN_TAG" ]] || stop "Claude 래퍼 릴리스의 창 고정이 ${PIN_TAG} 이 아님"
  say "5/8 끝 — Claude 래퍼 v${VER} 릴리스 (창 고정 ${PIN})"
}

st_install() {
  say "6/8 이 맥의 SCV 업데이트 (Codex 를 기다리지 않음)"
  dry "깔린 업데이트 도구 update.sh apply → scv ${VER} · 창 ${PIN} (지금 $(installed "$PLUGIN") · 창 $(installed "$DASH_PLUGIN"))" && return 0
  [[ "$(published "$CLAUDE" "v$VER")" == yes ]] || stop "Claude 래퍼 v${VER} 릴리스가 없음"
  local was dwas path now; was="$(installed "$PLUGIN")"; dwas="$(installed "$DASH_PLUGIN")"; path="$(where "$PLUGIN")"
  if [[ "$was" != "$VER" || "$dwas" != "$PIN" ]]; then
    [[ -f "$path/scripts/update.sh" ]] || stop "깔린 SCV 의 업데이트 도구를 찾지 못함"
    bash "$path/scripts/update.sh" apply > "$R/mac-update.log" 2>&1 || stop "업데이트 실패 — $(grep -E '^RESULT: failed|^DETAIL:' "$R/mac-update.log" | head -2 | tr '\n' ' ' | cut -c1-160) · $R/mac-update.log"
  fi
  now="$(installed "$PLUGIN")"; [[ "$now" == "$VER" ]] || stop "깔린 scv 가 ${VER} 이 아님 (${now:-읽지 못함}) · $R/mac-update.log"
  [[ "$(installed "$DASH_PLUGIN")" == "$PIN" ]] || stop "깔린 창이 ${PIN} 이 아님 ($(installed "$DASH_PLUGIN")) · $R/mac-update.log"
  say "6/8 끝 — scv ${was} → ${now} · 창 ${dwas} → ${PIN}"
}

st_verify() {
  say "7/8 설치본을 임시 저장소에서 돌려 본다"
  dry "verify-installed.sh <깔린 폴더> · 이번 고침이 깔린 SCV 와 창에 있는지" && return 0
  local now rc l miss IPATH; now="$(installed "$PLUGIN")"; [[ "$now" == "$VER" ]] || stop "깔린 scv 가 ${VER} 이 아님 (${now:-읽지 못함})"
  IPATH="$(where "$PLUGIN")"; miss="$(missing_proof "$CLAUDE_PROOF" installed_file)"
  [[ -z "$miss" ]] || stop "깔린 SCV 에 이번 고침이 없음: ${miss}"
  bash "$KIT/verify-installed.sh" "$IPATH/vendor/scv-core/core" > "$R/verify.out" 2>&1; rc=$?
  while IFS= read -r l; do say "   ${l}"; done < "$R/verify.out"
  IPATH="$(where "$DASH_PLUGIN")"; miss="$(missing_proof "$DASH_PROOF" installed_file)"
  [[ "$(jq -r .version "$IPATH/.claude-plugin/plugin.json" 2>/dev/null)" == "$PIN" && -z "$miss" ]] || stop "깔린 창이 ${PIN} 이 아니거나 이번 고침이 없음${miss:+: $miss} · $IPATH"
  say "   ✓ 깔린 창 ${PIN}"
  [[ $rc -eq 0 ]] || stop "설치본 확인에 안 맞는 것이 있음 · $R/verify.out"
  say "7/8 끝 — 설치본 확인 $(grep -c '^✓' "$R/verify.out")가지 맞음. 이미 열린 세션은 다시 불러와야 새 훅이 돈다"
}

st_codex() {
  say "8/8 Codex 래퍼가 따라 나오기를 기다린다 (한도 ${FOLLOW_MAX}분)"
  dry "core-sync.yml 이 PR 을 열면 tools/mac-gap.sh wrapper ${CODEX} <PR> (자리를 못 받은 맥 검사는 이 맥에서) → 같은 실행이 ${CODEX_TAG} 을 냄 → 실은 본체의 VERSION 확인" && return 0
  local miss; follow "$CODEX" "$CODEX_TAG" "Codex 래퍼"
  [[ "$(on_ref "$CODEX" plugins/scv/vendor/scv-core/VERSION "$CODEX_TAG" | tr -d '[:space:]')" == "$VER" ]] || stop "Codex 래퍼가 실은 본체가 ${VER} 이 아님"
  miss="$(missing_proof "$CORE_PROOF" codex_core_file)"
  [[ -z "$miss" ]] || stop "Codex 래퍼에 이번 고침이 없음: ${miss}"
  say "8/8 끝 — Codex 래퍼 ${CODEX_TAG} 릴리스"
}

# ------------------------------------------------------------------ 시작
[[ "${BASH_SOURCE[0]}" == "$0" ]] || return 0    # source 로 읽으면 함수만 쓴다(시험)
FROM="${2:-auto}"
if [[ "$FROM" != auto ]]; then case " $STAGES " in *" $FROM "*) ;; *) echo "chain.sh <실행 폴더> [${STAGES// /|}]" >&2; exit 2 ;; esac; fi
if [[ "$DRY" != 1 ]]; then
  if [[ -f "$R/chain.pid" ]] && kill -0 "$(cat "$R/chain.pid")" 2>/dev/null; then echo "체인이 이미 돌고 있음 (pid $(cat "$R/chain.pid"))" >&2; exit 2; fi
  echo $$ > "$R/chain.pid"
fi
[[ ! -e "$DONE" ]] || mv -f "$DONE" "$DONE.before"
touch "$MARKS"
say "── 시작 (from=${FROM}, 본체 ${VER}, 창 ${DASH:-내지 않음}, 두 래퍼, 이 맥, DRY=${DRY})"
for c in gh jq git claude python3; do command -v "$c" >/dev/null || stop "${c} 명령이 없음"; done
gh auth status >/dev/null 2>&1 || stop "gh 로그인이 안 되어 있음"
reached=0
for s in $STAGES; do
  STAGE="$s"
  [[ "$FROM" == auto || "$FROM" == "$s" ]] && reached=1
  [[ $reached -eq 1 ]] || continue
  # ready · push · linux 는 매번 진짜 상태를 본다(가지가 움직였을 수 있다). 뒤의 단계는 끝났으면 지나간다
  if [[ "$FROM" == auto && "$DRY" != 1 ]]; then case "$s" in ready|push|linux) ;; *) if qgrep -x "$s" "$MARKS"; then say "($s: 이미 끝남 — 건너뜀)"; continue; fi ;; esac; fi
  "st_${s//-/_}"
  [[ "$DRY" == 1 ]] || echo "$s" >> "$MARKS"
done
STAGE=end
[[ "$DRY" == 1 ]] && finish 0 "연습 끝 — 밖에 쓴 것 없음"
finish 0 "끝까지 감 — 본체 v${VER} · 창 ${PIN} · Claude 래퍼 v${VER} · 이 맥 ${VER} · Codex 래퍼 ${CODEX_TAG}"
