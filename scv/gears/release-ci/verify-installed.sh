#!/usr/bin/env bash
# verify-installed.sh <core folder of a copy> — runs that copy's own hooks in a scratch repository and looks at three things:
#   1. an agent that edited a file and COMMITTED it, with no plan record, is held at its end
#   2. once the record is written and another agent confirmed it, the same agent may end
#   3. with SCV_RECORD_CHECK=off the same scene is not held
# and the same as 1 for an edit committed in another git worktree (4), and two checks of 0.134.0:
#   5. a loose agent's edit is not attached to a plan that only shares words (and one waiting for a person's confirmation);
#      a plan that names the edited file and has work left still gets it
#   6. the shell gate does not read the text of a commit (here-document) as a delete — a real delete beside it is still held
# Prints one line per check (scene 2 also looks at 0.136.0: the end of the step is asked for once); 7-11 are 0.135.0's: a file only read by a command and changed by another is not held against the agent (7), one it changed
# by a command is (8), another repository's file in a record is not "left over" (9), the step check is on for the dashboard
# under its old and new marketplace name and off for others (10), a dashboard that dropped out is told once (11).
# exit 0 = all fit.
set -uo pipefail
export LANG=ko_KR.UTF-8 LC_ALL=ko_KR.UTF-8 PATH="/opt/homebrew/bin:$PATH"
unset CLAUDE_CODE_SESSION_ID CLAUDECODE CLAUDE_CODE_ENTRYPOINT SCV_CORE_ROOT SCV_RECORD_CHECK SCV_JOURNAL_DIR PROMOTE_DIR SCV_SETTINGS_FILE
core="${1:?core folder}"; bad=0
[[ -f "$core/scripts/record.sh" && -f "$core/template/hooks/on-agent-end.sh" ]] || { echo "✖ record.sh 나 끝 훅이 없음: $core"; exit 1; }
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
base="$(mktemp -d "${TMPDIR:-/tmp}/scv-verify.XXXXXX")"; base="$(cd "$base" && pwd -P)"
ok() { echo "✓ $1"; }
no() { echo "✖ $1"; bad=1; }

scene() { # scene <name> [off] → a fresh repository in $R0 with one plan and one launched agent; its start picture is taken
  R0="$base/$1/main"; W0="$base/$1/wt"; T0="$base/$1/agent-A1.jsonl"
  mkdir -p "$R0/scv/promote/p-real" "$R0/scv/journal" "$R0/src"
  printf 'x\n' > "$R0/src/a.js"; printf 'scv/journal/\n' > "$R0/.gitignore"
  [[ "${2:-}" != off ]] || printf '{\n  "SCV_RECORD_CHECK": "off"\n}\n' > "$R0/scv/scv_settings.json"
  printf -- '---\ntitle: 시험\nstatus: in_progress\n---\n# 시험\n\n## Suggested path\n\n1. 하나\n2. 둘\n\n## 변경 이력\n\n## Links\n' > "$R0/scv/promote/p-real/PLAN.md"
  ( cd "$R0" && git init -q . && git add -A && git commit -q -m init && git worktree add -q "$W0" -b side ) >/dev/null 2>&1
  printf 'launch\t100\ts1\tA1\tp-real\t2\t시험\t-\tauto\n' > "$R0/scv/journal/.lead-ledger"
  ( cd "$R0" && bash "$core/scripts/record.sh" snap --session s1 --agent A1 ) >/dev/null 2>&1
}
edit_commit() { # edit_commit <folder> → the agent edits src/a.js there and commits it; its own transcript says so
  printf 'new\n' >> "$1/src/a.js"
  jq -cn --arg f "$1/src/a.js" '{type:"assistant",message:{content:[{type:"tool_use",id:"e1",name:"Edit",input:{file_path:$f}}]}}' > "$T0"
  ( cd "$1" && git add src/a.js && git commit -q -m edit )
}
ending() { # ending <agent> <last words> → what the end hook answers
  jq -cn --arg a "$1" --arg t "$T0" --arg l "$2" '{session_id:"s1",agent_id:$a,agent_transcript_path:$t,hook_event_name:"SubagentStop",last_assistant_message:$l}' \
    | ( cd "$R0" && bash "$core/template/hooks/on-agent-end.sh" 2>/dev/null ); }
