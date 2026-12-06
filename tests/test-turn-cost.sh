#!/usr/bin/env bash
# test-turn-cost.sh — 측정 도구(tools/turn-cost.sh)가 손으로 센 값을 그대로 내는지 본다
# (계획 20261130-wookiya1364-help-rewrite-only T1).
#
# 턴 다섯 개짜리 세션 기록을 여기서 만든다: 도움말을 부른 턴 3개(1 · 3 · 5번째)와 도구 없는 턴 2개(2 · 4번째).
# 기대값은 아래 주석의 손 계산이다 — 도구의 출력과 글자 그대로 견준다. 같은 입력에 두 번 돌려 출력이 같은지도 본다.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TOOL="$ROOT/tools/turn-cost.sh"
PASS=0; FAIL=0
ok()   { echo "  ✓ $1"; PASS=$((PASS + 1)); }
fail() { echo "  ✖ FAIL: $1"; FAIL=$((FAIL + 1)); }

command -v jq >/dev/null 2>&1 || { echo "test-turn-cost: jq 없음 — 건너뜀"; exit 0; }
# 도구는 jq 1.7 이상에서 맞게 센다 — 1.6 에서는 이 시험의 8개가 어긋난다(2026-12-06, 실행 경로에 낡은 jq 가 먼저 잡히는 맥에서 확인).
# 낡은 jq 면 한 줄 알리고 건너뛴다. 판을 읽지 못하면 그대로 돈다.
JQV="$(jq --version 2>/dev/null)"; JQV="${JQV#jq-}"; JQ_MAJOR="${JQV%%.*}"; JQ_REST="${JQV#*.}"; JQ_MINOR="${JQ_REST%%[!0-9]*}"
if [[ "$JQ_MAJOR" =~ ^[0-9]+$ && "$JQ_MINOR" =~ ^[0-9]+$ ]] && (( JQ_MAJOR < 1 || (JQ_MAJOR == 1 && JQ_MINOR < 7) )); then
  echo "test-turn-cost: jq $JQV — 1.7 이상이 필요함, 건너뜀"; exit 0
fi

TMP="$(mktemp -d "${TMPDIR:-/tmp}/scv-turn-cost.XXXXXX")" || exit 1
trap 'rm -rf "$TMP"' EXIT
T="$TMP/session.jsonl"

# 기록 줄 만들기 — 시각은 2026-01-01 00:<분:초.밀리초>
U()  { printf '{"type":"user","message":{"content":"%s"},"timestamp":"2026-01-01T00:%sZ"}\n' "$2" "$1"; }
A()  { printf '{"type":"assistant","message":{"content":[{"type":"text","text":"%s"}]},"timestamp":"2026-01-01T00:%sZ"}\n' "$2" "$1"; }
C()  { printf '{"type":"assistant","message":{"content":[{"type":"tool_use","id":"%s","name":"%s","input":%s}]},"timestamp":"2026-01-01T00:%sZ"}\n' "$2" "$3" "$4" "$1"; }
R()  { printf '{"type":"user","message":{"content":[{"type":"tool_result","tool_use_id":"%s","content":"%s"}]},"timestamp":"2026-01-01T00:%sZ"}\n' "$2" "$3" "$1"; }

