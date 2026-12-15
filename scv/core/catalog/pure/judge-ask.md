# 판정/ask — 입력을 보고 예/아니오나 판정 이름 하나를 낸다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 5개.

### scv_ask_midwork
- 역할: 일하는 중에 나온 질문 도구 호출을 거절할지 정한다 — 처음과 끝만 묻는 방식에서, 이번 요청이 이미 파일을 바꿨고 아직 거절한 적이 없을 때만 거절
- 위치: scripts/lib/choices.sh · @pure · sh
- 예: `ends 3 0 → "deny"`
- 예: `ends 3 1 → "allow"`
- 예: `ends 0 0 → "allow"`
- 예: `all 3 0 → "allow"`
- 예: `ends x 0 → "allow"`

### scv_ask_mode
- 역할: 묻기 모드 설정 값을 all · ends 로 가른다 — every(대소문자 무관)만 all(결정마다 묻기), 없거나 다른 값은 ends(기본: 처음과 끝만 묻기)
- 위치: scripts/lib/choices.sh · @pure · sh
- 예: `"every" → "all"`
- 예: `" Every " → "all"`
- 예: `"" → "ends"`
- 예: `"ends" → "ends"`
- 예: `"all" → "ends"`

### scv_ask_mode_next
- 역할: 지금 묻기 모드와 명령 인자로 바꿀 모드를 고른다 — 인자가 ends · all 이면 그 값, 비었으면 뒤집기, 그 밖은 빈 값(잘못된 인자)
- 위치: scripts/lib/choices.sh · @pure · sh
- 예: `all "" → "ends"`
- 예: `ends "" → "all"`
- 예: `ends all → "all"`
- 예: `all ENDS → "ends"`
- 예: `all "maybe" → ""`

### scv_ask_policy
- 역할: 묻기 모드와 묻는 자리로 이 자리에서 물을지(ask) 추천대로 정할지(recommend)를 고른다
- 위치: scripts/lib/choices.sh · @pure · sh
- 예: `all mid → "ask"`
- 예: `ends outline → "ask"`
- 예: `ends verify → "ask"`
- 예: `ends irreversible → "ask"`
- 예: `ends mid → "recommend"`
- 예: `ends first-run → "recommend"`

### scv_lead_ask_route
- 역할: 지휘 방식에서 지금 사람에게 물을지 정한다 — 매번 묻기면 늘 ask. 처음과 끝만이면 처음 · 끝은 ask, 묶음 끝은 show(보여 주기만), 에이전트의 물음은 pick(추천 보기로 계속), 되돌릴 수 없는 일은 미룰 수 있으면 defer(끝 물음에 싣는다) 없으면 ask
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `all bundle 1 → "ask"`
- 예: `ends bundle 1 → "show"`
- 예: `ends question 1 → "pick"`
- 예: `ends irreversible 1 → "defer"`
- 예: `ends irreversible 0 → "ask"`
- 예: `ends first 1 → "ask"`
