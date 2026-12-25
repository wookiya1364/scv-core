# 꺼내기/power — 글 · JSON · 표에서 값이나 필드를 뽑는다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 3개.

### scv_power_git_dir
- 역할: 저장소가 함께 쓰는 .git 폴더의 자리를 낸다 — 둘째 값(.git 파일의 첫 줄)이 비었으면 그 폴더, 있으면 그 줄이 가리키는 곳에서 작업 폴더(worktree)의 몫을 뗀 것
- 위치: scripts/lib/power.sh · @pure · sh
- 예: `/w/app "" → "/w/app/.git"`
- 예: `/w/app-2 "gitdir: /w/app/.git/worktrees/app-2" → "/w/app/.git"`
- 예: `/w/app/sub "gitdir: ../.git/modules/sub" → "/w/app/sub/../.git/modules/sub"`
- 예: `/w/worktrees/app/sub "gitdir: /w/worktrees/app/.git/modules/sub" → "/w/worktrees/app/.git/modules/sub"`

### scv_power_key
- 역할: 스위치 파일의 이름을 낸다 — scv 폴더의 경로에서 저장소 맨 위를 뗀 것. 빗금은 + 로, 이름에 든 + 는 ++ 로 적는다
- 위치: scripts/lib/power.sh · @pure · sh
- 예: `/w/app /w/app/scv → "scv"`
- 예: `/w/app /w/app/FE/scv → "FE+scv"`
- 예: `/w/app /w/app/a+b/scv → "a++b+scv"`

### scv_power_session
- 역할: 훅 입력 글에서 세션 번호를 꺼낸다 — 파일 이름으로 쓸 수 있는 글자로만 된 것, 없으면 빈 글. 사람의 글 안에 적힌 것은 따옴표가 가려져 있어 세지 않는다
- 위치: scripts/lib/power.sh · @pure · sh
- 예: `'{"session_id":"a-1","prompt":"x"}' → "a-1"`
- 예: `'{"prompt":"\"session_id\":\"b\""}' → ""`
- 예: `'{"session_id":"../x"}' → ""`
