#!/usr/bin/env bash
# fan-out.sh — 계획 하나를 여러 판으로 만들었을 때: 계획의 확인으로 거르고, 살아남은 판만 한 화면에 보이고,
# 사람이 하나를 고른 뒤 나머지를 버린 까닭을 결정 기록에 남긴다. 사람에게 묻지 않는다 — 고른 이름은 인자로 받는다.
#
# 판을 나란히 만드는 일(작업 폴더 · 보조 에이전트)과 버린 판의 가지 · 작업 폴더를 지우는 일은 호스트가 한다
# (protocols/work.md Step 5d-2). 판 이름은 work.sh 가 VARIANT 줄로 낸다.
#
# Usage:
#   fan-out.sh board <계획 폴더> <판 폴더들이 있는 폴더> [--out DIR] [--check CMD] [--evidence FILE]
#       판마다(<폴더>/v1 …) 계획의 확인(TESTS.md 의 How to run, 또는 --check)을 그 판 폴더 안에서 돌린다.
#       <out>/board.html(살아남은 판만) · <out>/fan-out.rows(확인 결과)를 쓰고 LIVE · KILL 줄을 낸다.
#       종료 3 = 살아남은 판이 없다(고를 것이 없다).
#   fan-out.sh pick <계획 폴더> <판 이름|none> [--out DIR] [--why 글] [--author 이름] [--dry-run]
#       KEEP · KILL 줄과 결정 기록 글을 내고 <out>/record.txt 에 쓴다. 결정은 decisions-append.sh 로 쌓는다.
#       살아남지 못한 판 · 두 번째 고르기는 거절한다(종료 2). --dry-run 은 아무것도 쓰지 않는다.
#   --out 기본: <계획 폴더>/fan-out · --evidence 기본: evidence.txt(판 폴더 기준, 앞 20줄)
#
# 판정은 lib/fan-out.sh 의 순수 함수가 하고, 여기는 읽기 · 확인 돌리기 · 쓰기만 한다.
# Exit: 0 됨 · 1 쓰지 못함 · 2 잘못된 인자나 거절 · 3 살아남은 판 없음
set -uo pipefail
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
# shellcheck source=lib/fan-out.sh
source "$SCRIPT_DIR/lib/fan-out.sh"
# shellcheck source=lib/yaml.sh
source "$SCRIPT_DIR/lib/yaml.sh"
# shellcheck source=lib/attachment-scope.sh
source "$SCRIPT_DIR/lib/attachment-scope.sh"

# @effect die
# 이유: 까닭을 표준 오류에 쓰고 종료 코드 2 로 끝낸다
die() { echo "✖ fan-out: $1" >&2; exit 2; }

MODE="${1:-}"; PLAN_DIR="${2:-}"; ARG="${3:-}"
[[ "$MODE" == board || "$MODE" == pick ]] || { sed -n '2,17p' "$0" >&2; exit 2; }
[[ -n "$PLAN_DIR" && -n "$ARG" ]] || die "인자가 모자라다 — fan-out.sh $MODE <계획 폴더> <$([[ "$MODE" == board ]] && echo "판 폴더들이 있는 폴더" || echo "판 이름|none")>"
shift 3
OUT=""; CHECK=""; EVID="evidence.txt"; WHY=""; AUTHOR=""; DRY=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --out) OUT="${2:-}"; shift 2 || die "--out 에 값이 없다" ;;
    --check) CHECK="${2:-}"; shift 2 || die "--check 에 값이 없다" ;;
    --evidence) EVID="${2:-}"; shift 2 || die "--evidence 에 값이 없다" ;;
    --why) WHY="${2:-}"; shift 2 || die "--why 에 값이 없다" ;;
    --author) AUTHOR="${2:-}"; shift 2 || die "--author 에 값이 없다" ;;
    --dry-run) DRY=1; shift ;;
    *) die "모르는 인자: $1" ;;
  esac
done
PLAN_DIR="${PLAN_DIR%/}"; PLAN="$PLAN_DIR/PLAN.md"
[[ -f "$PLAN" ]] || die "계획이 없다: $PLAN"
[[ -n "$OUT" ]] || OUT="$PLAN_DIR/fan-out"
TITLE="$(yaml_get "$PLAN" title)"; SLUG="${PLAN_DIR##*/}"
COUNT="$(scv_fanout_count "$(yaml_get "$PLAN" variants)")"
(( COUNT > 0 )) || die "이 계획은 여러 판을 적지 않았다 — PLAN.md 머리에 variants: 2 이상을 적는다"

