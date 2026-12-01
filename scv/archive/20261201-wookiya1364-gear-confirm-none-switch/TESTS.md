# Test Plan — 기어 하나만 확인 없이 끝까지 돈다

## Overview

기어 글에 `confirm: none` 이 있을 때만 밖으로 나가는 단계의 확인이 꺼지는지, 그리고 그 밖의 멈춤과 검사가 그대로인지 본다. 시험은 임시 폴더에 시험용 기어와 톱니를 만들어 실행기를 실제로 돌린다.

## Test scenarios

### T1. 줄이 있는 기어는 멈추지 않는다

- **Setup**: 밖으로 표시 톱니 둘을 잇는 기어. 기어 글에 `confirm: none`.
- **Run**: `gear.sh run <기어>`
- **Expected**: 두 톱니가 차례로 돌고 결과가 나온다.
- **Pass criterion**: 종료 코드 0 · 표준 출력에 끝 톱니의 결과 · 표준 오류에 `GEAR_NO_CONFIRM:` 줄 2개.

### T2. 줄이 없는 기어는 지금처럼 멈춘다

- **Setup**: T1 과 같은 톱니, 기어 글에 confirm 줄 없음.
- **Run**: `gear.sh run <기어>`
- **Expected**: 첫 톱니 앞에서 멈춘다. 아무 톱니도 돌지 않는다.
- **Pass criterion**: 종료 코드 11 · 출력에 `[기어 확인` 표 · 톱니가 남기는 표시 파일이 없다.

### T3. 판단 단계는 스위치와 상관없이 멈춘다

- **Setup**: 톱니(밖으로) | @ | 톱니(밖으로) 흐름, `confirm: none`.
- **Run**: `gear.sh run <기어>` → 나온 표로 `gear.sh resume <표>`
- **Expected**: 첫 톱니는 바로 돌고 판단 단계에서 멈춘다. 이어 가면 끝 톱니가 확인 없이 돈다.
- **Pass criterion**: 첫 실행 종료 코드 10 · 이어 가기 종료 코드 0.

### T4. 값이 none 이 아니면 확인을 끄지 않는다

- **Setup**: 기어 글에 `confirm: off`, 또 하나는 `confirm: None`.
- **Run**: `gear.sh run <기어>` · `gear.sh check`
- **Expected**: 둘 다 멈춘다. 검사가 잘못된 값을 알린다.
- **Pass criterion**: run 종료 코드 11 · check 출력에 `GEAR_CONFIRM_BAD:` 줄 2개 · check 종료 코드 1.

### T5. 안쪽 기어의 줄은 바깥으로 번지지 않는다

- **Setup**: 안쪽 기어(`confirm: none`, 밖으로 톱니 하나)를 흐름에 넣은 바깥 기어(줄 없음). 반대로 바깥에만 줄이 있는 짝도 만든다.
- **Run**: 바깥 기어를 각각 돌린다.
- **Expected**: 바깥에 줄이 없으면 멈추고, 바깥에 줄이 있으면 안쪽의 밖으로 톱니도 멈추지 않는다.
- **Pass criterion**: 앞의 것 종료 코드 11 · 뒤의 것 종료 코드 0.

### T6. 톱니를 직접 돌리면 지금처럼 멈춘다

- **Setup**: 밖으로 표시 톱니 하나.
- **Run**: `gear.sh run <톱니>`
- **Pass criterion**: 종료 코드 11.

### T7. 목록 · 사전 · 검사에 보인다

- **Setup**: 줄이 있는 기어 하나, 없는 기어 하나.
- **Run**: `gear.sh list` · `gear.sh index` · `gear.sh check`
- **Expected**: 목록의 기어 줄에 확인 칸이 있고, 줄이 있는 기어는 `확인 없이`, 없는 기어는 `-`. 사전에서 줄이 있는 기어의 줄만 `confirm=none` 으로 끝난다. 검사는 줄이 있는 기어마다 알림 한 줄을 내고 통과한다.
- **Pass criterion**: 세 출력에 위 글이 있다 · 줄이 없는 기어의 사전 줄이 이 변경 전과 글자까지 같다 · check 종료 코드 0 · check 출력에 `GEAR_NO_CONFIRM:` 줄 1개.

### T8. 위험한 명령 검사는 그대로다

- **Setup**: 표시가 effect 인데 지우는 명령이 든 톱니를 흐름에 둔 기어, `confirm: none`.
- **Run**: `gear.sh run <기어>`
- **Pass criterion**: 종료 코드 1 · `GEAR_ERROR:` · 아무 톱니도 돌지 않는다.

### T9. 순수 함수의 예시가 맞는다

- **Run**: 순수 함수 목록 검사와 예시 실행.
- **Pass criterion**: 새 함수 둘(`scv_gear_confirm_switch` · `scv_gear_skip_line`)과 고친 함수 둘의 예시가 모두 맞고, 목록 검사가 통과한다.

### T10. 창의 기어 줄과 실행 버튼

- **Setup**: 창 모드의 시험 도구에 줄이 있는 기어 글과 없는 기어 글.
- **Expected**: 줄이 있는 기어는 꼬리표 `확인 없이`가 보이고 누르면 확인 카드 없이 실행 글을 보낸다. 줄이 없는 밖으로 기어는 지금처럼 확인 카드가 뜬다.
- **Pass criterion**: `gearConfirmOff` · `runPlan` 의 시험이 통과하고, 창 모드 시험 묶음 전체가 통과한다.

## How to run

```bash
bash core/tests/test-gear-run.sh
```

## Pass criteria

- T1–T9 가 본체의 기어 시험에서 통과한다(맥과 리눅스 — 리눅스는 PR 검사에서).
- T10 이 창 모드 시험에서 통과한다.
- 시험용 기어 둘을 실제로 돌린 출력이 증거 그림으로 남는다.

## Related Documents
