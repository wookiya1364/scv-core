#!/usr/bin/env bash
# quick.sh — 본체 가지의 빠른 검사를 이 맥에서 돌린다: 정적 검사와, 이번에 바뀐 부분의 시험(release.env 의 CORE_TESTS)을 맥의 옛 bash 로.
# 한 번에 두 개씩. 전체 시험은 GitHub 이 한 번 한다. 밖에는 아무것도 쓰지 않는다.
#   quick.sh <실행 폴더>     이 커밋이 이미 통과했으면(quick-<커밋>.ok) 지나간다. FORCE=1 이면 다시 돌린다
# 결과: 실행 폴더의 quick.log — 마지막 줄 "QUICK-END fail=<수> <커밋>"
set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/conf.sh" "${1:-}"
cd "$W" || exit 1
C="$(git rev-parse --short=10 HEAD)"; D="$R/logs/quick"; LOG="$R/quick.log"; mkdir -p "$D"
B3=/bin/bash; B5="$(command -v bash)"
say() { printf '[%s KST] %s\n' "$(date '+%m-%d %H:%M:%S')" "$*" >> "$LOG"; }
[[ "${FORCE:-0}" != 1 && -f "$R/quick-$C.ok" ]] && { say "(${C}: 이미 통과 — 건너뜀)"; exit 0; }
[[ -z "$(git status --porcelain --untracked-files=no)" ]] || { say "QUICK-END fail=1 ${C} — 커밋하지 않은 것이 있음"; exit 1; }
say "── 시작 ${C} $(git log -1 --format=%s | cut -c1-70)"
# 옛 bash 로 돌릴 때는 새 bash 가 PATH 에 없어야 한다. jq 가 거기에만 있으면 맨 뒤에 둔다
P5="$PATH"; P3="$(tr ':' '\n' <<<"$PATH" | grep -vx /opt/homebrew/bin | paste -sd: -)"
PATH="$P3" command -v jq >/dev/null 2>&1 || P3="$P3:/opt/homebrew/bin"
# one <이름> <셸> <명령…> → "<끝 코드> <이름> <초> <마지막 줄>"
one() { local name="$1" sh="$2" s=$SECONDS rc p="$P5"; shift 2; [[ "$sh" == /bin/bash ]] && p="$P3"
  PATH="$p" "$sh" "$@" > "$D/$name.log" 2>&1; rc=$?
  echo "$rc $name $((SECONDS - s))초 $(tail -1 "$D/$name.log" | cut -c1-110)"; }
syn='r=0; while IFS= read -r f; do "$0" -n "$f" || r=1; done < <(find core/scripts core/tests core/template tests tools .github scv/gears -type f -name "*.sh"); exit $r'
export -f one; export P5 P3 D syn
jobs="$(mktemp "$D/jobs.XXXXXX")"
{ echo 'one syntax5 '"$B5"' -c "$syn" '"$B5"
  echo 'one syntax32 '"$B3"' -c "$syn" '"$B3"
  echo "one frontmatter $B5 core/scripts/check-frontmatter.sh --project-dir ."
  echo "one readme $B5 tools/check-readme.sh --profile core ."
  echo "BASE_REF=main one privacy $B5 core/scripts/check-privacy.sh"
  echo "one digest $B5 core/scripts/compute-template-digest.sh --check core/TEMPLATE_DIGEST"
  echo "one deadcode $B5 core/scripts/dead-code.sh check"
  echo "one purity $B5 core/scripts/check-purity.sh"
  echo "one catalog32 $B3 core/scripts/pure-catalog.sh check"
  # test-pipe-grep 은 core · tests · tools 의 셸 파일을 모두 훑는다 — 무엇이 바뀌었든 늘 돌린다. CORE_TESTS 에 또 적혀 있어도 한 번만
  for t in $(printf '%s\n' test-pipe-grep $CORE_TESTS | awk '!seen[$0]++'); do
    [[ -f "core/tests/$t.sh" ]] || { echo "one $t.32 $B3 -c 'echo 시험이 없음; exit 1'"; continue; }
    echo "one $t.32 $B3 core/tests/$t.sh"
  done
} > "$jobs"
total="$(wc -l < "$jobs" | tr -d ' ')"; say "1/2 정적 검사와 바뀐 부분의 시험 ${total}번, 한 번에 2개"
sum="$D/summary"; : > "$sum"
tr '\n' '\0' < "$jobs" | xargs -0 -P 2 -n 1 "$B5" -c 'eval "$1"' _ >> "$sum" 2>&1; rm -f "$jobs"
fail="$(grep -vc '^0 ' "$sum")"
[[ "$(wc -l < "$sum" | tr -d ' ')" == "$total" ]] || { fail=$((fail + 1)); say "   끝난 수가 맞지 않음: $(wc -l < "$sum" | tr -d ' ')/${total}"; }
grep -c 'OK' "$D/catalog32.log" >/dev/null || { fail=$((fail + 1)); say "   실패 catalog32 — 끝까지 가지 않음(OK 없음)"; }
grep -v '^0 ' "$sum" | while IFS= read -r l; do say "   실패 ${l}"; done
say "2/2 끝 — 통과 $(grep -c '^0 ' "$sum") · 실패 ${fail}"
[[ "$fail" == 0 ]] && date > "$R/quick-$C.ok"
say "QUICK-END fail=${fail} ${C}"
[[ "$fail" == 0 ]]
