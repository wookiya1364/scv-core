# 세기/dead — 개수 · 길이 · 합계를 센다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_dead_refs
- 역할: 찾은 줄들에서 이름마다 쓰는 곳 수 · 정의 수 · 그 이름을 쓰는 시험 파일을 센다 — 주석 줄과 정의 줄은 세지 않고, 시험 파일의 줄은 쓰는 곳으로 치지 않는다
- 위치: scripts/lib/dead-code.sh · @deterministic · sh
- 예: `$'a\nb' $'x.sh\ta() {\nx.sh\t  b 1\ny.sh\ta 2\ntests/test-x.sh\tb 3\nx.sh\t# a 는 주석' → $'a\t1\t1\t\tx.sh\nb\t1\t0\ttests/test-x.sh\t'`
- 예: `"f" $'x.sh\tf() { :; }\ntests/test-x.sh\tf 1' → $'f\t0\t1\ttests/test-x.sh\tx.sh'`
- 예: `"" "x.sh"$'\t'"a" → ""`