{
  # ── 턴 1 — 준비 호출 6번(앞 묶음 5번), 다른 도구 1번
  U 00:00.000 "first SECRETWORD"
  C 00:01.000 s1 Skill '{"skill":"x:help","args":"first"}'                       # 입력 33
  R 00:02.000 s1 "ok"                                                            # 결과 2  → skill 35
  printf '{"type":"user","isMeta":true,"sourceToolUseID":"s1","message":{"content":[{"type":"text","text":"Base directory for this skill: /p/skills/help\\n\\nBODY"}]},"timestamp":"2026-01-01T00:00:03.000Z"}\n'   # 본문 첫 줄 45 + 줄바꿈 2 + 4 = 51
  C 00:04.000 r1 Read '{"file_path":"/p/protocols/help/full.md"}'                # 입력 41
  R 00:05.000 r1 "0123456789"                                                    # 결과 10 → protocol 51
  C 00:06.000 g1 Read '{"file_path":"/p/prompting/guide.md"}'                    # 입력 37
  R 00:07.000 g1 "가나다"                                                         # 결과 9(한글 3자 × 3바이트) → guide 46
  C 00:08.000 b1 Bash '{"command":"bash /p/scripts/help.sh --with-context && bash /p/scripts/model-prompting.sh register --x"}'   # 입력 103 — 도움말 스크립트와 등록을 묶은 호출은 등록 하나
  R 00:09.500 b1 "REGISTERED"                                                    # 결과 10 → register 113
  C 00:10.000 h1 Bash '{"command":"bash /p/scripts/help-state.sh mark"}'         # 입력 48
  R 00:11.000 h1 ""                                                              # 결과 0  → script 48 · 앞 묶음의 끝 = 11.0초
  C 00:12.000 o1 Bash '{"command":"ls"}'                                         # 다른 도구 — 앞 묶음이 여기서 끝난다
  R 00:13.000 o1 "x"
  C 00:20.000 j1 Bash '{"command":"bash /p/scripts/journal-append.sh --redact-only >> scv/conversations/a.md"}'   # 입력 87 — 대화 기록은 앞 묶음에 넣지 않는다
  R 00:21.000 j1 ""                                                              # 결과 0  → record 87
  A 00:22.000 "done SECRETWORD"
  # ── 턴 2 — 도구 없음
  U 01:00.000 "second"
  A 01:01.000 "answer"
  # ── 턴 3 — 준비 호출 3번(앞 묶음 2번). 한 답에 도구 둘, 곁가지 · 자동 알림 · 메타 글이 끼어 있다
  U 02:00.000 "third"
  printf '{"type":"assistant","isSidechain":true,"message":{"content":[{"type":"tool_use","id":"x3","name":"Skill","input":{"skill":"x:help"}}]},"timestamp":"2026-01-01T00:02:00.500Z"}\n'   # 곁가지 — 세지 않는다
  C 02:01.000 s3 Skill '{"skill":"help"}'                                        # 입력 16
  R 02:01.250 s3 "Launching"                                                     # 결과 9  → skill 25
  printf '{"type":"assistant","message":{"content":[{"type":"tool_use","id":"m3","name":"Bash","input":{"command":"bash /p/scripts/model-prompting.sh mark --turn 3"}},{"type":"tool_use","id":"e3","name":"Edit","input":{"file_path":"/x"}}]},"timestamp":"2026-01-01T00:02:02.000Z"}\n'   # 준비(입력 62) 다음에 다른 도구
  R 02:03.000 e3 "edited"
  R 02:04.000 m3 "ok"                                                            # 결과 2  → script 64 · 앞 묶음의 끝 = 4.0초
  printf '{"type":"user","isMeta":true,"message":{"content":"Stop hook feedback: SECRETWORD"},"timestamp":"2026-01-01T00:02:05.000Z"}\n'
  U 02:10.000 "<task-notification>SECRETWORD</task-notification>"                # 자동 알림 — 턴을 시작하지 않는다
  C 02:11.000 j3 Bash '{"command":"cat t | bash /p/scripts/journal-append.sh --redact-only >> scv/conversations/a.md"}'   # 입력 95
  R 02:12.000 j3 "ok"                                                            # 결과 2  → record 97
  # ── 턴 4 — 도구 없음
  U 03:00.000 "fourth"
  A 03:01.000 "answer"
  # ── 턴 5 — 준비 호출 2번(앞 묶음 1번). 사용자 글이 배열 꼴, 결과 없는 스킬 호출, 다른 스킬의 본문, 요약본, 깨진 줄
  printf '{"type":"user","message":{"content":[{"type":"text","text":"fifth"}]},"timestamp":"2026-01-01T00:04:00.000Z"}\n'
  C 04:01.000 s5 Skill '{"skill":"scv:help"}'                                    # 입력 20, 결과 없음 → skill 20
  printf '{"type":"user","isMeta":true,"message":{"content":"Base directory for this skill: /q/skills/help"},"timestamp":"2026-01-01T00:04:02.000Z"}\n'      # 본문 45 · 앞 묶음의 끝 = 2.0초
  printf '{"type":"user","isMeta":true,"message":{"content":"Base directory for this skill: /q/skills/helper"},"timestamp":"2026-01-01T00:04:03.000Z"}\n'    # 다른 스킬 — 세지 않는다
  printf 'this line is not json\n'
  printf '{"type":"user","isCompactSummary":true,"message":{"content":"This session is being continued SECRETWORD"},"timestamp":"2026-01-01T00:04:30.000Z"}\n'   # 요약본 — 턴을 시작하지 않는다
  C 04:31.000 j5 Bash '{"command":"bash /p/scripts/journal-append.sh --redact-only >> scv/conversations/a.md"}'   # 입력 87 — 다른 도구가 없어도 대화 기록에서 앞 묶음이 끝난다
  R 04:32.000 j5 "ok"                                                            # 결과 2  → record 89
} > "$T"