held() { [[ "$(jq -r '.decision // ""' <<<"$1" 2>/dev/null)" == block ]]; }
why() { jq -r '.reason // ""' <<<"$1" 2>/dev/null; }

scene s1; edit_commit "$R0"; o="$(ending A1 끝)"
if held "$o" && [[ "$(why "$o")" == *"빠짐: src/a.js"* ]]; then ok "고치고 커밋한 에이전트가 기록 없이 끝내려 하면 막힌다 (빠짐: src/a.js)"
else no "고치고 커밋했는데 기록이 없어도 막지 않음: $(printf '%s' "$o" | cut -c1-140)"; fi

( cd "$R0" && bash "$core/scripts/plan-link.sh" progress p-real --step 2 --state doing --note "시험 기록" --agent A1 --files "src/a.js" ) > "$base/record.out" 2>&1
o="$(ending A1 끝)"; w="$(why "$o")"
nonce="$(sed -n 's/.*확인: 맞음 \([^ ]*\) .*/\1/p' <<<"$w" | head -n 1)"
if [[ -n "$nonce" && "$w" != *"빠짐:"* ]]; then
  ending V9 "확인: 맞음 $nonce" >/dev/null; o="$(ending A1 끝)"
  w="$(why "$o")"
  if held "$o" && [[ "$w" == *"[SCV 단계의 끝]"*"2단계"* ]]; then ok "맡은 단계의 끝을 적지 않았으면 끝나기 전에 한 번 되돌려 적게 한다"; else no "단계의 끝을 묻지 않음: $(printf '%s' "$o" | cut -c1-140)"; fi
  ( cd "$R0" && bash "$core/scripts/plan-link.sh" progress p-real --step 2 --state done --note "시험 끝" --agent A1 ) >> "$base/record.out" 2>&1
  o="$(ending A1 끝)"
  if [[ -z "$o" ]]; then ok "기록하고 확인을 받고 단계의 끝을 적으면 통과한다"; else no "기록 · 확인 · 단계의 끝 뒤에도 막음: $(why "$o" | head -2 | tr '\n' ' ' | cut -c1-140)"; fi
else no "기록했는데 확인 단계로 가지 않음: $(printf '%s' "$w" | head -2 | tr '\n' ' ' | cut -c1-140) · $(head -1 "$base/record.out" | cut -c1-100)"; fi

scene s2 off; edit_commit "$R0"; o="$(ending A1 끝)"
if [[ -z "$o" ]]; then ok "SCV_RECORD_CHECK=off 면 같은 장면에서 막지 않는다"; else no "off 인데 막음: $(printf '%s' "$o" | cut -c1-140)"; fi

