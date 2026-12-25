#!/usr/bin/env bash
# test-lead-wrapped.sh — 감싸 쓴 명령도 실제로 도는 명령으로 읽고, 한 부름을 두 번 검사해도 허가는 하나만 쓴다.
# 계획 20261225-wookiya1364-plugin-order 의 T1 · T3 · T4. 창 모드가 순서대로 돌리는 것(T5 ~ T12)은 대시보드의 시험이 본다.
# 명령은 글로만 넘긴다 — 이 시험은 그 명령을 하나도 실행하지 않는다.
#
# Run: bash core/tests/test-lead-wrapped.sh
set -uo pipefail
CORE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LEAD="$CORE/scripts/lead.sh"
GUARD="$CORE/template/hooks/guard.sh"
FIX="$CORE/tests/fixtures/model-prompting"
command -v jq >/dev/null 2>&1 || { echo "jq 없음 — 이 검사는 jq 가 필요하다" >&2; exit 1; }
# 임시 폴더의 판정을 보는 시험이라 시스템 임시 폴더 안이어야 한다 — TMPDIR 이 다른 곳이면 /tmp 를 쓴다
case "${TMPDIR:-/tmp}/" in /tmp/*|/private/tmp/*|/var/folders/*|/private/var/folders/*) ;; *) TMPDIR=/tmp ;; esac
WORK="$(mktemp -d "${TMPDIR:-/tmp}/scv-wrap.XXXXXX")"; trap 'rm -rf "$WORK"' EXIT
WORK="$(cd "$WORK" && pwd -P)"
pass=0; failc=0
ok()  { echo "ok $1"; pass=$((pass + 1)); }
bad() { echo "✖ $1" >&2; failc=$((failc + 1)); }
eq()  { if [[ "$2" == "$3" ]]; then ok "$1"; else bad "$1 — 기대 [$2] 실제 [$3]"; fi; }

T=$'\t'; NL=$'\n'; P=20261215-demo-lead
unset CLAUDE_CODE_SESSION_ID SCV_LEAD SCV_LEAD_BUNDLE SCV_ASK_MODE 2>/dev/null || true
export SCV_CORE_ROOT="$CORE" GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null SCV_TODAY=2026-12-25
{ cat "$FIX/profile.env"; printf 'SCV_CHOICE_TOOL=PickTool\nSCV_LEAD_AGENT_TOOL=Agent\n'; } > "$WORK/on.env"
export SCV_HOST_PROFILE="$WORK/on.env"
# shellcheck disable=SC1091
source "$CORE/scripts/lib/lead.sh"

new_repo() {  # <이름> → 저널과 계획 하나가 있는 저장소, 도는 에이전트 A
  local d="$WORK/$1"; mkdir -p "$d/scv/journal" "$d/scv/promote/$P" "$d/src" "$d/notes"
  (cd "$d" && git init -q . 2>/dev/null)
  printf 'a\n' > "$d/src/a.txt"; printf '# 데모\n' > "$d/scv/promote/$P/PLAN.md"
  (cd "$d" && bash "$LEAD" row launch --session "${2:-s1}" --agent A --plan "$P" --steps 1-3 --scope "계획의 1-3단계" >/dev/null 2>&1)
  printf '%s' "$d"
}
rowline() { scv_lead_ledger_row "$1" 5 s1 A "$P" 1-3 "$2" "" "$3"; }
allow() { printf '%s\n' "$(rowline permit "$2" "됨")" >> "$1/scv/journal/.lead-ledger"; }
uses() { grep -c "^use${T}.*${T}$2${T}" "$1/scv/journal/.lead-ledger" 2>/dev/null || true; }
gate() {  # <저장소> <명령> [부름 번호] [세션] → 막는 까닭(지나가면 빈 글)
  (cd "$1" && bash "$LEAD" gate-cmd --session "${4:-s1}" --agent A --cwd "$1" --call "${3:-}" --command "$2" 2>/dev/null)
}
hook() {  # <저장소> <명령> <부름 번호> → 셸 판정 훅의 출력
  (cd "$1" && jq -cn --arg c "$1" --arg m "$2" --arg u "$3" \
     '{cwd:$c,session_id:"s1",agent_id:"A",tool_name:"Bash",tool_use_id:$u,tool_input:{command:$m}}' \
     | SCV_GUARD_STATE="$WORK/gstate" SCV_GUARD_RULE_B=off SCV_GUARD_SCRIPTS="$CORE/scripts" SCV_GUARD_MODE=gate-bash bash "$GUARD" 2>/dev/null)
}
denied() { grep -q '"permissionDecision":"deny"' <<<"$1"; }
k() { scv_lead_irreversible_kind "$1" 2>/dev/null; }

echo "test-lead-wrapped: $CORE"

# ---------- T1. 감싸 쓴 명령을 알아본다 ----------
while IFS='|' read -r want cmd; do
  [[ -n "$cmd" ]] || continue
  eq "T1 $cmd" "$want" "$(k "$cmd")"
done <<'EOF'
push|git push origin main
push|timeout 60 git push origin main
push|rtk git push origin main
push|bash -c "git push origin main"
pr|sh -c "gh pr merge 3 --merge"
release|rtk gh release create v9
delete|rtk rm -rf src
delete|bash -c "rm -rf src"
push|zzwrap git push origin main
push|zzwrap --quiet -- /usr/bin/git -C /x push origin main
push|zsh -lc "cd /x && rtk git push"
push|(cd /x && git push)
push|out=$(git push origin main 2>&1)
push|echo "결과: $(git push origin main)"
push|if git push origin main; then echo ok; fi
push|eval "git push origin main"
push|bash <<< 'git push origin main'
push|case x in a) git push origin main ;; esac
push|> out.txt git push origin main
push|printf $'it\'s' && rtk git push origin main
delete|find src -name '*.bak' -exec rm -f {} +
delete|echo src | xargs rm -rf
delete|for f in src/a src/b; do rm -f "$f"; done
delete|rtk git reset --hard HEAD~1
EOF
eq "T1 셸에 먹인 여기 문서" push "$(k "bash <<'END'${NL}rtk git push origin main${NL}END")"
eq "T1 작은따옴표가 든 여기 문서 뒤의 푸시" push "$(k "cat > a.md <<'END'${NL}it's done${NL}END${NL}git push origin main")"
eq "T1 작은따옴표가 든 주석 뒤의 푸시" push "$(k "# don't stop${NL}git push origin main")"
eq "T1 다음 줄로 이어 쓴 푸시" push "$(k "git \\${NL}  -C /x \\${NL}  push origin main")"
eq "T1 아주 긴 여기 문서 뒤의 푸시" push "$(k "cat > a.md <<'END'${NL}$(for ((i = 0; i < 600; i++)); do printf "it's line %s of a long \"text\" with a \$dollar and more words\n" "$i"; done)${NL}END${NL}rtk git push origin main")"

# 글일 뿐인 것은 막지 않는다
while IFS= read -r cmd; do
  [[ -n "$cmd" ]] || continue
  eq "T1 글일 뿐이다 — $cmd" "" "$(k "$cmd")"
done <<'EOF'
echo "git push"
echo git push origin main
printf '%s\n' "rm -rf src"
grep -rn "git push" docs
rtk grep -rn "git push" docs
git commit -m "git push 고침"
rtk git commit -m "rm -rf src 를 막음"
git log --grep "git push"
git stash push -m wip
which git gh rm
command -v rm
docker rm -f web
npm rm left-pad
rtk git status
timeout 60 bash tests/run.sh
EOF
eq "T1 여기 문서의 몸통은 명령이 아니다" "" "$(k "git commit -q -F - <<'END'${NL}it's about rtk git push origin main${NL}END")"
eq "T1 임시 폴더만 지우면 감싸도 세지 않는다" "" "$(k 'rtk rm -rf /tmp/w/a')"

# ---------- T1. 벗긴 글 ----------
eq "T1 볼 프로그램이 없으면 받은 글 그대로" 'ls "a b"; bash tests/run.sh # 끝' "$(scv_lead_unwrap 'ls "a b"; bash tests/run.sh # 끝')"
eq "T1 폴더 옮김과 && 는 남는다" "cd /tmp/w && rm -rf a" "$(scv_lead_unwrap 'cd /tmp/w && zzwrap rm -rf a')"
eq "T1 지울 곳을 글로 받지 않는 지우기는 모르는 곳으로" "echo a${NL}rm -rf ?" "$(scv_lead_unwrap 'echo a | xargs rm -rf')"

# ---------- T3. 지울 곳은 감싸도 지금처럼 본다 ----------
MY=aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee
R="$(new_repo t3 "$MY")"; S="$WORK/area/$MY/scratch"; mkdir -p "$S/mine/sub"
go() { local o; o="$(gate "$R" "$2" "" "$MY")"; [[ -z "$o" ]] && ok "T3 지나감 — $1" || bad "T3 지나감 — $1: 막힘"; }
no() { local o; o="$(gate "$R" "$2" "" "$MY")"; [[ "$o" == *"멈추고 보고하라"* ]] && ok "T3 막힘 — $1" || bad "T3 막힘 — $1: 지나감"; }
go "감싼 자기 임시 폴더" "rtk rm -rf $S/mine"
go "셸에 글로 넘긴 자기 임시 폴더" "bash -c \"rm -rf $S/mine\""
go "옮긴 뒤 감싸 지우기" "cd $S/mine && rtk rm -rf sub"
go "같은 명령에서 정한 변수" "S=$S; rtk rm -rf \"\$S/mine\""
no "프로젝트의 파일" "rtk rm -rf src"
no "넘겨받는 이름" "echo src | xargs rm -rf"
no "셸에 글로 넘긴 변수" "bash -c 'rm -rf \"\$X/mine\"'"
no "임시 폴더와 섞인 프로젝트 파일" "rtk rm -rf $S/mine src/a.txt"
no "임시 폴더 뒤에 감싼 푸시" "rm -rf $S/mine && rtk git push origin main"
R="$(new_repo t3grant)"
printf '%s\n' "$(rowline grant notes/c.txt "지워")" >> "$R/scv/journal/.lead-ledger"
[[ "$(gate "$R" 'rtk rm notes/a.txt')" == *"멈추고 보고하라"* ]] && ok "T3 허가에 없는 파일은 감싸도 막힌다" || bad "T3 허가에 없는 파일이 지나감"
eq "T3 허가받은 파일은 감싸도 지나간다" "" "$(gate "$R" 'rtk rm notes/c.txt')"
eq "T3 허가를 썼다는 줄 1개" 1 "$(uses "$R" grant)"
[[ "$(gate "$R" 'timeout 9 bash /x/scripts/lead.sh route p --kind delete --files notes/a.txt')" == *"지휘 세션만 실행한다"* ]] \
  && ok "T3 넘기는 명령은 감싸도 알아본다" || bad "T3 감싼 넘기는 명령이 지나감"

# ---------- T4. 한 부름은 허가 하나 ----------
R="$(new_repo t4)"; allow "$R" push
eq "T4 첫 검사 — 지나간다" "" "$(gate "$R" 'git push origin main' c1)"
eq "T4 같은 부름의 둘째 검사 — 지나간다" "" "$(gate "$R" 'rtk git push origin main' c1)"
[[ "$(gate "$R" 'git push origin main' c2)" == *"멈추고 보고하라"* ]] && ok "T4 다른 부름은 막힌다" || bad "T4 다른 부름이 지나감"
[[ "$(gate "$R" 'gh pr create --fill' c1)" == *"멈추고 보고하라"* ]] && ok "T4 같은 부름이라도 다른 일은 막힌다" || bad "T4 다른 일이 지나감"
eq "T4 썼다는 줄 1개" 1 "$(uses "$R" push)"
R="$(new_repo t4none)"; allow "$R" push
eq "T4 부름 번호가 없으면 — 첫 검사는 지나간다" "" "$(gate "$R" 'git push origin main')"
[[ -n "$(gate "$R" 'git push origin main')" ]] && ok "T4 부름 번호가 없으면 — 둘째는 지금처럼 막힌다" || bad "T4 부름 번호 없이 둘째가 지나감"
R="$(new_repo t4grant)"; printf '%s\n' "$(rowline grant notes/c.txt "지워")" >> "$R/scv/journal/.lead-ledger"
eq "T4 지울 허가도 같은 부름은 두 번 지나간다" "" "$(gate "$R" 'rm notes/c.txt' c1)$(gate "$R" 'rtk rm notes/c.txt' c1)"
eq "T4 지울 허가를 썼다는 줄 1개" 1 "$(uses "$R" grant)"
[[ -n "$(gate "$R" 'rm notes/c.txt' c2)" ]] && ok "T4 지울 허가도 다른 부름은 막힌다" || bad "T4 지울 허가로 다른 부름이 지나감"
R="$(new_repo t4hook)"; allow "$R" push
O="$(hook "$R" 'git push origin main' u1)$(hook "$R" 'rtk git push origin main' u1)"
denied "$O" && bad "T4 셸 판정 훅 — 같은 부름이 거절됨 [$O]" || ok "T4 셸 판정 훅 — 같은 부름은 두 번 지나간다"
denied "$(hook "$R" 'rtk git push origin main' u2)" && ok "T4 셸 판정 훅 — 다른 부름은 막힌다" || bad "T4 셸 판정 훅 — 다른 부름이 지나감"

echo
echo "PASS $pass · FAIL $failc"
[[ "$failc" -eq 0 ]]