# 손으로 센 값
#   턴 1: lead 5 · prep 6 · skill 35 · body 51 · script 48 · protocol 51 · guide 46 · register 113 · record 87 · 합 431 · 11.0초
#   턴 3: lead 2 · prep 3 · skill 25 · body 0  · script 64 · protocol 0  · guide 0  · register 0   · record 97 · 합 186 · 4.0초
#   턴 5: lead 1 · prep 2 · skill 20 · body 45 · script 0  · protocol 0  · guide 0  · register 0   · record 89 · 합 154 · 2.0초
#   요약: 중앙값 lead 2 · prep 3 · 초 4. 종류마다 평균(반올림) · 중앙값 —
#     skill (35+25+20)/3 = 26.67 → 27 · 25      body (51+0+45)/3 = 32 · 45             script (48+64+0)/3 = 37.33 → 37 · 48
#     protocol 51/3 = 17 · 0                    guide 46/3 = 15.33 → 15 · 0            register 113/3 = 37.67 → 38 · 0
#     record (87+97+89)/3 = 91 · 89             total (431+186+154)/3 = 257 · 186
WANT="$(printf '%s\n' \
  $'turn\tlead\tprep\tn_skill\tn_script\tn_protocol\tn_guide\tn_register\tn_record\tb_skill\tb_body\tb_script\tb_protocol\tb_guide\tb_register\tb_record\tb_total\tsecs' \
  $'1\t5\t6\t1\t1\t1\t1\t1\t1\t35\t51\t48\t51\t46\t113\t87\t431\t11.0' \
  $'3\t2\t3\t1\t1\t0\t0\t0\t1\t25\t0\t64\t0\t0\t0\t97\t186\t4.0' \
  $'5\t1\t2\t1\t0\t0\t0\t0\t1\t20\t45\t0\t0\t0\t0\t89\t154\t2.0' \
  '' \
  $'turns\t3' \
  $'lead_calls_median\t2' \
  $'prep_calls_median\t3' \
  $'secs_median\t4' \
  $'bytes_skill\t27\t25' \
  $'bytes_body\t32\t45' \
  $'bytes_script\t37\t48' \
  $'bytes_protocol\t17\t0' \
  $'bytes_guide\t15\t0' \
  $'bytes_register\t38\t0' \
  $'bytes_record\t91\t89' \
  $'bytes_total\t257\t186')"

