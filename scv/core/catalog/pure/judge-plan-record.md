# 판정/plan-record — 입력을 보고 예/아니오나 판정 이름 하나를 낸다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 6개.

### scv_pr_attach
- 역할: 임시 계획의 일이 코드를 고쳤을 때 붙일 정식 계획을 점수로 고른다 — 후보 줄("이름 탭 계획 글")마다 고친 파일의 이름이 글에 나오면 3점, 말의 낱말(두 글자 이상)이 나오면 낱말마다 1점. 4점 이상이고 단독 1등이면 그 이름, 아니면 빈 글
- 위치: scripts/lib/plan-record.sh · @pure · sh
- 예: `$'p-a\t로그인 화면 login.js 를 고친다\np-b\t결제 pay.js' "src/login.js" "로그인 버튼" → "p-a"`
- 예: `$'p-a\t로그인 화면 login.js\np-b\t로그인 화면 login.js' "src/login.js" "로그인" → ""`
- 예: `$'p-a\t로그인 화면' "src/x.js" "버튼" → ""`
- 예: `"" "a.js" "x" → ""`

### scv_pr_claims
- 역할: 한 에이전트가 부른 도구의 입력 글에서, 바뀐 파일 가운데 이름이 나오는 것을 "에이전트 탭 파일 탭 세기" 줄로 낸다(세기 S = 쓰기 도구, W = 셸 명령). 셸 명령은 고치는 명령(리다이렉트 · tee · mv · cp · rm · touch · sed -i · perl -i · 한 줄 파이썬/노드 등)일 때만 센다 — 읽기만 하는 명령(cat · grep · ls)은 세지 않는다. 파일 이름은 앞뒤가 끊는 글자이거나 줄의 끝일 때만 나온 것으로 세고, 셸 명령은 cd 를 따라가 상대 경로를 풀어 본 뒤, 못 풀면 바뀐 파일 가운데 이름이 하나뿐인 것에 한해 이름만으로 센다(같은 이름이 둘 이상이면 세지 않는다). 폴더를 여러 줄로 받으면 첫 줄이 프로젝트이고 나머지는 같은 저장소의 다른 작업 폴더라, 거기서 고친 파일도 같은 이름으로 센다. 여섯째 값이 1 이면 이름만으로 세는 것을 cd 가 안 풀린 자리에서만 한다. 변수에 든 경로 · 다른 명령이 만든 경로 · 스크립트 파일 안의 고침은 따라가지 못한다
- 위치: scripts/lib/plan-record.sh · @pure · sh
- 예: `A1 W $'sed -i s/x/y/ src/a.txt\nls' $'src/a.txt\nsrc/b.txt' → $'A1\tsrc/a.txt\tW'`
- 예: `A1 S "/w/p/src/a.txt" "src/a.txt" → $'A1\tsrc/a.txt\tS'`
- 예: `A1 W "cat src/ba.txt" "src/a.txt" → ""`
- 예: `A1 W "" "src/a.txt" → ""`
- 예: `A1 W "cat src/a.txt" "src/a.txt" → ""`
- 예: `A1 W "cd /w/p/src && printf x >> d.txt" "src/d.txt" "/w/p" → $'A1\tsrc/d.txt\tW'`
- 예: `A1 W "cd sub && printf x >> d.txt" $'src/d.txt\nsub/d.txt' "/w/p" → $'A1\tsub/d.txt\tW'`
- 예: `A1 W "cd /elsewhere && printf x >> d.txt" $'src/d.txt\nsub/d.txt' "/w/p" → ""`
- 예: `A1 W "cd /w/wt && printf x >> src/d.txt" "src/d.txt" $'/w/p\n/w/wt' 1 → $'A1\tsrc/d.txt\tW'`
- 예: `A1 W "cd /elsewhere && printf x >> d.txt" "src/d.txt" "/w/p" 1 → ""`
- 예: `A1 S "/w/wt/src/d.txt" "src/d.txt" $'/w/p\n/w/wt' → $'A1\tsrc/d.txt\tS'`

