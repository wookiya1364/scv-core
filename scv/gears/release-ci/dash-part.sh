#!/usr/bin/env bash
# dash-part.sh — 창(scv-dashboard)의 바뀐 부분 시험(release.env 의 DASH_TESTS)을, 창 작업 폴더의 지금 커밋을 복사해 돌린다.
# 전체 시험은 이 맥에서 시간 한도에 걸린다 — 릴리스 단추가 Linux 에서 돌린다.
#   dash-part.sh <실행 폴더>
# 결과: 실행 폴더의 dash-part.log — "DASH-AT <커밋>" … "DASH-END rc=<0|1>"
set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/conf.sh" "${1:-}"
export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8     # 창의 시험은 지금까지 이 말 설정으로 돌려 왔다
[[ -n "$DASH" ]] || { echo "이번에는 창을 내지 않음 (release.env 의 DASH 가 비어 있음)"; exit 0; }
M="$MW/marketplace/mods/scv-dashboard"; L="$R/dash-part.log"; mkdir -p "$R/logs"
[[ -z "$(git -C "$MW" status --porcelain --untracked-files=no)" ]] || { echo "창 작업 폴더에 커밋하지 않은 것이 있음"; exit 1; }
echo "DASH-AT $(git -C "$MW" rev-parse --short=10 HEAD)" > "$L.new"; bad=0
for t in $DASH_TESTS; do
  d="$(mktemp -d "$R/logs/mod.XXXXXX")"; cp -R "$M/." "$d/"
  find "$d/hooks" -name '*.test.ts*' ! -name "$t" -delete
  claude plugin test "$d" >> "$L.new" 2>&1 || bad=1
done
echo "DASH-END rc=$bad" >> "$L.new"; mv "$L.new" "$L"; grep -E '^ *[0-9]+ (pass|fail)|^DASH' "$L"; exit $bad
