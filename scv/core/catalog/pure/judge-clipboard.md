# 판정/clipboard — 입력을 보고 예/아니오나 판정 이름 하나를 낸다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_clip_kind
- 역할: 파일 이름의 확장자로 클립보드 항목의 종류를 가른다 — 대소문자를 가리지 않는다
- 위치: scripts/lib/clipboard.sh · @pure · sh
- 예: `"a.png" → "image"`
- 예: `"b.MOV" → "video"`
- 예: `"c.pdf" → "file"`
- 예: `"noext" → "file"`
