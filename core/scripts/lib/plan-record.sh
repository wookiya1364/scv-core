#!/usr/bin/env bash
# lib/plan-record.sh — 에이전트가 코드를 고친 일에 계획 기록이 있고 다른 에이전트가 맞다고 확인했는지 가르는 순수부.
# 효과(끝 훅 입력 · 장부 · 계획 글 · 바뀐 파일 읽기, 장부 · 계획 줄 쓰기)는 scripts/lead.sh 의 stop-check.
# 계획 20261222-wookiya1364-plan-code-match.
#
#   scv_pr_files   기록 글 · 에이전트    → 그 에이전트의 기록 줄이 가리킨 파일들(한 줄에 하나)
#   scv_pr_diff    바뀐 파일들 · 가리킨 파일들 → "빠짐: …" · "남음: …" 두 줄(없으면 빈 칸)
#   scv_pr_verdict 바뀐 수 · 빠진 수 · 남은 수 · 확인 · 되돌린 횟수 · 한도 → pass | back-record | back-verify | verify | unmatched
#   scv_pr_read    확인 에이전트의 마지막 글 · 번호 → 맞음 | 다름 | 빈 글
#   scv_pr_receipt 날짜 · 에이전트 · 받은 말 → 접수 줄 글
#   scv_pr_verify_text 번호 · 빠짐 · 남음 · 기록 파일 → 확인 에이전트에게 줄 글
#
# 기록 줄의 모양(계획의 변경 이력 안): 줄머리 "- **날짜 갈래** — 글" 다음 줄들에 "  - 에이전트: 이름" · "  - 파일: 경로, 경로".

# @deterministic
# 역할: 계획 글의 변경 이력에서 그 에이전트의 기록 줄이 "파일:" 로 가리킨 경로를 모은다 — 같은 경로는 한 번만, 먼저 나온 차례대로
# 종류: 조립/plan-record
# 예: $'- **2026-12-22 진행** — 한 일\n  - 에이전트: A1\n  - 파일: a.js, b.css\n- **2026-12-22 진행** — 남의 일\n  - 에이전트: B2\n  - 파일: z.js' A1 → $'a.js\nb.css'
# 예: $'- **2026-12-22 진행** — 한 일\n  - 에이전트: A1\n  - 파일: a.js\n- **2026-12-22 진행** — 또\n  - 에이전트: A1\n  - 파일: a.js, c.js' A1 → $'a.js\nc.js'
# 예: $'- **2026-12-22 진행** — 한 일\n  - 파일: a.js' A1 → ""
# 예: "" A1 → ""
# 예: "x" "" → ""
scv_pr_files() {
  local text="${1:-}" agent="${2:-}"
  [[ -n "$text" && -n "$agent" ]] || return 0
  printf '%s\n' "$text" | LC_ALL=C awk -v agent="$agent" '
    function flush(   i, n, p, parts) {
      if (mine) { n = split(files, parts, ","); for (i = 1; i != n + 1; i++) { p = parts[i]; gsub(/^[ \t]+|[ \t]+$/, "", p); if (p != "" && !(p in seen)) { seen[p] = 1; order[++cnt] = p } } }
      mine = 0; files = ""
    }
    /^- \*\*/ { flush(); next }
    /^  - 에이전트: / { v = substr($0, length("  - 에이전트: ") + 1); gsub(/[ \t]+$/, "", v); if (v == agent) mine = 1; next }
    /^  - 파일: / { files = files (files == "" ? "" : ",") substr($0, length("  - 파일: ") + 1); next }
    END { flush(); for (i = 1; i != cnt + 1; i++) print order[i] }'
}

