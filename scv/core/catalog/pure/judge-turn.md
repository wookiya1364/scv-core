# 판정/turn — 입력을 보고 예/아니오나 판정 이름 하나를 낸다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 13개.

### scv_dash_from
- 역할: 기록 크기 · 지난번에 읽은 곳 · 지난 상태 · 한 번에 읽을 한도로 이번에 읽기 시작할 곳과 이어받을 상태를 낸다 — 처음부터 다 읽을 수 있으면 fresh, 앞을 못 보면 unsure
- 위치: scripts/lib/dash-dropped.sh · @pure · sh
- 예: `100 "" "" 1000 → $'0\tfresh'`
- 예: `5000 "" "" 1000 → $'4000\tunsure'`
- 예: `5000 4800 gone 1000 → $'4800\tgone'`
- 예: `5000 1000 fresh 1000 → $'4000\tunsure'`
- 예: `5000 1000 here 1000 → $'4000\there'`
- 예: `300 900 gone 1000 → $'0\tfresh'`

### scv_dash_on
- 역할: 켜짐 표시와 설정 글들(뒤의 것이 이긴다)로 대시보드를 켜 두었는지 가린다 — 이름만 견주고 @ 뒤의 배포처 이름과 빈칸은 견주지 않는다(배포처는 옮겨진다). "이름@배포처": true 꼴이 아닌 표시는 off
- 위치: scripts/lib/dash-dropped.sh · @pure · sh
- 예: `'"d@m": true' '{"p": {"d@m": true}}' → "on"`
- 예: `'"d@m": true' '{"p": {"d@m": true}}' '{"p": {"d@m":false}}' → "off"`
- 예: `'"d@m": true' '{"p": {"d@m": false}}' '{"p": {"d@m": true}}' → "on"`
- 예: `'"d@m": true' '{"p": {"d@m": true}}' '{"p": {}}' → "on"`
- 예: `'"d@m": true' '{"p": {"d@new-place": true}}' → "on"`
- 예: `'"d@m": true' '{"p": {"other-d@m": true}}' → "off"`
- 예: `'"d@m": true' '{}' → "off"`
- 예: `"" '{"p": {"d@m": true}}' → "off"`

### scv_dash_state
- 역할: 더해짐 · 빠짐 · 없음의 글자 줄과 지난 상태로 지금 상태를 낸다 — 있음(here) · 빠짐(gone) · 처음부터 없음(missing) · 아직 모름(fresh · unsure). 처음부터 없음은 기록을 처음부터 보았을 때만 말한다
- 위치: scripts/lib/dash-dropped.sh · @pure · sh
- 예: `"+-" fresh → "gone"`
- 예: `"-+" here → "here"`
- 예: `"." fresh → "missing"`
- 예: `"." unsure → "unsure"`
- 예: `"." here → "here"`
- 예: `"" gone → "gone"`

### scv_dash_told_after
- 역할: 상태 · 이제까지 알린 정도 · 이번 턴 종류로 이 턴 뒤의 알린 정도를 낸다 — 빠졌을 때만 나아간다. 자동 턴에 알린 것은 사람 턴에 한 번 더 알린다
- 위치: scripts/lib/dash-dropped.sh · @pure · sh
- 예: `gone none human → "human"`
- 예: `gone none auto → "auto"`
- 예: `gone auto auto → "auto"`
- 예: `missing auto human → "human"`
- 예: `gone human auto → "human"`
- 예: `here none human → "none"`

### scv_light_turn
- 역할: 사람 메시지가 일을 시키는 글이 아니라 질문 · 진행 확인으로 보이는지 1 또는 0 으로 낸다 — 한 줄이고 짧고(200바이트 안), 고쳐 달라는 단서와 시키는 끝말이 없고, 물음표로 끝나거나 진행을 묻는 말이 있을 때만 1
- 위치: scripts/lib/light-turn.sh · @pure · sh
- 예: `"지금 뭐 하고 있어" → "1"`
- 예: `"이 값이 몇이야?" → "1"`
- 예: `"어디까지 됐어" → "1"`
- 예: `"what are you doing" → "1"`
- 예: `"이 값을 반으로 고쳐 줘" → "0"`
- 예: `"로그인 버튼 추가해 줘" → "0"`
- 예: `"이거 왜 안 돼?" → "0"`
- 예: `"확인해봐" → "0"`
- 예: `"테스트 돌려줄래?" → "0"`
- 예: `"" → "0"`