echo "── [T1] 턴 다섯 개 가운데 도움말을 부른 세 턴만, 손으로 센 값 그대로 ──"
GOT="$(bash "$TOOL" "$T" 2>&1)"; rc=$?
[[ $rc -eq 0 ]] && ok "종료 코드 0" || fail "종료 코드 $rc"
if [[ "$GOT" == "$WANT" ]]; then ok "출력이 손으로 센 값과 글자 그대로 같다(턴별 줄 3개 + 요약 12줄)"
else fail "출력이 다르다"; diff <(printf '%s\n' "$WANT") <(printf '%s\n' "$GOT") | head -20; fi
n_rows="$(printf '%s\n' "$GOT" | awk -F'\t' 'NF == 18 && $1 ~ /^[0-9]+$/' | wc -l | tr -d ' ')"
[[ "$n_rows" == 3 ]] && ok "턴별 줄 3개 — 도구 없는 턴 2개는 빠짐" || fail "턴별 줄 $n_rows 개"
AGAIN="$(bash "$TOOL" "$T" 2>&1)"
[[ "$GOT" == "$AGAIN" ]] && ok "같은 입력에 두 번 돌려 출력이 같다" || fail "두 번째 출력이 다르다"
printf '%s' "$GOT" | grep -q 'SECRETWORD' && fail "기록의 글이 출력에 나왔다" || ok "기록의 글은 출력에 없다(수만 낸다)"

echo "── 순수 함수 ──"
rows="$( (source "$TOOL"; scv_cost_rows < "$T") )"
[[ "$rows" == "$(printf '%s\n' "$WANT" | sed -n '2,4p')" ]] && ok "scv_cost_rows 는 턴별 줄만 낸다" || fail "scv_cost_rows: $rows"
sum="$( (source "$TOOL"; printf '%s\n' "$rows" | scv_cost_summary) )"
[[ "$sum" == "$(printf '%s\n' "$WANT" | sed -n '6,17p')" ]] && ok "scv_cost_summary 는 요약 묶음만 낸다" || fail "scv_cost_summary: $sum"
sum2="$( (source "$TOOL"; { printf '%s\n' "$WANT" | sed -n '1p'; printf '%s\n\n' "$rows"; } | scv_cost_summary) )"
[[ "$sum2" == "$sum" ]] && ok "요약은 머리 줄 · 빈 줄을 건너뛴다" || fail "머리 줄이 요약을 바꿨다"
even="$( (source "$TOOL"; printf '%s\n' "$rows" | sed -n '1,2p' | scv_cost_summary) | sed -n '2,4p' | tr '\n' ' ')"
[[ "$even" == $'lead_calls_median\t3.5 prep_calls_median\t4.5 secs_median\t7.5 ' ]] && ok "짝수 개의 중앙값은 가운데 둘의 평균" || fail "짝수 중앙값: $even"

