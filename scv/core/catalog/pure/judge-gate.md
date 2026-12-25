# 판정/gate — 훅이 막을지 · 넘길지 · 다시 물을지를 정한다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 40개.

### scv_choice_gate
- 역할: 묻는지 · 도구 이름 · 이미 전달 여부로 ok | block | warn 중 하나를 정한다 (도구가 없으면 늘 ok)
- 위치: scripts/lib/choices.sh · @pure · sh
- 예: `1 ChoiceTool 0 → $'block'`
- 예: `1 ChoiceTool 1 → $'warn'`
- 예: `1 "" 0 → "ok"`

### scv_choice_off_when
- 역할: "이름=값" 조건과 지금 그 이름의 환경 값이 같으면 1(선택지 도구가 없는 실행), 아니면 0 을 낸다
- 위치: scripts/lib/choices.sh · @pure · sh
- 예: `HEADLESS=1 1 → "1"`
- 예: `HEADLESS=1 0 → "0"`
- 예: `"" 1 → "0"`

### scv_dead_verdict
- 역할: 한 이름이 지금 쓰이는지, 안 쓰이면 이번 일 때문인지 전부터인지 가른다
- 위치: scripts/lib/dead-code.sh · @pure · sh
- 예: `1 2 3 → "used"`
- 예: `1 0 0 → "old"`
- 예: `1 2 0 → "plan-made"`
- 예: `0 0 0 → "plan-made"`
- 예: `0 "" 1 → "used"`

### scv_drift_decide
- 역할: 린트 위반과 스위치로 규칙 전문을 다음 턴에 다시 실을지(1|0)와 다음 턴 경고 줄을 정한다
- 위치: scripts/lib/help-state.sh · @pure · sh
- 예: `$'prose-long=4\x3e2' on → $'1\x1f[SCV 답 모양] 직전 답이 답 모양 계약을 벗어났다 (prose-long=4\x3e2) — 규칙 전문을 이번 턴에 다시 싣는다.'`
- 예: `"" on → $'0\x1f'`
- 예: `$'prose-long=4\x3e2' off → $'0\x1f'`

### scv_finish_gate
- 역할: 계획을 끝낼 때의 세 검사 결과로 보관해도 되는지 정한다 — 모두 깨끗하면 pass, 아니면 무엇이 남았는지 한 줄
- 위치: scripts/lib/dead-code.sh · @pure · sh
- 예: `0 0 ok → "pass"`
- 예: `2 0 ok → "이번 일이 안 쓰게 만든 코드 2개가 남았다"`
- 예: `0 1 fail → "없는 함수를 부르는 시험 1개가 남았다 · 순수 함수 사전이 코드와 다르다"`
- 예: `0 0 none → "pass"`

### scv_finish_needed
- 역할: 근거 목록으로 이번 턴 끝 보고에 무엇이 필요한지 판정한다 — 없음 · 한 줄 · 세 줄
- 위치: scripts/lib/finish-report.sh · @pure · sh
- 예: `"" → "none"`
- 예: `$'scv\x1fhelp\x1fok\x1fhelp\nask\x1fask\x1fok\x1f' → "short"`
- 예: `$'scv\x1fhelp\x1fok\x1fhelp\nread\x1fa.sh\x1fok\x1fa.sh' → "full"`

### scv_gates_delivered
- 역할: 이 검사가 이 세션 · 이 턴에 이미 전달됐는지 1 또는 0 으로 판정한다(깨진 기록은 1)
- 위치: scripts/lib/stop-gates.sh · @pure · sh
- 예: `g1 1 s t $'s\x1ft\x1fg1' → "1"`
- 예: `g1 1 s t $'s\x1ft\x1fg2' → "0"`
- 예: `g1 0 s t '' → "0"`

### scv_gates_drop
- 역할: 첫 멈춤에서 이 세션의 지난 기록이나 깨진 기록을 지워야 하면 1, 아니면 0 을 낸다
- 위치: scripts/lib/stop-gates.sh · @pure · sh
- 예: `s $'s\x1ft\x1fg1' 0 → "1"`
- 예: `s $'o\x1ft\x1fg1' 0 → "0"`
- 예: `s $'s\x1ft\x1fg1' 1 → "0"`

