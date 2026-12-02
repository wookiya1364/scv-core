# Test Plan — 대화를 비운 뒤에도 편집 허가가 이어진다

## Overview

편집 검사(`core/template/hooks/guard.sh`)를 훅 입력 그대로 불러, 비운 뒤 세션(새 세션 번호 · 대화 기록 머리에 앞 세션 줄)의 첫 편집이 어떻게 판정되는지 본다. 거절인지는 이 규칙의 이유 글("no SCV action has run in this session")로 가른다 — 다른 규칙의 거절과 섞이지 않게.

## Test scenarios

### T1. 앞 세션이 허가를 받았으면 비운 뒤 첫 편집이 거절되지 않는다

- **Setup**: 세션 A 가 액션 시작(mint)으로 허가를 받는다. 세션 B 의 대화 기록 머리에 `derived-from` 줄(A, via clear)이 있다.
- **Run**: 세션 B 로 작업 폴더 밖 파일(`src/app.js`) 편집을 검사에 넣는다.
- **Expected**: 이 규칙의 거절 글이 없다. B 의 허가 파일이 생긴다.
- **Pass criterion**: 거절 글 0건 · B 의 허가 파일이 비어 있지 않음. 고치기 전에는 거절 글 1건으로 실패한다.

### T2. 이어받은 뒤에는 대화 기록 없이도 통과한다

- **Setup**: T1 뒤.
- **Run**: 세션 B 의 같은 편집을 대화 기록 경로 없이 다시 넣는다.
- **Expected**: 거절 글이 없다(B 자신의 허가 기록으로 통과).
- **Pass criterion**: 거절 글 0건.

### T3. 앞 세션에 허가가 없으면 전과 같이 거절한다

- **Setup**: 허가를 받은 적 없는 세션 C. 세션 D 의 대화 기록 머리에 `derived-from` 줄(C).
- **Run**: 세션 D 의 편집을 넣는다.
- **Expected**: 이 규칙의 거절 글이 나온다. D 의 허가 파일은 없다.
- **Pass criterion**: 거절 글 1건 · 허가 파일 없음.

### T4. 앞 세션 줄이 없거나 대화 기록 경로가 없으면 전과 같이 거절한다

- **Setup**: 세션 A 는 허가가 있다. 세션 E 의 대화 기록에 `derived-from` 줄이 없다. 세션 F 는 대화 기록 경로가 없다.
- **Run**: E · F 의 편집을 넣는다.
- **Expected**: 둘 다 거절 글이 나온다.
- **Pass criterion**: 거절 글 각 1건.

### T5. 다른 프로젝트에서 받은 허가는 넘어오지 않는다

- **Setup**: 세션 A 가 프로젝트 1 에서 허가를 받았다. 세션 G 의 대화 기록 머리에 `derived-from` 줄(A).
- **Run**: 세션 G 로 프로젝트 2 의 파일 편집을 넣는다.
- **Expected**: 거절 글이 나온다.
- **Pass criterion**: 거절 글 1건.

### T6. 파일 이름으로 못 쓰는 앞 세션 번호는 버린다

- **Setup**: 허가 저장소 바깥에 내용이 있는 파일을 두고, 세션 H 의 `derived-from` 줄에 그 파일을 가리키는 경로 조각(`../바깥`)을 번호로 적는다.
- **Run**: 세션 H 의 편집을 넣는다. 순수 함수 `scv_guard_parent_ids` 에 후보(`a-1`, `../x`, 자기 번호, 빈 줄, `None`)를 넣는다.
- **Expected**: 거절 글이 나온다. 함수는 `a-1` 과 `None` 만 돌려준다.
- **Pass criterion**: 거절 글 1건 · 함수 출력이 두 줄(`a-1`, `None`).

### T7. 계획 파일 만들기도 이어받은 허가로 통과한다

- **Setup**: T1 과 같은 A · 새 세션 I(대화 기록 머리에 A).
- **Run**: 세션 I 로 `scv/promote/x/PLAN.md` 만들기를 넣는다.
- **Expected**: "may not be created by hand" 거절 글이 없다.
- **Pass criterion**: 그 거절 글 0건. 고치기 전에는 1건으로 실패한다.

## How to run

```bash
bash core/tests/test-guard-clear-receipt.sh
```

## Pass criteria

- T1 ~ T7 이 모두 `ok` 로 끝나고 종료 코드가 0 이다.
- 고치기 전 코드에서는 T1 · T7 이 실패한다.

## Related Documents
