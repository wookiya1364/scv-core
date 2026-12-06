# 고르기/release — 여럿 중 일부를 골라내거나 순서를 매긴다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_precheck_fail_summary
- 역할: 검사 기록(표준입력)에서 실패한 시험 이름과 실패 줄을 한도만큼 고르고, 마지막 줄에 한 줄 요약을 붙인다 — 실패 표시가 없으면 끝의 몇 줄
- 위치: scripts/lib/pr-precheck.sh · @deterministic · sh
- 예: `korean 3 <<< $'==> test-a.sh\n  ✓ ok\n==> test-b.sh\n  ✖ FAIL: 줄이 없다\ntest-b: PASS=1 FAIL=1' → $'실패한 시험: test-b.sh\n  ✖ FAIL: 줄이 없다\nPR 전 검사 실패 — 실패한 시험: test-b.sh · 첫 실패 줄: ✖ FAIL: 줄이 없다'`
- 예: `english 3 <<< $'PASS     1s  tests/test-a.sh\nFAIL     3s  tests/test-b.sh\n  ✖ FAIL: no row\nrun-focused: pass=1 fail=1 jobs=4 wall=3s' → $'failed tests: tests/test-b.sh\n  ✖ FAIL: no row\nPR precheck failed — failed tests: tests/test-b.sh · first failing line: ✖ FAIL: no row'`
- 예: `korean 2 <<< $'a\nb\nc' → $'  b\n  c\nPR 전 검사 실패 — 마지막 줄: c'`
