# 판정/turn — 입력을 보고 예/아니오나 판정 이름 하나를 낸다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 5개.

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
