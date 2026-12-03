---
title: 단계 신호가 열린 채 남지 않는다 — 확인 기다림 상태 · 측정 끝 알림 · 이름으로 다시 맞추기
slug: 20261203-wookiya1364-step-signals-settle
created_at: 2026-12-03
status: planned
---

# Architecture — 단계 신호가 열린 채 남지 않는다

> 이 기능의 그림 둘과 번호식 설명. **`/scv:work` 전에 읽고 고친다** — 그림은 계획에서 만든 것이라 틀린 곳이 있을 수 있다.

## 1. Component data flow

신호를 받는 길(위)과 창을 그리고 메시지에 글을 덧붙이는 길(아래). 판정은 모두 순수 함수이고, 저장소 · 화면 · 메시지는 양 끝에만 있다.

```mermaid
%%{init: {'theme':'base', 'themeVariables': {'primaryColor':'#1e1e1e','primaryTextColor':'#fff','primaryBorderColor':'#9096a8','lineColor':'#e7e9f0','secondaryColor':'#2d2d2d','tertiaryColor':'#1e1e1e','background':'#171922','edgeLabelBackground':'#171922'}}}%%
flowchart LR
  Claude[Claude — 단계 신호 도구] -->|"계획 · 단계 번호 · 상태(doing · done · blocked · review) · 메모"| Check[checkSignal]
  Check -->|"거절 까닭"| Claude
  Check -->|"받음"| Apply[applySignal]
  Apply -->|"신호 + 단계 이름 · 단계 수"| Store[(신호 저장소 — 최대 300개)]
  Apply -->|"새 신호들"| Quiet[quietOpenSteps]:::new
  Quiet -->|"이 세션의 30분 넘게 소식 없는 열린 단계"| Answer[signalAnswer]
  Answer -->|"기록함 + 열린 단계와 정리 방법"| Claude

  Store -->|"신호들"| Rematch[rematchSignals]:::new
  Plan[(계획서의 단계 목록)] -->|"번호 · 이름"| Rematch
  Rematch -->|"이름으로 번호를 다시 맞춘 신호들"| Merge[mergeMarks]
  Merge -->|"표시가 합쳐진 계획"| Stale[staleStepsOf]
  Stale -->|"확인 필요 단계들 (확인 기다림은 뺌)"| Stages[deriveStages]
  Stages -->|"단계 모습들 — 확인 기다림 포함"| Pane[SCV 창]

  Merge -->|"확인 기다림 단계들"| ReviewText[reviewNoticeText]:::new
  Behind[(뒤 일 목록과 주인 단계)] -->|"끝난 뒤 일의 주인 단계"| Ended[endedBehindSteps]:::new
  Ended -->|"아직 진행 중인 단계들"| EndText[behindEndNoticeText]:::new
  ReviewText -->|"한 줄 — 도중: 묻지 말고 계속 · 끝: 한 번에 정리"| Compose[사람의 메시지에 글 덧붙이기]
  EndText -->|"한 줄"| Compose
  Compose -->|"메시지 + 한 줄들"| Claude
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
    Types[types/index.d.ts — 신호의 모양]
    Words[hooks/words.ts — 창의 글]
    ModTest[hooks/register.test.tsx]
    NewFns[새 함수 다섯 — 다시 맞추기 · 한 줄 둘 · 열린 단계]:::new
  end
  subgraph "scv-core — core"
    WorkDoc[protocols/work.md — 단계 보고 규칙]
    StepLine[scripts/lib/step-report.sh — 매 턴 안내 한 줄]
    PlanLink[scripts/plan-link.sh — 진행 기록 명령]
    CoreTest[tests/test-step-report.sh · test-plan-link.sh]
  end
  Model -->|"×7 cochange"| Register
  Model -->|"×7 cochange"| ModTest
  Model -->|"×6 cochange"| Types
  Register -->|"×6 cochange"| Types
  NewFns -.->|"같은 파일에 더함"| Model
  Register -.->|"확인 기다림 글"| Words
  StepLine -.->|"상태 목록에 review"| WorkDoc
  PlanLink -.->|"--state review"| WorkDoc
  CoreTest -.-> StepLine
  CoreTest -.-> PlanLink
  WorkDoc -.->|"규칙 글이 도구의 상태를 설명"| Model
  classDef new fill:#FFE082,stroke:#F57C00,stroke-width:2px,color:#000
```

## 3. Screen mockups

### SCV 창 — 계획의 단계 흐름

