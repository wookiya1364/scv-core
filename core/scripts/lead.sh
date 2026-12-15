#!/usr/bin/env bash
# lead.sh — 지휘 세션의 입구. 이 세션은 말을 받아 보내고, 계획의 단계는 뒤에서 도는 일꾼(하위 에이전트)이 한다.
#
#   lead.sh header <계획 폴더>                         action:work 머리말의 LEAD: 한 줄(맡길 때만)
#   lead.sh brief <계획 폴더> --bundle <4-6>            일꾼에게 줄 글(지킬 것 · 끝 조건 · 맡은 단계 · 일하는 규칙)
#   lead.sh turn --session <S>                         일꾼이 도는 동안 매 턴에 실을 글
#   lead.sh row <종류> --session <S> [--agent · --plan · --steps · --scope · --act · --note · --answer · --evidence]
#                                                      지휘 장부에 한 줄을 덧붙인다(launch · forward · report · stop · shown · permit · refuse · close)
#   lead.sh report-check --session <S> --agent <A> <증거 파일…>   끝 보고의 증거를 판정한다 — ok 면 끝 보고 줄을 적는다
#   lead.sh gate-cmd --session <S> --agent <A> [--transcript <T>] --command <명령>
#                                                      일꾼의 되돌릴 수 없는 명령 — 허가가 없으면 막는 까닭을 낸다
#   lead.sh scope --session <S> --agent <A>            도는 일꾼의 범위(쓰기 판정이 읽는다)
#   lead.sh recap --session <S> [--transcript <T>]     비운 뒤 · 줄인 뒤에 다시 실을 지휘 상태
#   lead.sh state --session <S>                        장부에서 읽어 낸 지금 상태
#   lead.sh ask-route <first|end|bundle|question|irreversible> [0|1]   지금 묻는가(ask · show · pick · defer)
#   lead.sh session-notice <초>                        하위 세션으로 맡길 때의 알림 한 줄
#
# 입력: 설정 SCV_LEAD(기본 켜짐) · SCV_LEAD_BUNDLE(기본 3) · SCV_ASK_MODE, 호스트 프로필 SCV_LEAD_AGENT_TOOL · SCV_STEP_TOOL,
# 지휘 장부 <저널>/.lead-ledger(덧붙이기만 한다). 판단과 글은 lib/lead.sh 의 순수함수가 하고 여기는 읽기 · 쓰기 · 시각만 한다.
# 스위치가 꺼졌거나 호스트에 뒤에서 도는 에이전트 도구가 없으면 아무것도 내지 않고 아무것도 쓰지 않는다. 어떤 실패도 exit 0.
set -u
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" 2>/dev/null && pwd )" || exit 0
JOURNAL="${SCV_JOURNAL_DIR:-scv/journal}"
LEDGER="$JOURNAL/.lead-ledger"

CMD="${1:-}"
[[ $# -gt 0 ]] && shift
# 장부가 없으면 읽을 것이 없다 — 매 턴 도는 길이므로 아무것도 불러오기 전에 끝낸다.
case "$CMD" in
  turn|gate-cmd|scope|recap|state) [[ -s "$LEDGER" && ! -L "$LEDGER" ]] || exit 0 ;;
esac

# shellcheck source=lib/settings.sh
source "$SCRIPT_DIR/lib/settings.sh" 2>/dev/null || exit 0
# shellcheck source=lib/host-profile.sh
source "$SCRIPT_DIR/lib/host-profile.sh" 2>/dev/null || exit 0
# shellcheck source=lib/switch.sh
source "$SCRIPT_DIR/lib/switch.sh" 2>/dev/null || exit 0
# 명령을 조각으로 나누는 함수는 gate-cmd 만 쓴다 — 그 밖의 길은 그 파일을 읽지 않는다(lib/lead.sh 머리).
[[ "$CMD" == "gate-cmd" ]] || SCV_LEAD_LIGHT=1
# shellcheck source=lib/lead.sh
source "$SCRIPT_DIR/lib/lead.sh" 2>/dev/null || exit 0

SESSION="" AGENT="" PLAN="" STEPS="" SCOPE="" ACT="" NOTE="" ANSWER="" EVID="" TRANSCRIPT="" COMMAND="" BUNDLE=""
POS=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --session)    SESSION="${2:-}"; shift 2 || shift ;;
    --agent)      AGENT="${2:-}"; shift 2 || shift ;;
    --plan)       PLAN="${2:-}"; shift 2 || shift ;;
    --steps)      STEPS="${2:-}"; shift 2 || shift ;;
    --scope)      SCOPE="${2:-}"; shift 2 || shift ;;
    --act)        ACT="${2:-}"; shift 2 || shift ;;
    --note)       NOTE="${2:-}"; shift 2 || shift ;;
    --answer)     ANSWER="${2:-}"; shift 2 || shift ;;
    --evidence)   EVID="${2:-}"; shift 2 || shift ;;
    --transcript) TRANSCRIPT="${2:-}"; shift 2 || shift ;;
    --command)    COMMAND="${2:-}"; shift 2 || shift ;;
    --bundle)     BUNDLE="${2:-}"; shift 2 || shift ;;
    *) POS+=("$1"); shift ;;
  esac
