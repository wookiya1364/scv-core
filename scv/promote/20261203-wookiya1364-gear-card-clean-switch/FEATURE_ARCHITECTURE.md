---
title: 기어 칸을 깔끔하게 — 묻기 스위치를 단추로, 정보 줄을 없애고, 스위치와 지우기를 이름 줄 아래로
slug: 20261203-wookiya1364-gear-card-clean-switch
created_at: 2026-12-03
status: planned
---

# Architecture — 기어 칸을 깔끔하게

> 이 기능의 그림 둘과 번호식 설명. **`/scv:work` 전에 읽고 고친다** — 그림은 계획에서 만든 것이라 틀린 곳이 있을 수 있다.

## 1. Component data flow

스위치를 누른 뒤의 길(위)과 기어 칸을 그리는 길(아래). 판정은 순수 함수이고, 기어 글을 쓰는 일과 명령을 돌리는 일만 끝에 있다.

```mermaid
%%{init: {'theme':'base', 'themeVariables': {'primaryColor':'#1e1e1e','primaryTextColor':'#fff','primaryBorderColor':'#9096a8','lineColor':'#e7e9f0','secondaryColor':'#2d2d2d','tertiaryColor':'#1e1e1e','background':'#171922','edgeLabelBackground':'#171922'}}}%%
flowchart LR
  Person[사람 — 스위치 단추] -->|"누름: 기어 이름 · 원하는 상태"| Press[창의 누름 처리]
  Press -->|"본체 자리 · 이름 · ask 또는 none"| Argv[gearSetConfirmArgv]:::new
  Argv -->|"gear.sh set-confirm 이름 none"| Cmd[gear.sh set-confirm]:::new
  Cmd -->|"기어 글 · ask 또는 none"| SetFn[scv_gear_confirm_set]:::new
  SetFn -->|"고친 기어 글"| GearFile[(기어 글 GEAR.md)]
  Cmd -->|"write_index"| Index[(기어 사전 INDEX.tsv)]
  Cmd -->|"GEAR_CONFIRM_SET 또는 GEAR_ERROR 한 줄"| Press

  Index -->|"사전의 줄들"| Rows[gearRows]
  Script[(깔린 gear.sh 의 사용법 줄)] -->|"글"| Acts[gearActsOf]
  Rows -->|"기어 줄 — 꼬리표: 묻지 않음"| Switch[gearSwitchOf]:::new
  Acts -->|"명령 이름들"| Switch
  Switch -->|"줄 없음 · 글만 · 글 + 단추"| Pane[SCV 창의 기어 칸]
  Run[(실행이 낸 줄들)] -->|"줄들 · 지금 상태"| Out[gearOutLines]:::new
  Out -->|"SCV 의 자기 줄을 뺀 줄들"| Pane
  Steps[(실행의 단계들)] -->|"단계들 · 걸린 시간"| Now[flowNowLine]
  Now -->|"지금 줄 — 표시 줄 없음"| Pane
  classDef new fill:#FFE082,stroke:#F57C00,stroke-width:2px,color:#000
```

## 2. Position in whole architecture

이 기능이 닿는 곳. 새로 생기는 것은 노란색이다. 선의 숫자는 지난 계획들에서 두 파일이 같이 바뀐 횟수다.

> Source: scv graph (built 2026-12-03)

```mermaid
%%{init: {'theme':'base', 'themeVariables': {'primaryColor':'#1e1e1e','primaryTextColor':'#fff','primaryBorderColor':'#9096a8','lineColor':'#e7e9f0','secondaryColor':'#2d2d2d','tertiaryColor':'#1e1e1e','background':'#171922','edgeLabelBackground':'#171922'}}}%%
flowchart TB
  subgraph "scv-mods — scv-dashboard"
    Model[hooks/model.ts — 판정하는 순수 함수]
    Register[hooks/register.tsx — 읽기 · 쓰기 · 그리기]
    Words[hooks/words.ts — 창의 글]
    ModTest[hooks/register.test.tsx]
    NewFns[새 함수 셋 — 스위치의 모습 · 명령 · 보일 줄]:::new
  end
  subgraph "scv-core — core/scripts"
    GearSh[gear.sh — 기어 명령]
    GearLib[lib/gear.sh — 기어의 순수 함수]
    SetCmd[set-confirm 명령 · 글 바꾸는 함수]:::new
  end
  subgraph "scv-core — core/tests"
    GearTest[test-gear-run.sh · test-gear-runs.sh]
  end
  Model -->|"×7 cochange"| Register
  Model -->|"×7 cochange"| ModTest
  GearSh -->|"×2 cochange"| GearLib
  NewFns -.->|"같은 파일에 더함"| Model
  SetCmd -.->|"명령은 gear.sh, 함수는 lib"| GearSh
  SetCmd -.-> GearLib
  Register -.->|"스위치가 명령을 돌림"| GearSh
  Register -.->|"새 문구"| Words
  GearTest -.-> SetCmd
  classDef new fill:#FFE082,stroke:#F57C00,stroke-width:2px,color:#000
```

## 3. Screen mockups

