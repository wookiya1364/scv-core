# 조립/gear — 조각을 받아 정해진 모양의 글을 만든다 — 줄 · 표 · 메시지

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 14개.

### scv_gear_args_apply
- 역할: 톱니가 선언한 인자 줄들에 덮는 값을 얹는다 — 선언한 이름만 남고, 덮는 묶음에 있으면 그 값, 없으면 기본값
- 위치: scripts/lib/gear.sh · @deterministic · sh
- 예: `$'count=3\nsince=' $'count=5\nother=1' → $'count=5\nsince='`
- 예: `"count=3" "" → "count=3"`
- 예: `"" "count=5" → ""`

### scv_gear_args_merge
- 역할: 인자 줄 두 묶음을 합친다 — 같은 이름은 뒤 묶음의 값이 이기고, 순서는 처음 나온 차례
- 위치: scripts/lib/gear.sh · @deterministic · sh
- 예: `$'count=3\nsince=' "count=5" → $'count=5\nsince='`
- 예: `"count=3" "sep=," → $'count=3\nsep=,'`
- 예: `"" "" → ""`

### scv_gear_ask_rows
- 역할: 기어나 톱니를 쓸 때 정해야 할 값을 줄로 만든다 — 인자마다 "arg<TAB>이름<TAB>지금 값<TAB>open|fixed<TAB>설명"(기어가 정해 둔 인자는 fixed), 받는 값이 있으면 끝에 "input<TAB>값 이름"
- 위치: scripts/lib/gear.sh · @pure · sh
- 예: `$'count=5\nsince=' "count=5" $'count\t낼 줄 수\nsince\t어디부터' "lines" → $'arg\tcount\t5\tfixed\t낼 줄 수\narg\tsince\t\topen\t어디부터\ninput\tlines'`
- 예: `"os=mac" "" $'os\t돌릴 곳: mac · linux' "none" → $'arg\tos\tmac\topen\t돌릴 곳: mac · linux'`
- 예: `"" "" "" "none" → ""`
- 예: `"" "" "" "text" → $'input\ttext'`

### scv_gear_confirm_set
- 역할: 기어 글의 맨 위 칸에서 confirm 줄을 원하는 상태로 맞춘 글을 낸다 — none 이면 flow 줄 바로 아래에 confirm: none 한 줄만 두고, ask 이면 confirm 줄을 모두 뺀다. 이미 그 상태면 글 그대로, confirm 줄 밖은 한 글자도 바꾸지 않는다
- 위치: scripts/lib/gear.sh · @pure · sh
- 예: `$'flow: a | b\ndoes: x' none → $'flow: a | b\nconfirm: none\ndoes: x'`
- 예: `$'flow: a | b\nconfirm: none\ndoes: x' ask → $'flow: a | b\ndoes: x'`
- 예: `$'flow: a | b\nconfirm: off\ndoes: x' none → $'flow: a | b\nconfirm: none\ndoes: x'`
- 예: `$'flow: a | b\nconfirm: none\ndoes: x' none → $'flow: a | b\nconfirm: none\ndoes: x'`
- 예: `$'flow: a | b\ndoes: x\n\nconfirm: none' ask → $'flow: a | b\ndoes: x\n\nconfirm: none'`

### scv_gear_confirm_text
- 역할: 밖으로 나가는 톱니 앞에서 낼 글을 만든다 — 확인 표(표:단계) · 단계 · 묻는 방법(질문 끝의 표와 두 보기) · 이어가는 명령 · 그 톱니가 돌릴 글
- 위치: scripts/lib/gear.sh · @pure · sh
- 예: `"ab12cd34" "2/2 send — 보낸다" "git push" "gear.sh resume ab12cd34" "2" → $'GEAR_CONFIRM: ab12cd34\nGEAR_STEP: 2/2 send — 보낸다\n=== 밖으로 나가는 단계 ===\n사용자에게 선택 도구로 물어라 — 질문 글 끝에 [기어 확인 ab12cd34:2] 를 그대로 넣고, 보기는 "실행" 과 "실행하지 않음" 둘.\n"실행" 답이 온 뒤에만: gear.sh resume ab12cd34\n=== 이 단계가 돌릴 글 ===\ngit push'`

### scv_gear_handoff_text
- 역할: 판단 단계에서 모델에게 넘길 글을 만든다 — 이어가기 표 · 단계 · 그 기어의 글 · 앞 단계 결과 · 이어가는 명령
- 위치: scripts/lib/gear.sh · @pure · sh
- 예: `"ab12cd34" "2/3 @sum — 요약" "글" "앞" "gear.sh resume ab12cd34" → $'GEAR_HANDOFF: ab12cd34\nGEAR_STEP: 2/3 @sum — 요약\n=== 이 단계의 글 ===\n글\n=== 앞 단계 결과 ===\n앞\n=== 이어가기 ===\n이 단계의 결과만 표준 입력으로 넘겨라: gear.sh resume ab12cd34'`