done
P1=""; P2=""
[[ ${#POS[@]} -ge 1 ]] && P1="${POS[0]}"
[[ ${#POS[@]} -ge 2 ]] && P2="${POS[1]}"

# @effect lead_setting
# 이유: 설정 파일과 환경에서 값 하나를 읽는다
lead_setting() { settings_get "$1" 2>/dev/null || true; }

# @effect lead_on
# 이유: 설정과 호스트 프로필을 읽어, 지휘 방식이 켜져 있고 호스트에 뒤에서 도는 에이전트 도구가 있는지 답한다
lead_on() { [[ "$(scv_switch "$(lead_setting SCV_LEAD)")" == "on" && -n "${SCV_LEAD_AGENT_TOOL:-}" ]]; }

# @effect lead_now
# 이유: 지금 시각(초)을 읽는다
lead_now() { date +%s 2>/dev/null || printf '0'; }

# @effect lead_mtime
# 이유: 파일이 마지막으로 바뀐 시각(초)을 읽는다 — GNU 와 BSD 의 stat 둘 다 된다
lead_mtime() { stat -c '%Y' "$1" 2>/dev/null || stat -f '%m' "$1" 2>/dev/null || printf '0'; }

# @effect lead_rows
# 이유: 지휘 장부 파일을 읽는다
lead_rows() { [[ -f "$LEDGER" && ! -L "$LEDGER" ]] && printf '%s' "$(<"$LEDGER")"; return 0; }

# @effect lead_append
# 이유: 지휘 장부 파일의 끝에 한 줄을 덧붙인다(있는 줄은 고치지 않는다)
lead_append() {
  [[ -n "${1:-}" ]] || return 0
  [[ -L "$LEDGER" ]] && return 0
  [[ -d "$JOURNAL" ]] || mkdir -p "$JOURNAL" 2>/dev/null || return 0
  printf '%s\n' "$1" >> "$LEDGER" 2>/dev/null || true
}

# @effect lead_prev_sessions
# 이유: 대화 기록 파일의 머리에서, 이 세션이 이어받은 앞 세션의 이름들을 읽는다(비운 뒤의 새 세션)
lead_prev_sessions() {
  local tr="${1:-}"
  [[ -n "$tr" && -f "$tr" && ! -L "$tr" ]] || return 0
  command -v jq >/dev/null 2>&1 || return 0
  head -n 40 "$tr" 2>/dev/null | LC_ALL=C grep -F '"derived-from"' 2>/dev/null \
    | jq -Rr 'fromjson? | select(.type? == "derived-from") | .sessions[]? | (.id? // empty) | strings' 2>/dev/null | head -n 8
}

# @effect lead_my_rows
# 이유: 장부를 읽어 이 세션(과 이 세션이 이어받은 앞 세션들)의 줄만 낸다
lead_my_rows() {
  local all mine; all="$(lead_rows)"
  [[ -n "$all" && -n "$SESSION" ]] || return 0
  # 이어받은 줄(adopt)이 하나도 없으면 따라갈 앞 세션이 없다 — 장부를 한 번 덜 읽는다.
  mine="$SESSION"
  [[ $'\n'"$all" == *$'\nadopt\t'* ]] && mine="$(scv_lead_sessions "$all" "$SESSION")"
  scv_lead_ledger_rows "$all" "$mine" ""
}

# @effect lead_answer_time
# 이유: 이 세션의 선택 창 답이 적힌 시각을 읽는다 — 답 파일이 없으면 아무것도 내지 않는다
lead_answer_time() {
  local td f
  td="$(bash "$SCRIPT_DIR/model-prompting.sh" session --session "$SESSION" 2>/dev/null | sed -n 's/^TURN_DIR: //p' | head -1)"
  [[ -n "$td" ]] || td="$JOURNAL/.help-turns/$SESSION"
  f="$td/.help-answered"
  [[ -f "$f" && ! -L "$f" ]] || return 0
  lead_mtime "$f"
}

case "$CMD" in
  header)
    lead_on || exit 0
    [[ -n "$P1" && -f "$P1/PLAN.md" ]] || exit 0
    # shellcheck source=lib/plan-link.sh
    source "$SCRIPT_DIR/lib/plan-link.sh" 2>/dev/null || exit 0
    text="$(<"$P1/PLAN.md")"
    left="$(scv_lead_remaining "$(scv_plan_steps "$text")")"
    read -ra nums <<< "$left"
    verdict="$(scv_lead_should_delegate on "$SCV_LEAD_AGENT_TOOL" "${#nums[@]}")"
    out="$(scv_lead_header "$verdict" "$(scv_lead_bundles "$left" "$(lead_setting SCV_LEAD_BUNDLE)")" "bash $SCRIPT_DIR/settings-set.sh SCV_LEAD=off")"
    [[ -n "$out" ]] && printf '%s\n' "$out"
    ;;
  brief)
    lead_on || exit 0
    [[ -n "$P1" && -f "$P1/PLAN.md" && -n "$BUNDLE" ]] || exit 0
    # shellcheck source=lib/plan-link.sh
    source "$SCRIPT_DIR/lib/plan-link.sh" 2>/dev/null || exit 0
    # shellcheck source=lib/choices.sh
    source "$SCRIPT_DIR/lib/choices.sh" 2>/dev/null || exit 0
    text="$(<"$P1/PLAN.md")"
    slug="${P1%/}"; slug="${slug##*/}"
    out="$(scv_lead_brief "$(scv_lead_plan_section "$text" "Guardrails")" "$(scv_lead_plan_section "$text" "Exit criteria")" \
      "$(scv_plan_steps "$text")" "$BUNDLE" "$(scv_ask_mode "$(lead_setting SCV_ASK_MODE)")" "$slug" "${SCV_STEP_TOOL:-}")"
    [[ -n "$out" ]] && printf '%s\n' "$out"
    ;;
  turn)
    lead_on || exit 0
    out="$(scv_lead_turn_text "$(scv_lead_ledger_state "$(lead_my_rows)")" "$SCRIPT_DIR/lead.sh" "$SESSION")"
    [[ -n "$out" ]] && printf '%s\n' "$out"
    ;;
  state)
    lead_on || exit 0
    out="$(scv_lead_ledger_state "$(lead_my_rows)")"
    [[ -n "$out" ]] && printf '%s\n' "$out"
    ;;
  scope)
    lead_on || exit 0
    [[ -n "$AGENT" ]] || exit 0
    out="$(scv_lead_agent_field "$(scv_lead_ledger_state "$(lead_my_rows)")" "$AGENT" scope)"
    [[ -n "$out" ]] && printf '%s\n' "$out"
    ;;
  row)
    lead_on || exit 0
    kind="$(scv_lead_kind "$P1")"
    [[ -n "$kind" && -n "$SESSION" ]] || exit 0
    state="$(scv_lead_ledger_state "$(lead_my_rows)")"
    # 계획과 묶음을 주지 않았으면 그 일꾼이 맡은 것을 쓴다.
    if [[ "$kind" != "launch" && -n "$AGENT" ]]; then
      [[ -n "$PLAN" ]] || PLAN="$(scv_lead_agent_field "$state" "$AGENT" plan)"
      [[ -n "$STEPS" ]] || STEPS="$(scv_lead_agent_field "$state" "$AGENT" steps)"
    fi
    what="$SCOPE"
    case "$kind" in stop|permit|refuse|use) what="$ACT" ;; esac
    case "$kind" in
      permit)
        # 허가는 사람의 답으로만 적힌다: 그 일꾼이 그 일로 멈춰 있고, 멈춘 뒤에 온 선택 창의 답이 있어야 한다.
        [[ -n "$AGENT" && -n "$ACT" && -n "$ANSWER" ]] || exit 0
        # 적지 못했으면 까닭을 한 줄로 말하고 3으로 끝난다 — 조용히 끝나면 허가가 적힌 줄 알고 일꾼에게 전달하게 된다.
        if [[ -z "$(scv_lead_wait_of "$state" "$AGENT" "$ACT")" ]]; then
          printf '%s\n' "허가를 적지 않음 — 이 일꾼은 그 일($ACT)로 멈춰 있지 않다. 먼저 멈춤 줄(row stop)이 있어야 한다."
          exit 3
        fi
        stopped="$(scv_lead_stop_time "$(lead_my_rows)" "$AGENT" "$ACT")"
        answered="$(lead_answer_time)"
        if ! [[ "$stopped" =~ ^[0-9]+$ && "$answered" =~ ^[0-9]+$ && "$answered" -ge "$stopped" ]]; then
          printf '%s\n' "허가를 적지 않음 — 일꾼이 멈춘 뒤에 온 선택 창의 답이 없다. 사람에게 선택 창으로 묻고, 답이 온 뒤에 다시 실행한다."
          exit 3
        fi
        lead_append "$(scv_lead_ledger_row permit "$(lead_now)" "$SESSION" "$AGENT" "$PLAN" "$STEPS" "$ACT" "" "$ANSWER")"
        printf '%s\n' "$(scv_lead_permit_line "$ANSWER" "$ACT")"
        ;;
      *)
        lead_append "$(scv_lead_ledger_row "$kind" "$(lead_now)" "$SESSION" "$AGENT" "$PLAN" "$STEPS" "$what" "$EVID" "$NOTE")"
        ;;
    esac
    ;;
  report-check)
    lead_on || exit 0
    [[ -n "$SESSION" && -n "$AGENT" ]] || exit 0
    state="$(scv_lead_ledger_state "$(lead_my_rows)")"
    start="$(scv_lead_agent_field "$state" "$AGENT" start)"
    [[ "$start" =~ ^[0-9]+$ ]] || start=0
    files=""; joined=""
    for f in ${POS[@]+"${POS[@]}"}; do
      ext=""; case "${f##*/}" in *.*) ext="${f##*.}" ;; esac
      if [[ -f "$f" ]]; then row="$f"$'\t'"1"$'\t'"$ext"$'\t'"$(lead_mtime "$f")"; else row="$f"$'\t'"0"$'\t'"$ext"$'\t'"0"; fi
      [[ -n "$files" ]] && files="$files"$'\n'
      files="$files$row"
      [[ -n "$joined" ]] && joined="$joined,"
      joined="$joined$f"
    done
    verdict="$(scv_lead_report_check "$start" "$files")"
    printf '%s\n' "$verdict"
    if [[ "$verdict" == "ok" ]]; then
      lead_append "$(scv_lead_ledger_row report "$(lead_now)" "$SESSION" "$AGENT" \
        "$(scv_lead_agent_field "$state" "$AGENT" plan)" "$(scv_lead_agent_field "$state" "$AGENT" steps)" "" "$joined" "")"
    fi
    ;;
  gate-cmd)
    lead_on || exit 0
    [[ -n "$AGENT" && -n "$SESSION" && -n "$COMMAND" ]] || exit 0
    act="$(scv_lead_irreversible_kind "$COMMAND")"
    [[ -n "$act" ]] || exit 0
    rows="$(lead_my_rows)"
    if [[ -z "$rows" && -n "$TRANSCRIPT" ]]; then
      # 비운 뒤의 새 세션 번호로 온 일꾼의 호출 — 대화 기록의 머리에서 앞 세션을 찾아 그 줄을 본다.
      all="$(lead_rows)"
      rows="$(scv_lead_ledger_rows "$all" "$(lead_prev_sessions "$TRANSCRIPT" | tr '\n' ' ')" "")"
    fi
    [[ -n "$rows" ]] || exit 0
    why="$(scv_lead_permit_gate "$act" "$(scv_lead_ledger_state "$rows")" "$AGENT")"
    if [[ -n "$why" ]]; then
      printf '%s\n' "$why"
    else
      # 허가 하나에 일 하나 — 통과시키면서 그 허가를 썼다고 적는다.
      lead_append "$(scv_lead_ledger_row use "$(lead_now)" "$SESSION" "$AGENT" "" "" "$act" "" "")"
    fi
    ;;
  recap)
    lead_on || exit 0
    [[ -n "$SESSION" ]] || exit 0
    all="$(lead_rows)"
    mine=" $(scv_lead_sessions "$all" "$SESSION") "
    while IFS= read -r prev; do
      [[ -n "$prev" && "$prev" != "$SESSION" && "$mine" != *" $prev "* ]] || continue
      [[ -n "$(scv_lead_ledger_rows "$all" "$prev" "")" ]] || continue
      lead_append "$(scv_lead_ledger_row adopt "$(lead_now)" "$SESSION" "" "" "" "" "" "$prev")"
      mine="$mine$prev "
    done <<< "$(lead_prev_sessions "$TRANSCRIPT")"
    out="$(scv_lead_recap "$(scv_lead_ledger_state "$(lead_my_rows)")" "$SCRIPT_DIR/lead.sh")"
    [[ -n "$out" ]] && printf '%s\n' "$out"
    ;;
  ask-route)
    lead_on || exit 0
    # shellcheck source=lib/choices.sh
    source "$SCRIPT_DIR/lib/choices.sh" 2>/dev/null || exit 0
    out="$(scv_lead_ask_route "$(scv_ask_mode "$(lead_setting SCV_ASK_MODE)")" "$P1" "${P2:-1}")"
    [[ -n "$out" ]] && printf '%s\n' "$out"
    ;;
  session-notice)
    lead_on || exit 0
    out="$(scv_lead_session_notice "$P1")"
    [[ -n "$out" ]] && printf '%s\n' "$out"
    ;;
  *) echo "usage: lead.sh header|brief|turn|row|report-check|gate-cmd|scope|recap|state|ask-route|session-notice …" >&2 ;;
esac
exit 0