### scv_rec_turn_kind
- 역할: 이 턴의 종류를 가린다 — 자동 입력이거나 사용자 글이 없으면 auto, 다시 쓴 요청이 없으면 light, 둘 다 있으면 person
- 위치: scripts/lib/turn-record.sh · @pure · sh
- 예: `"버튼 추가해 줘" 0 "버튼을 추가한다" → "person"`
- 예: `"지금 뭐 해" 0 "" → "light"`
- 예: `"" 0 "" → "auto"`
- 예: `"앞 턴의 글" 1 "앞 턴의 등록" → "auto"`

### scv_rec_wanted
- 역할: 이 턴을 대화 기록에 적을지 1|0 으로 정한다 — 일반 대화도 SCV 로 다루는 프로젝트는 늘 적고, 그 스위치를 끈 프로젝트는 사용자가 SCV 액션을 친 턴만 적는다
- 위치: scripts/lib/turn-record.sh · @pure · sh
- 예: `on "버튼 추가해 줘" "action:" → "1"`
- 예: `"" "버튼 추가해 줘" "action:" → "1"`
- 예: `off "버튼 추가해 줘" "action:" → "0"`
- 예: `off 'x:help "환불 버튼"' "x:" → "1"`
- 예: `off "" "action:" → "0"`
- 예: `off "아무 글" "" → "0"`

### scv_tc_shell_code_target
- 역할: 쓰는 자리의 후보 하나가 프로젝트의 코드 파일이면 그 경로를 낸다 — 앞의 변수는 대입과 반복문 목록으로 풀고, 못 풀면 빈 글
- 위치: scripts/lib/turn-check.sh · @pure · sh
- 예: `'src/a.ts' 'echo 1 > src/a.ts' "/p" → "src/a.ts"`
- 예: `'$F' "F=src/a.ts; sed -i '' 's/a/b/' \"\$F\"" "/p" → "src/a.ts"`
- 예: `'$f' "for f in notes.txt src/b.ts; do sed -i '' 's/a/b/' \"\$f\"; done" "/p" → "src/b.ts"`
- 예: `'$D/out.json' 'D=/tmp/w; echo 1 > "$D/out.json"' "/p" → ""`
- 예: `'$U/out.json' 'echo 1 > "$U/out.json"' "/p" → ""`
- 예: `'notes.txt' 'echo 1 > notes.txt' "/p" → ""`
- 예: `'scv/x.json' 'echo 1 > scv/x.json' "/p" → ""`

### scv_tc_shell_path_use
- 역할: 글 안에서 파일 이름이 어떤 꼴로 적혔는지 가린다 — 그대로 적혔으면 bare, 따옴표 바로 안이면 quoted, 대입 값이면 assign, 프로젝트의 절대 경로나 변수 뒤면 unsure, 그런 곳이 없으면 빈 글. 여러 곳이면 unsure · assign · quoted · bare 순으로 앞의 것을 낸다
- 위치: scripts/lib/turn-check.sh · @pure · sh
- 예: `'echo 1 > out.json' 'out.json' '/p' → "bare"`
- 예: `'echo 1 > ./out.json' 'out.json' '/p' → "bare"`
- 예: `"open('out.json','w')" 'out.json' '/p' → "quoted"`
- 예: `'F=out.json; cat x' 'out.json' '/p' → "assign"`
- 예: `'F="out.json"; echo 1 > out.json' 'out.json' '/p' → "assign"`
- 예: `'echo 1 > /p/out.json' 'out.json' '/p' → "unsure"`
- 예: `'echo 1 > "$D/out.json"' 'out.json' '/p' → "unsure"`
- 예: `'cat /tmp/w/out.json' 'out.json' '/p' → ""`
- 예: `'cat sub/out.json' 'out.json' '/p' → ""`
- 예: `'cat out.jsonl' 'out.json' '/p' → ""`

