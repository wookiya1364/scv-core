#!/usr/bin/env bash
# lib/fan-out.sh — 계획 하나를 여러 판으로 만들어 하나를 고른다: 판 이름 · 거르기 · 한 화면 · 버린 기록의 순수부.
#
# 흐름(양 끝만 바깥을 만진다 — fan-out.sh · work.sh):
#   계획의 판 수 → scv_fanout_count → scv_fanout_names                              (work.sh 가 판 줄로 싣는다)
#   판마다 확인을 돌린 결과 → scv_fanout_row → scv_fanout_filter → scv_fanout_board   (fan-out.sh board)
#   고른 이름 → scv_fanout_verdicts → scv_fanout_lines · _discarded · _decision      (fan-out.sh pick)
#
# 줄 모양: 칸은 \x1f 로, 한 칸 안의 여러 줄(증거)은 \x1e 로 가른다 — 탭은 read 가 공백으로 보아 빈 칸을 삼킨다.
#   확인 결과 줄: 이름 · 접근 한 줄 · 종료 코드 · 까닭(확인 출력의 마지막 글 줄) · 증거
#   판정 줄:      live(살아 있음) | keep(고름) | kill(고르지 않음) | drop(확인에서 떨어짐) · 이름 · 까닭 · 접근 한 줄
# 꺾쇠는 변수로 적는다 — 순수성 검사가 꺾쇠를 파일 읽기 · 쓰기와 가르지 못한다.

# shellcheck source=text.sh
declare -F scv_html_escape >/dev/null 2>&1 || source "${BASH_SOURCE[0]%/*}/text.sh"