### scv_lang_stop_decide
- 역할: 최종 답의 다른 언어 줄 수와 이번 턴 전달 여부로 끝내기를 막을지 정한다
- 위치: scripts/lib/lang-enforce.sh · @pure · sh
- 예: `3 0 → "block"`
- 예: `3 1 → "ok"`
- 예: `0 0 → "ok"`

### scv_lang_user_other
- 역할: 이번 턴 사용자 글이 다른 언어를 요청하거나 다른 언어로 쓰였는지 1 또는 0 으로 판정한다
- 위치: scripts/lib/lang-enforce.sh · @pure · sh
- 예: `"영어로 답해 줘" → "1"`
- 예: `"Please answer this one in English." → "1"`
- 예: `"로그인 버그 고쳐 줘" → "0"`
- 예: `"" → "0"`

### scv_lead_agent_registers
- 역할: 에이전트의 셸 명령이 요청 등록이나 가이드 읽음 표시를 부르는지 1|0 으로 정한다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `'bash "/p/scripts/model-prompting.sh" mark --model m' → "1"`
- 예: `'S=/p/scripts/model-prompting.sh; printf x | bash "$S" register --model m' → "1"`
- 예: `'bash /p/scripts/model-prompting.sh status --model m' → "0"`
- 예: `'grep -n "model-prompting.sh register" a.md' → "0"`

### scv_lead_delete_covered
- 역할: 에이전트의 지우기 명령이 받은 지울 허가로 모두 덮이는지 본다 — rm 으로 지우는 프로젝트 안의 파일 하나하나가 그 에이전트가 받은 허가(같은 파일, 또는 / 로 끝나는 허가의 그 폴더와 그 아래)에 들 때만, 쓰인 허가를 한 줄에 하나씩 낸다. 폴더를 옮기는 토막 · 무늬 · 변수 · 프로젝트 밖 경로 · 다른 되돌릴 수 없는 일이 섞였거나 허가에 없는 파일이 하나라도 있으면 아무것도 내지 않는다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `'rm notes/c.txt' $'grant\tA\tnotes/c.txt' A /r /r → "notes/c.txt"`
- 예: `'rm -f ./c.txt' $'grant\tA\tnotes/c.txt' A /r /r/notes → "notes/c.txt"`
- 예: `'rm -rf notes/old' $'grant\tA\tnotes/old/' A /r /r → "notes/old/"`
- 예: `'rm notes/c.txt notes/a.txt' $'grant\tA\tnotes/c.txt' A /r /r → ""`
- 예: `'rm notes/*.txt' $'grant\tA\tnotes/c.txt' A /r /r → ""`
- 예: `'cd notes && rm c.txt' $'grant\tA\tnotes/c.txt' A /r /r → ""`
- 예: `'rm notes/c.txt && git clean -fd' $'grant\tA\tnotes/c.txt' A /r /r → ""`
- 예: `'rm notes/c.txt' $'grant\tA\tnotes/c.txt' B /r /r → ""`

### scv_lead_permit_gate
- 역할: 에이전트의 되돌릴 수 없는 일을 넘길지 정한다 — 그 에이전트의 그 일에 아직 쓰지 않은 허가가 있으면 빈 글(넘김), 없으면 막는 까닭(멈추고 보고하라)
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `pr $'worker\tA\tP\t4-6\t범위\t1\trunning\npermit\tA\tpr' A → ""`
- 예: `pr $'worker\tA\tP\t4-6\t범위\t1\trunning' A → "SCV 지휘: 되돌릴 수 없는 일(pr)은 사람의 허가 뒤에만 한다 — 이 명령은 하지 말고, 멈추고 보고하라: 무엇을 하려 했는지와 그 명령을 끝 보고에 적는다. 허가는 지휘 세션이 사람에게 선택 창으로 받아 장부에 적는다(허가 하나에 일 하나)."`
- 예: `release $'permit\tA\tpr' A → "SCV 지휘: 되돌릴 수 없는 일(release)은 사람의 허가 뒤에만 한다 — 이 명령은 하지 말고, 멈추고 보고하라: 무엇을 하려 했는지와 그 명령을 끝 보고에 적는다. 허가는 지휘 세션이 사람에게 선택 창으로 받아 장부에 적는다(허가 하나에 일 하나)."`
- 예: `"" "" A → ""`

