# 고르기/flow — 여럿 중 일부를 골라내거나 순서를 매긴다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 2개.

### scv_flow_plan_path
- 역할: 경로가 계획 글(계획 폴더 바로 아래의 PLAN.md) 자리인지 읽어 계획 폴더 이름을 낸다 — 아니면 빈 글
- 위치: scripts/lib/flow.sh · @pure · sh
- 예: `"scv/promote/p-a/PLAN.md" → "p-a"`
- 예: `"./scv/promote/p-a/PLAN.md" → "p-a"`
- 예: `"FE/scv/promote/p-a/PLAN.md" "FE/scv/promote" → "p-a"`
- 예: `"scv/promote/p-a/TESTS.md" → ""`
- 예: `"scv/promote/p-a/sub/PLAN.md" → ""`
- 예: `"scv/archive/p-a/PLAN.md" → ""`
- 예: `"src/PLAN.md" → ""`

### scv_review_mode
- 역할: 검토 자료 설정값을 세 값(off · flow · replay) 중 하나로 읽는다 — 없거나 모르는 값은 replay
- 위치: scripts/lib/flow.sh · @pure · sh
- 예: `"" → "replay"`
- 예: `"OFF" → "off"`
- 예: `"flow" → "flow"`
- 예: `"yes" → "replay"`
