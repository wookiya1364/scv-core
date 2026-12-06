# Test Plan — PR 을 만들기 전에 저장소가 정한 검사가 스스로 돈다

## Overview

설정에 검사 명령을 적은 저장소에서 PR 도구와 검사 스크립트가 그 명령을 돌리는지, 실패하면 PR 을 만들지 않고 실패한 시험 이름과 실패 줄을 보이는지, 통과하면 한 줄만 내고 지나가는지, 설정이 없으면 아무 일도 하지 않는지 확인한다. 모두 임시 저장소와 가짜 `gh` 로 본다. 실제 네트워크와 실제 PR 은 쓰지 않는다.

## Test scenarios

### T1. 판단과 글 만들기 — 순수 함수

- **Setup**: `core/scripts/lib/pr-precheck.sh` 를 불러온다.
- **Run**: 네 함수에 값을 넣어 부른다.
- **Expected**:
  - `scv_precheck_decide`: 명령 없음 · 빈칸뿐 → `skip`. 명령 · 지문이 지난 기록과 같음 → `reuse`. 지문이 다름 · 명령이 다름 · 지문이 빔 · 기록이 없음 → `run`.
  - `scv_precheck_start_line`: 지난번 초가 62 → 줄에 `62초` 가 있다. 초가 없음 → 측정한 적 없다는 말이 있다. 둘 다 한 줄이고 명령이 들어 있다.
  - `scv_precheck_fail_summary`: 겹쳐 돌린 기록(`FAIL  3s  tests/test-b.sh` 줄 + `✖ FAIL: …` 줄)에서 시험 이름 `tests/test-b.sh` 와 실패 줄을 낸다. 차례로 돌린 기록(`==> test-b.sh` 뒤 실패)에서는 `test-b.sh` 를 낸다. 실패 표시가 없는 기록은 끝의 몇 줄을 낸다. 한도를 넘는 줄은 내지 않는다.
  - `scv_precheck_pass_line`: `54` → 한 줄, `54초` 가 있다.
- **Pass criterion**: 견준 값이 모두 같다(견준 수와 틀린 수를 출력 — 틀린 수 0).

### T2. 설정이 없으면 건너뛴다

- **Setup**: 임시 저장소. 설정 파일에 `SCV_PR_PRECHECK` 가 없다. `tests/run.sh` 는 있다(실패하는 파일).
- **Run**: 검사 스크립트를 돌린다.
- **Expected**: 출력이 없고 종료 코드 0. `tests/run.sh` 는 돌지 않는다.
- **Pass criterion**: 출력 0바이트 · 종료 코드 0 · 실행 표시 파일 없음.

### T3. 바깥층 시험이 실패하면 멈춘다

- **Setup**: 임시 저장소. `tests/run.sh` 가 `==> test-a.sh` · `==> test-b.sh` 를 내고 `✖ FAIL: 시간표에 줄이 없다` 를 낸 뒤 1 로 끝난다. 설정에 `SCV_PR_PRECHECK` = `bash tests/run.sh`.
- **Run**: 검사 스크립트를 돌린다.
- **Expected**: 시작 줄 한 줄, 실패한 시험 이름 `test-b.sh`, 실패 줄 `시간표에 줄이 없다` 가 보이고 종료 코드 1. 통과 기록 파일은 생기지 않는다.
- **Pass criterion**: 종료 코드 1 · 출력에 `test-b.sh` 와 `시간표에 줄이 없다` · 통과 기록 없음.

### T4. 통과하면 한 줄만 내고 지나간다

- **Setup**: T3 의 저장소에서 `tests/run.sh` 를 통과하는 것으로 바꾼다.
- **Run**: 검사 스크립트를 돌린다.
- **Expected**: 시작 줄 하나와 통과 줄 하나, 종료 코드 0. 명령의 출력은 보이지 않는다.
- **Pass criterion**: 종료 코드 0 · 출력 2줄(시작 1 + 통과 1).

### T5. 같은 내용이면 다시 돌지 않는다