### scv_lead_runs_script
- 역할: 셸 명령이 이름 붙은 스크립트를 실제로 돌리는지 본다 — 돌리거나 돌리는지 확실하지 않으면 "1", 읽기 · 찾기 · 견주기 · 글로 적기만 하면 빈 글. 감싼 것 · 셸에 넘긴 글(-c · eval · 여기 문서) · 파이프로 먹이기 · 변수와 반복문에 담은 이름 · 같은 명령에서 옮겨 적은 사본까지 따라간다. 셋째 · 넷째 값은 글 안의 글을 다시 볼 때 쓴다(몇 겹째인지 · 이미 그 스크립트를 대신하는 것들)
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `'cd /p && timeout 9 bash a/x.sh go' x.sh → "1"`
- 예: `'bash -c "x.sh go"' x.sh → "1"`
- 예: `'H=a/x.sh; bash "$H" go' x.sh → "1"`
- 예: `'cat a/x.sh | bash -s go' x.sh → "1"`
- 예: `'cp a/x.sh /tmp/y; bash /tmp/y go' x.sh → "1"`
- 예: `'sed -n 1,9p a/x.sh | head -3' x.sh → ""`
- 예: `'git commit -m "x.sh 를 고침"; bash b.sh' x.sh → ""`
- 예: `'for f in a/x.sh b.sh; do wc -l "$f"; done' x.sh → ""`

### scv_lead_script_use
- 역할: 간단한 명령 하나(scv_lead_lex 에 이름을 주어 낸 낱말 줄들)가 그 이름의 스크립트를 돌리는지 본다 — 돌리거나 돌리는지 확실하지 않으면 "run". 아니면 그 이름을 말했을 때 "hit", 그 스크립트를 대신하게 된 것이 있으면 한 줄에 하나씩 더 낸다(담은 변수는 "$이름", 옮겨 적은 파일은 "/이름"). 읽기만 하는 프로그램 · 제 스크립트가 따로 있는 셸 · 글로만 받는 SCV 스크립트는 지나가고, 모르는 프로그램에 그 이름을 넘기면 묻는 쪽이 된다. 값: 낱말 줄들 · 이름 · 명령 글(변수의 값을 찾는다) · 이미 대신하는 것들 · 앞의 파이프가 그 이름을 말했으면 1 · 몇 겹 안의 글인지
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'w\ttimeout\nw\t9\nw\tbash\nw\tx.sh' x.sh → "run"`
- 예: `$'w\tsed\nw\t1p\nw\tx.sh' x.sh → "hit"`
- 예: `$'w\tcat\nw\tx.sh\no\t/tmp/y' x.sh → $'hit\n/y'`
- 예: `$'w\tH=a/x.sh' x.sh → $'hit\n$H'`
- 예: `$'w\tbash\nw\t/tmp/y' x.sh "" "/y" → "run"`
- 예: `$'w\tbash\nw\ta.sh' x.sh → ""`
- 예: `$'w\tnode\nw\ta.mjs\nw\tx.sh' x.sh → "run"`

### scv_lead_switches_off
- 역할: 셸 명령이 SCV 를 끄는지(power.sh off) 본다 — 끄면 "1", 아니면 빈 글. 명령에 off 라는 말이 없거나, 그 스크립트를 값 보기 · 켜기로만 부르거나, 읽기만 하면 빈 글이다. 이름만 같은 프로젝트의 스크립트를 가르는 것은 부르는 쪽이 한다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `'timeout 9 bash /p/scv/scripts/power.sh off' → "1"`
- 예: `'P=/p/scv/scripts/power.sh; bash "$P" off' → "1"`
- 예: `'for v in on off; do bash /p/scv/scripts/power.sh "$v"; done' → "1"`
- 예: `'cat /p/scv/scripts/power.sh | bash -s off' → "1"`
- 예: `'bash /p/scv/scripts/power.sh --project-dir /w | grep "SCV: off"' → ""`
- 예: `'cd /w && bash /p/scv/scripts/power.sh on 2>&1; echo off' → ""`
- 예: `'grep -n off /p/scv/scripts/power.sh' → ""`

### scv_lead_temp_own
- 역할: 지울 곳이 모두 자기 임시 폴더 안인지 1|0 으로 정한다 — 링크를 푼 실제 경로가 시스템 임시 폴더 안이고, 프로젝트(root)와 겹치지 않고, 다른 세션의 이름이 붙은 폴더가 아니고, 이 세션의 이름이 붙은 폴더면 그 두 칸 아래이고(바로 아래는 이 세션의 에이전트들이 함께 쓴다), 다른 에이전트가 고친 파일을 담지 않아야 한다. 하나라도 아니거나 "?" 가 있으면 0
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'/private/tmp/w/a\n/tmp/b' /r s1 "" → "1"`
- 예: `'/private/tmp/w/a' /private/tmp/w s1 "" → "0"`
- 예: `'/usr/x' /r s1 "" → "0"`
- 예: `$'/tmp/w/a\n?' /r s1 "" → "0"`
- 예: `'/tmp/*' /r s1 "" → "0"`
- 예: `'/tmp/c/s1/t' /r s1 "" → "0"`
- 예: `'/tmp/c/s1/t/a' /r "s1 s0" "" → "1"`
- 예: `'/tmp/c/11111111-2222-3333-4444-555555555555/t/a' /r s1 "" → "0"`
- 예: `'/tmp/w/a' /r s1 '/tmp/w/a/x.sh' → "0"`
- 예: `"" /r s1 "" → "0"`