### scv_tc_shell_scratch_pass
- 역할: 폴더를 옮긴 뒤 쓰는 파일을 막지 않을지 정한다 — 파일이 놓일 폴더가 프로젝트 밖이고 깃 저장소 밖일 때만 pass
- 위치: scripts/lib/turn-check.sh · @pure · sh
- 예: `"/tmp/w" "/p" no → "pass"`
- 예: `"/tmp/w" "/p" yes → "keep"`
- 예: `"/p/build" "/p" no → "keep"`
- 예: `"/p" "/p" no → "keep"`
- 예: `"" "/p" no → "keep"`
- 예: `"tmp/w" "/p" no → "keep"`

### scv_tc_shell_script_risky
- 역할: 스크립트 글(파이썬 · node 줄)이 파일 이름에 다른 폴더를 붙여 쓸 수 있는지 본다 — 폴더를 옮기거나(chdir) 경로를 잇거나(join) 바깥 값(환경 · 인자 · 변수)을 쓰거나 프로젝트 경로가 보이면 yes
- 위치: scripts/lib/turn-check.sh · @pure · sh
- 예: `"open('a.py','w').write('x')" "/p" → ""`
- 예: `"open(os.path.join(d,'a.py'),'w').write('x')" "/p" → "yes"`
- 예: `"os.chdir('/q'); open('a.py','w')" "/p" → "yes"`
- 예: `"open('/p/src/a.py','w')" "/p" → "yes"`
- 예: `'open(f"$D/a.py","w")' "/p" → "yes"`

### scv_tc_shell_write_target
- 역할: 셸 명령이 고치려는 프로젝트의 코드 파일 하나를 낸다 — 그런 파일이 없으면 빈 글. 코드 파일은 쓰기 도구로 고친다
- 위치: scripts/lib/turn-check.sh · @pure · sh
- 예: `"sed -i '' 's/a/b/' src/a.ts" "/p" → "src/a.ts"`
- 예: `"echo 1 > src/out.json" "/p" → "src/out.json"`
- 예: `"sed -i '' 's/a/b/' /p/src/a.ts" "/p" → "src/a.ts"`
- 예: `"sed -i '' 's/a|b/c;d/' src/a.ts" "/p" → "src/a.ts"`
- 예: `"cat src/a.ts" "/p" → ""`
- 예: `"echo x > /tmp/a.ts" "/p" → ""`
- 예: `"sed -i '' 's/a/b/' scv/x/PLAN.md" "/p" → ""`
- 예: `"sed -n '1,5p' src/a.ts" "/p" → ""`
- 예: `"cat src/a.ts; sed -i '' 's/a/b/' notes.txt" "/p" → ""`
- 예: `'P=/tmp/w; echo 1 > "$P/out.json"' "/p" → ""`
- 예: `'bash tools/teeth/build.sh | bash tools/teeth/up.sh' "/p" → ""`
- 예: `"echo 1 > a.json; sed -i '' 's/a/b/' src/b.ts; echo 2 > a.json" "/p" all → $'a.json\nsrc/b.ts'`

### scv_tc_snap_plan
- 역할: 사진에 담을 파일을 셋으로 가른다 — 적어 둔 지문을 다시 쓸 것(=) · 읽고 지문책에 적을 것(+) · 읽기만 할 것(-). 첫 줄(#)은 읽을 묶음의 수와 적을 파일의 수다
- 위치: scripts/lib/turn-check.sh · @deterministic · sh
- 예: `<<< $'k\nk\na.txt\t5.000000001:5.000000001:4:7:81a4\taaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa\n\036\n/now\n/now\t9.000000001:9.000000001:1:8:81a4\na.txt\t5.000000001:5.000000001:4:7:81a4\n\036\n\036\na.txt' → $'#\t0\t0\n=\ta.txt\t5.000000001:5.000000001:4:7:81a4\taaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'`
- 예: `<<< $'k\n\036\n/now\n/now\t9.000000001:9.000000001:1:8:81a4\nold.txt\t5.000000001:5.000000001:4:7:81a4\nnew.txt\t5.000000001:8.000000001:4:6:81a4\n\036\nold.txt: text: set\n\036\ngone.txt\nnew.txt\nold.txt' → $'#\t1\t1\n-\tgone.txt\t\t1\n-\tnew.txt\t\t1\n+\told.txt\t5.000000001:5.000000001:4:7:81a4,text: set\t1'`
