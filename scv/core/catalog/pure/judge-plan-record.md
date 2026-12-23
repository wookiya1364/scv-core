# 판정/plan-record — 입력을 보고 예/아니오나 판정 이름 하나를 낸다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 8개.

### scv_pr_attach
- 역할: "점수 탭 이름" 줄에서 붙일 계획 하나를 정한다 — 점수가 가장 높은 것이 하나뿐이면 그 이름, 1등이 둘 이상이거나 줄이 없으면 빈 글(확실하지 않으면 남의 계획에 붙이지 않는다)
- 위치: scripts/lib/plan-record.sh · @pure · sh
- 예: `$'4\tp-a\n7\tp-b' → "p-b"`
- 예: `$'5\tp-a\n5\tp-b' → ""`
- 예: `$'5\tp-a\n5\tp-b\n6\tp-c' → "p-c"`
- 예: `"" → ""`

### scv_pr_claims
- 역할: 한 에이전트가 부른 도구의 입력 글에서, 바뀐 파일 가운데 이름이 나오는 것을 "에이전트 탭 파일 탭 세기" 줄로 낸다(세기 S = 쓰기 도구, W = 셸 명령). 셸 명령은 고치는 명령(리다이렉트 · tee · mv · cp · rm · touch · sed -i · perl -i · 한 줄 파이썬/노드 등)일 때만 센다 — 읽기만 하는 명령(cat · grep · ls)은 세지 않는다. 파일 이름은 앞뒤가 끊는 글자이거나 줄의 끝일 때만 나온 것으로 세고, 셸 명령은 cd 를 따라가 상대 경로를 풀어 본 뒤, 못 풀면 바뀐 파일 가운데 이름이 하나뿐인 것에 한해 이름만으로 센다(같은 이름이 둘 이상이면 세지 않는다). 폴더를 여러 줄로 받으면 첫 줄이 프로젝트이고 나머지는 같은 저장소의 다른 작업 폴더라, 거기서 고친 파일도 같은 이름으로 센다. 파일 줄에 탭 뒤로 폴더를 붙이면 그 폴더에서 바뀐 파일이라, 다른 자리의 같은 이름은 세지 않는다. 여섯째 값이 1 이면 이름만으로 세는 것을 cd 가 안 풀린 자리에서만 한다. 변수에 든 경로 · 다른 명령이 만든 경로 · 스크립트 파일 안의 고침은 따라가지 못한다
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
- 예: `A1 W "cd /w/p && cat src/d.txt > /tmp/o" $'src/d.txt\t/w/wt' $'/w/p\n/w/wt' 1 → ""`
- 예: `A1 W "cd /w/wt && printf x >> src/d.txt" $'src/d.txt\t/w/wt' $'/w/p\n/w/wt' 1 → $'A1\tsrc/d.txt\tW'`

### scv_pr_diff
- 역할: 실제로 바뀐 파일과 기록이 가리킨 파일을 맞댄다 — 바뀌었는데 안 가리킨 것은 "빠짐", 가리켰는데 안 바뀐 것은 "남음". 계획 폴더(scv/) 아래 파일은 어느 쪽에서도 세지 않는다
- 위치: scripts/lib/plan-record.sh · @deterministic · sh
- 예: `$'a\nb\nc' $'a\nd' → $'빠짐: b, c\n남음: d'`
- 예: `$'a\nb' $'a\nb' → ""`
- 예: `$'a\nscv/x.md' "a" → ""`
- 예: `"" "d" → "남음: d"`
- 예: `"a" "" → "빠짐: a"`

### scv_pr_file_named
- 역할: 글에 그 파일 이름이 온전히 나오는지 본다 — 앞뒤에 이름을 잇는 글자가 붙어 있으면(data.js 속의 a.js) 다른 파일이다. 나오면 yes, 아니면 no
- 위치: scripts/lib/plan-record.sh · @pure · sh
- 예: `"src/a.js 를 고친다" a.js → yes`
- 예: `"data.js 를 고친다" a.js → no`
- 예: `"a.json 다음 a.js" a.js → yes`
- 예: `"" a.js → no`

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

### scv_pr_timed
- 역할: 셸 명령에 이름이 나온 것(W)을 고친 근거로 볼 수 있는지 때를 맞대어 거른다 — 파일이 바뀐 때(시각 줄 "파일 탭 시각 탭 시각")가 그 에이전트의 명령이 돌던 사이에 들고, 그 명령이 파일의 이름(끝 글자 .js 등은 없어도 됨)을 대거나 파일의 이름을 댄 앞 명령과 같은 스크립트를 돌릴 때만 남긴다. 읽어서 다른 곳에 저장한 명령, 남이 뒤에 고친 파일을 여기서 뺀다. 지워진 파일("파일 탭 gone")은 이름을 댄 명령에 지우거나 옮기는 말이 있을 때만 남긴다. 뒤에서 도는 명령과 결과가 안 보이는 명령은 끝난 때를 모르므로 그 뒤를 모두 본다. 명령이나 파일의 시각을 모르면 그대로 남긴다. 명령 줄은 "W 탭 번호 탭 시작 탭 뒤에서(1|0) 탭 명령", 끝난 때는 "R 탭 번호 탭 시각"
- 위치: scripts/lib/plan-record.sh · @pure · sh
- 예: `$'A\tsrc/a.js\tW' $'W\tb1\t100\t0\tsed -i s/x/y/ src/a.js\nR\tb1\t105\t' $'src/a.js\t103\t103' → $'A\tsrc/a.js\tW'`
- 예: `$'A\tsrc/a.js\tW' $'W\tb1\t100\t0\tcmp src/a.js b > o\nR\tb1\t105\t' $'src/a.js\t500\t500' → ""`
- 예: `$'A\tsrc/a.js\tW' $'W\tb1\t100\t0\tcat src/a.js > f.py\nR\tb1\t101\t\nW\tb2\t200\t0\tpython3 f.py\nR\tb2\t205\t' $'src/a.js\t203\t203' → $'A\tsrc/a.js\tW'`
- 예: `$'A\tsrc/a.js\tW' $'W\tb1\t100\t1\tsleep 9; touch src/a.js\nR\tb1\t100\t' $'src/a.js\t500\t500' → $'A\tsrc/a.js\tW'`
- 예: `$'A\tsrc/a.js\tW' $'W\tb1\t100\t0\tcat src/a.js > o\nR\tb1\t105\t' $'src/a.js\tgone' → ""`
- 예: `$'A\tsrc/a.js\tW' $'W\tb1\t0\t0\tcat src/a.js > o' $'src/a.js\t500\t500' → $'A\tsrc/a.js\tW'`
- 예: `$'A\tsrc/a.js\tW' $'W\tb1\t100\t0\tcat src/a.js > o' "" → $'A\tsrc/a.js\tW'`
- 예: `"" "" "" → ""`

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
