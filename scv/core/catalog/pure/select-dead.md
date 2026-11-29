# 고르기/dead — 여럿 중 일부를 골라내거나 순서를 매긴다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_dead_callees
- 역할: 지워진 줄의 낱말 가운데 정의 줄에도 나오는 것만 고른다 — 지워진 줄에서 불리던 함수 이름의 후보. 언어의 예약어와 두 글자 안 되는 낱말은 뺀다
- 위치: scripts/lib/dead-code.sh · @deterministic · sh
- 예: `$'bb\necho\nif\nzz' $'aa\nbb\nfunction\nzz' → $'bb\nzz'`
- 예: `"" "a" → ""`
