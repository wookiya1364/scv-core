#!/usr/bin/env bash
# test-release-program.sh — 저장소에 있는 릴리스 프로그램(scv/gears/release-ci/chain.sh)
#   R1. 저장소에 들어간 파일에 이 컴퓨터의 경로가 없고, 기어 검사가 통과한다
#   R2. 마른 실행(DRY=1)을 0.136.0 의 값(release.env.example)으로 — 끝 코드 0, 밖에 쓴 것 0
#   R3. 차례와 멈춤 — 실패하면 그 자리에서 멈추고, 같은 명령으로 이어 간다
#   R4. 래퍼의 맥 검사는 이 맥의 도구가 돌려 합치고, 도구가 못 돌린다고 하면 예전처럼 GitHub 을 기다린다
# 가짜 GitHub 과 진짜 git 저장소를 쓴다. 밖으로 나가는 것은 없다.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
KIT_SRC="$ROOT/scv/gears/release-ci"
PASS=0; FAIL=0
ok()   { echo "  ✓ $1"; PASS=$((PASS+1)); }
fail() { echo "  ✖ FAIL: $1"; FAIL=$((FAIL+1)); }
if [[ ! -d "$KIT_SRC" ]]; then echo "릴리스 프로그램이 없는 사본 — 볼 것 없음"; exit 0; fi
WORK="$(mktemp -d "${TMPDIR:-/tmp}/scv-release-program.XXXXXX")"; WORK="$(cd "$WORK" && pwd -P)"; trap 'rm -rf "$WORK"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
SHA=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa

echo "R1. 저장소에 들어간 파일"
home_paths() { grep -nE '/(Users|home)/[A-Za-z0-9._-]+/' "$@" | grep -vE '/home/(u|runner)/'; }
printf 'cd /Users/%s/work\n' someone-real > "$WORK/leak"
[[ -n "$(home_paths "$WORK/leak")" ]] && ok "R1a 이런 경로가 있으면 찾는다" || fail "R1a"
o="$(home_paths "$KIT_SRC"/*)"; [[ -z "$o" ]] && ok "R1b 이 컴퓨터의 경로 0개" || fail "R1b $o"
o=""; for f in "$KIT_SRC"/*.sh; do bash -n "$f" 2>>"$WORK/syntax" || o="$o $(basename "$f")"; done
[[ -z "$o" ]] && ok "R1c 문법" || fail "R1c$o $(cat "$WORK/syntax")"
o="$(cd "$ROOT" && bash core/scripts/gear.sh check 2>&1)"; rc=$?
[[ $rc -eq 0 ]] && ok "R1d 기어 검사 통과 ($(tail -1 <<<"$o" | cut -c1-80))" || fail "R1d rc=$rc $o"

# 숨길 말 검사: 커밋 하나에 넣고 다음 커밋에서 뺀 말도 찾는다. 낱말은 글자 그대로다(정규식 글자가 들어도)
sw="$WORK/sweep"; mkdir "$sw"; ( cd "$sw"; git init -q -b main .; echo a > f; git add f; git commit -q -m a; git switch -q -c x; echo "숨길/낱말(1) 이 든 줄" >> f; git commit -q -am b; echo a > f; git commit -q -am c ) >/dev/null 2>&1
printf '숨길/낱말(1)\n' > "$WORK/words"; printf '다른 말\n' > "$WORK/words2"
o="$(bash "$KIT_SRC/sweep.sh" "$sw" main "$WORK/words")"; rc=$?
[[ $rc -eq 1 && "$o" == *"▒▒▒ 이 든 줄"* && "$o" != *숨길* ]] && ok "R1e 숨길 말을 찾고, 그 말은 가리고 보인다" || fail "R1e rc=$rc $o"
o="$(bash "$KIT_SRC/sweep.sh" "$sw" main "$WORK/words2")"; rc=$?; bash "$KIT_SRC/sweep.sh" "$sw" main "$WORK/none" >/dev/null; r2=$?
[[ $rc -eq 0 && "$o" == SWEEP-OK* && $r2 -eq 2 ]] && ok "R1f 없으면 0, 낱말 목록을 못 읽으면 2 — 못 본 것을 '없음'이라고 하지 않는다" || fail "R1f rc=$rc r2=$r2 $o"

# ── 가짜 세상: 본체 · 창 · Claude 래퍼의 작업 폴더(진짜 git, 저마다 가까운 origin)와 실행 폴더
stub() { printf '#!/usr/bin/env bash\n%s\n' "$2" > "$1"; }     # stub <파일> <본문>
repo() { ( cd "$1" && git init -q -b main . && git add -A && git commit -q -m init && git init -q --bare "$S/origin/$2" && git remote add origin "$S/origin/$2" && git push -q origin main && git switch -q -c "$3" ) >/dev/null 2>&1; }
pin() { printf '{"plugins":[{"name":"scv-dashboard","version":"%s","source":{"ref":"scv-dashboard--v%s"}}]}\n' "$1" "$1"; }
world() { # world → $S 에 새 세상. 본체 가지는 이 프로그램을 더한 가지다(제 숨길 말 검사를 제가 통과해야 한다)
  S="$(mktemp -d "$WORK/w.XXXXXX")"; export S; local f
  CWD="$S/node/scv-core-wt"; mkdir -p "$S/origin" "$S/run" "$CWD/tools" "$CWD/core/scripts" "$CWD/scv/gears"
  echo 0.135.0 > "$CWD/VERSION"; stub "$CWD/core/scripts/check-provenance.sh" 'exit 0'
  # 맥 도구: merge <PR> · wrapper <저장소> <PR>. here-<PR> 파일의 수가 끝 코드다(없으면 0 = 돌려서 합쳤다)
  stub "$CWD/tools/mac-gap.sh" 'echo "tool $*" >> "$S/calls"; n="${3:-}"; echo "도구 줄 하나"
[[ "$1" == merge ]] && { [[ -f "$S/tool-fails" ]] && { echo "::error::실패한 검사가 있어 합치지 않는다: X"; exit 1; }; touch "$S/m700"; echo core-merge >> "$S/order"; echo "합쳤다"; exit 0; }
rc="$(cat "$S/here-$n" 2>/dev/null || echo 0)"
case "$rc" in 0) touch "$S/m$n"; echo "here-$n" >> "$S/order"; echo "합쳤다" ;; 3) echo "처음 보는 모양 — GitHub 을 기다려야 한다" ;; *) echo "::error::이 맥에서 실패함: Y"; echo "실패한 시험의 로그 줄" ;; esac
exit "$rc"'
  repo "$CWD" core.git fix/agent-missing-end
  cp -R "$KIT_SRC" "$CWD/scv/gears/"; mkdir -p "$CWD/docs/releases"; echo 0.136.0 > "$CWD/VERSION"
  printf '## [0.136.0]\n' > "$CWD/CHANGELOG.md"; echo 글 > "$CWD/docs/releases/0.136.0.md"
  ( cd "$CWD" && git add -A && git commit -q -m "chore: 0.136.0" ); HEADC="$(git -C "$CWD" rev-parse HEAD)"
  # 창
  f="$S/node/scv-mods-wt-agent-end"; mkdir -p "$f/marketplace/mods/scv-dashboard/.claude-plugin" "$f/docs/releases/scv-dashboard"
  echo '{"version":"0.42.0"}' > "$f/marketplace/mods/scv-dashboard/.claude-plugin/plugin.json"; repo "$f" mods.git fix/agent-end-unknown
  echo 글 > "$f/docs/releases/scv-dashboard/0.43.0.md"; ( cd "$f" && git add -A && git commit -q -m notes ); HEADM="$(git -C "$f" rev-parse HEAD)"
  # Claude 래퍼
  f="$S/node/scv-claude-code-wt-0136"; mkdir -p "$f/.claude-plugin" "$f/.github/scripts" "$f/vendor/scv-core/core/scripts"
  ( cd "$f"; mkdir -p scripts tests template assets protocols contracts skills docs/releases adapter hooks
    for d in template assets protocols contracts skills adapter docs/releases hooks; do echo x > "$d/x"; done
    echo '{"core_version":"0.135.0"}' > core.lock; for d in TEMPLATE_VERSION host-profile.env ralph-template-scv.md .claude-plugin/plugin.json; do echo x > "$d"; done
    pin 0.42.0 > .claude-plugin/marketplace.json; echo 0.135.0 > VERSION )
  stub "$f/scripts/sync-core.sh" 'set -e; echo "sync $*" >> "$S/calls"; echo new > vendor/scv-core/x; echo "{\"core_version\":\"$2\"}" > core.lock'
  stub "$f/.github/scripts/prepare-wrapper-release.sh" 'set -e; [ -s "$3" ]; echo "$1" > VERSION; echo notes > "docs/releases/$1.md"'
  stub "$f/tests/test-core-contract.sh" '[ ! -f "$S/contract-fails" ]'
  for d in tests/test-dashboard-move.sh .github/scripts/test-ci-fast-lanes.sh .github/scripts/test-release-flow.sh vendor/scv-core/core/scripts/check-provenance.sh vendor/scv-core/core/scripts/check-vendor-provenance.sh; do stub "$f/$d" 'exit 0'; done
  repo "$f" claude.git chore/core-v0.136.0
  if [[ "${1:-}" != no-dash ]]; then pin 0.43.0 > "$f/.claude-plugin/marketplace.json"; ( cd "$f" && git commit -q -am pin ); fi
  # 실행 폴더
  cp "$KIT_SRC/release.env.example" "$S/run/release.env"; printf '숨길낱말\n' > "$S/run/private-terms.txt"
  [[ "${1:-}" != no-dash ]] || printf 'DASH=""\n' >> "$S/run/release.env"
  for d in core mods claude; do echo "fix: 시험 [no-plan: x]" > "$S/run/$d-pr.title"; printf '글\n\nGenerated with [Claude Code](https://claude.com/claude-code)\n' > "$S/run/$d-pr.md"; done
  echo "x WRAPPERS-END rc=0 ${HEADC:0:10} 실패 0개" > "$S/run/wrappers.log"; : > "$S/run/quick-${HEADC:0:10}.ok"
  printf 'DASH-AT %s\nDASH-END rc=0\n' "${HEADM:0:10}" > "$S/run/dash-part.log"; touch "$S/calls" "$S/order"
  # pr-await-merge.sh 의 가짜: <PR> [--no-merge]. real-fail = 검사가 돌다 실패함 · late = 처음에는 맥 자리가 없음
  stub "$S/await.sh" 'echo "await $*" >> "$S/calls"
[ -f "$S/real-fail" ] && { echo "::error::Checks failed on #$1"; exit 1; }
if [ -f "$S/late" ]; then mv "$S/late" "$S/late.was"; echo "::error::#$1 was still BLOCKED after 5400s: no runner came for every job (3 re-runs) — not merging."; exit 1; fi
[ "${2:-}" = --no-merge ] && exit 0
touch "$S/m$1"; echo "merge-$1" >> "$S/order"; echo "Merged #$1"'
}
refs() { local r; for r in "$S"/origin/*.git; do git -C "$r" for-each-ref; done; }

echo "R2. 마른 실행 — 0.136.0 의 값으로"
# 읽기에는 답하고, 그 밖의 부름은 모두 '밖에 쓰려 함'으로 적는다
BIN="$WORK/bin"; mkdir "$BIN"
cat > "$BIN/gh" <<'EOF'
#!/usr/bin/env bash
case "$*" in
  "auth status") exit 0 ;;
  "release view v0.135.0 "*|"release view v0.135.0-codex.1 "*) echo "false false" ;;
  "release view "*) exit 1 ;;
  "pr list "*) echo "" ;;
  "api repos/"*"/contents/VERSION?ref=main "*) echo 0.135.0 ;;
  "api repos/"*"/contents/.claude-plugin/marketplace.json?ref=main "*) echo '{"plugins":[{"name":"scv-dashboard","source":{"ref":"scv-dashboard--v0.42.0"}}]}' ;;
  *) echo "gh $*" >> "$S/writes"; exit 1 ;;
esac
EOF
cat > "$BIN/claude" <<'EOF'
#!/usr/bin/env bash
case "$*" in
  "plugin validate "*) exit 0 ;;
  "plugin test "*) echo " 3 pass" ;;
  "plugin list --json") echo '[{"id":"scv@scv-claude-code","version":"0.135.0"},{"id":"scv-dashboard@scv-claude-code","version":"0.42.0"}]' ;;
  *) echo "claude $*" >> "$S/writes"; exit 1 ;;
esac
EOF
chmod +x "$BIN/gh" "$BIN/claude"; world
rehearse() { DRY=1 RELEASE_BIN="$BIN" bash "$CWD/scv/gears/release-ci/chain.sh" "$S/run" > "$S/dry.out" 2>&1; }
before="$(refs)"; rehearse; rc=$?; last="$(tail -1 "$S/dry.out")"
[[ $rc -eq 0 && "$last" == *"CHAIN-END rc=0 연습 끝 — 밖에 쓴 것 없음" ]] && ok "R2a 끝 코드 0" || fail "R2a rc=$rc $(tail -4 "$S/dry.out") · $(tail -3 "$S/run/chain-dry-out.log")"
[[ ! -e "$S/writes" && "$(refs)" == "$before" && ! -s "$S/calls" ]] && ok "R2b 밖에 쓴 것 0 — GitHub 에 쓰는 명령 0번 · 세 저장소의 가지 그대로" || fail "R2b $(cat "$S/writes" "$S/calls" 2>/dev/null)"
[[ "$(grep -c '(연습)' "$S/dry.out")" == 10 && "$(grep -oE '\] [1-8]/8 ' "$S/dry.out" | sort -u | wc -l | tr -d ' ')" == 8 ]] && ok "R2c ready 는 진짜로 보고, 나머지 10단계는 할 일을 말하기만 한다" || fail "R2c $(cat "$S/dry.out")"
grep -q "1/8 끝 — $(git -C "$CWD" rev-parse --short HEAD) .*공개되면 안 되는 글 없음" "$S/dry.out" && grep -qx 3 <<<"$(grep -c 'SWEEP-OK' "$S/run/chain-dry-out.log")" && ok "R2d 세 저장소에서 더한 글을 모두 훑었다 — 이 프로그램의 글도 제 검사를 통과한다" || fail "R2d $(cat "$S/run/chain-dry-out.log")"
grep -q 'mac-gap.sh wrapper wookiya1364/scv-claude-code <PR>' "$S/dry.out" && grep -q 'mac-gap.sh wrapper wookiya1364/scv-codex <PR>' "$S/dry.out" && ok "R2e 두 래퍼 모두 이 맥의 도구를 거친다" || fail "R2e"
echo "숨길낱말 이 들어간 글" >> "$S/run/core-pr.title"; rehearse; rc=$?
[[ $rc -eq 1 && "$(cat "$S/run/chain-dry.done")" == rc=1*"PR 글 core-pr 에 공개되면 안 되는 글"* ]] && ok "R2f 숨길 말이 있으면 연습에서도 멈춘다" || fail "R2f rc=$rc $(cat "$S/run/chain-dry.done")"
o="$(bash "$CWD/scv/gears/release-ci/chain.sh" "$S/none" 2>&1)"; rc=$?; [[ $rc -eq 2 && "$o" == *"실행 폴더가 없음"* ]] && ok "R2g 실행 폴더가 없으면 시작하지 않는다" || fail "R2g rc=$rc $o"
mkdir "$CWD/run-in"; o="$(bash "$CWD/scv/gears/release-ci/chain.sh" "$CWD/run-in" 2>&1)"; rc=$?; [[ $rc -eq 2 && "$o" == *"저장소 밖"* ]] && ok "R2h 저장소 안의 폴더는 실행 폴더로 받지 않는다" || fail "R2h rc=$rc $o"

# 미리 검사 셋: 저마다 실행 폴더에 결과를 남기고, ready 가 그것을 읽는다. 검사와 시험 자체는 빈 껍데기다
world; K="$CWD/scv/gears/release-ci"
( cd "$CWD" && mkdir -p core/tests core/template tests .github && for d in core/scripts/check-frontmatter core/scripts/check-privacy core/scripts/compute-template-digest core/scripts/dead-code \
    core/scripts/check-purity core/scripts/pure-catalog core/tests/test-lead-truth core/tests/test-pipe-grep tools/check-readme; do stub "$d.sh" 'echo "OK $0 $*"'; done
  git add -A && git commit -q -m "검사 껍데기" )
H10="$(git -C "$CWD" rev-parse --short=10 HEAD)"; rm -f "$S/run/wrappers.log" "$S/run/dash-part.log"
o="$(bash "$K/quick.sh" "$S/run" 2>&1)"; rc=$?
[[ $rc -eq 0 && -f "$S/run/quick-$H10.ok" && "$(tail -1 "$S/run/quick.log")" == *"QUICK-END fail=0 $H10" && "$(cat "$S/run/quick.log")" == *"시험 11번"* ]] && ok "R2i quick.sh — 정적 검사 9개와 바뀐 부분의 시험 2개를 돌리고 통과 표를 남긴다" || fail "R2i rc=$rc $o $(cat "$S/run/quick.log")"
stub "$CWD/core/tests/test-pipe-grep.sh" 'echo "까닭 한 줄"; exit 1'; git -C "$CWD" commit -q -am "깨진 시험"; bash "$K/quick.sh" "$S/run" >/dev/null 2>&1; rc=$?
[[ $rc -eq 1 && "$(tail -3 "$S/run/quick.log")" == *"실패 1 test-pipe-grep.32"*"까닭 한 줄"*"QUICK-END fail=1"* ]] && ok "R2j 시험이 깨지면 1 로 끝나고 이름과 까닭이 남는다" || fail "R2j rc=$rc $(tail -3 "$S/run/quick.log")"
git -C "$CWD" reset -q --hard HEAD~1
o="$(bash "$K/wrappers.sh" "$S/run" 2>&1)"; rc=$?; [[ $rc -eq 2 && "$o" == *"래퍼의 사본이 없음"* ]] && ok "R2k 래퍼의 사본이 없으면 그렇다고 말하고 멈춘다" || fail "R2k rc=$rc $o"
copy() { local d="$S/run/$1" f; shift; mkdir -p "$d"; for f in "$@"; do mkdir -p "$d/$(dirname "$f")"; stub "$d/$f" 'echo "$PWD: $(basename "$0") $*" >> "$S/steps"; [[ ! -f "$S/wrapper-fails" || "$0" != *"$(cat "$S/wrapper-fails" 2>/dev/null)"* ]]'; done; ( cd "$d" && git init -q . && git add -A && git commit -q -m x ); }
V=plugins/scv/vendor/scv-core
copy pre-codex tools/vendor-core.sh tools/prepare-release.sh plugins/scv/tests/test-update.sh plugins/scv/prompting/check.sh $V/tools/check-readme.sh $V/core/tests/test-lead-truth.sh $V/core/tests/test-plan-record-flow.sh $V/core/tests/test-pipe-grep.sh
copy pre-claude scripts/sync-core.sh .github/scripts/prepare-wrapper-release.sh tests/test-core-contract.sh vendor/scv-core/tools/check-readme.sh tests/test-guard.sh
stub "$K/verify-installed.sh" 'echo "verify $*" >> "$S/steps"'     # 깔린 사본을 돌려 보는 일은 여기서 하지 않는다
o="$(bash "$K/wrappers.sh" "$S/run" 2>&1)"; rc=$?; n="$(wc -l < "$S/steps" | tr -d ' ')"
[[ $rc -eq 0 && "$(tail -1 "$S/run/wrappers.log")" == *"WRAPPERS-END rc=0 $H10 "* && "$n" == 15 ]] && grep -q "vendor-core.sh --source $CWD\$" "$S/steps" && grep -q "sync-core.sh --source $CWD\$" "$S/steps" && ok "R2l wrappers.sh — 이 본체를 두 사본에 싣고 있는 시험만 돌린다" || fail "R2l rc=$rc 단계 $n $o $(cat "$S/run/wrappers.log" "$S/steps")"
echo test-guard.sh > "$S/wrapper-fails"; bash "$K/wrappers.sh" "$S/run" >/dev/null 2>&1; rc=$?
[[ $rc -eq 1 && "$(tail -1 "$S/run/wrappers.log")" == *"rc=1 $H10 실패 1개 claude-test-guard"* ]] && ok "R2m 하나가 실패하면 1 로 끝나고 이름이 남는다" || fail "R2m rc=$rc $(tail -2 "$S/run/wrappers.log")"
rm "$S/wrapper-fails"; bash "$K/wrappers.sh" "$S/run" >/dev/null 2>&1; git -C "$CWD" checkout -q -- .
M="$S/node/scv-mods-wt-agent-end/marketplace/mods/scv-dashboard/hooks"; mkdir -p "$M"; : > "$M/lead.test.ts"; : > "$M/register.test.tsx"; ( cd "$M" && git add -A && git commit -q -m tests )
o="$(RELEASE_BIN="$BIN" bash "$K/dash-part.sh" "$S/run" 2>&1)"; rc=$?
[[ $rc -eq 0 && "$(head -1 "$S/run/dash-part.log")" == "DASH-AT $(git -C "$M" rev-parse --short=10 HEAD)" && "$(tail -1 "$S/run/dash-part.log")" == "DASH-END rc=0" ]] && ok "R2n dash-part.sh — 창의 바뀐 부분 시험을 돌리고 그 커밋을 적는다" || fail "R2n rc=$rc $o"
rehearse; rc=$?; [[ $rc -eq 0 ]] && ok "R2o 세 결과가 다 있으면 ready 가 지나간다" || fail "R2o rc=$rc $(tail -3 "$S/dry.out")"
rm "$S/run/dash-part.log"; rehearse; rc=$?; [[ $rc -eq 1 && "$(cat "$S/run/chain-dry.done")" == *"창의 바뀐 부분 시험이 깨끗하지 않음"* ]] && ok "R2p 하나라도 없으면 멈추고 무엇을 돌릴지 말한다" || fail "R2p rc=$rc $(cat "$S/run/chain-dry.done")"

# run <단계…> → 프로그램의 단계들을 가짜 GitHub 위에서 돌린다. 기다림은 자지 않는다
run() {
  ( export DRY=0; . "$CWD/scv/gears/release-ci/chain.sh" "$S/run"; trap - INT TERM HUP
    AWAIT="$S/await.sh"; touch "$MARKS"
    sleep() { [[ "$1" -ge 600 ]] && command sleep 30; return 0; }
    published() { case "$1 $2" in "$CORE v$VER") [[ -f "$S/core-out" ]] && echo yes ;; "$MODS $PIN_TAG") [[ -f "$S/dash-out" ]] && echo yes ;;
      "$CLAUDE v$VER") [[ -f "$S/claude-out" ]] && echo yes ;; "$CODEX $CODEX_TAG") [[ -f "$S/codex-out" ]] && echo yes ;; esac; }
    press() { case "$1" in "$MODS") touch "$S/dash-out"; echo dash-release >> "$S/order" ;; "$CORE") touch "$S/core-out"; echo core-release >> "$S/order" ;;
      "$CLAUDE") touch "$S/claude-out"; echo claude-release >> "$S/order" ;; "$CODEX") touch "$S/codex-out"; echo codex-button >> "$S/order" ;; esac; echo 77; }
    run_ok() { return 0; }; checks_line() { echo "상태 글"; }
    pin_ref() { if [[ -f "$S/m900" ]]; then echo "$PIN_TAG"; else echo "$PREV_PIN_TAG"; fi; }
    on_ref() { case "$2" in *VERSION) echo "$VER" ;; core.lock) echo "{\"core_version\":\"$VER\"}" ;; *plugin.json) echo "{\"version\":\"$DASH\"}" ;; *hooks.json) echo '{"command":"bash on-agent-end.sh"}' ;;
      *) [[ -f "$S/no-fix" ]] || echo 'def denied'; seq 1 20000 ;; esac; }
    tag_commit() { echo "$SHA"; }; any_pr() { case "$1" in "$CORE") echo 700 ;; "$MODS") echo 800 ;; "$CLAUDE") [[ -f "$S/pr900" ]] && echo 900 ;; esac; }
    pr_field() { case "$3" in state) [[ -f "$S/m$2" ]] && echo MERGED || echo OPEN ;;
      headRefOid) case "$2" in 900) git -C "$S/origin/claude.git" rev-parse chore/core-v0.136.0 ;; 800) echo "$HEADM" ;; *) echo "$HEADC" ;; esac ;; mergeCommit) [[ -f "$S/m$2" ]] && echo "$SHA" ;; esac; }
    gh() { case "$*" in
      *"commits/main"*) echo "$SHA" ;; *"--json publishedAt"*) echo 2026-12-22T00:00:00Z ;; *"--json assets"*) echo 2 ;; *"--json body"*) echo "본체 글" ;; "pr create"*) touch "$S/pr900"; echo pr-900 >> "$S/order" ;;
      "run rerun"*) echo "$*" >> "$S/calls"; touch "$S/codex-out" ;;
      # Codex 의 따라가기 실행: 합쳐진 것을 보면 릴리스를 낸다. follow-died = 합치기 전에 이미 실패로 끝나 있음
      "run list"*) if [[ -f "$S/follow-died" ]]; then echo '[{"databaseId":9,"status":"completed","conclusion":"failure","createdAt":"2026-12-22T01:00:00Z"}]'
        else [[ ! -f "$S/m12" ]] || touch "$S/codex-out"; echo '[{"databaseId":9,"status":"in_progress","conclusion":"","createdAt":"2026-12-22T01:00:00Z"}]'; fi ;;
      "pr list"*) echo 12 ;;
      "pr view 700 "*statusCheckRollup) case "$(cat "$S/linux" 2>/dev/null)" in fail) echo '{"statusCheckRollup":[{"name":"Shard (ubuntu 2/6)","status":"COMPLETED","conclusion":"FAILURE"},{"name":"Shard (macos 1/7)","status":"QUEUED","conclusion":""}]}' ;;
        *) if [[ ! -f "$S/linux-seen" ]]; then touch "$S/linux-seen"; echo '{"statusCheckRollup":[{"name":"Plan","status":"COMPLETED","conclusion":"SUCCESS"},{"name":"Shard (ubuntu 2/6)","status":"IN_PROGRESS","conclusion":""}]}'
           else echo linux-ok >> "$S/order"; echo '{"statusCheckRollup":[{"name":"Contracts (ubuntu-latest)","status":"COMPLETED","conclusion":"SUCCESS"},{"name":"Shard (macos 1/7)","status":"QUEUED","conclusion":""},{"name":"Shard (macos 2/7)","status":"COMPLETED","conclusion":"CANCELLED"}]}'; fi ;; esac ;;
      "pr view"*) if [[ -f "$S/real-only" ]]; then printf 'Contract (ubuntu-latest)\thttps://x/job/6\tFAILURE\n'; else printf 'Contract (macos-latest)\thttps://x/job/5\tCANCELLED\n'; fi ;;
      *"/5/annotations"*) echo 1 ;; *annotations*) echo 0 ;; esac; }
    for s in "$@"; do STAGE="$s"
      qgrep -x "$s" "$MARKS" && { say "($s: 건너뜀)"; continue; }
      "st_${s//-/_}"; echo "$s" >> "$MARKS"; done
    STAGE=end; finish 0 "끝" ) > "$S/last" 2>&1; }
done_() { cat "$S/run/chain.done" 2>/dev/null; }
order() { tr '\n' ' ' < "$S/order"; }
calls() { grep -c "$1" "$S/calls"; }
ALL="linux dashboard hold merge core-release claude codex"

echo "R3. 차례와 멈춤"
world; echo fail > "$S/linux"; run $ALL
[[ "$(done_)" == rc=1*linux*"Shard (ubuntu 2/6)"* && ! -s "$S/order" && ! -f "$S/dash-out" && ! -f "$S/core-out" ]] && ok "R3a 본체의 Linux 검사가 실패하면 아무것도 합치거나 공개하지 않고 멈춘다" || fail "R3a $(done_) · $(order)"
world; touch "$S/tool-fails"; run $ALL
[[ "$(done_)" == rc=1*merge*"실패한 검사가 있어 합치지 않는다"* && ! -f "$S/core-out" ]] && ok "R3b 본체를 합치지 못하면 rc=1 과 단계와 까닭이 남는다" || fail "R3b $(done_)"
mv "$S/tool-fails" "$S/x"; run $ALL
[[ "$(done_)" == rc=0* ]] && grep -q 'dashboard: 건너뜀' "$S/run/chain.log" && ok "R3c 다시 시작하면 끝난 단계를 건너뛰고 끝까지 간다" || fail "R3c $(done_) $(tail -3 "$S/last")"
[[ "$(order)" == "linux-ok merge-800 dash-release core-merge core-release pr-900 here-900 claude-release here-12 " ]] && ok "R3d 차례: Linux 검사 → 창 → 본체 → Claude 래퍼 → Codex 래퍼" || fail "R3d $(order)"
[[ "$(git -C "$S/origin/claude.git" log --format=%s main..chore/core-v0.136.0 | tr '\n' ',')" == "chore(core): sync scv-core v0.136.0,pin," && "$(git -C "$S/origin/claude.git" show chore/core-v0.136.0:.claude-plugin/marketplace.json)" == "$(pin 0.43.0)" ]] && ok "R3e 올라간 래퍼 가지에 창 고정과 본체가 함께 있다" || fail "R3e $(git -C "$S/origin/claude.git" log --oneline chore/core-v0.136.0)"
world; touch "$S/dash-out" "$S/core-out" "$S/contract-fails"; run hold claude
[[ "$(done_)" == rc=1*claude*test-core-contract.sh* && ! -f "$S/pr900" ]] && ok "R3f 래퍼 확인이 실패하면 PR 을 열지 않고 멈춘다" || fail "R3f $(done_)"
rm "$S/contract-fails"; run hold claude
[[ "$(done_)" == rc=0* && -f "$S/claude-out" && "$(calls '^sync')" == 2 ]] && ok "R3g 그 뒤 같은 명령으로 처음부터 다시 싣고 끝까지 간다" || fail "R3g $(done_) $(tail -3 "$S/last")"
world; touch "$S/dash-out" "$S/core-out" "$S/no-fix"; run hold claude
[[ "$(done_)" == rc=1*claude*"이번 고침이 없음: core/scripts/lib/lead.sh · def denied"* ]] && ok "R3h 릴리스된 래퍼에 이번 고침이 없으면 멈추고 무엇이 없는지 말한다" || fail "R3h $(done_)"
world no-dash; run $ALL
[[ "$(done_)" == rc=0* && "$(order)" == "linux-ok core-merge core-release pr-900 here-900 claude-release here-12 " ]] && ok "R3i 창을 내지 않는 릴리스는 창의 단계를 지나간다" || fail "R3i $(done_) · $(order) $(tail -3 "$S/last")"

echo "R4. 래퍼의 맥 검사"
world; touch "$S/dash-out" "$S/core-out"; run hold claude codex
[[ "$(done_)" == rc=0* && "$(calls '^await')" == 0 && "$(calls '^tool wrapper wookiya1364/scv-claude-code 900$')" == 1 && "$(calls '^tool wrapper wookiya1364/scv-codex 12$')" == 1 ]] && ok "R4a 두 래퍼 모두 이 맥의 도구가 한 번씩 돌려 합친다" || fail "R4a $(done_) $(cat "$S/calls")"
[[ -f "$S/codex-out" && "$(order)" != *codex-button* && "$(calls 'run rerun')" == 0 ]] && ok "R4b Codex 의 릴리스는 따라가기 실행이 낸다 — 단추도 다시 돌리기도 0번" || fail "R4b $(order) $(cat "$S/calls")"
world; touch "$S/core-out" "$S/follow-died"; run codex
[[ "$(done_)" == rc=0* && "$(order)" == "here-12 codex-button " ]] && ok "R4c 따라가기 실행이 합치기 전에 끝나 있었으면 릴리스 단추를 한 번 누른다" || fail "R4c $(done_) · $(order)"
world; touch "$S/dash-out" "$S/core-out" "$S/late"; echo 3 > "$S/here-900"; run hold claude
[[ "$(done_)" == rc=0* && "$(calls '^await 900$')" == 2 && "$(order)" == "pr-900 merge-900 claude-release " ]] && ok "R4d 이 맥에서 돌릴 수 없으면 GitHub 을 기다렸다 합친다(맥 자리가 늦으면 더 기다린다)" || fail "R4d $(done_) $(cat "$S/calls")"
world; touch "$S/core-out" "$S/follow-died"; echo 3 > "$S/here-12"; run codex
[[ "$(done_)" == rc=0* && "$(calls '^await 12 --no-merge$')" == 1 && "$(calls '^run rerun 9 ')" == 1 ]] && ok "R4e Codex 도 그렇다: 못 돈 검사를 GitHub 에서 다시 돌리고 따라가기 실행을 잇는다" || fail "R4e $(done_) $(cat "$S/calls")"
world; touch "$S/dash-out" "$S/core-out"; echo 1 > "$S/here-900"; run hold claude
[[ "$(done_)" == rc=1*claude*"이 맥에서 실패함: Y"* && ! -f "$S/claude-out" && "$(calls '^await')" == 0 ]] && ok "R4f 검사가 진짜로 실패하면 합치지도 릴리스하지도 않는다" || fail "R4f $(done_)"
world; touch "$S/core-out" "$S/follow-died"; echo 1 > "$S/here-12"; run codex
[[ "$(done_)" == rc=1*codex*"이 맥에서 실패함: Y"* && "$(calls 'run rerun')" == 0 && "$(order)" == "" ]] && ok "R4g Codex 도 그렇다: 다시 돌리지 않고 멈춘다" || fail "R4g $(done_) $(cat "$S/calls")"
world; touch "$S/core-out" "$S/follow-died" "$S/real-only"; echo 3 > "$S/here-12"; run codex
[[ "$(done_)" == rc=1*codex*"Contract (ubuntu-latest)(실패)"* && "$(calls '^await')" == 0 ]] && ok "R4h GitHub 을 기다리다가도 진짜 실패가 있으면 다시 돌리지 않고 멈춘다" || fail "R4h $(done_) · $(cat "$S/calls")"

echo "── ${PASS} passed, ${FAIL} failed"
[[ $FAIL -eq 0 ]]