### scv_pr_diff
- 역할: 실제로 바뀐 파일과 기록이 가리킨 파일을 맞댄다 — 바뀌었는데 안 가리킨 것은 "빠짐", 가리켰는데 안 바뀐 것은 "남음". 계획 폴더(scv/) 아래 파일은 어느 쪽에서도 세지 않는다
- 위치: scripts/lib/plan-record.sh · @deterministic · sh
- 예: `$'a\nb\nc' $'a\nd' → $'빠짐: b, c\n남음: d'`
- 예: `$'a\nb' $'a\nb' → ""`
- 예: `$'a\nscv/x.md' "a" → ""`
- 예: `"" "d" → "남음: d"`
- 예: `"a" "" → "빠짐: a"`

### scv_pr_owned
- 역할: 바뀐 파일마다 이 에이전트의 것인지 가린다 — 쓰기 도구로 고친 것(S)이 있으면 그 에이전트들의 것, 없으면 셸 명령에 이름이 나온 것(W)이 이 에이전트 하나뿐일 때만 이 에이전트의 것. 다른 에이전트만 고쳤거나 이름을 댔으면 other, 누구의 것인지 모르거나 둘 이상이 W 로 다투면 none. 남이 고친 흔적이 없고 이 에이전트가 스스로 커밋한 파일(C)이면 이 에이전트의 것 — 스크립트로 고친 뒤 커밋한 것이 여기 잡힌다. "파일 탭 mine|other|none" 줄을 낸다
- 위치: scripts/lib/plan-record.sh · @pure · sh
- 예: `$'a\nb\nc' $'A1\ta\tS\nB1\tb\tS' A1 → $'a\tmine\nb\tother\nc\tnone'`
- 예: `"a" $'A1\ta\tW\nB1\ta\tW' A1 → $'a\tnone'`
- 예: `"a" $'A1\ta\tW\nB1\ta\tS' A1 → $'a\tother'`
- 예: `"a" $'A1\ta\tS\nB1\ta\tS' B1 → $'a\tmine'`
- 예: `"a" $'A1\ta\tW' A1 → $'a\tmine'`
- 예: `"a" $'A1\ta\tC' A1 → $'a\tmine'`
- 예: `"a" $'A1\ta\tC\nB1\ta\tW' A1 → $'a\tother'`
- 예: `"" $'A1\ta\tS' A1 → ""`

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
- 역할: 끝 훅이 낼 판정을 정한다 — 바뀐 파일이 없으면 pass, 기록과 파일이 안 맞으면 back-record, 맞는데 확인이 없으면 verify, 확인이 다름이면 back-verify, 확인이 맞음이면 pass. 되돌림(기록 빠짐 · 확인 다름)은 되돌림 한도에서, 확인 요청은 따로 센 요청 한도에서 unmatched 가 된다 — 확인 요청은 되돌림으로 세지 않는다
- 위치: scripts/lib/plan-record.sh · @pure · sh
- 예: `0 0 0 "" 0 2 → "pass"`
- 예: `3 1 0 "" 0 2 → "back-record"`
- 예: `3 0 1 "" 1 2 → "back-record"`
- 예: `3 1 0 "" 2 2 → "unmatched"`
- 예: `3 0 0 "" 0 2 → "verify"`
- 예: `3 0 0 "" 2 2 → "verify"`
- 예: `3 0 0 "" 0 2 4 4 → "unmatched"`
- 예: `3 0 0 "" 0 2 3 4 → "verify"`
- 예: `3 0 0 맞음 2 2 → "pass"`
- 예: `3 0 0 다름 1 2 → "back-verify"`
- 예: `3 0 0 다름 2 2 → "unmatched"`
- 예: `x 0 0 "" 0 2 → "pass"`
