# 변환/settle — 한 표기를 다른 표기로 바꾼다 — 경로 · 날짜 · 단위 · 인코딩

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 2개.

### scv_plan_auto_reopen
- 역할: 에이전트의 일이 끝나 저절로 닫힌 자동 계획(단계 없음)을 다시 열고 변경 이력에 "다시 엶" 한 줄을 붙인다 — 사람이 확인해 닫은 것과 그 밖의 계획은 글을 그대로 낸다
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'---\nstatus: done\norigin: auto\n---\n## 변경 이력\n\n- **d 완료** — 맡은 에이전트의 일이 모두 끝나 완료로 넘김' "e" → $'---\nstatus: draft\norigin: auto\n---\n## 변경 이력\n\n- **d 완료** — 맡은 에이전트의 일이 모두 끝나 완료로 넘김\n\n- **e 다시 엶** — 맡은 에이전트의 일이 아직 끝나지 않음'`
- 예: `$'---\nstatus: done\norigin: auto\n---\n- **d 완료** — 사람이 확인해 완료로 넘김' "e" → $'---\nstatus: done\norigin: auto\n---\n- **d 완료** — 사람이 확인해 완료로 넘김'`
- 예: `$'---\nstatus: done\n---\n- **d 완료** — 맡은 에이전트의 일이 모두 끝나 완료로 넘김' "e" → $'---\nstatus: done\n---\n- **d 완료** — 맡은 에이전트의 일이 모두 끝나 완료로 넘김'`

### scv_plan_reopen
- 역할: 닫힌 계획에 할 일이 다시 생겼을 때 다시 연다 — 완료(done)를 스크립트가 만든 계획(origin: auto)이면 draft 로, 그 밖이면 in_progress 로 되돌린다. 다른 상태는 글을 그대로 낸다
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'---\nstatus: done\n---\n# a' → $'---\nstatus: in_progress\n---\n# a'`
- 예: `$'---\nstatus: done\norigin: auto\n---\n# a' → $'---\nstatus: draft\norigin: auto\n---\n# a'`
- 예: `$'---\nstatus: paused\n---\n# a' → $'---\nstatus: paused\n---\n# a'`
