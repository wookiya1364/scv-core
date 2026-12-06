# 변환/flow — 한 표기를 다른 표기로 바꾼다 — 경로 · 날짜 · 단위 · 인코딩

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 2개.

### scv_flow_events
- 역할: 실행 한 번(명령 · 출력 · 끝 코드)을 기록 줄들(JSON 한 줄씩)로 바꾼다 — 표시가 맞은 출력 줄마다 한 단계, 없으면 실행 전체가 한 단계 (jq 필요)
- 위치: scripts/lib/flow.sh · @deterministic · sh
- 예: `"t0" "첫실행" "printf hi" "hi" 0 "a,b" "" → '{"at":"t0","label":"첫실행","cmd":"printf hi","exit":0,"nodes":["a","b"],"ok":true,"out":"hi","cut":false}'`
- 예: `"t0" "" "run" $'ok W1 x\nbad W2 y' 1 "" $'W1=a,b\nW2=a,c' → $'{"at":"t0","label":"W1","cmd":"run","exit":1,"nodes":["a","b"],"ok":true,"out":"ok W1 x","cut":false}\n{"at":"t0","label":"W2","cmd":"run","exit":1,"nodes":["a","c"],"ok":false,"out":"bad W2 y","cut":false}'`

### scv_flow_layout
- 역할: 흐름 자료의 칸마다 줄 · 열을 "칸<TAB>줄<TAB>열" 로 낸다 — 줄은 시작에서 가장 먼 길, 열은 들어오는 첫 화살표의 순서 (jq 필요)
- 위치: scripts/lib/flow.sh · @deterministic · sh
- 예: `'{"nodes":[{"id":"a","label":"A"},{"id":"b","label":"B"},{"id":"c","label":"C"}],"edges":[{"from":"a","to":"b"},{"from":"a","to":"c"}]}' → $'a\t0\t0\nb\t1\t0\nc\t1\t1'`
- 예: `'{"nodes":[{"id":"a","label":"A"},{"id":"b","label":"B","row":3,"col":2}],"edges":[{"from":"a","to":"b"}]}' → $'a\t0\t0\nb\t3\t2'`