### scv_gear_index_build
- 역할: 사전 줄들을 이름 순(바이트 순)으로 늘어놓아 사전 글을 만든다 — 빈 줄은 뺀다
- 위치: scripts/lib/gear.sh · @deterministic · sh
- 예: `$'b\ttooth\tpure\t*\t*\t둘\t\na\ttooth\tpure\t*\t*\t하나\t' → $'a\ttooth\tpure\t*\t*\t하나\t\nb\ttooth\tpure\t*\t*\t둘\t'`
- 예: `"" → ""`

### scv_gear_list_rows
- 역할: 사전 글에서 목록에 낼 줄들을 만든다 — 톱니는 이름 · 표시 · 값 · 인자 · 하는 일, 기어는 이름 · 값 · 인자 · 하는 일 · 확인(인자가 없으면 -, 확인 스위치를 켠 기어는 "확인 없이" 아니면 -)
- 위치: scripts/lib/gear.sh · @deterministic · sh
- 예: `$'g\tgear\t-\tlines\tlines\t앞 줄\t\tcount=3\nup\ttooth\tpure\ttext\ttext\t대문자\t' "gear" → $'g\tlines → lines\tcount=3\t앞 줄\t-'`
- 예: `$'d\tgear\toutward\t*\t*\t배포\t\t\tconfirm=none' "gear" → $'d\t* → *\t-\t배포\t확인 없이'`
- 예: `$'g\tgear\t-\tlines\tlines\t앞 줄\t\tcount=3\nup\ttooth\tpure\ttext\ttext\t대문자\t' "tooth" → $'up\tpure\ttext → text\t-\t대문자'`
- 예: `"" "gear" → ""`

### scv_gear_notice_line
- 역할: 알림 한 줄을 만든다 — 맞는 기어가 있으면 그 기어를, 비슷한 지난 요청이 있으면 기어로 만들지 묻게 하는 말을, 둘 다 있으면 한 줄에 이어서. 둘 다 없으면 빈 값
- 위치: scripts/lib/gear.sh · @pure · sh
- 예: `$'release-ci\t릴리스 전 검사' "" "/c/gear.sh" → "[SCV 기어 알림] 이 요청과 낱말이 겹치는 기어가 있다: release-ci — 릴리스 전 검사. 같은 일이면 그 기어로 하라(bash /c/gear.sh run release-ci, 값은 bash /c/gear.sh ask release-ci). 다른 일이면 이 줄을 무시한다."`
- 예: `"" $'2\t릴리스 노트 써줘' "/c/gear.sh" → "[SCV 기어 알림] 비슷한 요청이 전에도 있었다(2번): \"릴리스 노트 써줘\" — 같은 일의 반복이면 이번 일을 마친 뒤 선택 도구로 \"이것을 별도의 기어로 만들어 재사용할 수 있게 할까요?\"를 물어라(만들기: SCV gear 액션 · 만들지 않음: bash /c/gear.sh decline). 일을 시키는 글이 아니면(진행 · 상태를 묻는 말) 묻지 말고 bash /c/gear.sh decline 으로 적어 다시 알리지 않게 하라. 묻지 않았으면 답 끝에 그 이유를 한 줄로 알려라."`
- 예: `$'release-ci\t릴리스 전 검사' $'1\t릴리스 노트 써줘' "/c/gear.sh" → "[SCV 기어 알림] 이 요청과 낱말이 겹치는 기어가 있다: release-ci — 릴리스 전 검사. 같은 일이면 그 기어로 하라(bash /c/gear.sh run release-ci, 값은 bash /c/gear.sh ask release-ci). 그 기어가 하는 일과 다르면 — 비슷한 요청이 전에도 있었다(1번): \"릴리스 노트 써줘\" — 같은 일의 반복이면 이번 일을 마친 뒤 선택 도구로 \"이것을 별도의 기어로 만들어 재사용할 수 있게 할까요?\"를 물어라(만들기: SCV gear 액션 · 만들지 않음: bash /c/gear.sh decline). 일을 시키는 글이 아니면(진행 · 상태를 묻는 말) 묻지 말고 bash /c/gear.sh decline 으로 적어 다시 알리지 않게 하라. 묻지 않았으면 답 끝에 그 이유를 한 줄로 알려라."`
- 예: `"" "" "/c/gear.sh" → ""`
- 예: `"" $'2\t릴리스 노트 써줘' "/c/gear.sh" ends → "[SCV 기어 알림] 비슷한 요청이 전에도 있었다(2번): \"릴리스 노트 써줘\" — 같은 일의 반복이면 묻지 말고, 이번 일을 마친 뒤 끝 보고에 '기어로 만들 만한 반복'이라고 한 줄로 알려라(기어는 만들지 않는다). 일을 시키는 글이 아니면(진행 · 상태를 묻는 말) bash /c/gear.sh decline 으로 적어 다시 알리지 않게 하라."`