if [[ "$MODE" == board ]]; then
  [[ -d "$ARG" ]] || die "판 폴더들이 있는 폴더가 없다: $ARG"
  [[ -n "$CHECK" ]] || CHECK="$(attachment_scope_read_test_command "$PLAN_DIR/TESTS.md" 2>/dev/null || true)"
  [[ -n "${CHECK//[[:space:]]/}" ]] || die "확인 명령이 없다 — $PLAN_DIR/TESTS.md 의 '## How to run' 또는 --check"
  ROWS=""
  while IFS=$'\x1f' read -r name _branch hint; do
    dir="${ARG%/}/$name"; ev=""
    if [[ -d "$dir" ]]; then
      out="$( cd "$dir" && "$BASH" -c "$CHECK" 2>&1 < /dev/null )"; rc=$?
      [[ -f "$dir/$EVID" ]] && ev="$(head -n 20 "$dir/$EVID")"
    else
      out="판 폴더가 없다"; rc=127
    fi
    ROWS+="${ROWS:+$'\n'}$(scv_fanout_row "$name" "$hint" "$rc" "$out" "$ev")"
  done <<< "$(scv_fanout_names "$SLUG" "$COUNT" "$(yaml_get_list "$PLAN" variant_hints)")"
  LIVE="$(scv_fanout_filter pass "$ROWS")"
  mkdir -p "$OUT" || exit 1
  printf '%s\n' "$ROWS" > "$OUT/fan-out.rows" || exit 1
  scv_fanout_board "$TITLE" "$LIVE" "$COUNT" > "$OUT/board.html" || exit 1
  echo "BOARD: $OUT/board.html"
  scv_fanout_lines "$(scv_fanout_verdicts "$ROWS" "")"; echo
  [[ -n "$LIVE" ]] || exit 3
  exit 0
fi

[[ -f "$OUT/fan-out.rows" ]] || die "확인 결과가 없다 — 먼저 fan-out.sh board 를 돌린다: $OUT/fan-out.rows"
[[ -e "$OUT/record.txt" ]] && die "이미 골랐다 — 버린 기록이 있다: $OUT/record.txt"
ROWS="$(cat "$OUT/fan-out.rows")"
VERDICTS="$(scv_fanout_verdicts "$ROWS" "$ARG")" \
  || die "고를 수 없는 판: $ARG — LIVE 줄의 이름이나 none 만 고른다"$'\n'"$(scv_fanout_lines "$(scv_fanout_verdicts "$ROWS" "")")"
{ IFS= read -r D_TITLE; IFS= read -r D_VERDICT; IFS= read -r D_WHY; } <<< "$(scv_fanout_decision "$TITLE" "$VERDICTS" "$WHY")"
SCV_ROOT="${PLAN_DIR%/*}"; SCV_ROOT="${SCV_ROOT%/*}"; DEC="$SCV_ROOT/DECISIONS.md"
ARGS=(--title "$D_TITLE" --key "$SLUG-pick" --verdict "$D_VERDICT" --why "$D_WHY" --refs "$PLAN_DIR/PLAN.md · $OUT/board.html")
DISCARDED="$(scv_fanout_discarded "$VERDICTS")"
[[ -n "$DISCARDED" ]] && ARGS+=(--discarded "$DISCARDED")
[[ -n "$AUTHOR" ]] && ARGS+=(--author "$AUTHOR")
if [[ $DRY -eq 1 ]]; then
  ENTRY="$(SCV_DIR="$SCV_ROOT" "$BASH" "$SCRIPT_DIR/decisions-append.sh" "${ARGS[@]}" --dry-run)" || exit 1
else
  BEFORE="$(wc -c 2>/dev/null < "$DEC" | tr -d '[:space:]')"
  SCV_DIR="$SCV_ROOT" "$BASH" "$SCRIPT_DIR/decisions-append.sh" "${ARGS[@]}" > /dev/null \
    || { echo "✖ fan-out: 결정 기록을 쓰지 못했다 — 아무 판도 버리지 않는다" >&2; exit 1; }
  ENTRY="$(tail -c "+$(( ${BEFORE:-0} + 1 ))" "$DEC")"
fi
RECORD="$(scv_fanout_lines "$VERDICTS")"$'\n'"=== decision record ($DEC) ==="$'\n'"$ENTRY"
[[ $DRY -eq 1 ]] || { printf '%s\n' "$RECORD" > "$OUT/record.txt" || exit 1; }
printf '%s\n' "$RECORD"
