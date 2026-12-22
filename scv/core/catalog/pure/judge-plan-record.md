# 판정/plan-record — 입력을 보고 예/아니오나 판정 이름 하나를 낸다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 4개.

### scv_pr_attach
- 역할: 임시 계획의 일이 코드를 고쳤을 때 붙일 정식 계획을 점수로 고른다 — 후보 줄("이름 탭 계획 글")마다 고친 파일의 이름이 글에 나오면 3점, 말의 낱말(두 글자 이상)이 나오면 낱말마다 1점. 4점 이상이고 단독 1등이면 그 이름, 아니면 빈 글
- 위치: scripts/lib/plan-record.sh · @pure · sh
- 예: `$'p-a\t로그인 화면 login.js 를 고친다\np-b\t결제 pay.js' "src/login.js" "로그인 버튼" → "p-a"`
- 예: `$'p-a\t로그인 화면 login.js\np-b\t로그인 화면 login.js' "src/login.js" "로그인" → ""`
- 예: `$'p-a\t로그인 화면' "src/x.js" "버튼" → ""`
- 예: `"" "a.js" "x" → ""`

### scv_pr_diff
- 역할: 실제로 바뀐 파일과 기록이 가리킨 파일을 맞댄다 — 바뀌었는데 안 가리킨 것은 "빠짐", 가리켰는데 안 바뀐 것은 "남음". 계획 폴더(scv/) 아래 파일은 어느 쪽에서도 세지 않는다
- 위치: scripts/lib/plan-record.sh · @deterministic · sh
- 예: `$'a\nb\nc' $'a\nd' → $'빠짐: b, c\n남음: d'`
- 예: `$'a\nb' $'a\nb' → ""`
- 예: `$'a\nscv/x.md' "a" → ""`
- 예: `"" "d" → "남음: d"`
- 예: `"a" "" → "빠짐: a"`

### scv_pr_read
- 역할: 확인 에이전트의 마지막 글에서 판정을 읽는다 — 글머리가 "확인: 맞음 번호" 또는 "확인: 다름 번호" 이고 번호가 같은 줄만 센다(인용 · 들여쓴 줄 · 다른 번호는 안 센다). 여럿이면 마지막 줄
- 위치: scripts/lib/plan-record.sh · @pure · sh
- 예: `$'조사했다\n확인: 맞음 n7' n7 → "맞음"`
- 예: `$'확인: 맞음 n7\n확인: 다름 n7' n7 → "다름"`
- 예: `$'확인: 맞음 n8' n7 → ""`
- 예: `$'  확인: 맞음 n7' n7 → ""`
- 예: `$'> 확인: 맞음 n7' n7 → ""`
- 예: `"" n7 → ""`
- 예: `"확인: 맞음 n7" "" → ""`

### scv_pr_verdict
- 역할: 끝 훅이 낼 판정을 정한다 — 바뀐 파일이 없으면 pass, 기록과 파일이 안 맞으면 back-record, 맞는데 확인이 없으면 verify, 확인이 다름이면 back-verify, 확인이 맞음이면 pass. 되돌린 횟수가 한도에 닿았으면 pass 가 아닌 모든 판정은 unmatched
- 위치: scripts/lib/plan-record.sh · @pure · sh
- 예: `0 0 0 "" 0 2 → "pass"`
- 예: `3 1 0 "" 0 2 → "back-record"`
- 예: `3 0 1 "" 1 2 → "back-record"`
- 예: `3 1 0 "" 2 2 → "unmatched"`
- 예: `3 0 0 "" 0 2 → "verify"`
- 예: `3 0 0 "" 2 2 → "unmatched"`
- 예: `3 0 0 맞음 2 2 → "pass"`
- 예: `3 0 0 다름 1 2 → "back-verify"`
- 예: `3 0 0 다름 2 2 → "unmatched"`
- 예: `x 0 0 "" 0 2 → "pass"`