### scv_lead_writes_grant
- 역할: 셸 명령이 지휘 장부에 지울 허가를 적는 명령(지휘 입구의 route)인지 본다 — 그렇다면 "route", 아니면 빈 글. 에이전트가 스스로 지울 허가를 적지 못하게 막는 데 쓴다. 글 안의 낱말은 명령이 아니다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `'bash /p/scripts/lead.sh route scv/promote/p --kind delete --files a' → "route"`
- 예: `'cd /x && /p/scripts/lead.sh route scv/promote/p --kind add' → "route"`
- 예: `'bash /p/scripts/lead.sh brief scv/promote/p --bundle 1-3' → ""`
- 예: `'echo "lead.sh route"' → ""`
- 예: `"" → ""`

### scv_mp_decision
- 역할: 색인 행 유무 · 읽음 기록 · 지금 지문 · 모델 id 로 원문을 읽어야 하는지(load · loaded · none) 정한다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `1 $'n1\x1fm' n1 m → "loaded"`
- 예: `1 "" n1 m → "load"`
- 예: `0 "" n1 m → "none"`

### scv_mp_guide_decide
- 역할: 필요한 가이드 파일을 모두 읽었으면 loaded, 덜 읽은 것이 있으면 load 로 정한다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `'m:u1:g.md=1-10' 'g.md=10' → "loaded"`
- 예: `'' 'g.md=10' → "load"`
- 예: `N 'g.md=10' → ""`

### scv_mp_not_asked
- 역할: 등록 글의 '요청에 없는 일' 줄에서 보탠 일이 있는지 본다 — 비었거나 없음을 뜻하는 말이면 none, 그 밖은 added
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `"없음" → "none"`
- 예: `"none" → "none"`
- 예: `" - " → "none"`
- 예: `"" → "none"`
- 예: `"전 스테이지 승률을 다시 측정" → "added"`

### scv_mp_principle_gate
- 역할: 문제 표 · 스위치 · 이미 전달 여부로 종료를 허용할지(ok · block · warn) 정한다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `1 on 0 → "block"`
- 예: `1 on 1 → "warn"`
- 예: `0 on 0 → "ok"`

### scv_mp_principle_show
- 역할: 원칙 전문을 이번 등록에 다시 실을지(full) 한 줄만 실을지(short) 정한다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `"" abc → "full"`
- 예: `abc abc → "short"`
- 예: `abc "" → "full"`

### scv_mp_register_problems
- 역할: 제출 텍스트에 다시 쓴 요청과 범위가 있는지 보고 빠진 줄들을 낸다(통과면 빈 값)
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `$'scope\tmsg\tv\nrewrite\t-\tr' → ""`
- 예: `$'a\tmsg\tv\nscope\t-\tv\nrewrite\t-\tr' → ""`
- 예: `'' → $'missing scope\nmissing rewrite\n'`

### scv_mp_rewrite_recorded
- 역할: 대화 블록에 "다시 쓴 요청" 단락이 있는지 1|0 으로 정한다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `$'a\n**Rewritten request**: x' → "1"`
- 예: `"없음" → "0"`

