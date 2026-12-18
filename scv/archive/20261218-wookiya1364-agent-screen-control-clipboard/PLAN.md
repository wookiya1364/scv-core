---
title: 에이전트가 화면 조작을 하고, 지휘 세션은 사람에게 묻는 일만 한다
slug: 20261218-wookiya1364-agent-screen-control-clipboard
author: wookiya1364
created_at: 20261218
status: testing
kind: feature
lang: korean
tags: [lead, computer-use, clipboard]
raw_sources: []
refs: []
invariants:
  - "지휘 세션 자신의 화면 도구 호출은 막지 않는다(지금과 같다)"
  - "되돌릴 수 없는 일(delete 등)의 허가 규칙은 그대로다"
  - "SCV_LEAD_SCREEN_TOOLS 가 없는 호스트(codex 등)는 지금과 똑같이 돈다"
review_visual: flow
---

# 에이전트가 화면 조작을 하고, 지휘 세션은 사람에게 묻는 일만 한다

## Summary

지휘 방식에서 에이전트의 화면 조작(`mcp__computer-use__*`) 거절을 푼다. 화면 조작도 다른 일처럼 에이전트에게 맡기고, 지휘 세션에는 사람에게 묻는 일만 남긴다. 에이전트는 허가 목록을 먼저 읽고, 허가가 없을 때만 허가 요청을 한 번 부른다. 글 · 이미지 · 영상 여러 개를 macOS 클립보드에 한 번에 올리는 명령을 더해, Gemini 같은 앱에 한 번에 붙여 넣게 한다.

사용자 원문(2026-12-18 KST): "어떤 앱이든 서브에이전트가 제대로 다룰수만있으면 돼. computer use 한다고 자꾸 권한요청하지말고 … 서브에이전트가 권한요청 그만좀 하고 했으면좋겠다." 승인: 선택 창 "이대로 계획".

## Goals / Non-Goals

- **Goals**
  - 에이전트의 화면 도구 호출을 막지 않는다(`gate-tool` 이 거절 글을 내지 않는다).
  - 지휘 규칙 셋째 줄: 화면 조작은 맡기는 일이고, 사람에게 묻는 일 · 사람이 직접 하라고 한 일만 이 세션이 한다.
  - 맡기는 글(brief)의 화면 줄: 허가 목록(`list_granted_applications`)부터 보고, 없을 때만 `request_access` 를 한 번 부른다.
  - 지휘 세션의 화면 도구 호출도 "일"로 센다(맡기라는 멈춤 글의 대상).
  - 새 명령 `core/scripts/clipboard.sh`: 파일 · 글 여러 개를 NSPasteboard `writeObjects` 로 한 번에 올린다(JXA).
- **Non-Goals**
  - 클립보드 저장 · 되돌리기.
  - 호스트의 "항상 허용" 설정 변경 — 사람이 허가 카드에서 고른다.
  - 허가를 건너뛰는 길(허가 우회) — 만들지 않는다.
  - 래퍼(scv-claude-code)의 훅 등록 변경 — 이 계획은 core 만. 훅은 남아도 아무 일도 하지 않는다.

## Approach Overview

- `scv_lead_screen_text deny` 를 빈 글로 바꾸고, `lead.sh gate-tool` 은 장부에 `block` 줄을 적지 않고 바로 끝난다. 장부 읽기의 옛 `block` · `screen` 줄은 그대로 읽는다(옛 장부 호환).
- `scv_lead_screen_text brief` 를 새 규칙 줄로 바꾼다(허가 목록 먼저 → 없을 때만 요청 한 번 → 거절되면 멈추고 보고).
- `scv_lead_rules_text` 셋째 줄에서 "화면 조작"을 빼고, 첫째 줄의 일 목록에 "화면 조작"을 넣는다.
- `scv_lead_call_kind` 의 화면 도구 예외를 지워, 지휘 세션의 화면 호출이 `call` 로 세어지게 한다. `scv_lead_stop_at` 글의 "화면 조작" 예외 말도 뺀다.
- `scv_lead_dedicated` 는 새 `screen` 범위를 만들지 않는다(gate-tool 이 적지 않으므로 자연히).
- 클립보드: 인자(파일 경로 · `--text 글`)를 항목으로 가르고(글 · 이미지 · 영상 · 그 밖 파일), JXA 글을 만들고, 맥에서만 `osascript -l JavaScript` 로 돈다. JXA 는 `p.clearContents` 를 괄호 없이 쓰고, 배열은 `$([...])` 로 넘긴다. 리눅스는 "macOS 전용" 한 줄과 종료 코드 2.
- 계약 글: `core/contracts/host-profile.md` 의 `SCV_LEAD_SCREEN_TOOLS` 설명을 새 뜻으로 고친다(열쇠 이름 · 읽기 · 검사 · 만들기 세 곳은 그대로).

