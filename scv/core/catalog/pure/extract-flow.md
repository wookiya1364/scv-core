# 꺼내기/flow — 글 · JSON · 표에서 값이나 필드를 뽑는다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_flow_unvisited
- 역할: 기록에서 한 번도 지나지 않은 칸의 이름을 한 줄씩 낸다 — 모두 지났으면 빈 글 (jq 필요)
- 위치: scripts/lib/flow.sh · @deterministic · sh
- 예: `'{"nodes":[{"id":"a","label":"A"},{"id":"b","label":"B"},{"id":"c","label":"C"}],"edges":[]}' '{"nodes":["a","b"]}' → "c"`
- 예: `'{"nodes":[{"id":"a","label":"A"}],"edges":[]}' '{"nodes":["a"]}' → ""`
