# 고르기/flow — 여럿 중 일부를 골라내거나 순서를 매긴다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_review_mode
- 역할: 검토 자료 설정값을 세 값(off · flow · replay) 중 하나로 읽는다 — 없거나 모르는 값은 replay
- 위치: scripts/lib/flow.sh · @pure · sh
- 예: `"" → "replay"`
- 예: `"OFF" → "off"`
- 예: `"flow" → "flow"`
- 예: `"yes" → "replay"`
