# 판정/fanout — 입력을 보고 예/아니오나 판정 이름 하나를 낸다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_fanout_verdicts
- 역할: 확인 결과 줄들과 고른 이름으로 시안마다 판정 줄을 낸다 — 고르기 전("")은 live · drop, 고른 뒤는 keep · kill · drop, none 은 아무것도 남기지 않음. 살아남지 못한 이름을 고르면 출력 없이 실패 1
- 위치: scripts/lib/fan-out.sh · @pure · sh
- 예: `$'v1\x1fa\x1f0\x1fok\x1f\nv2\x1fb\x1f1\x1f빈 줄\x1f' "" → $'live\x1fv1\x1f확인 통과\x1fa\ndrop\x1fv2\x1f확인 실패 — 빈 줄\x1fb'`
- 예: `$'v1\x1fa\x1f0\x1fok\x1f\nv3\x1fc\x1f0\x1fok\x1f' v3 → $'kill\x1fv1\x1f고르지 않음\x1fa\nkeep\x1fv3\x1f고름\x1fc'`
- 예: `$'v1\x1fa\x1f0\x1fok\x1f' none → $'kill\x1fv1\x1f고르지 않음\x1fa'`
- 예: `$'v2\x1fb\x1f1\x1f빈 줄\x1f' v2 → [1]`
