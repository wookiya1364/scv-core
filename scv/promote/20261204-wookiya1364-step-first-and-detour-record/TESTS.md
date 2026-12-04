# Test Plan — 단계 신호는 일하기 전에, 나온 계획은 멈춤 기록으로

## Overview

본체: 단계 신호 전의 첫 쓰기를 한 번 막는지, 새 계획이 열린 계획을 적고 멈춤 기록이 없으면 턴 끝에 막는지 본다. 창: 막 만든 계획이 신호 전에도 띠 · 화면에 나오는지 본다.

## Test scenarios

### T1. 본체 — 쓰기 앞 판정과 도구 앞 훅 (core/tests/test-step-first.sh S1 · S3 · S4 · S7)

- **Run**: 대시보드 켜짐 · 진행 중 계획 있음 · 신호 없음에서 scv 밖 파일을 두 번 쓴다. 신호 있음 · scv 안 · 꺼짐 · 계획 없음도 본다.
- **Expected**: 첫 쓰기만 거절 글(단계 보고 도구 이름 포함), 두 번째와 나머지 경우는 거절 없음. 새 턴에는 다시 한 번.
- **Pass criterion**: S1 · S3 · S4 · S7 통과.

### T2. 본체 — 나온 계획 (S2 · S5 · S6)

- **Run**: 이번 턴에 새 계획을 만들고 본문에 열린 계획 이름을 적는다. 턴을 끝낸다. pause 뒤 다시 끝낸다. 이름을 적지 않은 새 계획, 턴 전부터 있던 계획도 본다.
- **Expected**: 첫 끝은 block(pause 명령 알림), pause 뒤 pass. 나머지는 pass.
- **Pass criterion**: S2 · S5 · S6 통과.

### T3. 창 — 막 만든 계획 (fresh-plan T1 ~ T3)

- **Run**: 앞 계획의 신호 뒤에 새 계획을 만들고(승인 시각 있음, 제목이 조금 다름), 신호 없이 창을 그린다. 그다음 첫 신호를 보낸다.
- **Expected**: 띠가 "지금 하는 계획 · <새 계획>"과 "막 만든 계획 — 아직 단계 신호 없음"을 보이고 화면이 새 계획. 첫 신호 뒤에는 "1단계 · 마지막 신호".
- **Pass criterion**: fresh-plan T1 ~ T3 통과.

### T4. 지난 시험

- **Expected**: 관련 본체 시험과 대시보드 시험 전체가 그대로 통과한다.

## How to run

```bash
bash core/tests/test-step-first.sh
```

## Pass criteria

- T1 ~ T4 통과.
