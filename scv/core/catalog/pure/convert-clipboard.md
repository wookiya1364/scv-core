# 변환/clipboard — 한 표기를 다른 표기로 바꾼다 — 경로 · 날짜 · 단위 · 인코딩

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 2개.

### scv_clip_esc
- 역할: 값을 항목 한 줄에 담을 수 있게 바꾼다 — 역슬래시 · 줄바꿈 · 탭 · CR 을 \\ · \n · \t · \r 로(JavaScript 문자열과 같은 표기)
- 위치: scripts/lib/clipboard.sh · @pure · sh
- 예: `'a\b' → 'a\\b'`
- 예: `$'x\ny' → 'x\ny'`

### scv_clip_items
- 역할: 명령 인자를 클립보드 항목 줄로 바꾼다 — "--text 글" 은 글 항목, 그 밖은 파일 경로(확장자로 종류). 순서를 지키고, 값의 줄바꿈 · 탭 · 역슬래시는 한 줄 표기로 바꾼다
- 위치: scripts/lib/clipboard.sh · @pure · sh
- 예: `"--text" "안녕" "a.png" "b.MOV" "c.pdf" → $'text\t안녕\nimage\ta.png\nvideo\tb.MOV\nfile\tc.pdf'`
- 예: `"--text" $'두\n줄' → $'text\t두\\n줄'`
- 예: `→ ""`
