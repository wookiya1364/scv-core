# 판정/settle — 입력을 보고 예/아니오나 판정 이름 하나를 낸다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 2개.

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