### scv_mp_scope_forbid
- 역할: 범위 칸이 변경을 막는 첫머리면 그 문구를, 아니면 빈 값을 낸다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `"읽기 전용 — 코드는 안 건드림" → "읽기 전용"`
- 예: `"파일은 바꾸지 않고 새 문서만" → ""`

### scv_mp_stop_gate
- 역할: 등록 · 보임 · 이미 전달 · 맨 위 인용으로 종료를 허용할지(ok · block · warn) 정한다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `1 1 0 1 → "ok"`
- 예: `0 "" 0 "" → "block"`
- 예: `0 "" 1 "" → "warn"`

### scv_mp_turn_verdict
- 역할: 결정 · 읽음 · 기록 · 인용 여부로 경고 판정(unread · unshown)을 낸다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `load 0 0 "" → $'unread\n'`
- 예: `loaded 1 1 0 → $'unshown\n'`
- 예: `none 0 0 0 → ""`

### scv_mp_warn_carries_guide
- 역할: 예약된 경고 글이 가이드 파일 줄을 싣고 있는지 1|0 으로 정한다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `$'[SCV 가이드] 직전 턴에 …\n  GUIDE_FILE: /g/a.md' → "1"`
- 예: `'[SCV 가이드] 직전 턴: 다시 쓴 요청을 답에 보이지 않았다' → "0"`

### scv_mp_warn_has_principle
- 역할: 경고 글에 원칙 검사가 남긴 줄("[SCV 원칙]")이 있는지 가른다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `$'[SCV 직전 답] [SCV 원칙] 문제 표 없이 다시 써라.\n' → "1"`
- 예: `$'[SCV 확인 범위] 끝 보고에 고칠 것\n' → "0"`
- 예: `"" → "0"`

### scv_mp_write_gate
- 역할: 이번 턴 등록 상태로 파일 쓰기를 허용할지(ok · unregistered · answered · forbidden) 정한다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `tok1 "" "" 0 0 → "unregistered"`
- 예: `tok1 $'tok1\x1fm\x1f3' '' 1 1 → "forbidden"`
- 예: `"" "" "" 0 0 → "ok"`

### scv_pd_write_verdict
- 역할: 편집 전에는 없던, 편집으로 새로 선언이 빠진 함수 이름들을 낸다(없으면 빈 값 — 통과)
- 위치: scripts/lib/pure-declare.sh · @pure · sh
- 예: `"old" $'old\nnew' → "new"`
- 예: `$'old\nnew' "old" → ""`
- 예: `"" "" → ""`

