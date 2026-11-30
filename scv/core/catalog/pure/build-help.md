# 조립/help — 조각을 받아 정해진 모양의 글을 만든다 — 줄 · 표 · 메시지

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_help_overview
- 역할: 요청 없이 부른 도움말의 짧은 안내 글을 만든다 — SCV 소개 두 줄, 받은 액션 목록, 갈 곳 두 줄(첫 설치 · 일의 상태). 언어가 korean 이면 소개와 갈 곳을 한국어로
- 위치: scripts/lib/help.sh · @pure · sh
- 예: `english "  action:x  X" → $'SCV — Standard · Cowork · Verify\n  One plan grammar (PLAN + TESTS per plan folder): raw material (scv/raw) is promoted into a plan (scv/promote).\n  A plan is archived (scv/archive) only when its tests pass, and archived tests keep running as regression.\n\nActions\n  action:x  X\n\nWhere to go\n  First-time setup  : action:install\n  State of the work : action:status'`
- 예: `korean "  action:x  X" → $'SCV — Standard · Cowork · Verify\n  계획 하나에 PLAN 과 TESTS 를 두고, 모은 자료(scv/raw)를 계획(scv/promote)으로 다듬어 넘긴다.\n  계획은 시험을 통과해야 보관(scv/archive)되고, 보관된 시험은 회귀 검사로 계속 돈다.\n\nActions\n  action:x  X\n\n어디로\n  처음 설치      : action:install\n  지금 일의 상태 : action:status'`
- 예: `"" "" → $'SCV — Standard · Cowork · Verify\n  One plan grammar (PLAN + TESTS per plan folder): raw material (scv/raw) is promoted into a plan (scv/promote).\n  A plan is archived (scv/archive) only when its tests pass, and archived tests keep running as regression.\n\nWhere to go\n  First-time setup  : action:install\n  State of the work : action:status'`