### scv_gear_request_line
- 역할: 요청 기록에 쌓을 한 줄을 만든다 — "날짜<탭>맞춰 보기용 글<탭>보이는 글(한 줄, 80바이트 안쪽에서 글자 경계로 자름)"
- 위치: scripts/lib/gear.sh · @deterministic · sh
- 예: `"릴리스 노트를 써 줘" "2026-11-25" → $'2026-11-25\t릴리스노트를써줘\t릴리스 노트를 써 줘'`
- 예: `$'첫 줄\n둘째\t줄' "2026-11-25" → $'2026-11-25\t첫줄둘째줄\t첫 줄 둘째 줄'`
- 예: `"" "2026-11-25" → ""`

### scv_gear_run_row
- 역할: 한 실행의 값을 탭으로 나눈 한 줄로 만든다 — 표 · 기어 · 종류(confirm · handoff, 멈추지 않았으면 run) · 멈춘 단계 · 지금 단계 · 단계 수 · 멈춘 때(초). 빈 값은 - 로 적고, 표나 기어 이름이 없으면 빈 값
- 위치: scripts/lib/gear.sh · @pure · sh
- 예: `"ab12cd34" "deploy" "confirm" "2" "2" "3" "1700000000" → $'ab12cd34\tdeploy\tconfirm\t2\t2\t3\t1700000000'`
- 예: `"ab12cd34" "deploy" "" "" "1" "3" "" → $'ab12cd34\tdeploy\trun\t-\t1\t3\t-'`
- 예: `"ab12cd34" "deploy" "confirm" "x" "2" "3" "soon" → $'ab12cd34\tdeploy\tconfirm\t-\t2\t3\t-'`
- 예: `"" "deploy" "confirm" "2" "2" "3" "1" → ""`
- 예: `"ab12cd34" "" "confirm" "2" "2" "3" "1" → ""`

### scv_gear_skip_line
- 역할: 확인을 건너뛴 밖으로 톱니의 알림 한 줄을 만든다 — 단계 · 톱니 이름 · 하는 일 · 건너뛴 까닭
- 위치: scripts/lib/gear.sh · @pure · sh
- 예: `"2/4" "send" "밖으로 보낸다" → "GEAR_NO_CONFIRM: 2/4 send — 밖으로 보낸다 · 확인 없이 실행(기어 글의 confirm: none)"`

### scv_gear_tooth_entry
- 역할: 톱니 사전에 덧붙일 항목 글을 만든다 — 이름 · 역할 · 표시 · 값 · 예시(있으면)
- 위치: scripts/lib/gear.sh · @pure · sh
- 예: `"up" "대문자로" "pure" "text" "text" "\"a\" → \"A\"" → $'### up\n- 역할: 대문자로\n- 표시: pure\n- 값: text → text\n- 예: "a" → "A"'`
- 예: `"log" "커밋을 모은다" "effect" "none" "subjects" "" → $'### log\n- 역할: 커밋을 모은다\n- 표시: effect\n- 값: none → subjects'`

