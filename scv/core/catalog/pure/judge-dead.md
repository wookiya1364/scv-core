# 판정/dead — 입력을 보고 예/아니오나 판정 이름 하나를 낸다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_dead_is_test
- 역할: 경로가 시험 파일로 보이는지 1 또는 0 으로 낸다 — 시험 폴더 안이거나 파일 이름이 시험 꼴일 때
- 위치: scripts/lib/dead-code.sh · @pure · sh
- 예: `"core/tests/test-a.sh" → "1"`
- 예: `"src/a.test.ts" → "1"`
- 예: `"pkg/a_test.go" → "1"`
- 예: `"tests/unit/a.py" → "1"`
- 예: `"e2e/login.spec.ts" → "1"`
- 예: `"src/latest.ts" → "0"`
- 예: `"core/scripts/a.sh" → "0"`
