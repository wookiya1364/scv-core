# Test Plan — 에이전트가 화면 조작을 하고, 지휘 세션은 사람에게 묻는 일만 한다

## Overview

에이전트의 화면 조작이 막히지 않는지, 맡기는 글이 "허가 목록 먼저"를 싣는지, 지휘 세션의 규칙이 "사람에게 묻는 일만"으로 바뀌었는지, 클립보드 명령이 여러 항목을 한 번에 올리는지 본다. 순수 단계는 맥 · 리눅스 두 셸에서, 실제 클립보드와 허가 목록은 맥에서 본다.

## Test scenarios

### T1. 에이전트가 지휘 세션의 허가를 본다 (1단계, 실제)

- **Setup**: 지휘 세션이 앱 하나 이상을 이미 허가받은 상태.
- **Run**: 뒤에서 띄운 에이전트가 `mcp__computer-use__list_granted_applications` 를 한 번 부른다(읽기만).
- **Expected**: 지휘 세션이 받은 앱이 목록에 보인다. 허가 카드가 뜨지 않는다.
- **Pass criterion**: 응답에 앱 이름이 1개 이상 있고, 사람 화면에 권한 요청이 0회. 보이지 않으면 계획을 멈추고 보고(실패로 적음).

### T2. gate-tool 이 에이전트의 화면 호출을 막지 않는다

- **Setup**: `SCV_LEAD_SCREEN_TOOLS=mcp__screen__*,ScreenTool`, 지휘 장부에 에이전트 a1 이 계획 P 로 띄워져 있다.
- **Run**: `lead.sh gate-tool --session s1 --agent a1 --tool mcp__screen__click`
- **Expected**: 출력 빈 글, 종료 0, 장부에 `block` 줄이 새로 생기지 않는다.
- **Pass criterion**: stdout 0바이트 · exit 0 · 장부 줄 수 그대로.

### T3. 맡기는 글에 허가 목록 먼저 규칙이 실린다

- **Setup**: 같은 프로필, 계획 P.
- **Run**: `lead.sh brief P ...` 와 `scv_lead_screen_text brief`
- **Expected**: 한 줄에 `list_granted_applications` 와 `request_access` 가 있고, "없을 때만 한 번" · "거절되면 멈추고 보고"가 있다. "쓰지 않는다" 말은 없다.
- **Pass criterion**: grep 으로 두 도구 이름 있음, "쓰지 않는다" 0회.

### T4. deny 글은 빈 글이다

- **Run**: `scv_lead_screen_text deny ClickTool`
- **Expected**: 빈 글.
- **Pass criterion**: 출력 0바이트.

### T5. 지휘 규칙 셋째 줄이 사람에게 묻는 일만 남긴다

- **Run**: `scv_lead_rules_text Agent`
- **Expected**: 셋째 줄에 "화면 조작"이 없고 "사람에게 묻는 일"이 있다. 첫째 줄 일 목록에 "화면 조작"이 있다.
- **Pass criterion**: 줄별 grep 결과가 위와 같다.

### T6. 지휘 세션의 화면 호출을 일로 센다

- **Run**: `scv_lead_call_kind ScreenTap "app,path" "" "Agent" "" "Screen*"`
- **Expected**: `call`(전에는 빈 글).
- **Pass criterion**: 출력이 `call`. 다른 기존 예(handed · shell · wrote · 빈 글)는 그대로.

### T7. 화면 도구 판별은 그대로다

- **Run**: T42 무늬 시험 다섯 줄.
- **Expected**: 지금과 같은 값.
- **Pass criterion**: 다섯 줄 모두 통과.

### T8. 옛 장부의 block 줄을 계속 읽는다

- **Setup**: `block ... screen` 줄이 있는 옛 장부.
- **Run**: `scv_lead_ledger_state` · `scv_lead_dedicated`
- **Expected**: 지금과 같은 결과(오류 없음).
- **Pass criterion**: 기존 시험 값 그대로.