### SCV 창 — 펼친 기어 (돌리지 않을 때)

```screen
{
  "title": "SCV 창 — 기어 칸 (고친 뒤)",
  "autoMarkers": false,
  "body": [
    { "type": "card", "title": "저장해 둔 일(기어) 3", "body": [
      { "type": "text", "value": "하려는 일을 그냥 말해도 맞는 것을 씁니다" },
      { "type": "toolbar", "marker": "1", "items": [
        { "type": "button", "label": "▾ 지금 작업 폴더를 서버에 올림 · 묻지 않음", "variant": "secondary" },
        { "type": "button", "label": "실행", "variant": "secondary" } ] },
      { "type": "toolbar", "marker": "2", "items": [
        { "type": "button", "label": "밖으로 나갈 때 물어보기  끔", "variant": "secondary" },
        { "type": "button", "label": "켜기", "variant": "secondary" },
        { "type": "button", "label": "지우기", "variant": "danger" } ] },
      { "type": "text", "marker": "3", "value": "지금 작업 폴더를 서버에 올림 — 빌드 · 검증 · 교체" },
      { "type": "text", "value": "[ build ] — [ check ] — [ swap ] — [ open ]" },
      { "type": "button", "label": "Claude 에게 시키기", "variant": "secondary" } ] },
    { "type": "card", "title": "같은 기어 — 돌리는 중", "marker": "4", "body": [
      { "type": "text", "value": "▾ 지금 작업 폴더를 서버에 올림 · 돌리는 중 · 묻지 않음" },
      { "type": "text", "value": "지금 작업 폴더를 서버에 올림 — 빌드 · 검증 · 교체" },
      { "type": "text", "value": "[ build ✓ ] — [ check ✓ ] — [ swap ● ] — [ open ]" },
      { "type": "text", "value": "지금: 3/4 swap — 새 서버로 교체 · 42초" },
      { "type": "button", "label": "멈춤", "variant": "secondary" } ] }
  ],
  "functions": [
    { "marker": "1", "title": "기어 이름 줄", "step": "gearRows",
      "notes": ["꼬리표가 \"확인 없이\"에서 \"묻지 않음\"으로 바뀐다", "실행 단추는 지금 자리 그대로다"] },
    { "marker": "2", "title": "스위치 · 지우기 줄", "step": "gearSwitchOf",
      "notes": ["이름 줄 바로 아래, 설명 줄 위에 있다", "스위치는 밖으로 나가는 기어에만 있다", "옛 본체와 보는 세션에서는 글만 보이고 단추가 없다", "지우기는 지금처럼 한 번 더 물은 뒤에 지운다"] },
    { "marker": "3", "title": "설명과 단계 그림", "step": "gearRows",
      "notes": ["그 아래에 있던 정보 줄 넷이 없다: 이름 · 정할 값 · 이럴 때 · 밖으로 나감"] },
    { "marker": "4", "title": "돌리는 중", "step": "gearOutLines",
      "notes": ["스위치 · 지우기 줄이 없다 — 도는 기어의 설정은 바꾸지 않는다", "\"표시: …\" 줄과 \"│ GEAR_NO_CONFIRM: …\" 줄이 없다 (flowNowLine)", "실패하면 오류의 마지막 다섯 줄이, 끝나면 돌려준 값이 지금처럼 보인다"] }
  ],
  "actions": [
    { "marker": "2", "title": "켜기 / 끄기 단추", "step": "gearSetConfirmArgv",
      "notes": ["누르면 gear.sh set-confirm <이름> ask 또는 none 이 한 번 돈다", "한 번 더 묻지 않는다", "실패하면 까닭 한 줄이 기어 칸에 나오고 스위치의 글은 그대로다"] }
  ],
  "statesTitle": "스위치 줄의 모습",
  "states": [
    { "marker": "2", "label": "경우마다", "body": [
      { "type": "table", "columns": ["경우", "글", "단추"], "rows": [
        ["밖으로 나가는 기어 · 묻는 중", "밖으로 나갈 때 물어보기  켬", "끄기"],
        ["밖으로 나가는 기어 · 묻지 않음", "밖으로 나갈 때 물어보기  끔", "켜기"],
        ["밖으로 나가지 않는 기어", "없음", "없음 (지우기만)"],
        ["옛 본체 · 보는 세션", "글만", "없음"],
        ["돌리는 중", "줄 없음", "없음"]] } ] }
  ],
  "validations": {
    "title": "본체 명령의 거절",
    "columns": ["번호", "조건", "보이는 것", "영향"],
    "rows": [
      ["2", "없는 기어 · 톱니의 이름", "GEAR_ERROR 한 줄", "기어 글 · 사전 그대로"],
      ["2", "값이 ask · none 이 아님", "GEAR_ERROR 한 줄", "기어 글 · 사전 그대로"],
      ["2", "그 기어가 돌고 있음", "GEAR_ERROR 한 줄 → 창에 까닭 줄", "기어 글 · 사전 그대로"],
      ["2", "이미 그 상태", "GEAR_CONFIRM_SET 한 줄", "기어 글이 글자까지 그대로"]
    ]
  }
}
```