echo "── 세지 않는 것 ──"
none() { (source "$TOOL"; scv_cost_rows) | wc -l | tr -d ' '; }
n="$( { U 00:00.000 "q"; C 00:01.000 k Skill '{"skill":"keybindings-help"}'; C 00:02.000 g Read '{"file_path":"/p/prompting/g.md"}'; } | none)"
[[ "$n" == 0 ]] && ok "다른 스킬(…-help)만 부른 턴은 줄이 없다" || fail "다른 스킬 턴: $n 줄"
n="$( { C 00:01.000 s Skill '{"skill":"x:help"}'; R 00:02.000 s "ok"; } | none)"
[[ "$n" == 0 ]] && ok "사람의 글 없이 시작한 호출은 어느 턴에도 넣지 않는다" || fail "턴 밖 호출: $n 줄"
n="$( { U 00:00.000 "<command-name>/x</command-name>"; C 00:01.000 s Skill '{"skill":"x:help"}'; U 00:02.000 "<local-command-stdout>y"; U 00:03.000 "  "; } | none)"
[[ "$n" == 0 ]] && ok "명령 줄 · 로컬 명령 출력 · 빈 글은 턴을 시작하지 않는다" || fail "명령 줄 턴: $n 줄"
r="$( { U 00:00.000 "q"; C 00:01.000 t Bash '{"command":"bash tests/test-help.sh"}'; C 00:02.000 s Skill '{"skill":"x:help"}'; } | (source "$TOOL"; scv_cost_rows) | cut -f2,3,5)"
[[ "$r" == $'0\t1\t0' ]] && ok "이름만 비슷한 스크립트(test-help.sh)는 준비가 아니다 — 그 뒤의 준비 호출은 앞 묶음에 들지 않는다" || fail "비슷한 이름: $r"
r="$( { U 00:00.000 "q"; C 00:01.000 b Bash '{"command":"bash /p/scripts/model-prompting.sh register --x"}'; R 00:02.000 b "REGISTERED"; C 00:03.000 o Bash '{"command":"ls"}'; } | (source "$TOOL"; scv_cost_rows) | cut -f2,3,4,8,17,18)"
[[ "$r" == $'1\t1\t0\t1\t71\t2.0' ]] && ok "도움말을 부르지 않고 등록만 한 턴도 줄이 된다(앞 묶음 1 · 준비 1 · 스킬 0 · 등록 1 · 입력 61 + 결과 10 = 71바이트)" || fail "등록만 한 턴: $r"
r="$( { U 00:00.000 "q"; C 00:01.000 b Bash '{"command":"bash /p/scripts/model-prompting.sh register --x"}'; C 00:02.000 g Bash '{"command":"cat /p/prompting/g.md | head -150"}'; C 00:03.000 h Bash '{"command":"cat /p/protocols/help/x.md"}'; C 00:04.000 m Bash '{"command":"bash /p/scripts/model-prompting.sh --help"}'; } | (source "$TOOL"; scv_cost_rows) | cut -f3,6,7,8)"
[[ "$r" == $'3\t1\t1\t1' ]] && ok "셸로 읽은 가이드 · 규약도 준비로 센다 — 등록 스크립트 이름(model-prompting.sh)만으로는 가이드가 아니다" || fail "셸로 읽은 가이드: $r"
r="$( { U 00:00.000 "q"; C 00:01.000 g Bash '{"command":"bash /p/scripts/model-prompting.sh guide --model m"}'; C 00:02.000 b Bash '{"command":"bash /p/scripts/model-prompting.sh mark --model m; bash /p/scripts/model-prompting.sh register --x"}'; } | (source "$TOOL"; scv_cost_rows) | cut -f2,3,5,8)"
[[ "$r" == $'2\t2\t1\t1' ]] && ok "가이드 경로를 받는 호출(model-prompting.sh guide)은 도움말 스크립트로 센다 — 읽음 표시와 등록을 묶은 호출은 등록 하나" || fail "가이드 경로 받기: $r"
r="$( { U 00:00.000 "q"; C 00:01.000 s Skill '{"skill":"x:help"}'; } | sed 's/"timestamp":"[^"]*"/"timestamp":"?"/' | (source "$TOOL"; scv_cost_rows) | cut -f18)"
[[ "$r" == "-" ]] && ok "시각을 못 읽으면 초는 '-'" || fail "시각 없음: $r"

echo "── 입구 ──"
bash "$TOOL" >/dev/null 2>&1; [[ $? -eq 2 ]] && ok "인자 없음 → 2" || fail "인자 없음"
bash "$TOOL" "$TMP/none.jsonl" >/dev/null 2>&1; [[ $? -eq 1 ]] && ok "없는 파일 → 1" || fail "없는 파일"
: > "$TMP/empty.jsonl"
e="$(bash "$TOOL" "$TMP/empty.jsonl" 2>&1 | sed -n '3p')"
[[ "$e" == $'turns\t0' ]] && ok "빈 기록 → turns 0" || fail "빈 기록: $e"

echo "test-turn-cost: PASS=$PASS FAIL=$FAIL"
(( FAIL == 0 ))