scene s3; edit_commit "$W0"; o="$(ending A1 끝)"
if held "$o" && [[ "$(why "$o")" == *"빠짐: src/a.js"* ]]; then ok "다른 작업 폴더에서 고치고 커밋해도 막힌다"; else no "다른 작업 폴더의 커밋을 막지 않음: $(printf '%s' "$o" | cut -c1-140)"; fi
REC="$core/scripts/record.sh"; LEAD="$core/scripts/lead.sh"; T=$'\t'
attach_scene() { # attach_scene <name> → repository $R5 with a loose agent L1 (temp plan) that just got its launch rows
  R5="$base/$1"; mkdir -p "$R5/scv/promote" "$R5/scv/journal" "$R5/src"; ( cd "$R5" && git init -q . && printf 'x\n' > src/cart.js && git add -A && git commit -q -m init ) >/dev/null 2>&1
}
plan5() { # plan5 <name> <status> <title> <body> [history] → a plan with two steps
  mkdir -p "$R5/scv/promote/$1"
  printf -- '---\ntitle: %s\nstatus: %s\n---\n# %s\n\n%s\n\n## Suggested path\n\n1. 만들기\n2. 확인\n\n## 변경 이력\n\n%b\n## Links\n' "$3" "$2" "$3" "$4" "${5:-}" > "$R5/scv/promote/$1/PLAN.md"
}
went5() { LC_ALL=C awk -F'\t' -v a="$1" '$1 == "made" && $4 == a { p = $5 } END { print p }' "$R5/scv/journal/.lead-ledger"; }
edit5() { # edit5 <agent> <said> <file> → the loose agent is launched and its first edit is seen
  printf 'launch\t100\ts1\t%s\ttemp-20261222-1\t-\t%s\t-\tauto\n' "$1" "$2" >> "$R5/scv/journal/.lead-ledger"
  ( cd "$R5" && SCV_NOW=1000 PROMOTE_DIR=scv/promote SCV_JOURNAL_DIR=scv/journal bash "$REC" edit-first --session s1 --agent "$1" "$3" ) >/dev/null 2>&1
}
attach_scene s5a
plan5 p-guides planned "모델 가이드 추가" "가이드를 더한다. 래퍼 릴리스 준비도 한다. 도구가 못 읽은 원인을 적는다." '- **2026-12-22 진행** — 1단계 끝: x\n- **2026-12-22 진행** — 2단계 확인 기다림: y\n'
plan5 p-cart in_progress "장바구니" "src/cart.js 를 고친다. 장바구니 합계." '- **2026-12-22 진행** — 1단계 끝: x\n'
edit5 L1 "릴리스 준비 도구 원인 고치기" tests/test-gap.sh; w1="$(went5 L1)"
edit5 L2 "장바구니 합계 고치기" src/cart.js; w2="$(went5 L2)"
if [[ -n "$w1" && "$w1" != p-guides && "$w1" != p-cart && "$w2" == p-cart ]]; then ok "맡긴 일이 낱말만 겹친 계획에 붙지 않고, 파일이 맞는 계획에는 붙는다 (${w1} · ${w2})"
else no "맡긴 일을 엉뚱한 계획에 붙임: 낱말만 겹침→[${w1}] 파일이 맞음→[${w2}]"; fi

