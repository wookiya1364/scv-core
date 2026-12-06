# 다듬기 — 글자를 정리한다 — 공백 · 대소문자 · 이스케이프 · 자르기

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 22개.

### record_kind_normalize
- 역할: 기록 종류 이름의 앞뒤 공백을 떼고 소문자로 맞춘다 — 모르는 종류는 빈 값
- 위치: scripts/lib/record-index.sh · @pure · sh
- 예: `' Decision ' → "decision"`
- 예: `plan → "plan"`
- 예: `nope → ""`

### scv_answer_body
- 역할: 답에서 코드 블록(``` 울타리 안)과 인용 줄을 빼고 본문만 남긴다
- 위치: scripts/lib/choices.sh · @pure · sh
- 예: `$'a?\n> quoted?\n```\ncode?\n```\nb\n' → $'a?\nb'`

### scv_force_trim_diagnosis
- 역할: 표준입력 점검 출력에서 진단부터 끝까지만 남긴다(표지를 못 찾으면 전체 그대로)
- 위치: scripts/lib/force-help.sh · @pure · sh
- 예: `<<< $'no marker here' → "no marker here"`
- 예: `<<< $'intro\nCurrent project diagnosis\nstate ok\nLearn more\nlong text' → $'Current project diagnosis\nstate ok'`

### scv_gear_one_line
- 역할: 사전 한 칸에 넣을 글을 한 줄로 만든다 — 탭과 줄바꿈을 빈칸으로 바꾼다
- 위치: scripts/lib/gear.sh · @pure · sh
- 예: `$'a\tb\nc' → "a b c"`
- 예: `"" → ""`

### scv_html_escape
- 역할: 글을 HTML 본문에 그대로 넣을 수 있게 & 와 꺾쇠를 글자 표기(&amp; · &lt; · &gt;)로 바꾼다
- 위치: scripts/lib/text.sh · @pure · sh
- 예: `"a & b" → "a &amp; b"`
- 예: `$'\x3cb\x3e굵게' → "&lt;b&gt;굵게"`
- 예: `"" → ""`

### scv_lang_drop_machine
- 역할: 사람이 쓰지 않은 기계 글 블록(작업 완료 알림 · 시스템 안내 · 명령 기록 · 이벤트)을 지운다 — 언어 판정이 사람 글만 보게
- 위치: scripts/lib/lang-enforce.sh · @pure · sh
- 예: `"<task-notification><summary>Background command completed</summary></task-notification>" → ""`
- 예: `"<system-reminder>## You are a session started from another session</system-reminder>잡몹 고치기" → "잡몹 고치기"`
- 예: `"영어로 답해 줘" → "영어로 답해 줘"`

### scv_lint_strip_quoted
- 역할: 글에서 따옴표 · 괄호 안을 비워 인용문 속 마침표를 문장 끝으로 세지 않게 한다
- 위치: scripts/lib/help-state.sh · @pure · sh
- 예: `'a "b. c" d' → "a   d"`

### scv_lower
- 역할: ASCII 대문자만 소문자로 바꾼다 — 공백 · 한글 · 기호는 그대로(맥 기본 bash 3.2 에서도 됨)
- 위치: scripts/lib/text.sh · @pure · sh
- 예: `" AbC-1 " → " abc-1 "`
- 예: `"한글 OK" → "한글 ok"`
- 예: `"" → ""`

### scv_mp_guide_rebase
- 역할: 기록된 가이드 경로 · 표시 명령을 지금 설치본 자리로 바꿔 쓴다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `$'m\nGUIDE_FILE: /old/1.0/prompting/g.md\nGUIDE_MARK_CMD: bash "/old/1.0/scripts/model-prompting.sh" mark --model "m"' /new/prompting /new/scripts/model-prompting.sh → $'m\nGUIDE_FILE: /new/prompting/g.md\nGUIDE_MARK_CMD: bash "/new/scripts/model-prompting.sh" mark --model "m"'`
- 예: `$'none' /new/prompting /new/s.sh → "none"`

### scv_mp_normalize_id
- 역할: 모델 id 를 앞뒤 공백 없이 소문자로 바꾸고 끝의 "[…]" 표기를 지운다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `"  Model-X-4[1m] " → "model-x-4"`
- 예: `"X-5" → "x-5"`

### scv_mp_principle_text
- 역할: 구역에서 표식 줄과 통로별 해로운 변경 줄을 뺀 원칙 전문을 낸다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `$'tag: [P]\nbody\nharm-text: x' → "body"`
- 예: `plain → "plain"`

### scv_mp_register_normalize
- 역할: 제출 텍스트를 탭 구분 세 칸으로 맞춘다(" | " 도 받고 앞뒤 공백을 자른다)
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `$'a | msg | v\n\nb\tna\tv2' → $'a\tmsg\tv\nb\tna\tv2\n'`

### scv_mx_strip_comment
- 역할: 값 뒤의 " # 주석" 과 감싼 따옴표를 떼고 남은 값을 낸다
- 위치: scripts/lib/metrics.sh · @pure · sh
- 예: `'"my title" # note' → "my title"`

### scv_mx_trim
- 역할: 앞뒤 공백 · 탭 · 줄바꿈을 지운다
- 위치: scripts/lib/metrics.sh · @pure · sh
- 예: `"  a b  " → "a b"`

### scv_plan_norm_req
- 역할: 요건 글 하나를 맞대기 좋게 다듬는다 — 끝의 부정 말(안 함 · 하지 않음 · 않는다 · 금지)과 문장 부호 · 앞뒤 공백을 떼고, 단계 꼬리(" — " 뒤)를 뗀다
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `"결제 한도 변경 안 함" → "결제 한도 변경"`
- 예: `"끝난 단계를 다시 쓰거나 지우는 일 — 아무거나" → "끝난 단계를 다시 쓰거나 지우는 일"`
- 예: `"  화면 만들기.  " → "화면 만들기"`

### scv_resume_last_turn
- 역할: 기록 글에서 마지막 턴("## Turn " 으로 시작하는 마지막 머리 줄부터 끝까지)을 뽑는다 — 정한 글자 수보다 길면 앞부분과 끝부분만 남기고 가운데에 줄임 표시 한 줄을 넣는다(턴 머리가 없으면 빈 글)
- 위치: scripts/lib/resume-recap.sh · @deterministic · sh
- 예: `$'## Turn 1\nabc\n## Turn 2\ndef' 100 → $'## Turn 2\ndef'`
- 예: `$'## Turn 1\nabc\n## Turn 2\ndef' 0 → $'## Turn 2\ndef'`
- 예: `$'abc\ndef' 100 → ""`

### scv_resume_tail
- 역할: 글이 정한 글자 수보다 길면 끝부분만 남긴다 — 남긴 부분 안의 첫 머리 줄("## " 로 시작하는 줄)에서 시작하고, 머리 줄이 없으면 끝에서 글자 수만큼 그대로(짧으면 받은 글 그대로)
- 위치: scripts/lib/resume-recap.sh · @deterministic · sh
- 예: `$'## Turn 1\nabc\n## Turn 2\ndef' 16 → $'## Turn 2\ndef'`
- 예: `$'## Turn 1\nabc\n## Turn 2\ndef' 100 → $'## Turn 1\nabc\n## Turn 2\ndef'`
- 예: `$'abc\ndef\nghi' 5 → $'f\nghi'`
- 예: `"가나다라마바사" 3 → "마바사"`
- 예: `"가나다" 0 → "가나다"`

### scv_tc_cut_chars
- 역할: 글을 글자 수로 자른다 — 언어 설정과 상관없이 글자 경계에서 자르고, 잘렸으면 끝에 … 를 붙인다
- 위치: scripts/lib/turn-check.sh · @pure · sh
- 예: `"가나다라" 2 → "가나…"`
- 예: `"abc" 3 → "abc"`
- 예: `"a가b" 2 → "a가…"`
- 예: `"" 5 → ""`

### scv_tc_project_rel
- 역할: 경로를 프로젝트 기준 경로로 바꾼다 — 프로젝트 밖 · scv 안 · node_modules 면 빈 글
- 위치: scripts/lib/turn-check.sh · @pure · sh
- 예: `"./src/a.ts" "/p" → "src/a.ts"`
- 예: `"/p/src/a.ts" "/p" → "src/a.ts"`
- 예: `"/tmp/a.ts" "/p" → ""`
- 예: `"../o/a.ts" "/p" → ""`
- 예: `"scv/x.json" "/p" → ""`
- 예: `"web/node_modules/m/i.js" "/p" → ""`

### scv_tc_shell_segments
- 역할: 셸 명령을 따옴표 밖의 ; & | 줄바꿈에서 토막 낸다 — 한 줄에 한 토막. 따옴표 안의 줄바꿈은 빈칸으로 바꾼다
- 위치: scripts/lib/turn-check.sh · @pure · sh
- 예: `"cat a.ts; sed -i '' 's/a|b/c;d/' b.ts" → $'cat a.ts\n sed -i \'\' \'s/a|b/c;d/\' b.ts'`
- 예: `'a && b' → $'a \n\n b'`
- 예: `$'echo "x\ny" | wc' → $'echo "x y" \n wc'`
- 예: `'echo a\;b' → 'echo a\;b'`
- 예: `"" → ""`

### scv_tc_strip_attach
- 역할: 요청 원문에서 첨부 파일의 경로를 지우고 그 자리에 "[첨부]"를 둔다 — 원문은 계획 기록(공개될 수 있는 글)에 붙으므로 내 컴퓨터의 경로가 남지 않게
- 위치: scripts/lib/turn-check.sh · @pure · sh
- 예: `'@"/Users/x/uploads/s/a.png" 이 화면처럼 고쳐줘' → "[첨부] 이 화면처럼 고쳐줘"`
- 예: `'둘 다 봐 @"/Users/x/a b.png" @"~/c.pdf" 끝' → "둘 다 봐 [첨부] [첨부] 끝"`
- 예: `"이것 @/Users/x/shot.png 처럼" → "이것 [첨부] 처럼"`
- 예: `'이름에 골뱅이 @"/Users/x/a@2x.png" 끝' → "이름에 골뱅이 [첨부] 끝"`
- 예: `"전사 체력 87로 수정해" → "전사 체력 87로 수정해"`
- 예: `'메일은 a@b.com, 경로 글 @"상대/경로" 는 그대로' → '메일은 a@b.com, 경로 글 @"상대/경로" 는 그대로'`

### scv_tc_words
- 역할: 글을 맞대기용 낱말들로 나눈다 — 2자 이상, 끝 조사를 떼고, 흔한 말은 뺀다(빈칸으로 이음)
- 위치: scripts/lib/turn-check.sh · @pure · sh
- 예: `"환불 버튼을 추가해" → "환불 버튼 추가해"`
- 예: `"결제 화면 기능" → "결제"`
- 예: `"서버에서 받는다" → "서버 받는다"`
- 예: `"x" → ""`
