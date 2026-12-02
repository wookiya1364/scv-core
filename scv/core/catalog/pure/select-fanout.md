# 고르기/fanout — 여럿 중 일부를 골라내거나 순서를 매긴다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_fanout_filter
- 역할: 확인 결과 줄들에서 통과한 시안(pass — 종료 코드 0)이나 떨어진 시안(fail)의 줄만 고른다
- 위치: scripts/lib/fan-out.sh · @pure · sh
- 예: `pass $'v1\x1fa\x1f0\x1fok\x1fe\nv2\x1fb\x1f1\x1f빈 줄\x1f' → $'v1\x1fa\x1f0\x1fok\x1fe'`
- 예: `fail $'v1\x1fa\x1f0\x1fok\x1fe\nv2\x1fb\x1f1\x1f빈 줄\x1f' → $'v2\x1fb\x1f1\x1f빈 줄\x1f'`
- 예: `pass "" → ""`