mkdir -p "$base/s6/scv/journal" "$base/s6/scv/promote/p6" "$base/s6/src"; printf '# 시험\n' > "$base/s6/scv/promote/p6/PLAN.md"; ( cd "$base/s6" && git init -q . )
printf 'launch\t100\ts1\tA\tp6\t-\t커밋 글을 넘긴다\t-\tauto\n' > "$base/s6/scv/journal/.lead-ledger"
printf 'SCV_LEAD_AGENT_TOOL=Agent\n' > "$base/on.env"   # the lead way is on only where the host has a tool for background agents
gate6() { ( cd "$base/s6" && SCV_HOST_PROFILE="$base/on.env" bash "$LEAD" gate-cmd --session s1 --agent A --cwd "$base/s6" --command "$1" 2>/dev/null ); }
NL=$'\n'; HD="git commit -q -F - <<'EOF'"
o_ok="$(gate6 "git add -A && ${HD}${NL}fix: 시험${NL}${NL}- 고친 파일${NL}- 다른 줄${NL}rm -rf src 를 막는다${NL}EOF${NL}git status --short")"
o_rm="$(gate6 "rm -rf src; ${HD}${NL}- 글${NL}EOF")"
if [[ -z "$o_ok" && "$o_rm" == *"되돌릴 수 없는 일"* ]]; then ok "커밋 글의 \"- \" 줄 · 지우기 말을 삭제로 읽지 않고, 진짜 지우기는 막는다"
else no "커밋 글 판정이 어긋남: 커밋만=[$(printf '%s' "$o_ok" | cut -c1-80)] 진짜 지우기=[$(printf '%s' "$o_rm" | cut -c1-60)]"; fi
# Scenes 7 – 11 are 0.135.0's. Times are fixed numbers, nothing here measures time.
at() { jq -nr --argjson t "$1" '$t | todateiso8601'; }
stamp() { TZ=UTC0 touch -t "$(jq -nr --argjson t "$1" '$t | strftime("%Y%m%d%H%M.%S")')" "$2"; }
shell_ran() { # shell_ran <command> <start> <end> → the agent's own transcript says it ran this command then
  jq -cn --arg c "$1" --arg t "$(at "$2")" '{type:"assistant",timestamp:$t,cwd:"",message:{content:[{type:"tool_use",id:"h1",name:"Bash",input:{command:$c}}]}}' > "$T0"
  jq -cn --arg t "$(at "$3")" '{type:"user",timestamp:$t,message:{content:[{type:"tool_result",tool_use_id:"h1",content:"ok"}]}}' >> "$T0"
}
READ="python3 -c \"from PIL import Image; o.paste(Image.open('src/a.js')); o.save('/tmp/out.png')\""
export SCV_NOW=1000; scene s7; export SCV_NOW=1010
printf 'theirs\n' >> "$R0/src/a.js"; stamp 5000 "$R0/src/a.js"; shell_ran "$READ" 2000 2002; o="$(ending A1 끝)"
if [[ "$(why "$o")" != *"빠짐:"* && "$(why "$o")" != *"확인: 맞음"* ]]; then ok "명령으로 읽기만 한 파일을 남이 고쳤으면 막지 않는다"; else no "읽기만 했는데 막음: $(why "$o" | head -2 | tr '\n' ' ' | cut -c1-140)"; fi
export SCV_NOW=1000; scene s8; export SCV_NOW=1010
printf 'mine\n' >> "$R0/src/a.js"; stamp 2001 "$R0/src/a.js"; shell_ran "sed -i s/x/y/ src/a.js" 2000 2002; o="$(ending A1 끝)"
if held "$o" && [[ "$(why "$o")" == *"빠짐: src/a.js"* ]]; then ok "명령으로 고친 파일은 그대로 막는다 (빠짐: src/a.js)"; else no "명령으로 고쳤는데 막지 않음: $(printf '%s' "$o" | cut -c1-140)"; fi
unset SCV_NOW

scene s9; edit_commit "$R0"
( cd "$R0" && bash "$core/scripts/plan-link.sh" progress p-real --step 2 --state doing --note "시험 기록" --agent A1 --files "src/a.js,hooks/other-repo.ts" ) > "$base/record9.out" 2>&1
w="$(why "$(ending A1 끝)")"
if [[ "$w" == *"확인: 맞음"* && "$w" != *"남음:"* && "$w" != *"빠짐:"* ]]; then ok "기록에 적은 다른 저장소의 파일을 남음으로 세지 않는다"
else no "다른 저장소의 파일을 남음으로 셈: $(printf '%s' "$w" | head -2 | tr '\n' ' ' | cut -c1-160)"; fi