### scv_gear_turn_text
- 역할: 기어 턴에 실을 짧은 안내 글을 만든다 — 값 · 실행 · 답 세 줄. 첫 줄은 요청이 그 기어의 일이 아니면(낱말만 겹쳐 붙은 경우) 돌리지 말고 그대로 답하라고 일러 둔다. 값 줄은 값 안내 줄들(arg · input)을 쉬운 말로 옮기고(넣을 자료가 요청에 없으면 돌리기 전에 묻게 한다 — 물을 사람이 없으면 돌리지 않게), 실행 줄은 넣을 자료가 있으면 표준 입력으로 넣는 꼴을 보인다. 값 안내가 비면 값 안내 명령을 먼저 돌리게 한다. 선택 도구 이름이 있으면 빠진 값은 그 도구로 묻게 하고, 물을 사람이 없는 실행(다섯째 인자 1)이면 기본값을 쓰게 한다
- 위치: scripts/lib/gear.sh · @pure · sh
- 예: `"make-list" "/c/gear.sh" "" $'input\ttext' → $'[SCV 기어 턴] 이 요청은 저장해 둔 기어 make-list 를 돌리라는 것이다 — 가벼운 길: 도움말 · 요청 등록 · 다시 쓴 요청 인용 · 세 줄 끝 보고를 하지 않는다. 요청이 이 기어가 하는 일이 아니면(질문 · 다른 일 — 낱말만 겹쳐 붙은 경우) 기어를 돌리지 말고 요청에 그대로 답한다.\n1) 값: 넣을 자료는 표준 입력으로(text) — 인자가 아니다, 요청에 자료가 없으면 돌리기 전에 묻는다. 요청에 있는 값은 그대로 쓰고, 빠진 열린 값만 한 번에 묻는다(기본값으로 되면 묻지 않는다).\n2) 실행: printf \'%s\' \'넣을 자료\' | bash /c/gear.sh run make-list — 멈추면(확인 · 판단 단계) 그 안내를 따르고, 오래 걸릴 일이면 뒤에서 돌린다.\n3) 답: 무엇을 돌렸고 결과가 무엇인지 두세 줄. 파일을 직접 고치지 않는다 — 고칠 일이면 그렇다고 말하고 끝낸다.'`
- 예: `"ci" "/c/gear.sh" "Pick" $'arg\tos\tmac\topen\t돌릴 곳: mac · linux\narg\tjobs\t4\tfixed\t겹쳐 돌릴 수' → $'[SCV 기어 턴] 이 요청은 저장해 둔 기어 ci 를 돌리라는 것이다 — 가벼운 길: 도움말 · 요청 등록 · 다시 쓴 요청 인용 · 세 줄 끝 보고를 하지 않는다. 요청이 이 기어가 하는 일이 아니면(질문 · 다른 일 — 낱말만 겹쳐 붙은 경우) 기어를 돌리지 말고 요청에 그대로 답한다.\n1) 값: 인자 os=mac(열림 — 돌릴 곳: mac · linux) · 인자 jobs=4(정해 둠 — 바꾸지 않는다). 요청에 있는 값은 그대로 쓰고, 빠진 열린 값만 Pick 로 한 번에 묻는다(기본값으로 되면 묻지 않는다).\n2) 실행: bash /c/gear.sh run ci 이름=값 … — 멈추면(확인 · 판단 단계) 그 안내를 따르고, 오래 걸릴 일이면 뒤에서 돌린다.\n3) 답: 무엇을 돌렸고 결과가 무엇인지 두세 줄. 파일을 직접 고치지 않는다 — 고칠 일이면 그렇다고 말하고 끝낸다.'`
- 예: `"make-list" "/c/gear.sh" "" "" → $'[SCV 기어 턴] 이 요청은 저장해 둔 기어 make-list 를 돌리라는 것이다 — 가벼운 길: 도움말 · 요청 등록 · 다시 쓴 요청 인용 · 세 줄 끝 보고를 하지 않는다. 요청이 이 기어가 하는 일이 아니면(질문 · 다른 일 — 낱말만 겹쳐 붙은 경우) 기어를 돌리지 말고 요청에 그대로 답한다.\n1) 값: bash /c/gear.sh ask make-list 로 읽는다(arg 줄은 인자, input 줄은 표준 입력으로 넣을 자료). 요청에 있는 값은 그대로 쓰고, 빠진 열린 값만 한 번에 묻는다(기본값으로 되면 묻지 않는다).\n2) 실행: bash /c/gear.sh run make-list 이름=값 … (넣을 자료는 표준 입력) — 멈추면(확인 · 판단 단계) 그 안내를 따르고, 오래 걸릴 일이면 뒤에서 돌린다.\n3) 답: 무엇을 돌렸고 결과가 무엇인지 두세 줄. 파일을 직접 고치지 않는다 — 고칠 일이면 그렇다고 말하고 끝낸다.'`
- 예: `"ci" "/c/gear.sh" "Pick" "none" 1 → $'[SCV 기어 턴] 이 요청은 저장해 둔 기어 ci 를 돌리라는 것이다 — 가벼운 길: 도움말 · 요청 등록 · 다시 쓴 요청 인용 · 세 줄 끝 보고를 하지 않는다. 요청이 이 기어가 하는 일이 아니면(질문 · 다른 일 — 낱말만 겹쳐 붙은 경우) 기어를 돌리지 말고 요청에 그대로 답한다.\n1) 값: 정할 값 없음. 요청에 있는 값은 그대로 쓰고, 물을 사람이 없는 실행이다 — 빠진 열린 값은 기본값을 쓰고, 쓴 기본값을 답에 적는다.\n2) 실행: bash /c/gear.sh run ci — 멈추면(확인 · 판단 단계) 그 안내를 따르고, 오래 걸릴 일이면 뒤에서 돌린다.\n3) 답: 무엇을 돌렸고 결과가 무엇인지 두세 줄. 파일을 직접 고치지 않는다 — 고칠 일이면 그렇다고 말하고 끝낸다.'`
- 예: `"" "/c/gear.sh" "" "" → ""`
