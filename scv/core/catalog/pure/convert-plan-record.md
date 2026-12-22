# 변환/plan-record — 한 표기를 다른 표기로 바꾼다 — 경로 · 날짜 · 단위 · 인코딩

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_pr_canon
- 역할: 파일 경로를 프로젝트 기준 이름으로 바꾼다 — 폴더 목록(프로젝트와, 같은 저장소의 다른 작업 폴더에서 프로젝트에 해당하는 자리) 가운데 가장 길게 맞는 것을 앞에서 뗀다. 어느 폴더에서 고쳤든 같은 파일은 같은 이름이 된다. 맞는 폴더가 없으면 그대로 두고, 줄 수와 차례는 바꾸지 않는다. "=" 로 시작하는 폴더 줄은 프로젝트의 다른 표기(링크를 거친 경로)다
- 위치: scripts/lib/plan-record.sh · @deterministic · sh
- 예: `$'/w/p/src/a.txt\n/w/wt/src/b.txt\nsrc/c.txt' $'/w/p\n/w/wt' → $'src/a.txt\nsrc/b.txt\nsrc/c.txt'`
- 예: `"/w/p/.wt/x/src/a.txt" $'/w/p\n/w/p/.wt/x' → "src/a.txt"`
- 예: `$'./a.txt\n/other/a.txt' "/w/p" → $'a.txt\n/other/a.txt'`
- 예: `"/w/p2/a.txt" "/w/p" → "/w/p2/a.txt"`
- 예: `"/tmp/p/a.txt" $'/private/tmp/p\n=/tmp/p' → "a.txt"`
- 예: `"" "/w/p" → ""`