- **Setup**: T4 뒤의 저장소(통과 기록 있음). `tests/run.sh` 는 돌 때마다 실행 표시 파일(저장소 밖)에 한 줄을 더한다.
- **Run**: 검사 스크립트를 한 번 더 돌린다. 그다음 저장소의 파일 하나를 바꾸고 또 돌린다.
- **Expected**: 두 번째에는 "이미 통과함" 한 줄만 내고 명령을 돌리지 않는다. 파일을 바꾼 뒤에는 다시 돈다. 그때의 시작 줄에는 지난번에 걸린 초가 있다.
- **Pass criterion**: 실행 표시 줄 수가 1 → 1 → 2.

### T6. PR 도구 — 검사가 실패하면 PR 을 만들지 않는다

- **Setup**: 기능 가지의 임시 저장소(보관 폴더는 커밋 전), 가짜 `gh`, 실패하는 `tests/run.sh`, 설정에 검사 명령.
- **Run**: PR 도구를 돌린다(`--no-push --no-rerun`).
- **Expected**: 종료 코드 1. 실패한 시험 이름이 보인다. 커밋이 늘지 않는다. 가짜 `gh` 가 `pr create` 로 불리지 않는다.
- **Pass criterion**: 종료 코드 1 · 커밋 수 그대로 · `pr create` 0번.

### T7. PR 도구 — 검사가 통과하면 PR 을 만든다

- **Setup**: T6 의 저장소에서 `tests/run.sh` 를 통과하는 것으로 바꾼다.
- **Run**: PR 도구를 돌린다.
- **Expected**: 종료 코드 0. 통과 줄이 보이고 가짜 `gh` 가 `pr create` 로 한 번 불린다.
- **Pass criterion**: 종료 코드 0 · `pr create` 1번.

### T8. PR 도구 — 설정이 없으면 지금과 같다. 미리 보기는 검사를 돌리지 않는다

- **Setup**: 설정에 검사 명령이 없는 저장소(실패하는 `tests/run.sh` 는 있음). 설정 파일이 아예 없는 저장소. 그리고 검사 명령이 있는 저장소.
- **Run**: 앞 저장소에서 PR 도구를 돌린다. 뒤 저장소에서 `--dry-run` 으로 돌린다.
- **Expected**: 앞 — PR 이 만들어지고 출력에 검사 줄이 없다. 뒤 — 미리 보기가 나오고 `tests/run.sh` 는 돌지 않는다.
- **Pass criterion**: 앞 `pr create` 1번 · 검사 줄 0개. 설정 파일이 없는 저장소도 `pr create` 1번(걷어 낼 설정 키가 0개인 경우). 뒤 종료 코드 0 · 실행 표시 없음.

### T9. 기어의 관문 — 실패한 명령의 마지막 줄이 보인다

- **Setup**: 본체 저장소의 관문 톱니(`scv/gears/teeth/ci-gate.sh`). 이 파일이 없는 사본에서는 건너뛴다.
- **Run**: 실패 줄 하나(다섯째 칸에 마지막 줄)를 넣는다. 통과 줄 하나를 넣는다.
- **Expected**: 실패 — 종료 코드 1, 알림에 명령 · 기록 경로 · 마지막 줄이 있다. 통과 — `RELEASE_OK: 1개 통과`.
- **Pass criterion**: 두 경우의 종료 코드와 글이 같다.

### T10. `test-turn-cost.sh` — 낡은 jq 에서는 건너뛴다

- **Setup**: `--version` 에 `jq-1.6` 을 내는 가짜 jq 를 실행 경로 앞에 둔다. 이 시험 파일이 없는 사본에서는 건너뛴다.
- **Run**: `tests/test-turn-cost.sh` 를 돌린다.
- **Expected**: 건너뛴다는 한 줄을 내고 종료 코드 0.
- **Pass criterion**: 종료 코드 0 · 출력에 `건너뜀` 과 `1.7`.

## How to run

```bash
bash core/tests/test-pr-precheck.sh && /bin/bash core/tests/test-pr-precheck.sh
```

## Pass criteria

- 위 명령이 종료 코드 0 으로 끝난다(두 bash 모두 `FAIL=0`).
- 본체 저장소에서 `bash core/scripts/pr-precheck.sh` 가 통과 줄을 내고 종료 코드 0 으로 끝난다(바깥층 시험 14개).

## Related Documents