# @pure
# 역할: 계획에 적힌 판 수(variants 값)로 나란히 만들 판 수를 정한다 — 숫자가 아니거나 2보다 작으면 0(여러 판 없음), 10보다 크면 10
# 종류: 판정/fanout
# 예: "3" → "3"
# 예: "1" → "0"
# 예: "" → "0"
# 예: "100" → "10"
# 예: "3 # 판 셋" → "3"
# 예: "셋" → "0"
scv_fanout_count() {
  local v="${1:-}"
  [[ "$v" =~ ^([0-9]{1,4})([[:space:]]+#.*)?$ ]] || { printf '0'; return 0; }
  v=$(( 10#${BASH_REMATCH[1]} ))
  (( v >= 2 )) || v=0
  (( v > 10 )) && v=10
  printf '%s' "$v"
}

# @pure
# 역할: 계획 이름 · 판 수 · 접근 줄들로 판마다 "이름 · 가지 · 접근 한 줄"(칸은 \x1f) 줄을 만든다 — 이름이 곧 판 폴더 이름, 접근이 모자란 판은 빈 칸
# 종류: 조립/fanout
# 예: greet 2 $'짧게\n길게' → $'v1\x1fvariant/greet/v1\x1f짧게\nv2\x1fvariant/greet/v2\x1f길게'
# 예: s 2 "짧게" → $'v1\x1fvariant/s/v1\x1f짧게\nv2\x1fvariant/s/v2\x1f'
# 예: s 0 "a" → ""
scv_fanout_names() {
  local slug="${1:-}" n="${2:-0}" hints="${3:-}" U=$'\x1f' nl=$'\n' i=1 hint out=""
  [[ "$n" =~ ^[0-9]+$ ]] || return 0
  {
    while (( i <= n )); do
      hint=""; IFS= read -r hint || true
      out+="${out:+$nl}v$i${U}variant/$slug/v$i${U}${hint//$U/ }"
      i=$(( i + 1 ))
    done
  } <<< "$hints"
  printf '%s' "$out"
}

# @pure
# 역할: 판 하나의 확인 결과를 한 줄로 만든다 — 까닭은 확인 출력의 마지막 글 줄(200자까지), 증거는 앞 20줄을 \x1e 로 이음, 숫자가 아닌 종료 코드는 1
# 종류: 조립/fanout
# 예: v1 "짧게" 0 $'시작\n한 줄을 냄\n' "안녕" → $'v1\x1f짧게\x1f0\x1f한 줄을 냄\x1f안녕'
# 예: v2 h 1 "  빈 줄을 냄  " $'a\nb' → $'v2\x1fh\x1f1\x1f빈 줄을 냄\x1fa\x1eb'
# 예: v9 "" "?" "" "" → $'v9\x1f\x1f1\x1f\x1f'
scv_fanout_row() {
  local name="${1:-}" hint="${2:-}" rc="${3:-}" out="${4:-}" ev="${5:-}" U=$'\x1f' R=$'\x1e' line t msg="" e="" n=0
  [[ "$rc" =~ ^[0-9]+$ ]] || rc=1
  hint="${hint//$U/ }"; out="${out//$U/ }"; out="${out//$R/ }"; ev="${ev//$U/ }"; ev="${ev//$R/ }"
  while IFS= read -r line; do
    t="${line#"${line%%[![:space:]]*}"}"; t="${t%"${t##*[![:space:]]}"}"
    [[ -n "$t" ]] && msg="$t"
  done <<< "$out"
  while IFS= read -r line && (( n < 20 )); do
    (( n > 0 )) && e+="$R"
    e+="$line"; n=$(( n + 1 ))
  done <<< "$ev"
  printf '%s' "$name$U$hint$U$rc$U${msg:0:200}$U$e"
}

# @pure
# 역할: 확인 결과 줄들에서 통과한 판(pass — 종료 코드 0)이나 떨어진 판(fail)의 줄만 고른다
# 종류: 고르기/fanout
# 예: pass $'v1\x1fa\x1f0\x1fok\x1fe\nv2\x1fb\x1f1\x1f빈 줄\x1f' → $'v1\x1fa\x1f0\x1fok\x1fe'
# 예: fail $'v1\x1fa\x1f0\x1fok\x1fe\nv2\x1fb\x1f1\x1f빈 줄\x1f' → $'v2\x1fb\x1f1\x1f빈 줄\x1f'
# 예: pass "" → ""
scv_fanout_filter() {
  local want="${1:-pass}" rows="${2:-}" U=$'\x1f' nl=$'\n' line name hint rc rest out="" got
  while IFS= read -r line; do
    IFS="$U" read -r name hint rc rest <<< "$line"
    [[ -n "$name" ]] || continue
    got=fail; [[ "$rc" == 0 ]] && got=pass
    [[ "$got" == "$want" ]] && out+="${out:+$nl}$line"
  done <<< "$rows"
  printf '%s' "$out"
}

# @pure
# 역할: 확인 결과 줄들과 고른 이름으로 판마다 판정 줄을 낸다 — 고르기 전("")은 live · drop, 고른 뒤는 keep · kill · drop, none 은 아무것도 남기지 않음. 살아남지 못한 이름을 고르면 출력 없이 실패 1
# 종류: 판정/fanout
# 예: $'v1\x1fa\x1f0\x1fok\x1f\nv2\x1fb\x1f1\x1f빈 줄\x1f' "" → $'live\x1fv1\x1f확인 통과\x1fa\ndrop\x1fv2\x1f확인 실패 — 빈 줄\x1fb'
# 예: $'v1\x1fa\x1f0\x1fok\x1f\nv3\x1fc\x1f0\x1fok\x1f' v3 → $'kill\x1fv1\x1f고르지 않음\x1fa\nkeep\x1fv3\x1f고름\x1fc'
# 예: $'v1\x1fa\x1f0\x1fok\x1f' none → $'kill\x1fv1\x1f고르지 않음\x1fa'
# 예: $'v2\x1fb\x1f1\x1f빈 줄\x1f' v2 → [1]
scv_fanout_verdicts() {
  local rows="${1:-}" pick="${2:-}" U=$'\x1f' nl=$'\n' name hint rc msg ev out="" found=0 word why
  while IFS="$U" read -r name hint rc msg ev; do
    [[ -n "$name" ]] || continue
    if [[ "$rc" != 0 ]]; then word=drop; why="확인 실패 — ${msg:-종료 코드 $rc}"
    elif [[ -z "$pick" ]]; then word=live; why="확인 통과"
    elif [[ "$name" == "$pick" ]]; then word=keep; why="고름"; found=1
    else word=kill; why="고르지 않음"; fi
    out+="${out:+$nl}$word$U$name$U$why$U$hint"
  done <<< "$rows"
  [[ -z "$pick" || "$pick" == none || $found -eq 1 ]] || return 1
  printf '%s' "$out"
}

# @pure
# 역할: 판정 줄들을 사람과 호스트가 읽는 줄로 바꾼다 — "LIVE|KEEP|KILL: 이름 — 까닭 (접근 한 줄)", 확인에서 떨어진 판도 KILL
# 종류: 조립/fanout
# 예: $'kill\x1fv1\x1f고르지 않음\x1fa\ndrop\x1fv2\x1f확인 실패 — 빈 줄\x1fb\nkeep\x1fv3\x1f고름\x1f' → $'KILL: v1 — 고르지 않음 (a)\nKILL: v2 — 확인 실패 — 빈 줄 (b)\nKEEP: v3 — 고름'
# 예: $'live\x1fv1\x1f확인 통과\x1fa' → "LIVE: v1 — 확인 통과 (a)"
# 예: "" → ""
scv_fanout_lines() {
  local v="${1:-}" U=$'\x1f' nl=$'\n' word name why hint out="" tag
  while IFS="$U" read -r word name why hint; do
    case "$word" in live) tag=LIVE ;; keep) tag=KEEP ;; kill|drop) tag=KILL ;; *) continue ;; esac
    out+="${out:+$nl}$tag: $name — $why${hint:+ ($hint)}"
  done <<< "$v"
  printf '%s' "$out"
}

# @pure
# 역할: 판정 줄들에서 버린 판(kill · drop)을 결정 기록의 '버린 대안' 한 줄로 잇는다 — "이름(접근) — 까닭; …"
# 종류: 조립/fanout
# 예: $'kill\x1fv1\x1f고르지 않음\x1fa\ndrop\x1fv2\x1f확인 실패 — 빈 줄\x1fb\nkeep\x1fv3\x1f고름\x1fc' → "v1(a) — 고르지 않음; v2(b) — 확인 실패 — 빈 줄"
# 예: $'keep\x1fv1\x1f고름\x1fa' → ""
scv_fanout_discarded() {
  local v="${1:-}" U=$'\x1f' word name why hint out=""
  while IFS="$U" read -r word name why hint; do
    [[ "$word" == kill || "$word" == drop ]] || continue
    out+="${out:+; }$name${hint:+($hint)} — $why"
  done <<< "$v"
  printf '%s' "$out"
}

# @pure
# 역할: 계획 제목 · 판정 줄들 · 사람이 적은 까닭으로 결정 기록의 제목 · 판정 · 근거 세 줄을 만든다 — 고른 판이 있으면 adopted, 없으면 not-needed
# 종류: 조립/fanout
# 예: "인사말" $'kill\x1fv1\x1f고르지 않음\x1fa\ndrop\x1fv2\x1f확인 실패 — 빈 줄\x1fb\nkeep\x1fv3\x1f고름\x1fc' "" → $'인사말 — 판 v3 고름\nadopted\n판 3개를 나란히 만들어 계획의 확인으로 걸렀다(통과 2 · 탈락 1). 사람이 고른 판: v3(c).'
# 예: "인사말" $'kill\x1fv1\x1f고르지 않음\x1f' "길다" → $'인사말 — 고른 판 없음\nnot-needed\n판 1개를 나란히 만들어 계획의 확인으로 걸렀다(통과 1 · 탈락 0). 사람이 고른 판: 없음. 까닭: 길다'
scv_fanout_decision() {
  local title="${1:-}" v="${2:-}" say="${3:-}" U=$'\x1f' word name why hint total=0 failed=0 kept="" khint="" text
  while IFS="$U" read -r word name why hint; do
    [[ -n "$name" ]] || continue
    total=$(( total + 1 ))
    [[ "$word" == drop ]] && failed=$(( failed + 1 ))
    [[ "$word" == keep ]] && { kept="$name"; khint="$hint"; }
  done <<< "$v"
  text="판 ${total}개를 나란히 만들어 계획의 확인으로 걸렀다(통과 $(( total - failed )) · 탈락 $failed). 사람이 고른 판: "
  if [[ -n "$kept" ]]; then
    printf '%s\n%s\n%s' "$title — 판 $kept 고름" adopted "$text$kept${khint:+($khint)}.${say:+ 까닭: $say}"
  else
    printf '%s\n%s\n%s' "$title — 고른 판 없음" not-needed "${text}없음.${say:+ 까닭: $say}"
  fi
}

# @pure
# 역할: 제목 · 확인을 통과한 판의 줄들 · 만든 판 수로 한 화면(HTML 글 하나, 휴대폰 너비 · 밝은 화면 · 어두운 화면)을 만든다 — 판마다 접근 · 확인 결과 · 증거, 떨어진 판은 수만 적는다
# 종류: 조립/fanout
# <제목> <확인 결과 줄들> <만든 판 수> → HTML 글. 종료 코드가 0 이 아닌 줄은 넘겨도 그리지 않는다. 만든 판이 없으면(0) 빈 값. 같은 입력이면 바이트까지 같은 글.
# 예: "t" "" 0 → ""
scv_fanout_board() {
  local title="${1:-}" rows="${2:-}" total="${3:-0}" U=$'\x1f' R=$'\x1e' nl=$'\n' L=$'\x3c' G=$'\x3e'
  local name hint rc msg ev cards="" live=0 gone sum foot=""
  [[ "$total" =~ ^[1-9][0-9]*$ ]] || return 0
  while IFS="$U" read -r name hint rc msg ev; do
    [[ -n "$name" && "$rc" == 0 ]] || continue
    live=$(( live + 1 ))
    cards+="${L}article class=\"card\"${G}${L}h2${G}$(scv_html_escape "$name")${L}/h2${G}"
    cards+="${L}p class=\"hint\"${G}$(scv_html_escape "${hint:-접근을 적지 않음}")${L}/p${G}"
    cards+="${L}p class=\"ok\"${G}확인 통과${msg:+ — $(scv_html_escape "$msg")}${L}/p${G}"
    cards+="${L}p class=\"lab\"${G}증거${L}/p${G}${L}pre${G}$(scv_html_escape "${ev:-(증거 없음)}")${L}/pre${G}${L}/article${G}$nl"
  done <<< "$rows"
  cards="${cards//$R/$nl}"
  gone=$(( total - live )); (( gone < 0 )) && gone=0
  if (( live == 0 )); then sum="살아남은 판이 없다 — 판 ${total}개가 모두 계획의 확인에서 떨어졌다."
  elif (( gone == 0 )); then sum="판 ${live}개가 모두 계획의 확인을 통과했다."
  else sum="판 ${total}개 가운데 ${gone}개는 계획의 확인에서 떨어져 여기에 없다. 살아남은 ${live}개를 보인다."; fi
  (( live > 0 )) && foot="${L}p class=\"foot\"${G}하나를 고르면 나머지는 버리고, 버린 까닭을 결정 기록에 남긴다.${L}/p${G}$nl"
  printf '%s\n' "${L}!doctype html${G}"
  printf '%s\n' "${L}html lang=\"ko\"${G}${L}head${G}${L}meta charset=\"utf-8\"${G}${L}meta name=\"viewport\" content=\"width=device-width, initial-scale=1\"${G}"
  printf '%s\n' "${L}title${G}판 고르기 — $(scv_html_escape "$title")${L}/title${G}" "${L}style${G}"
  printf '%s\n' ':root{color-scheme:light dark;--bg:#fcfcfb;--fg:#0b0b0b;--sub:#52514e;--card:#fff;--line:#e3e2de;--ok:#1a7f37;--code:#f3f2ee}'
  printf '%s\n' '@media (prefers-color-scheme:dark){:root{--bg:#141413;--fg:#f2f1ed;--sub:#a8a7a2;--card:#1e1e1c;--line:#34332f;--ok:#56d364;--code:#262623}}'
  printf '%s\n' '*{box-sizing:border-box}'
  printf '%s\n' 'body{margin:0;padding:24px 16px;background:var(--bg);color:var(--fg);font:16px/1.6 -apple-system,"Apple SD Gothic Neo","Noto Sans KR",system-ui,sans-serif}'
  printf '%s\n' 'main{max-width:760px;margin:0 auto}' 'h1{font-size:20px;line-height:1.35;margin:0 0 6px}'
  printf '%s\n' '.sum,.foot{color:var(--sub);margin:0 0 20px}' '.foot{font-size:14px;margin:20px 0 0}'
  printf '%s\n' '.cards{display:grid;gap:12px;grid-template-columns:repeat(auto-fit,minmax(260px,1fr))}'
  printf '%s\n' '.card{background:var(--card);border:1px solid var(--line);border-radius:12px;padding:16px;min-width:0}'
  printf '%s\n' '.card h2{font-size:18px;margin:0}' '.hint{color:var(--sub);margin:0 0 12px}'
  printf '%s\n' '.ok{color:var(--ok);font-weight:600;margin:0 0 10px}' '.lab{font-size:13px;color:var(--sub);margin:0 0 4px}'
  printf '%s\n' 'pre{margin:0;padding:10px 12px;background:var(--code);border-radius:8px;white-space:pre-wrap;word-break:break-word;font:14px/1.5 ui-monospace,Menlo,monospace}'
  printf '%s\n' "${L}/style${G}${L}/head${G}${L}body${G}${L}main${G}"
  printf '%s\n' "${L}h1${G}$(scv_html_escape "$title")${L}/h1${G}" "${L}p class=\"sum\"${G}$sum${L}/p${G}"
  (( live > 0 )) && printf '%s\n%s%s\n%s' "${L}section class=\"cards\"${G}" "$cards" "${L}/section${G}" "$foot"
  printf '%s\n' "${L}/main${G}${L}/body${G}${L}/html${G}"
}
