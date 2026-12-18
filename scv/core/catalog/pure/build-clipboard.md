# 조립/clipboard — 조각을 받아 정해진 모양의 글을 만든다 — 줄 · 표 · 메시지

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_clip_jxa
- 역할: 항목 줄들로 클립보드에 한 번에 올리는 JXA 글을 만든다 — 값은 이미 한 줄 표기라 큰따옴표만 더 막는다. 글은 NSString, 파일은 파일 주소(NSURL). clearContents 는 괄호 없이, 배열은 $([...]) 로 넘긴다. 항목이 없으면 빈 글
- 위치: scripts/lib/clipboard.sh · @pure · sh
- 예: `$'text\thi\nimage\t/a.png' → $'ObjC.import(\'AppKit\');\nvar p = $.NSPasteboard.generalPasteboard;\np.clearContents;\nvar ok = p.writeObjects($([\n  $.NSString.alloc.initWithUTF8String("hi"),\n  $.NSURL.fileURLWithPath("/a.png")\n]));\nok ? \'ok\' : \'fail\';'`
- 예: `"" → ""`
