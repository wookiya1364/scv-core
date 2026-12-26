# 변환/plan-record — 한 표기를 다른 표기로 바꾼다 — 경로 · 날짜 · 단위 · 인코딩

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 3개.

### scv_pr_canon
- 역할: 파일 경로를 프로젝트 기준 이름으로 바꾼다 — 폴더 목록(프로젝트와, 같은 저장소의 다른 작업 폴더에서 프로젝트에 해당하는 자리) 가운데 가장 길게 맞는 것을 앞에서 뗀다. 어느 폴더에서 고쳤든 같은 파일은 같은 이름이 된다. 맞는 폴더가 없으면 그대로 두고, 줄 수와 차례는 바꾸지 않는다. "=" 로 시작하는 폴더 줄은 프로젝트의 다른 표기(링크를 거친 경로)다
- 위치: scripts/lib/plan-record.sh · @deterministic · sh
- 예: `$'/w/p/src/a.txt\n/w/wt/src/b.txt\nsrc/c.txt' $'/w/p\n/w/wt' → $'src/a.txt\nsrc/b.txt\nsrc/c.txt'`
- 예: `"/w/p/.wt/x/src/a.txt" $'/w/p\n/w/p/.wt/x' → "src/a.txt"`
- 예: `$'./a.txt\n/other/a.txt' "/w/p" → $'a.txt\n/other/a.txt'`
- 예: `"/w/p2/a.txt" "/w/p" → "/w/p2/a.txt"`
- 예: `"/tmp/p/a.txt" $'/private/tmp/p\n=/tmp/p' → "a.txt"`
- 예: `"" "/w/p" → ""`

### scv_pr_shape
- 역할: 자동 계획 글의 제목과 목표를 실제 한 일로 바꾼다 — 앞머리의 title · 큰 제목 · Goals 아래 줄들만 바꾸고 단계와 변경 이력은 그대로 둔다. 제목이나 목표를 빈 글로 주면 그쪽은 그대로
- 위치: scripts/lib/plan-record.sh · @pure · sh
- 예: `$'---\ntitle: 옛\n---\n# 옛\n- **Goals**\n  - 옛\n- **Non-Goals**\n  - x' "새 이름" $'하나\n둘' → $'---\ntitle: 새 이름\n---\n# 새 이름\n- **Goals**\n  - 하나\n  - 둘\n- **Non-Goals**\n  - x'`
- 예: `$'# 옛\n- **Goals**\n  - 옛' "" "" → $'# 옛\n- **Goals**\n  - 옛'`
- 예: `$'- **Goals**\n  - 옛\n\n## 변경 이력\n- **Goals**\n  - 이력' "" "새" → $'- **Goals**\n  - 새\n\n## 변경 이력\n- **Goals**\n  - 이력'`

### scv_pr_unglob
- 역할: 기록에 묶어 적은 이름(별표가 든 part-* , 끝이 / 인 폴더)을 바뀐 파일 이름들로 푼다 — 별표는 폴더를 넘지 않고, 폴더는 그 아래 모두다. 맞는 파일이 없는 묶음은 뺀다(저장소가 안 보는 파일이거나 다른 저장소의 것이라 바뀌었는지 모른다). 그 밖의 이름은 그대로 두고, 같은 이름은 한 번만 낸다
- 위치: scripts/lib/plan-record.sh · @pure · sh
- 예: `$'src/part-*\nb.js' $'src/part-1.js\nsrc/part-2.js\nsrc/x.js' → $'src/part-1.js\nsrc/part-2.js\nb.js'`
- 예: `"src/*" "src/d/a.js" → ""`
- 예: `"src/" $'src/d/a.js\nsrcs/b.js' → "src/d/a.js"`
- 예: `"a.js" "b.js" → "a.js"`
- 예: `"" "a.js" → ""`
