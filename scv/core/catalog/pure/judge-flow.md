# 판정/flow — 입력을 보고 예/아니오나 판정 이름 하나를 낸다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 3개.

### scv_flow_check
- 역할: 흐름 자료(칸 · 화살표 JSON)의 틀린 점을 한 줄씩 낸다 — 맞으면 빈 글 (jq 필요)
- 위치: scripts/lib/flow.sh · @deterministic · sh
- 예: `'{"nodes":[{"id":"a","label":"시작"},{"id":"b","label":"끝"}],"edges":[{"from":"a","to":"b"}]}' → ""`
- 예: `'{"nodes":[{"id":"a","label":"시작"},{"id":"a","label":"끝"}],"edges":[]}' → "칸 이름이 겹침: a"`
- 예: `'{"nodes":[{"id":"a","label":"시작"},{"id":"b","label":"끝"}],"edges":[{"from":"a","to":"c"}]}' → $'없는 칸을 가리키는 화살표: a → c\n시작에서 닿지 않는 칸: b'`
- 예: `"글" → "JSON 이 아니거나 모양이 틀림"`

### scv_flow_end_gate
- 역할: 재생 화면이 없거나 낡은 계획의 끝 질문 · 보관을 막을지 정한다 — 질문은 한 턴에 한 번, 보관은 재생 화면이 생길 때까지
- 위치: scripts/lib/flow.sh · @pure · sh
- 예: `replay replay missing ask 0 → "deny"`
- 예: `replay replay missing ask 1 → "allow"`
- 예: `replay replay stale ask 0 → "deny"`
- 예: `replay replay ok ask 0 → "allow"`
- 예: `replay replay missing archive 1 → "deny"`
- 예: `replay flow missing archive 0 → "allow"`
- 예: `off replay missing archive 0 → "allow"`

### scv_flow_gate
- 역할: 흐름 그림이 없는 계획의 코드 쓰기를 막을지 정한다 — 설정이 꺼졌거나, 계획에 표시가 없거나, scv 안 · 프로젝트 밖 파일이면 지나간다
- 위치: scripts/lib/flow.sh · @pure · sh
- 예: `replay replay no "src/a.ts" → "deny"`
- 예: `flow flow no "src/a.ts" → "deny"`
- 예: `replay replay yes "src/a.ts" → "allow"`
- 예: `off replay no "src/a.ts" → "allow"`
- 예: `replay "" no "src/a.ts" → "allow"`
- 예: `replay replay no "scv/promote/x/FLOW.json" → "allow"`
- 예: `replay replay no "/tmp/x" → "allow"`