# @deterministic
# 역할: 실제로 바뀐 파일과 기록이 가리킨 파일을 맞댄다 — 바뀌었는데 안 가리킨 것은 "빠짐", 가리켰는데 안 바뀐 것은 "남음". 계획 폴더(scv/) 아래 파일은 어느 쪽에서도 세지 않는다
# 종류: 판정/plan-record
# 예: $'a\nb\nc' $'a\nd' → $'빠짐: b, c\n남음: d'
# 예: $'a\nb' $'a\nb' → ""
# 예: $'a\nscv/x.md' "a" → ""
# 예: "" "d" → "남음: d"
# 예: "a" "" → "빠짐: a"
scv_pr_diff() {
  local changed="${1:-}" named="${2:-}"
  SCV_PR_CHANGED="$changed" SCV_PR_NAMED="$named" LC_ALL=C awk '
    function keep(p) { return p != "" && p !~ /^scv\// && p !~ /\/scv\// }
    function list(order, n,   i, s) { s = ""; for (i = 1; i != n + 1; i++) s = s (s == "" ? "" : ", ") order[i]; return s }
    BEGIN {
      changed = ENVIRON["SCV_PR_CHANGED"]; named = ENVIRON["SCV_PR_NAMED"]
      n1 = split(changed, c, "\n"); for (i = 1; i != n1 + 1; i++) if (keep(c[i])) { inc[c[i]] = 1 }
      n2 = split(named, d, "\n");   for (i = 1; i != n2 + 1; i++) if (keep(d[i])) { inn[d[i]] = 1 }
      for (i = 1; i != n1 + 1; i++) if (keep(c[i]) && !(c[i] in inn) && !(c[i] in sm)) { sm[c[i]] = 1; m[++mc] = c[i] }
      for (i = 1; i != n2 + 1; i++) if (keep(d[i]) && !(d[i] in inc) && !(d[i] in se)) { se[d[i]] = 1; e[++ec] = d[i] }
      if (mc != 0) print "빠짐: " list(m, mc)
      if (ec != 0) print "남음: " list(e, ec)
    }'
}

# @pure
# 역할: 끝 훅이 낼 판정을 정한다 — 바뀐 파일이 없으면 pass, 기록과 파일이 안 맞으면 back-record, 맞는데 확인이 없으면 verify, 확인이 다름이면 back-verify, 확인이 맞음이면 pass. 되돌린 횟수가 한도에 닿았으면 pass 가 아닌 모든 판정은 unmatched
# 종류: 판정/plan-record
# 예: 0 0 0 "" 0 2 → "pass"
# 예: 3 1 0 "" 0 2 → "back-record"
# 예: 3 0 1 "" 1 2 → "back-record"
# 예: 3 1 0 "" 2 2 → "unmatched"
# 예: 3 0 0 "" 0 2 → "verify"
# 예: 3 0 0 "" 2 2 → "unmatched"
# 예: 3 0 0 맞음 2 2 → "pass"
# 예: 3 0 0 다름 1 2 → "back-verify"
# 예: 3 0 0 다름 2 2 → "unmatched"
# 예: x 0 0 "" 0 2 → "pass"
scv_pr_verdict() {
  local changed="${1:-0}" missing="${2:-0}" extra="${3:-0}" verify="${4:-}" backs="${5:-0}" cap="${6:-2}" bad=""
  [[ "$changed" =~ ^[0-9]+$ && "$changed" -gt 0 ]] || { printf 'pass'; return 0; }
  [[ "$missing" =~ ^[0-9]+$ ]] || missing=0
  [[ "$extra" =~ ^[0-9]+$ ]] || extra=0
  [[ "$backs" =~ ^[0-9]+$ ]] || backs=0
  [[ "$cap" =~ ^[0-9]+$ ]] || cap=2
  if [[ "$missing" -gt 0 || "$extra" -gt 0 ]]; then bad="back-record"
  elif [[ "$verify" == "맞음" ]]; then printf 'pass'; return 0
  elif [[ "$verify" == "다름" ]]; then bad="back-verify"
  else bad="verify"; fi
  if [[ "$backs" -ge "$cap" ]]; then printf 'unmatched'; else printf '%s' "$bad"; fi
}

# @pure
# 역할: 확인 에이전트의 마지막 글에서 판정을 읽는다 — 글머리가 "확인: 맞음 번호" 또는 "확인: 다름 번호" 이고 번호가 같은 줄만 센다(인용 · 들여쓴 줄 · 다른 번호는 안 센다). 여럿이면 마지막 줄
# 종류: 판정/plan-record
# 예: $'조사했다\n확인: 맞음 n7' n7 → "맞음"
# 예: $'확인: 맞음 n7\n확인: 다름 n7' n7 → "다름"
# 예: $'확인: 맞음 n8' n7 → ""
# 예: $'  확인: 맞음 n7' n7 → ""
# 예: $'> 확인: 맞음 n7' n7 → ""
# 예: "" n7 → ""
# 예: "확인: 맞음 n7" "" → ""
scv_pr_read() {
  local text="${1:-}" nonce="${2:-}" line out="" word rest
  [[ -n "$text" && -n "$nonce" ]] || return 0
  while IFS= read -r line; do
    [[ "$line" == "확인: "* ]] || continue
    rest="${line#확인: }"; word="${rest%% *}"; rest="${rest#"$word"}"; rest="${rest# }"
    [[ "$rest" == "$nonce" ]] || continue
    case "$word" in 맞음|다름) out="$word" ;; esac
  done <<< "$text"
  printf '%s' "$out"
}

# @pure
# 역할: 말을 넘겼을 때 계획의 변경 이력에 넣을 접수 줄 글을 만든다 — 받은 말은 한 줄로 줄여 앞 80자만 싣는다
# 종류: 조립/plan-record
# 예: 2026-12-22 A1 "색을 바꿔 줘" → $'- **2026-12-22 접수** — 색을 바꿔 줘\n  - 에이전트: A1'
# 예: 2026-12-22 A1 $'두 줄\n이다' → $'- **2026-12-22 접수** — 두 줄 이다\n  - 에이전트: A1'
# 예: 2026-12-22 "" "x" → ""
# 예: "" A1 "x" → ""
# 예: 2026-12-22 A1 "" → ""
scv_pr_receipt() {
  local day="${1:-}" agent="${2:-}" said="${3:-}"
  [[ -n "$day" && -n "$agent" ]] || return 0
  said="${said//$'\n'/ }"; said="${said//$'\t'/ }"
  said="${said#"${said%%[![:space:]]*}"}"; said="${said%"${said##*[![:space:]]}"}"
  [[ -n "$said" ]] || return 0
  printf -- '- **%s 접수** — %s\n  - 에이전트: %s' "$day" "${said:0:80}" "$agent"
}

# @pure
# 역할: 고친 에이전트가 확인 에이전트에게 줄 글을 만든다 — 번호 · 맞댄 결과 · 읽을 곳을 싣고, 판정을 마지막 줄 "확인: 맞음 번호" 또는 "확인: 다름 번호" 로 쓰게 한다. 고친 에이전트의 설명이 아니라 차이를 직접 읽게 한다
# 종류: 조립/plan-record
# 예: n7 "" "" "" → $'[SCV 확인 n7] 다른 에이전트로서 아래 일이 맞는지 본다. 고친 에이전트의 설명을 믿지 말고, 계획의 변경 이력 줄과 고친 파일의 실제 차이(바뀐 줄 목록이나 파일)를 직접 읽어 줄의 뜻과 변경이 맞는지 판단한다.\n마지막 줄을 글머리 없이 꼭 이 모양으로 쓴다 — 확인: 맞음 n7  또는  확인: 다름 n7 (다르면 그 위에 까닭을 쓴다).'
# 예: "" "" "" "" → ""
scv_pr_verify_text() {
  local nonce="${1:-}" missing="${2:-}" extra="${3:-}" files="${4:-}"
  [[ -n "$nonce" ]] || return 0
  printf '%s\n' "[SCV 확인 $nonce] 다른 에이전트로서 아래 일이 맞는지 본다. 고친 에이전트의 설명을 믿지 말고, 계획의 변경 이력 줄과 고친 파일의 실제 차이(바뀐 줄 목록이나 파일)를 직접 읽어 줄의 뜻과 변경이 맞는지 판단한다."
  [[ -z "$files" ]] || printf '%s\n' "읽을 파일: $files"
  [[ -z "$missing" ]] || printf '%s\n' "$missing"
  [[ -z "$extra" ]] || printf '%s\n' "$extra"
  printf '%s' "마지막 줄을 글머리 없이 꼭 이 모양으로 쓴다 — 확인: 맞음 $nonce  또는  확인: 다름 $nonce (다르면 그 위에 까닭을 쓴다)."
}
