# Test Plan — 훅이 아래 폴더에서도 돈다

## Overview

작업 폴더가 프로젝트의 아래 폴더에 있을 때 훅 다섯이 프로젝트를 찾아 도는지, SCV 를 쓰지 않는 폴더와 저장소의 경계 밖에서는 지금처럼 조용한지 확인한다. 임시 저장소를 만들어 훅을 직접 돌린다.

## Test scenarios

### T1. 글을 보낼 때의 훅 — 아래 폴더에서도 규칙이 실린다

- **Setup**: 임시 저장소(`scv/journal` · 설정 파일 · `scv/promote/x`).
- **Run**: 맨 위 폴더에서 한 번, `scv/promote/x` 에서 한 번 훅을 돌린다.
- **Expected**: 두 출력이 모두 비어 있지 않고, 언어 규칙 줄이 둘 다 있다.
- **Pass criterion**: 아래 폴더의 출력에 `[SCV 언어]` 가 있다.

### T2. 턴이 끝날 때의 훅 — 아래 폴더에서 끝난 턴이 프로젝트의 대화 기록에 적힌다

- **Setup**: T1 의 저장소, 원본 기록 파일(사용자 글 하나 · 답 하나).
- **Run**: `scv/promote/x` 에서 글을 보낼 때의 훅을 돌리고, 같은 폴더에서 턴 끝 훅을 돌린다.
- **Expected**: 프로젝트의 `scv/conversations/` 에 파일이 하나 생기고 그 안에 턴 블록이 하나 있다. 아래 폴더 안에는 `scv` 폴더가 생기지 않는다.
- **Pass criterion**: 대화 기록 파일 1개, `## Turn 1` 줄 1개, `scv/promote/x/scv` 없음.

### T3. 깊은 아래 폴더와 scv 밖의 아래 폴더

- **Setup**: T1 의 저장소에 `src/a/b/c` 폴더.
- **Run**: `src/a/b/c` 에서 글을 보낼 때의 훅을 돌린다.
- **Expected**: 규칙이 실린다.
- **Pass criterion**: 출력에 `[SCV 언어]` 가 있다.

### T4. SCV 를 쓰지 않는 폴더 — 조용하다

- **Setup**: `scv` 폴더가 없는 임시 저장소(`.git` 있음), 그 아래 폴더.
- **Run**: 두 폴더에서 훅 다섯을 돌린다.
- **Expected**: 출력이 없고 끝 값이 0 이다. 폴더에 새 파일이 생기지 않는다.
- **Pass criterion**: 출력 0바이트 · 끝 값 0 이 10번.

### T5. 저장소의 경계를 넘지 않는다

- **Setup**: `scv` 가 있는 바깥 저장소 안에, `scv` 가 없는 안쪽 저장소(`.git` 있음)를 둔다.
- **Run**: 안쪽 저장소와 그 아래 폴더에서 글을 보낼 때의 훅 · 턴 끝 훅을 돌린다.
- **Expected**: 출력이 없다. 바깥 저장소의 `scv/conversations` 와 `scv/journal` 에 아무것도 적히지 않는다.
- **Pass criterion**: 출력 0바이트, 바깥 저장소의 대화 기록 파일 0개.

### T6. 나머지 훅 셋도 아래 폴더에서 프로젝트를 찾는다

- **Setup**: T1 의 저장소.
- **Run**: `scv/promote/x` 에서 세션이 시작될 때의 훅(비움) · 선택에 답할 때의 훅 · 언어 검사 훅을 돌린다.
- **Expected**: 셋 모두 끝 값 0. 세션이 시작될 때의 훅은 프로젝트의 짝 표(`scv/journal/.help-rec-sessions`)에 "비운 뒤 열림" 줄을 남긴다 — 아래 폴더에서 돌았어도 프로젝트의 파일에.
- **Pass criterion**: 끝 값 0 이 3번, 프로젝트의 짝 표에 그 세션의 줄 1개.

### T7. 훅 틀에 "작업 폴더만 보는 가드"가 없다

- **Setup**: 본체의 훅 틀 폴더.
- **Run**: 훅 다섯의 글을 읽는다.
- **Expected**: `[[ -d scv ]] || exit 0` 한 줄짜리 가드가 어느 파일에도 없고, 다섯 파일의 찾는 줄이 글자까지 같다.
- **Pass criterion**: 옛 가드 0개, 찾는 줄의 지문이 1가지.

### T8. 맨 위 폴더에서는 지금과 같다

- **Setup**: 지난 시험.
- **Run**: 턴 기록 · 종료 알림 · 매 턴 훅의 지난 시험을 돌린다.
- **Expected**: 기대값을 바꾸지 않고 모두 통과한다.
- **Pass criterion**: 실패 0개.

## How to run

```bash
bash core/tests/test-hooks-subfolder.sh
```

## Pass criteria

- T1 ~ T8 이 모두 통과한다.
- `bash core/scripts/compute-template-digest.sh` 의 값이 `core/TEMPLATE_DIGEST` 와 같다.

## Related Documents