### scv_plan_append_gate
- 역할: 계획에 새 단계를 붙여도 되는지 정한다 — 마지막 단계가 끝난 계획은 길이 끝난 것이라 붙이지 않는다(끝 표시는 가장 새 진행 줄의 "끝", 진행 줄이 없으면 단계 줄의 끝 표시)
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'## Suggested path\n\n1. [x] a\n2. b' → "pass"`
- 예: `$'## Suggested path\n\n1. [x] a\n2. [x] b' → "마지막 단계(2단계)가 끝난 계획이다"`
- 예: `$'## Suggested path\n\n1. a\n2. b\n\n## 변경 이력\n\n- **d 진행** — 2단계 시작: x\n- **d 진행** — 2단계 끝: y' → "마지막 단계(2단계)가 끝난 계획이다"`
- 예: `$'## Suggested path\n\n1. a\n2. b\n\n## 변경 이력\n\n- **d 진행** — 2단계 끝: y\n- **d 진행** — 2단계 시작: 다시' → "pass"`
- 예: `"# a" → "pass"`

### scv_reg_block_memo_ok
- 역할: 블록이 다른 폴더로 옮겨 가면(cd · pushd) 공유 결과를 쓰면 안 되므로 1, 아니면 0 — 괄호 하위 셸 안의 cd 는 괜찮다
- 위치: scripts/lib/regression-memo.sh · @pure · sh
- 예: `$'bash t/a.sh\necho ok' → [0]`
- 예: `$'cd sub && bash t/a.sh' → [1]`
- 예: `$'out=$( cd "$X" && bash t/a.sh )\nbash t/b.sh' → [0]`
- 예: `$'echo abcd' → [0]`

### scv_small_fits
- 역할: 바뀐 파일 수와 줄 수가 작은 일의 한도 안인지 본다 — 둘 다 한도 안이어야 fits
- 위치: scripts/lib/turn-check.sh · @pure · sh
- 예: `3 40 3 40 → "fits"`
- 예: `4 10 3 40 → "too-big"`
- 예: `1 41 3 40 → "too-big"`
- 예: `1 x 3 40 → "too-big"`
- 예: `2 5 "" "" → "fits"`

### scv_tc_exempt_ok
- 역할: 계획 없이 해도 되는 정한 예외 종류인지 가린다 — 릴리스 · 동기화 · 작은 일
- 위치: scripts/lib/turn-check.sh · @pure · sh
- 예: `"release" → "yes"`
- 예: `"sync" → "yes"`
- 예: `"small" → "yes"`
- 예: `"misc" → "no"`

### scv_tc_judge
- 역할: 턴 끝 판정 — 바뀐 파일 · 영수증 · 새 구조 줄 · 요청 번호 줄 · 예외 · 진행 중 계획 수 · 막힌 횟수 · 단계 보고 필요/횟수 · 되돌아갈 계획으로 통과 여부를 정한다
- 위치: scripts/lib/turn-check.sh · @pure · sh
- 예: `0 0 0 0 no 1 0 no 0 "" → "pass"`
- 예: `2 1 1 1 no 1 0 no 0 "" → "pass"`
- 예: `2 0 1 1 no 1 0 no 0 "" → "block in-plan"`
- 예: `2 1 0 0 no 0 0 no 0 "" → "block no-plan"`
- 예: `2 1 0 0 yes 0 0 no 0 "" → "pass"`
- 예: `2 0 0 0 no 1 2 no 0 "" → "pass-unrecorded"`
- 예: `2 1 1 1 no 1 0 yes 0 "" → "block step"`
- 예: `2 1 1 1 no 1 0 yes 1 "" → "pass"`
- 예: `2 1 1 1 no 1 0 no 0 "b" → "block return"`

### scv_tc_write_gate
- 역할: 쓰기 도구 앞 판정 — 대시보드가 켜졌고 진행 중 계획이 있는데 이번 턴에 단계 신호가 아직 없으면, scv 밖 파일을 쓰는 첫 호출을 한 번 막는다
- 위치: scripts/lib/turn-check.sh · @pure · sh
- 예: `yes 1 0 0 "src/a.ts" → "deny"`
- 예: `yes 1 1 0 "src/a.ts" → "allow"`
- 예: `yes 1 0 1 "src/a.ts" → "allow"`
- 예: `no 1 0 0 "src/a.ts" → "allow"`
- 예: `yes 0 0 0 "src/a.ts" → "allow"`
- 예: `yes 1 0 0 "scv/promote/x/PLAN.md" → "allow"`
- 예: `yes 1 0 0 "/tmp/x" → "allow"`
- 예: `yes 1 0 0 "" → "allow"`

### scv_template_decide
- 역할: 도장 · 꾸러미의 지문과 버전을 보고 템플릿을 어떻게 할지 한 단어(skip:backward 등)로 판정한다
- 위치: scripts/lib/template-digest.sh · @pure · sh
- 예: `abc abc 1.0.0 1.0.0 → "skip:same"`
- 예: `abc def 1.1.0 1.0.0 → "skip:backward"`
- 예: `abc def 1.1.0 1.2.0 → "refresh"`

### scv_wait_kind
- 역할: 도구 입력이 앞에서 오래 기다리는 호출인지 가른다 — 긴 대기 값이면 wait, 뒤로 보내지 않은 셸 명령이 잠자기로 기다리면 sleep, 아니면 none
- 위치: scripts/lib/wait-gate.sh · @pure · sh
- 예: `200000 "" "" → "wait"`
- 예: `5000 "" "" → "none"`
- 예: `"" "" "sleep 120 && tail log" → "sleep"`
- 예: `"" true "sleep 120 && tail log" → "none"`
- 예: `"" "" "until grep -q DONE log; do sleep 15; done" → "sleep"`
- 예: `"" "" "sleep 2; echo ok" → "none"`
- 예: `"" "" "echo 잠자기 sleepy" → "none"`
