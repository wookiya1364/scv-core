# 꺼내기/turn — 글 · JSON · 표에서 값이나 필드를 뽑는다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_dash_marks
- 역할: 대화 기록 줄들에서 도구 목록이 바뀐 줄만 차례로 읽어 그 도구가 더해짐(+) · 빠짐(-) · 목록에 없음(.) 의 글자 줄을 낸다 — 글 속에 같은 이름이 든 줄 · 하위 에이전트의 줄 · 깨진 줄은 세지 않는다
- 위치: scripts/lib/dash-dropped.sh · @deterministic · sh
- 예: `$'{"attachment":{"type":"deferred_tools_delta","addedNames":["a","t"]}}\n{"attachment":{"type":"deferred_tools_delta","removedNames":["t"]}}' t → "+-"`
- 예: `'{"attachment":{"type":"deferred_tools_delta","addedNames":["a"]}}' t → "."`
- 예: `'{"type":"user","message":{"content":"deferred_tools_delta removedNames t"}}' t → ""`
- 예: `$'broken\n{"attachment":{"type":"deferred_tools_delta","addedNames":[]}}' t → ""`