```screen
{
  "title": "SCV 창 — 단계 흐름 (확인 기다림이 따로 보인다)",
  "autoMarkers": false,
  "body": [
    { "type": "card", "title": "한 줄 요약", "marker": "1", "body": [
      { "type": "text", "value": "진행 4/9 · 진행 중 2 · 확인 기다림 1 · 확인 필요 0" } ] },
    { "type": "card", "title": "단계 흐름", "marker": "2", "body": [
      { "type": "text", "value": "✓ 1 실패하는 시험을 쓴다 — 끝" },
      { "type": "text", "value": "✓ 2 설정 값을 읽는다 — 끝" },
      { "type": "text", "value": "◐ 3 설정 화면을 만든다 — 확인 기다림 · 12분 전" },
      { "type": "text", "value": "   볼 것: 설정 화면 영상 보냄" },
      { "type": "text", "value": "● 4 속도 측정을 돌린다 — 진행 중(백그라운드)" },
      { "type": "text", "value": "● 5 수치를 맞춘다 — 진행 중" },
      { "type": "text", "value": "○ 6 릴리스 — 대기" } ] },
    { "type": "card", "title": "Claude 가 신호를 보냈을 때 받는 답", "marker": "3", "body": [
      { "type": "text", "value": "기록함: 5단계 시작 — 진행 2/9 · 진행 중: 2 · 4 · 5단계" },
      { "type": "text", "value": "소식 없는 열린 단계: 2단계(31분 전 시작)" },
      { "type": "text", "value": "끝났으면 done · 사람을 기다리면 review · 못 가면 blocked · 같이 하는 중이면 그대로" } ] },
    { "type": "card", "title": "사람의 다음 메시지에 덧붙는 글", "marker": "4", "body": [
      { "type": "text", "value": "[SCV] 확인 기다림: 설정 화면 계획 3단계 — 묻지 말고 계속. 이 메시지가 그 단계를 말할 때만 done 또는 doing" },
      { "type": "text", "value": "[SCV] 뒤 일이 끝남: 설정 화면 계획 4단계 — 결과를 읽고 done · blocked · review" } ] }
  ],
  "functions": [
    { "marker": "1", "title": "한 줄 요약", "step": "deriveStages",
      "notes": ["확인 기다림 수가 확인 필요와 따로 선다", "확인 기다림 단계는 확인 필요로 세지 않는다 (staleStepsOf)"] },
    { "marker": "2", "title": "단계 흐름", "step": "mergeMarks",
      "notes": ["확인 기다림 단계는 제 모습(◐)과 메모 한 줄을 가진다", "계획 가운데에 단계를 넣거나 지워도 표시는 단계 이름을 따라간다 (rematchSignals)", "여러 단계가 같이 진행 중일 수 있다 — 막지 않는다"] },
    { "marker": "3", "title": "신호의 답", "step": "signalAnswer",
      "notes": ["신호는 언제나 받아들인다 — 거절하지 않는다", "이 세션이 시작했고 30분 넘게 소식 없는 열린 단계만 덧붙인다 (quietOpenSteps)", "다른 세션의 단계 · 뒤에서 도는 단계는 덧붙이지 않는다"] },
    { "marker": "4", "title": "메시지에 덧붙는 글", "step": "reviewNoticeText",
      "notes": ["확인 기다림은 일을 세우지 않는다 — 일하는 도중에는 사람에게 묻지 않는다", "남은 단계가 없으면 글이 바뀐다: 끝 질문에서 확인 기다림 단계를 한 번에 확인받고 done", "확인 기다림 단계가 있을 때만 — 5개까지 이름을 대고 나머지는 외 N개", "뒤 일이 끝났는데 주인 단계가 아직 진행 중일 때만 (endedBehindSteps · behindEndNoticeText)", "단계가 정리되면 다음 메시지부터 사라진다"] }
  ],
  "statesTitle": "단계 신호의 상태",
  "states": [
    { "marker": "5", "label": "상태 넷", "body": [
      { "type": "table", "columns": ["상태", "창의 글", "다음에 갈 수 있는 상태"], "rows": [
        ["doing", "진행 중", "done · blocked · review"],
        ["review (새)", "확인 기다림 — 일은 계속 감", "done · doing · blocked"],
        ["blocked", "막힘", "doing · done · review"],
        ["done", "끝", "없음 — 다시 열 수 없음(지금과 같음)"]] } ] },
    { "marker": "6", "label": "저장되는 신호", "body": [
      { "type": "table", "columns": ["칸", "쓰임"], "rows": [
        ["계획 이름 · 단계 번호", "지금의 열쇠 — 그대로"],
        ["단계 이름 (새)", "번호가 밀렸을 때 다시 맞추는 열쇠"],
        ["단계 수 (새)", "이름이 사라졌을 때 고친 것인지 지운 것인지 가림"]] } ] }
  ],
  "validations": {
    "title": "거절과 가장자리",
    "columns": ["번호", "조건", "보이는 것", "영향"],
    "rows": [
      ["3", "review 에 메모가 없음", "\"확인 기다림에는 무엇을 볼지(note)가 필요합니다\"", "신호를 적지 않음"],
      ["3", "끝난 단계에 review", "\"N단계는 이미 끝났습니다\"", "지금의 규칙 그대로"],
      ["3", "소식 없는 앞 단계가 있는데 새 단계를 시작", "받아들임 + 답에 열린 단계", "거절 0 — 나란히 하기를 막지 않음"],
      ["2", "신호의 단계 이름이 다른 번호에 있음", "표시가 그 번호로 옮겨 감", "저장된 신호의 수는 그대로"],
      ["2", "이름이 사라졌고 단계 수가 그대로", "같은 번호에 표시가 남음", "이름만 고친 것으로 봄"],
      ["2", "이름이 사라졌고 단계 수가 달라짐", "어느 단계에도 표시가 없음", "지운 단계로 봄"],
      ["2", "단계 이름이 없는 옛 신호", "지금처럼 번호로 붙음", "바뀌지 않음"]
    ]
  }
}
```
