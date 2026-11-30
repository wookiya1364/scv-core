# 세기/turn — 개수 · 길이 · 합계를 센다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_rec_turn_number
- 역할: 기록 글의 마지막 턴 제목("## Turn <번호>")을 찾아 다음 턴 번호를 낸다 — 제목이 없으면 1
- 위치: scripts/lib/turn-record.sh · @pure · sh
- 예: `$'## Turn 1 — a\n글\n## Turn 2 — b\n글' → "3"`
- 예: `$'---\nslug: x\n---\n' → "1"`
- 예: `$'## Turn 7 — a\nprotocol: ab12cd34\n\n**User**: x' → "8"`
- 예: `$'## Turn 3 — a\n## Turn around\n' → "4"`
