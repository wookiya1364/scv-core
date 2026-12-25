# 판정/settle — 입력을 보고 예/아니오나 판정 이름 하나를 낸다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 4개.

### scv_plan_auto_bare
- 역할: 스크립트가 저절로 만든 계획(origin: auto)인데 적힌 단계가 하나도 없으면 그 상태(status)를 낸다 — 단계가 있거나 사람이 쓴 계획이면 빈 값
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'---\nstatus: draft\norigin: auto\n---\n# a' → "draft"`
- 예: `$'---\nstatus: draft\norigin: auto\n---\n## Suggested path\n\n1. a' → ""`
- 예: `$'---\nstatus: draft\n---\n# a' → ""`

### scv_plan_auto_verdict
- 역할: 단계가 없는 자동 계획의 일이 끝났는지 지휘 장부의 줄로 정한다. 맡은 에이전트(계획의 "에이전트:" 줄에 적힌 것과, 장부에서 이 계획을 받은 것)가 모두 할 일을 마치고 끝났으면 "닫기", 하나라도 돌거나 뒤에서 도는 일을 기다리면 "도는 중", 할 일을 남기고 끝났거나 하루 넘게 소식이 없거나 사람의 확인을 기다리면 "남음 까닭", 장부에 없으면 "모름 까닭". 다른 계획으로 옮겨 간 에이전트는 이 계획에 남긴 일이 없는 것이다. "닫기" 밑의 줄들은 에이전트의 마지막 말이다(끝 갈래가 적히지 않은 옛 줄이 있어 부르는 쪽이 말로 한 번 더 본다). 받는 값: 계획 글 · 계획 이름 · 장부 줄 · 지금 시각(초)
- 위치: scripts/lib/plan-link.sh · @deterministic · sh
- 예: `"  - 에이전트: A" P $'launch\t1\ts\tA\ttemp-1\t-\t일\t-\tauto\nmade\t2\ts\tA\tP\t-\t-\t-\t-\nend\t3\ts\tA\ttemp-1\t-\tauto\t-\t고침' 9 → $'닫기\n고침'`
- 예: `"  - 에이전트: A" P $'made\t2\ts\tA\tP\t-\t-\t-\t-\nend\t3\ts\tA\tP\t-\tauto\t-\t고침\nresume\t4\ts\tA\tP\t-\tresumed\t-\t또' 9 → "도는 중"`
- 예: `"  - 에이전트: A" P $'made\t2\ts\tA\tP\t-\t-\t-\t-\nend\t3\ts\tA\tP\t-\tauto\tsaid:wait\t기다림' 9 → "도는 중"`
- 예: `"  - 에이전트: A" P $'made\t2\ts\tA\tP\t-\t-\t-\t-\nend\t3\ts\tA\tP\t-\tauto\tsaid:wait\t기다림' 99999 → "남음 하루 넘게 소식이 없는 에이전트가 있음"`
- 예: `"  - 에이전트: A" P $'made\t2\ts\tA\tP\t-\t-\t-\t-\nend\t3\ts\tA\tP\t-\tauto\tsaid:left\t둘이 남음' 9 → "남음 에이전트의 마지막 말: 둘이 남음"`
- 예: `"" P $'made\t2\ts\tA\tP\t-\t-\t-\t-\nmade\t3\ts\tA\tQ\t-\t-\t-\t-\nend\t4\ts\tA\tQ\t-\tauto\tsaid:left\t남음' 9 → "닫기"`
- 예: `$'- **d 진행** — 1단계 확인 기다림: x\n  - 에이전트: A' P $'made\t2\ts\tA\tP\t-\t-\t-\t-\nend\t3\ts\tA\tP\t-\tauto\t-\t보냄' 9 → "남음 1단계 확인 기다림"`
- 예: `"  - 에이전트: A" P "" 9 → "모름 맡은 에이전트가 끝났는지 지휘 장부에 없다"`

### scv_plan_settle_gate
- 역할: 단계가 모두 끝난 계획을 완료로 넘겨도 되는 상태인지 정한다 — 하는 중인 상태(planned · in_progress · testing)와 스크립트가 만든 계획(origin: auto)의 draft 는 pass, 그 밖은 넘기지 않는 까닭 한 줄
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'---\nstatus: in_progress\n---\n# a' → "pass"`
- 예: `$'---\nstatus: draft\norigin: auto\n---\n# a' → "pass"`
- 예: `$'---\nstatus: draft\n---\n# a' → "상태 칸이 'draft' 다 — planned · in_progress · testing 과, 스크립트가 만든 계획(origin: auto)의 draft 만 완료로 넘긴다"`
- 예: `$'---\nstatus: paused\norigin: auto\n---\n# a' → "보류된 계획이다(paused) — 다시 이어 간 뒤에 닫는다"`
- 예: `$'---\nstatus: done\n---\n# a' → "이미 닫힌 계획이다(done)"`
- 예: `"# a" → "상태(status) 칸이 없거나 비었다 — in_progress 로 적은 뒤 다시 한다"`

### scv_plan_settle_verdict
- 역할: 계획을 지금 어떻게 할지 정한다 — 단계가 모두 끝이면 "닫기"(사람에게 묻지 않고 완료로), 끝과 확인 기다림만 있으면 "묻기 번호,번호"(확인만 남음 — 모아서 묻는다), 하나라도 시작 · 막힘 · 없음이거나 단계가 없으면 "그대로"(할 일이 남은 계획은 닫지 않는다)
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'## Suggested path\n\n1. a\n2. b\n\n## 변경 이력\n\n- **d 진행** — 1단계 끝: x\n- **d 진행** — 2단계 끝: y' → "닫기"`
- 예: `$'## Suggested path\n\n1. a\n2. b\n3. c\n\n## 변경 이력\n\n- **d 진행** — 1단계 끝: x\n- **d 진행** — 2단계 확인 기다림: y\n- **d 진행** — 3단계 확인 기다림: z' → "묻기 2,3"`
- 예: `$'## Suggested path\n\n1. a\n2. b\n\n## 변경 이력\n\n- **d 진행** — 1단계 끝: x\n- **d 진행** — 2단계 시작: y' → "그대로"`
- 예: `$'## Suggested path\n\n1. a\n2. b\n\n## 변경 이력\n\n- **d 진행** — 1단계 끝: x' → "그대로"`
- 예: `$'## Suggested path\n\n1. a\n2. b\n3. c\n\n## 변경 이력\n\n- **d 진행** — 1단계 시작: x\n- **d 진행** — 3단계 끝: z' → "묻기 1,2"`
- 예: `"# a" → "그대로"`
