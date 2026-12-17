#!/usr/bin/env bash
# test-release-verify.sh — 릴리스 검증이 여섯 조각으로 나뉘어도 모든 시험이 한 번씩 돌고,
# 조각이 모두 통과해야만 릴리스가 나가는지 본다 (계획 20261112-wookiya1364-release-verify-shards).
# 릴리스는 버튼(수동 실행)으로만 시작하고, 태그도 조각이 통과한 뒤에 만든다 (계획 20261202-wookiya1364-release-direct-to-main).
# 설정 파일의 모양은 글로 읽고, 조각 나누기는 조각 실행기의 순수 함수를 그대로 불러 본다.
#
# Run: bash tests/test-release-verify.sh
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REL="$ROOT/.github/workflows/release.yml"
CI="$ROOT/.github/workflows/core-ci.yml"
RUNNER="$ROOT/core/tests/run-focused.sh"
PASS=0; FAIL=0
ok()   { echo "  ✓ $1"; PASS=$((PASS + 1)); }
fail() { echo "  ✖ FAIL: $1"; FAIL=$((FAIL + 1)); }
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

# 작업 하나의 글 — '  <이름>:' 줄부터 다음 작업 줄 앞까지
job_block() { awk -v j="$2" '
  $0 ~ "^  " j ":[[:space:]]*$" { on = 1; print; next }
  on && /^  [A-Za-z0-9_-]+:[[:space:]]*$/ { exit }
  on { print }' "$1"; }

# 조각 명령에서 '--shard' 앞의 인자만(무엇을 도는가)
shard_args() { grep -E 'run-focused\.sh .*--shard' <<< "$1" | head -1 | sed -E 's/^.*run-focused\.sh[[:space:]]+//; s/[[:space:]]*--shard.*$//'; }

# 릴리스 설정의 문제를 한 줄에 하나씩 낸다(없으면 빈 글). 인자: 릴리스 설정 · PR 검사 설정
rv_problems() {
  local rel="$1" ci="$2" v r list n cmd_n want got
  v="$(job_block "$rel" verify)"; r="$(job_block "$rel" release)"
  [[ -n "$v" ]] || { echo "조각 작업(verify)이 없다"; return 0; }
  list="$(grep -E '^[[:space:]]+shard:[[:space:]]*\[' <<< "$v" | head -1 | sed -E 's/^[^[]*\[//; s/\].*$//; s/[[:space:]]//g')"
  n="$(tr ',' '\n' <<< "$list" | grep -c .)"
  [[ "$list" == "$(seq -s, 1 "$n" | sed 's/,$//')" ]] || echo "조각 목록이 1부터 차례가 아니다: [$list]"
  cmd_n="$(grep -E 'run-focused\.sh .*--shard' <<< "$v" | head -1 | sed -E 's/^.*--shard[[:space:]]+[^/]*\/([0-9]+).*$/\1/')"
  [[ "$cmd_n" == "$n" ]] || echo "조각 수가 어긋난다: 목록 ${n}개 · 명령 /${cmd_n:-없음}"
  want="$(shard_args "$(job_block "$ci" shards-ubuntu)")"; got="$(shard_args "$v")"
  [[ -n "$got" && "$got" == "$want" ]] || echo "조각이 도는 것이 PR 검사와 다르다: [$got] ≠ [$want]"
  grep -Eq '^[[:space:]]+needs:[[:space:]]*\[[[:space:]]*plan,[[:space:]]*verify[[:space:]]*\][[:space:]]*$' <<< "$r" || echo "릴리스 작업이 조각을 기다리지 않는다(needs: [plan, verify] 없음)"
  grep -Eq "^[[:space:]]+if:.*github\.event_name == 'workflow_dispatch'" <<< "$r" || echo "릴리스 작업이 버튼을 눌렀을 때만 돌지 않는다"
  grep -Eq '^  (push|schedule):' "$rel" && echo "버튼 말고도 릴리스가 시작된다(push · schedule)"
  grep -q 'git tag' <<< "$v" && echo "조각이 통과하기 전에 태그를 만든다"
  grep -Eq 'for[[:space:]]+[A-Za-z_]+[[:space:]]+in[[:space:]]+core/tests/test-\*\.sh|bash tests/run\.sh' "$rel" && echo "시험을 하나씩 도는 반복이 다시 생겼다"
  grep -q 'pnpm/action-setup' <<< "$v" && grep -q 'actions/setup-node' <<< "$v" || echo "조각에 기획서 도구(pnpm · node)가 없다 — 기획서 시험이 건너뛴다"
  grep -Eq '^[[:space:]]+cache:' <<< "$v" && echo "조각의 node 준비에 cache 가 있다 — 설치가 없는 조각이 끝에서 실패한다"
  return 0
}

echo "T4. 릴리스 설정 — 여섯 조각, 릴리스는 조각을 기다린다"
p="$(rv_problems "$REL" "$CI")"
[[ -z "$p" ]] && ok "릴리스 설정에 문제 없음" || fail "릴리스 설정: $(tr '\n' ';' <<< "$p")"
n_rel="$(job_block "$REL" verify | grep -E 'run-focused\.sh .*--shard' | head -1 | sed -E 's/^.*--shard[[:space:]]+[^/]*\/([0-9]+).*$/\1/')"
# 여덟 조각(사용자 결정 2026-11-12): 여섯일 때는 조각 평균이 약 227초라 러너가 조금만 느려도 4분을 넘었다(네 번 재서 네 번).
[[ "$n_rel" == 8 ]] && ok "조각은 여덟" || fail "조각 수: ${n_rel:-없음}"

# 맥 조각(PR 검사) — 조각 수는 이름 · 조각 목록 · 명령 세 곳에 적힌다. 하나만 고치면 어떤 조각은 돌지 않거나 두 번 돈다.
# @effect mac_problems
# 이유: PR 검사 설정 파일을 읽어 맥 조각 작업의 어긋남을 한 줄에 하나씩 낸다(없으면 빈 글)
mac_problems() {
  local m list n cmd_n name_n
  m="$(job_block "$1" shards-macos)"
  [[ -n "$m" ]] || { echo "맥 조각 작업(shards-macos)이 없다"; return 0; }
  list="$(grep -E '^[[:space:]]+shard:[[:space:]]*\[' <<< "$m" | head -1 | sed -E 's/^[^[]*\[//; s/\].*$//; s/[[:space:]]//g')"
  n="$(tr ',' '\n' <<< "$list" | grep -c .)"
  [[ "$list" == "$(seq -s, 1 "$n" | sed 's/,$//')" ]] || echo "조각 목록이 1부터 차례가 아니다: [$list]"
  cmd_n="$(grep -E 'run-focused\.sh .*--shard' <<< "$m" | head -1 | sed -E 's/^.*--shard[[:space:]]+[^/]*\/([0-9]+).*$/\1/')"
  name_n="$(grep -E '^[[:space:]]+name:[[:space:]]*Shard \(macos' <<< "$m" | head -1 | sed -E 's/^.*\/([0-9]+)\).*$/\1/')"
  [[ "$cmd_n" == "$n" && "$name_n" == "$n" ]] || echo "조각 수가 어긋난다: 목록 ${n}개 · 명령 /${cmd_n:-없음} · 이름 /${name_n:-없음}"
  grep -Eq 'run-focused\.sh .*--timings core/tests/timings-macos\.tsv' <<< "$m" || echo "맥 시간표로 나누지 않는다"
  return 0
}

echo "T4c. PR 검사의 맥 조각 — 일곱 조각, 한도 15분"
p="$(mac_problems "$CI")"
[[ -z "$p" ]] && ok "맥 조각 설정에 문제 없음" || fail "맥 조각 설정: $(tr '\n' ';' <<< "$p")"
n_mac="$(job_block "$CI" shards-macos | grep -E 'run-focused\.sh .*--shard' | head -1 | sed -E 's/^.*--shard[[:space:]]+[^/]*\/([0-9]+).*$/\1/')"
t_mac="$(job_block "$CI" shards-macos | sed -n -E 's/^[[:space:]]+timeout-minutes:[[:space:]]*([0-9]+).*$/\1/p' | head -1)"
# 일곱 조각 · 15분(사용자 결정 2026-11-12): 다섯 조각일 때 가장 긴 조각이 455 ~ 577초로 10분 한도에 붙어 있었다.
[[ "$n_mac" == 7 && "$t_mac" == 15 ]] && ok "맥 조각은 일곱 · 한도 15분" || fail "맥 조각 수 ${n_mac:-없음} · 한도 ${t_mac:-없음}분"
# @effect mac_mut
# 이유: 설정을 바꾼 사본을 임시 폴더에 쓰고 확인 결과를 찍는다
mac_mut() {  # <이름> <sed 식> — 바꿔 본 설정에서 "조각 수가 어긋난다"가 나와야 한다
  sed -E "$2" "$CI" > "$TMP/mac.yml"
  if cmp -s "$CI" "$TMP/mac.yml"; then fail "$1 — 바꿔 본 것이 원본과 같다(시험이 낡았다)"; return; fi
  if grep -q "조각 수가 어긋난다" <<<"$(mac_problems "$TMP/mac.yml")"; then ok "$1 → 잡음"; else fail "$1 → 못 잡음: [$(mac_problems "$TMP/mac.yml" | tr '\n' ';')]"; fi
}
mac_mut "맥 조각 목록을 다섯으로"   's/shard: \[1, 2, 3, 4, 5, 6, 7\]/shard: [1, 2, 3, 4, 5]/'
mac_mut "맥 명령의 조각 수를 5로"   's#(matrix\.shard \}\})/7 --timings#\1/5 --timings#'
mac_mut "맥 이름의 조각 수를 5로"   's#(Shard \(macos \$\{\{ matrix\.shard \}\})/7#\1/5#'

echo "T4b. 틀어진 설정은 잡는다"
mut() {  # <이름> <sed 식> <나와야 할 글>
  sed -E "$2" "$REL" > "$TMP/$1.yml"
  if cmp -s "$REL" "$TMP/$1.yml"; then fail "$1 — 바꿔 본 것이 원본과 같다(시험이 낡았다)"; return; fi
  if grep -q "$3" <<<"$(rv_problems "$TMP/$1.yml" "$CI")"; then ok "$1 → 잡음"; else fail "$1 → 못 잡음: [$(rv_problems "$TMP/$1.yml" "$CI" | tr '\n' ';')]"; fi
}
mut "조각 목록을 다섯으로"     's/shard: \[1, 2, 3, 4, 5, 6, 7, 8\]/shard: [1, 2, 3, 4, 5]/'  "조각 수가 어긋난다"
mut "기다림을 지움"            '/^    needs: \[plan, verify\]$/d'                     "조각을 기다리지 않는다"
mut "PR 에서도 릴리스가 돎"    "/^    if: github.event_name == 'workflow_dispatch' && needs\.plan\.outputs\.tag != ''\$/d" "버튼을 눌렀을 때만"
mut "합치면 릴리스가 시작됨"   's/^  workflow_dispatch:$/  push:/'                     "버튼 말고도 릴리스가 시작된다"
mut "도는 폴더를 줄임"         's/--dir tests --dir core\/tests --also/--dir core\/tests --also/' "PR 검사와 다르다"
mut "기획서 도구를 뺌"         '/pnpm\/action-setup@v4/d'                              "기획서 도구"
{ cat "$REL"; printf '          for test_file in core/tests/test-*.sh; do bash "$test_file"; done\n'; } > "$TMP/loop.yml"
grep -q "반복이 다시 생겼다" <<<"$(rv_problems "$TMP/loop.yml" "$CI")" && ok "하나씩 도는 반복을 다시 넣음 → 잡음" || fail "반복을 못 잡음"

echo "T4c · T3. 여섯 조각이 모든 시험을 한 번씩 돈다 — 시간표에 빠진 시험이 없고 조각이 고르다"
# shellcheck source=../core/tests/run-focused.sh
source "$RUNNER"
set +e   # 실행기가 켠 옵션과 무관하게 아래 판정을 끝까지 돈다
ALL="$(cd "$ROOT" && rf_list_tests D:tests D:core/tests F:core/tests/run-dry.sh | rf_classify)"
n_all="$(grep -c . <<< "$ALL")"
keys_of() { cut -f2 <<< "$1" | while IFS= read -r q; do [[ -n "$q" ]] && rf_key "$q"; done; }
check_table() {  # <이름> <시간표 파일> <조각 수>
  local name="$1" file="$2" n="$3" t i part union="" missing sums max min avg longest total
  t="$(cat "$file")"
  missing="$(keys_of "$ALL" | while IFS= read -r k; do awk -F'\t' -v k="$k" '$1 == k { f = 1 } END { exit !f }' <<< "$t" || printf '%s ' "$k"; done)"
  [[ -z "$missing" ]] && ok "$name 시간표: 모으는 시험 ${n_all}개가 모두 있다" || fail "$name 시간표에 없는 시험: $missing"
  sums=""
  for i in $(seq 1 "$n"); do
    part="$(rf_partition "$t" "$i" "$n" <<< "$ALL")"
    union+="$part"$'\n'
    sums+="$(keys_of "$part" | while IFS= read -r k; do awk -F'\t' -v k="$k" '$1 == k { print $2; f = 1 } END { if (!f) print 5 }' <<< "$t"; done | awk '{ s += $1 } END { print s + 0 }') "
  done
  [[ "$(grep . <<< "$union" | LC_ALL=C sort)" == "$(LC_ALL=C sort <<< "$ALL")" ]] \
    && ok "$name: ${n}조각의 합집합 = 전체 ${n_all}개 — 빠짐 0 · 겹침 0" || fail "$name: 조각의 합집합이 전체와 다르다"
  total="$(grep -v '^#' <<< "$t" | awk -F'\t' '{ s += $2 } END { print s + 0 }')"
  longest="$(grep -v '^#' <<< "$t" | awk -F'\t' '$2 > m { m = $2 } END { print m + 0 }')"
  max="$(tr ' ' '\n' <<< "$sums" | awk '$1 > m { m = $1 } END { print m + 0 }')"; avg=$(( total / n ))
  (( max <= avg + longest )) && ok "$name: 조각 합 [${sums% }]초 — 가장 무거운 ${max}초 ≤ 평균 ${avg} + 가장 긴 시험 ${longest}" \
    || fail "$name: 조각이 쏠렸다 [${sums% }] (평균 $avg · 가장 긴 시험 $longest)"
  # 시험 하나가 조각 평균보다 길면 그 시험이 든 조각은 반드시 평균을 넘는다 — 고르게 맞출 수 없으니 그 시험을 나눠야 한다.
  # (어림값으로 절반 · 3분의 2 를 차례로 잡았으나 실제 값에 맞지 않았다. 따져야 할 것은 "조각 하나보다 긴가"다.)
  (( longest <= avg )) && ok "$name: 가장 긴 시험 ${longest}초 ≤ 조각 평균 ${avg}초" \
    || fail "$name: 가장 긴 시험 ${longest}초가 조각 평균 ${avg}초보다 길다 — 그 시험을 나눠라"
  min="$(tr ' ' '\n' <<< "$sums" | grep . | awk 'NR == 1 || $1 < m { m = $1 } END { print m + 0 }')"
  (( max - min <= 5 )) && ok "$name: 가장 무거운 조각 − 가장 가벼운 조각 = $(( max - min ))초 (5초 안)" \
    || fail "$name: 조각의 차이 $(( max - min ))초 — 시간표를 다시 적어라"
}
check_table "리눅스(PR 검사 6조각)" "$ROOT/core/tests/timings.tsv" 6
check_table "리눅스(릴리스 8조각)" "$ROOT/core/tests/timings.tsv" "$n_rel"
check_table "맥(PR 검사 ${n_mac}조각)" "$ROOT/core/tests/timings-macos.tsv" "$n_mac"
# 시간표에서 한 줄을 지우면 그 이름을 댄다
grep -v '^core/tests/test-run-focused\.sh' "$ROOT/core/tests/timings.tsv" > "$TMP/short.tsv"
t="$(cat "$TMP/short.tsv")"
miss="$(keys_of "$ALL" | while IFS= read -r k; do awk -F'\t' -v k="$k" '$1 == k { f = 1 } END { exit !f }' <<< "$t" || printf '%s ' "$k"; done)"
[[ "$miss" == "core/tests/test-run-focused.sh " ]] && ok "시간표에서 한 줄을 지우면 그 이름을 댄다" || fail "지운 줄을 못 댐: [$miss]"

echo "test-release-verify: PASS=$PASS FAIL=$FAIL"
[[ "$FAIL" -eq 0 ]]