# 10 · 11: only where the copy's host profile names a step tool (the Claude wrapper). Elsewhere the check must stay off.
prof="$core/host-profile.env"; tool="$(sed -n 's/^SCV_STEP_TOOL=//p' "$prof" 2>/dev/null)"
P9="$base/s10"; H9="$base/home"; mkdir -p "$P9/scv/promote/p1" "$P9/src" "$H9/.claude"
printf -- '---\ntitle: 시험\nslug: p1\nstatus: in_progress\n---\n\n# 시험\n\n## Suggested path\n\n1. 하나\n' > "$P9/scv/promote/p1/PLAN.md"
printf 'a\n' > "$P9/src/a.ts"; ( cd "$P9" && git init -q . )
asks() { # asks <plugin that is on, or empty> → what the gate before the first write says
  rm -rf "$P9/scv/journal"; printf '{"enabledPlugins": {%s}}\n' "${1:+\"$1\": true}" > "$H9/.claude/settings.json"
  ( cd "$P9" && export HOME="$H9" && unset SCV_HOST_PROFILE SCV_STEP_TOOL SCV_STEP_TOOL_ON_FILE SCV_STEP_TOOL_ON_MARK \
    && printf '고쳐' | bash "$core/scripts/turn-check.sh" start --session s1 && bash "$core/scripts/turn-check.sh" write-gate --session s1 "$P9/src/a.ts" ) 2>/dev/null
}
new="$(asks scv-dashboard@scv-claude-code)"; old="$(asks scv-dashboard@scv-mods)"; off="$(asks "")$(asks other@scv-claude-code)"
if [[ -z "$tool" ]]; then
  if [[ -z "$new$old$off" ]]; then ok "단계 도구가 없는 호스트에서는 단계 검사가 돌지 않는다"; else no "단계 도구가 없는 호스트인데 단계를 요구함"; fi
elif [[ "$new" == *"$tool"* && "$old" == *"$tool"* && -z "$off" ]]; then ok "단계 검사가 대시보드의 옛 이름과 새 이름에서 모두 켜지고, 안 쓰면 돌지 않는다"
else no "단계 검사가 어긋남: 새 이름=[$(cut -c1-30 <<<"$new")] 옛 이름=[$(cut -c1-30 <<<"$old")] 안 씀=[$(cut -c1-30 <<<"$off")]"; fi

T11="$base/t11.jsonl"; mkdir -p "$P9/scv/journal/.help-turns/s1"
printf '{"enabledPlugins": {"scv-dashboard@scv-claude-code": true}}\n' > "$H9/.claude/settings.json"
delta() { jq -cn --arg a "$1" --arg r "$2" '{type:"attachment",isSidechain:false,attachment:{type:"deferred_tools_delta",addedNames:([$a]|map(select(.!=""))),removedNames:([$r]|map(select(.!="")))}}'; }
delta "${tool:-x_step}" "" > "$T11"; delta "" "${tool:-x_step}" >> "$T11"
told() { ( cd "$P9" && export HOME="$H9" && unset SCV_HOST_PROFILE && bash "$core/scripts/step-report.sh" gone --session s1 --transcript "$T11" --kind human ) 2>/dev/null; }
n1="$(told)"; n2="$(told)"
if [[ -z "$tool" ]]; then
  if [[ -z "$n1$n2" ]]; then ok "단계 도구가 없는 호스트에서는 대시보드 알림이 없다"; else no "단계 도구가 없는 호스트인데 알림: $n1"; fi
elif [[ "$n1" == *"/reload-plugins"* && -z "$n2" ]]; then ok "대시보드가 빠지면 되살리는 법을 한 번 알린다"
else no "빠진 대시보드 알림이 어긋남: 처음=[$(cut -c1-60 <<<"$n1")] 다음=[$(cut -c1-60 <<<"$n2")]"; fi
# 12 – 14 are 0.136.0's: an end the hook could not write is filled in later (12), last words that are not finished are
# marked in the end row, and "nothing is left" is finished (13), a box is closed only by a step's "done" record (14).
L12="$base/s12"; mkdir -p "$L12/scv/journal" "$L12/scv/promote" "$base/log12/s1/subagents"; ( cd "$L12" && git init -q . ); : > "$base/log12/s1.jsonl"
TP="temp-20261224-1"; led="$L12/scv/journal/.lead-ledger"
lead12() { ( cd "$L12" && SCV_HOST_PROFILE="$base/on.env" bash "$LEAD" "$@" ) >/dev/null 2>&1; }
words12() { jq -cn --arg t "$1" --arg s "$2" --arg w "$3" '{type:"assistant",timestamp:$t,message:{stop_reason:$s,content:[(if $s == "end_turn" then {type:"text",text:$w} else {type:"tool_use",id:"x",name:"Bash",input:{}} end)]}}'; }
for a in A B; do printf 'launch\t100\ts1\t%s\t%s\t-\t일 %s\t-\tauto\n' "$a" "$TP" "$a"; done > "$led"
words12 1970-01-01T00:05:00.250Z end_turn "표를 고쳤습니다." > "$base/log12/s1/subagents/agent-A.jsonl"
words12 1970-01-01T00:05:00.250Z tool_use "" > "$base/log12/s1/subagents/agent-B.jsonl"
lead12 fill-ends --session s1 --transcript "$base/log12/s1.jsonl"; lead12 fill-ends --session s1 --transcript "$base/log12/s1.jsonl"
got="$(awk -F'\t' '$1 == "end" { print $4, $2 }' "$led" | tr '\n' ',')"
if [[ "$got" == "A 300," ]]; then ok "끊겨서 빠진 끝 줄을 실제로 끝난 시각으로 한 번 채우고, 도는 에이전트는 건드리지 않는다"; else no "빠진 끝 줄이 어긋남: [$got]"; fi