### T9. SCV_LEAD_SCREEN_TOOLS 가 없는 호스트는 그대로다

- **Setup**: 열쇠 없는 프로필.
- **Run**: gate-tool · brief · mark.
- **Expected**: gate-tool 빈 글, brief 에 화면 줄 없음, call_kind 는 지금과 같다.
- **Pass criterion**: 출력 비교 일치.

### T10. 클립보드 항목 가르기

- **Run**: `scv_clip_items --text "안녕" a.png b.MOV c.pdf`
- **Expected**: `text\t안녕`, `image\ta.png`, `video\tb.MOV`, `file\tc.pdf` 네 줄, 순서 그대로. 확장자 대소문자 무관.
- **Pass criterion**: 줄 4개, 값 일치.

### T11. JXA 글 모양

- **Run**: `scv_clip_jxa` 에 T10 항목.
- **Expected**: `p.clearContents` 가 괄호 없이 있고, `writeObjects($([` 로 배열을 넘기며, 글은 NSString, 파일은 `NSURL.fileURLWithPath` 로 들어간다. 따옴표 · 줄바꿈이 든 글이 깨지지 않는다.
- **Pass criterion**: grep 셋 통과, `clearContents()` 0회, 따옴표 든 글로 만든 JXA 가 `osascript -l JavaScript` 문법 검사를 통과(맥).

### T12. 맥에서 세 항목을 한 번에 올린다 (실제)

- **Setup**: 시험용 png 1 · mov 1 · 글 1.
- **Run**: `bash core/scripts/clipboard.sh --text "시험" x.png y.mov` 뒤에 JXA 로 `NSPasteboard.generalPasteboard.pasteboardItems.count` 를 읽는다.
- **Expected**: 종료 0, 항목 수 3.
- **Pass criterion**: 읽은 값 `3`.

### T13. 리눅스 · 없는 파일

- **Run**: (a) `uname` 이 Darwin 이 아닌 곳에서 실행, (b) 없는 파일 경로.
- **Expected**: (a) "macOS 전용" 한 줄 · 종료 2 · osascript 부르지 않음, (b) 그 경로를 이름 짓는 한 줄 · 종료 1 · 클립보드 그대로.
- **Pass criterion**: 종료 코드와 글 일치.

### T14. 맡기는 글에 조작 규칙이 실린다 (11단계)

- **Run**: `lead.sh brief` (SCV_LEAD_SCREEN_TOOLS 가 있는 호스트).
- **Expected**: 화면 조작 줄 하나에 "요소 번호(element_index)로 누른다 — 좌표 · 창 번호(window_id)로 누르지 않는다", "글은 입력 도구(app_type)로 넣고", "파일은 앱의 첨부 단추나 작업 폴더 경로로 넣는다", "붙여넣기(⌘V · 우클릭 메뉴)는 막히니 사람에게 맡긴다".
- **Pass criterion**: 네 글이 모두 있고 "화면 조작 도구" 줄은 1개 (test-lead.sh T42).

### T15. Gemini 입력창에 요소 번호 + app_type 으로 글을 넣는다 (실제, 11단계)

- **Run**: app_screenshot → 입력창 요소 번호로 app_click → app_type "SCV 시험 글" → 입력창만 찍기 → 글 지우기 → app_release. 보내지 않는다.
- **Expected**: "사용자 중단" 없이 입력창에 글이 보이고, 지운 뒤 비어 있다.
- **Pass criterion**: 입력창 그림에 "SCV 시험 글".

## How to run

```bash
bash core/tests/test-lead.sh && bash core/tests/test-clipboard.sh
```

## Pass criteria

- T2~T11 · T13 이 맥 · 리눅스 두 셸에서 통과한다.
- T1 · T12 는 맥에서 실제로 확인하고 결과를 evidence 에 남긴다(T1 실패면 계획을 멈춤).
- 순수성 · 카탈로그 검사 통과.

## Related Documents

- `core/tests/test-lead.sh` (T42 · T44)
