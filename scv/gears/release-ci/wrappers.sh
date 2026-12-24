#!/usr/bin/env bash
# wrappers.sh — 이 본체를 두 래퍼의 사본에 실어, 래퍼의 관련 시험을 릴리스 전에 이 맥에서 미리 돌린다. 두 래퍼를 나란히, 밖에는 아무것도
# 쓰지 않는다. 사본은 실행 폴더에 미리 둔다: pre-codex(Codex 래퍼의 main) · pre-claude(Claude 래퍼의 릴리스 가지)
#   git clone <Codex 래퍼 폴더> <실행 폴더>/pre-codex      git clone <Claude 래퍼 작업 폴더> <실행 폴더>/pre-claude
#   wrappers.sh <실행 폴더>
# 결과: 실행 폴더의 wrappers.log — 마지막 줄 "WRAPPERS-END rc=<0|1> <본체 커밋>"
set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/conf.sh" "${1:-}"
NOTES="$W/docs/releases/$VER.md"; X="$R/pre-codex"; V="$X/plugins/scv/vendor/scv-core"; C="$R/pre-claude"
L="$R/logs/wrappers"; OUT="$R/wrappers.log"; mkdir -p "$L"
say() { printf '[%s KST] %s\n' "$(date '+%m-%d %H:%M:%S')" "$*" >> "$OUT"; }
for d in "$X" "$C"; do [[ -d "$d" ]] || conf_stop "래퍼의 사본이 없음: $d — 만드는 법은 이 파일의 머리글에 있다"; done
step() { local name="$1" dir="$2" code=0 s=$SECONDS; shift 2
  (cd "$dir" && "$@") > "$L/$name.log" 2>&1 || code=$?
  say "$([[ $code -eq 0 ]] && echo 통과 || echo "실패(${code})") $name ($((SECONDS - s))초) $(tail -1 "$L/$name.log" | cut -c1-110)"
  [[ $code -eq 0 ]] || echo "$name" >> "$L/failed"; }
codex_() { local t
  step codex-vendor "$X" bash tools/vendor-core.sh --source "$W"
  step codex-prepare "$X" bash tools/prepare-release.sh "$VER" --core-notes-file "$NOTES"
  for t in test-shared-core-adapter test-apply-model-policy test-update test-release-scripts test-guard-registration test-ci-shards test-release-flow; do
    [[ -f "$X/plugins/scv/tests/$t.sh" ]] && step "codex-$t" "$X" bash "plugins/scv/tests/$t.sh"
  done
  step codex-hooks-verify "$X" bash "$KIT/verify-installed.sh" "$V/core"
  step codex-prompting "$X" bash plugins/scv/prompting/check.sh
  step codex-readme "$X" bash "$V/tools/check-readme.sh" --profile codex .
  # Codex 의 검사는 실은 사본에서 본체 시험도 돌린다: 이번에 바뀐 부분의 것만 미리
  for t in $COPY_TESTS; do step "codex-core-$t" "$V" bash "core/tests/$t.sh"; done
}
claude_() { local t
  step claude-sync "$C" bash scripts/sync-core.sh --source "$W"
  step claude-prepare "$C" bash .github/scripts/prepare-wrapper-release.sh "$VER" --core-notes-file "$NOTES"
  step claude-contract "$C" bash tests/test-core-contract.sh
  step claude-readme "$C" bash vendor/scv-core/tools/check-readme.sh --profile claude .
  for t in test-ci-fast-lanes test-release-flow test-prompting-guides; do
    [[ -f "$C/.github/scripts/$t.sh" ]] && step "claude-$t" "$C" bash ".github/scripts/$t.sh"
  done
  for t in test-relay test-dashboard-move test-update test-guard; do
    [[ -f "$C/tests/$t.sh" ]] && step "claude-$t" "$C" bash "tests/$t.sh"
  done
  step claude-hooks-verify "$C" bash "$KIT/verify-installed.sh" "$C/vendor/scv-core/core"
}
: > "$L/failed"
say "── 시작 본체 $(git -C "$W" log -1 --format='%h %s' | cut -c1-70) → Codex $(git -C "$X" log -1 --format=%h) · Claude $(git -C "$C" log -1 --format=%h)"
codex_ & claude_ & wait
n="$(wc -l < "$L/failed" | tr -d ' ')"
say "WRAPPERS-END rc=$([[ $n -eq 0 ]] && echo 0 || echo 1) $(git -C "$W" rev-parse --short=10 HEAD) 실패 ${n}개 $(tr '\n' ' ' < "$L/failed")"
[[ $n -eq 0 ]]