## 순수함수 · 파이프라인 (Pure functions & pipeline)

지휘 쪽(도구 호출 한 번):

```
flow(
  scv_lead_screen_tool,   // (도구 이름, 무늬) → "yes" | ""
  scv_lead_call_kind,     // (도구, 키, 명령, …, 무늬) → call | shell | wrote | handed | ""
  scv_lead_screen_text,   // (deny|brief) → 글 ("" | 허가 목록 먼저 규칙)
  scv_lead_rules_text,    // (에이전트 도구) → 규칙 세 줄
)
```

클립보드:

```
flow(
  scv_clip_items,    // 인자 배열 → "종류<탭>값" 줄들 (text | image | video | file)
  scv_clip_jxa,      // 항목 줄들 → JXA 글
)  // 입구: 인자 읽기 · 파일 있는지 확인 / 출구: osascript 실행
```

| # | 단계 | 하는 일 | 받는 값 → 돌려주는 값 | 순수/부수효과 |
|---|---|---|---|---|
| 1 | `scv_lead_screen_tool` | 도구 이름이 화면 조작 도구인지 본다(그대로 씀) | 이름, 무늬 → yes / "" | 순수 |
| 2 | `scv_lead_call_kind` | 지휘 세션의 화면 호출도 일(call)로 센다 | 도구 · 키 · 무늬 → 종류 | 순수 |
| 3 | `scv_lead_screen_text` | deny 는 빈 글, brief 는 "허가 목록 먼저" 규칙 | 종류 → 글 | 순수 |
| 4 | `scv_lead_rules_text` | 셋째 줄을 "사람에게 묻는 일만"으로 | 도구 이름 → 규칙 글 | 순수 |
| 5 | `scv_clip_items` | 인자를 글 · 이미지 · 영상 · 파일 항목으로 가른다 | 인자들 → 항목 줄들 | 순수 |
| 6 | `scv_clip_jxa` | 항목들로 writeObjects JXA 글을 만든다 | 항목 줄들 → JXA 글 | 순수 |
| 7 | `clipboard.sh` | 파일 확인 · OS 확인 · osascript 실행 | 인자 → 종료 코드 | 부수효과 (입구/출구) |
| 8 | `lead.sh gate-tool` | 아무것도 막지 않고 끝난다 | 훅 입력 → 없음 | 부수효과 (출구 없음) |

- 부수효과 위치: `clipboard.sh` 의 파일 존재 확인 · `uname` · `osascript` 호출, `lead.sh` 의 장부 쓰기(gate-tool 에서는 이제 쓰지 않음).
- 재사용: `scv_lead_screen_tool` 그대로. 장부 읽기(`scv_lead_ledger_state`, `scv_lead_dedicated`)의 옛 `block` 줄 처리 그대로.

### 합성 설계 체크리스트 (Composition checklist)

| # | 물음 | 답 | 근거 |
|---|---|---|---|
| 1 | 각 단계가 요소 단위 단항 순수 함수인가 | 예 — 1~6은 인자만 받고 글만 낸다 | `core/scripts/lib/lead.sh` 1636 · 1665, 새 `core/scripts/lib/clipboard.sh` |
| 3 | 요소 단위로 먼저 합성한 뒤 순회는 한 번만 하는가 | 예 — `scv_clip_items` 가 인자를 한 번 돌고, `scv_clip_jxa` 가 항목 줄을 한 번 돈다 | 단계 5 · 6 |
| 7 | 부수효과가 파이프라인 양 끝에만 있는가 | 예 — 파일 확인 · osascript 는 `clipboard.sh` 입구/출구에만 | 단계 7 |
| 그 밖 | 2 · 4 · 5 · 6 · 8 · 9 · 10 | 해당 없음 | 큰 자료 · 병렬 · 캐시 없음 — 도구 호출 한 번, 인자 몇 개 |

## Guardrails

- 지휘 세션 자신의 화면 도구 호출을 막는 코드를 넣지 않는다(셈만 한다 — 기존 멈춤 글은 한 턴에 한 번, 같은 호출을 다시 부르면 지나간다).
- 허가 우회 금지: `request_access` 를 건너뛰거나 "항상 허용"을 바꾸는 글 · 코드를 넣지 않는다.
- 클립보드 저장 · 되돌리기 기능을 넣지 않는다.
- `SCV_LEAD_SCREEN_TOOLS` 열쇠 이름 · 형식 검사(`tools/validate-host-profile.sh`) · 만들기(`tools/materialize-profile.sh`)는 바꾸지 않는다.
- 옛 장부의 `block`(화면 조작 막음) 줄은 계속 읽힌다 — 지우지 않는다.
- 맥 · 리눅스 둘 다: 순수 단계 시험은 두 셸에서 돈다. `osascript` 는 맥에서만 부르고, 리눅스에서는 부르지 않는다.
- 원본 폴더(scv-core, 가지 feat/gear-confirm-none)의 사용자 기록은 건드리지 않는다.