for a in A B C; do printf 'launch\t100\ts1\t%s\t%s\t-\t일 %s\t-\tauto\n' "$a" "$TP" "$a"; done > "$led"; T0="$base/none.jsonl"
end12() { jq -cn --arg a "$1" --arg l "$2" '{session_id:"s1",agent_id:$a,hook_event_name:"SubagentStop",last_assistant_message:$l}' | ( cd "$L12" && SCV_HOST_PROFILE="$base/on.env" bash "$core/template/hooks/on-agent-end.sh" >/dev/null 2>&1 ); }
end12 A "안 셋을 그렸습니다. 어느 안으로 할지 정해 주세요."; end12 B "표를 고쳤습니다. 남은 일은 없습니다."; end12 C "앞의 둘을 넣었습니다. 나머지는 아직입니다."
got="$(awk -F'\t' '$1 == "end" { print $4, $8 }' "$led" | tr '\n' ',')"
if [[ "$got" == "A said:ask,B -,C said:left," ]]; then ok "답을 기다린다 · 남았다로 끝난 말은 끝 줄에 적고, \"남은 일은 없습니다\"는 마친 말로 읽는다"; else no "마지막 말의 갈래가 어긋남: [$got]"; fi

mkdir -p "$L12/scv/promote/p12"
printf -- '---\ntitle: t\nstatus: testing\n---\n# t\n\n## Suggested path\n\n1. 하나\n2. 둘\n\n## 변경 이력\n\n- **2026-12-22 진행** — 1단계 시작: x\n- **2026-12-22 진행** — 2단계 시작: x\n' > "$L12/scv/promote/p12/PLAN.md"
{ printf 'launch\t100\ts1\tA\tp12\t1\t일 A\t-\tauto\nlaunch\t100\ts1\tB\tp12\t2\t일 B\t-\tauto\n'
  printf 'end\t200\ts1\tA\tp12\t1\tauto\t-\t고쳤습니다.\nend\t200\ts1\tB\tp12\t2\tauto\t-\t고쳤습니다.\n'; } > "$led"
wrote12() { jq -cn --arg w "$2" '{type:"user",timestamp:"1970-01-01T00:02:30.250Z",message:{content:[{type:"tool_result",content:$w}]}}' > "$base/log12/s1/subagents/agent-$1.jsonl"; }
wrote12 A "PROGRESS: p12 (1단계 doing: x)"; wrote12 B "PROGRESS: p12 (2단계 done: x)"
lead12 fill-ends --session s1 --transcript "$base/log12/s1.jsonl"
got="$(awk -F'\t' '$1 == "close" { print $4 }' "$led" | tr '\n' ',')"
if [[ "$got" == "B," ]]; then ok "옛 칸은 그 단계에 끝 기록이 있을 때만 닫고, 시작만 있으면 닫지 않는다"; else no "닫힘이 어긋남: [$got]"; fi
exit $bad
