# 조립/fanout — 조각을 받아 정해진 모양의 글을 만든다 — 줄 · 표 · 메시지

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 6개.

### scv_fanout_board
- 역할: 제목 · 확인을 통과한 시안의 줄들 · 만든 시안 수로 한 화면(HTML 글 하나, 휴대폰 너비 · 밝은 화면 · 어두운 화면)을 만든다 — 시안마다 접근 · 확인 결과 · 든 값(있을 때만) · 증거(글 · 그림), 떨어진 시안은 수만 적는다
- 위치: scripts/lib/fan-out.sh · @pure · sh
- 예: `"t" "" 0 → ""`

### scv_fanout_decision
- 역할: 계획 제목 · 판정 줄들 · 사람이 적은 까닭으로 결정 기록의 제목 · 판정 · 근거 세 줄을 만든다 — 고른 시안이 있으면 adopted, 없으면 not-needed
- 위치: scripts/lib/fan-out.sh · @pure · sh
- 예: `"인사말" $'kill\x1fv1\x1f고르지 않음\x1fa\ndrop\x1fv2\x1f확인 실패 — 빈 줄\x1fb\nkeep\x1fv3\x1f고름\x1fc' "" → $'인사말 — 시안 v3 고름\nadopted\n시안 3개를 나란히 만들어 계획의 확인으로 걸렀다(통과 2 · 탈락 1). 사람이 고른 시안: v3(c).'`
- 예: `"인사말" $'kill\x1fv1\x1f고르지 않음\x1f' "길다" → $'인사말 — 고른 시안 없음\nnot-needed\n시안 1개를 나란히 만들어 계획의 확인으로 걸렀다(통과 1 · 탈락 0). 사람이 고른 시안: 없음. 까닭: 길다'`

### scv_fanout_discarded
- 역할: 판정 줄들에서 버린 시안(kill · drop)을 결정 기록의 '버린 대안' 한 줄로 잇는다 — "이름(접근) — 까닭; …"
- 위치: scripts/lib/fan-out.sh · @pure · sh
- 예: `$'kill\x1fv1\x1f고르지 않음\x1fa\ndrop\x1fv2\x1f확인 실패 — 빈 줄\x1fb\nkeep\x1fv3\x1f고름\x1fc' → "v1(a) — 고르지 않음; v2(b) — 확인 실패 — 빈 줄"`
- 예: `$'keep\x1fv1\x1f고름\x1fa' → ""`

### scv_fanout_lines
- 역할: 판정 줄들을 사람과 호스트가 읽는 줄로 바꾼다 — "LIVE|KEEP|KILL: 이름 — 까닭 (접근 한 줄)", 확인에서 떨어진 시안도 KILL
- 위치: scripts/lib/fan-out.sh · @pure · sh
- 예: `$'kill\x1fv1\x1f고르지 않음\x1fa\ndrop\x1fv2\x1f확인 실패 — 빈 줄\x1fb\nkeep\x1fv3\x1f고름\x1f' → $'KILL: v1 — 고르지 않음 (a)\nKILL: v2 — 확인 실패 — 빈 줄 (b)\nKEEP: v3 — 고름'`
- 예: `$'live\x1fv1\x1f확인 통과\x1fa' → "LIVE: v1 — 확인 통과 (a)"`
- 예: `"" → ""`

### scv_fanout_names
- 역할: 계획 이름 · 시안 수 · 접근 줄들로 시안마다 "이름 · 가지 · 접근 한 줄"(칸은 \x1f) 줄을 만든다 — 이름이 곧 시안 폴더 이름, 접근이 모자란 시안은 빈 칸
- 위치: scripts/lib/fan-out.sh · @pure · sh
- 예: `greet 2 $'짧게\n길게' → $'v1\x1fvariant/greet/v1\x1f짧게\nv2\x1fvariant/greet/v2\x1f길게'`
- 예: `s 2 "짧게" → $'v1\x1fvariant/s/v1\x1f짧게\nv2\x1fvariant/s/v2\x1f'`
- 예: `s 0 "a" → ""`

### scv_fanout_row
- 역할: 시안 하나의 확인 결과를 한 줄로 만든다 — 까닭은 확인 출력의 마지막 글 줄(200자까지), 증거는 앞 20줄을 \x1e 로 이음, 숫자가 아닌 종료 코드는 1, 든 값 · 증거 그림은 있을 때만 칸을 붙임
- 위치: scripts/lib/fan-out.sh · @pure · sh
- 예: `v1 "짧게" 0 $'시작\n한 줄을 냄\n' "안녕" → $'v1\x1f짧게\x1f0\x1f한 줄을 냄\x1f안녕'`
- 예: `v2 h 1 "  빈 줄을 냄  " $'a\nb' → $'v2\x1fh\x1f1\x1f빈 줄을 냄\x1fa\x1eb'`
- 예: `v9 "" "?" "" "" → $'v9\x1f\x1f1\x1f\x1f'`
- 예: `v1 h 0 ok e "270000 312" → $'v1\x1fh\x1f0\x1fok\x1fe\x1f270000 312'`
- 예: `v1 h 0 ok e "" evidence.png → $'v1\x1fh\x1f0\x1fok\x1fe\x1f\x1fevidence.png'`