## Exit criteria

- All TESTS.md scenarios pass
- 1단계 확인: 에이전트가 `list_granted_applications` 로 지휘 세션의 허가를 본다(보이지 않으면 여기서 멈추고 사람에게 보고).
- 에이전트의 `mcp__computer-use__*` 호출에 `gate-tool` 이 아무 글도 내지 않는다(종료 0, 출력 빈 글).
- 맡기는 글(brief)에 "허가 목록 먼저 · 없을 때만 요청 한 번" 줄이 실린다.
- `clipboard.sh` 로 글 1 · 이미지 1 · 영상 1 을 한 번에 올리면 클립보드 항목이 3개다(맥, 실제 실행).
- 관련 시험(`core/tests/test-lead.sh`, 새 `core/tests/test-clipboard.sh`) + 순수성 · 카탈로그 검사가 두 셸에서 통과한다.

## Suggested path

1. 에이전트 하나가 `list_granted_applications` 를 읽기만 부르고, 지휘 세션이 받은 허가가 보이는지 적는다(WRAPUP 4번) — 허가가 보이는지 읽기 호출로 확인한다
2. 시험을 먼저 고친다: T42 무늬 시험은 그대로, deny/brief · rules · call_kind · gate-tool 기대값을 새 뜻으로 — 시험이 먼저 실패하는지 본다
3. `scv_lead_screen_text` 의 deny 를 빈 글로, brief 를 새 규칙 줄로 — `scv_lead_screen_text`
4. `scv_lead_rules_text` 셋째 줄 · 첫째 줄 일 목록을 고친다 — `scv_lead_rules_text`
5. `scv_lead_call_kind` 의 화면 예외를 지우고 멈춤 글의 예외 말을 고친다 — `scv_lead_call_kind`
6. `lead.sh gate-tool` 이 장부에 적지 않고 끝나게 한다 — `lead.sh gate-tool`
7. 클립보드 순수 단계와 명령을 만든다 — `scv_clip_items`, `scv_clip_jxa`, `clipboard.sh`
8. 맥에서 글 · 이미지 · 영상 세 개를 올리고 항목 수를 읽어 증거로 남긴다 — 실제 클립보드에 세 항목이 올라가는지 확인한다
9. `core/contracts/host-profile.md` · CHANGELOG 글을 새 뜻으로 고친다 — 계약 글과 바뀐 내용을 적는다
10. 관련 시험 + 순수성 · 카탈로그 검사를 두 셸에서 돌린다 — 관련 시험을 돌린다
11. 맡기는 글의 화면 조작 줄에 조작 규칙을 더한다 — 요소 번호로 누르고 좌표 · 창 번호는 쓰지 않고, 글은 app_type 으로, 파일은 첨부 단추나 폴더로, 붙여넣기는 사람에게 — 그리고 Gemini 입력창에 app_type 으로 시험 글을 넣어 본다 — `scv_lead_screen_text`

## Related Documents

- `core/scripts/lib/lead.sh` (640~646, 665~690, 1636~1669)
- `core/scripts/lead.sh` (gate-tool, mark, brief)
- `core/contracts/host-profile.md` (`SCV_LEAD_SCREEN_TOOLS`)
- `core/tests/test-lead.sh` (T42 · T44)

## Risks / Open Questions

- 1단계에서 에이전트가 지휘 세션의 허가를 보지 못하면, 에이전트마다 허가 요청이 다시 뜬다 — 그때는 계획을 멈추고 사람에게 보고한다(확인되지 않음).
- 래퍼의 `on-lead-tool.sh` 훅 등록은 남는다 — 할 일이 없는 훅이 도구 호출마다 한 번 돈다(빠른 끝남). 지우는 일은 래퍼 쪽 후속.
- 영상 파일을 NSPasteboard 에 파일 URL 로 올렸을 때 Gemini 가 받는지는 앱마다 다르다(미검증) — 8단계는 클립보드 항목 수까지만 확인한다.
- 지휘 세션의 화면 호출을 "일"로 세면, 사람에게 보여 주려고 한 번 찍는 일도 멈춤 글을 받는다 — 같은 호출을 다시 부르면 지나간다.

## 변경 이력

- **2026-12-18 추가** — 10단계 뒤에 새 단계
  - 새 단계: 맡기는 글의 화면 조작 줄에 조작 규칙을 더한다
  - 이유: 사용자 승인(에이전트 조작 규칙 추가): 백그라운드 조작은 클립보드 붙여넣기를 일부러 막고, 좌표 · 창 번호 호출은 사람이 쓰는 동안 끊긴다

## Links

- Raw originals: (listed in frontmatter)
- Wrap-up: [`WRAPUP.md`](./WRAPUP.md)
- Related PRs:
