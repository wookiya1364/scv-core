# 조립/flow — 조각을 받아 정해진 모양의 글을 만든다 — 줄 · 표 · 메시지

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 3개.

### scv_flow_page
- 역할: 만들기 전에 보는 흐름 그림 페이지의 HTML 글을 만든다 — 제목 · 그림 · 칸과 화살표의 수 (jq 필요)
- 위치: scripts/lib/flow.sh · @deterministic · sh
- 예: `"T" "글" → [1]`
- 예: `"T" '{"nodes":[{"id":"a","label":"A"},{"id":"a","label":"B"}],"edges":[]}' → [1]`

### scv_flow_replay_page
- 역할: 만든 뒤에 보는 재생 화면의 HTML 글을 만든다 — 위 줄(제목 · 이전 · 다음 · 재생 · 번호), 로그 칸, 흐름 칸(범례 · 지난 칸 수), 기록 자료 (jq 필요)
- 위치: scripts/lib/flow.sh · @deterministic · sh
- 예: `"T" "글" "" → [1]`

### scv_flow_svg
- 역할: 흐름 자료를 SVG 글로 그린다 — 칸은 이름표 n-<id>, 화살표는 e-<from>--<to>, 갈림 칸은 마름모 (jq 필요)
- 위치: scripts/lib/flow.sh · @deterministic · sh
- 예: `'{"title":"T","nodes":[{"id":"a","label":"A","kind":"start"},{"id":"b","label":"B"}],"edges":[{"from":"a","to":"b","label":"예"}]}' → $'<svg viewBox="0 0 204 220" role="img" aria-label="T">\n<g class="edge" id="e-a--b"><polyline class="ln" points="102,86 102,134"/><polygon class="hd" points="98,127 106,127 102,134"/><text x="110" y="100" text-anchor="start">예</text></g>\n<g class="node k-start" id="n-a"><rect class="shape" x="28" y="38" width="148" height="48" rx="24"/><text x="102" y="66">A</text></g>\n<g class="node k-step" id="n-b"><rect class="shape" x="28" y="134" width="148" height="48" rx="6"/><text x="102" y="162">B</text></g>\n</svg>'`
