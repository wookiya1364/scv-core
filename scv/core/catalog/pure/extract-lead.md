# 꺼내기/lead — 글 · JSON · 표에서 값이나 필드를 뽑는다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 17개.

### scv_lead_agent_field
- 역할: 장부 상태에서 한 에이전트의 것 하나를 꺼낸다 — 무엇(scope · start · plan · steps)을 주면 도는 그 에이전트의 범위 · 띄운 시각 · 계획 · 단계 묶음. 도는 에이전트가 아니면 빈 글
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'worker\tA\tP\t4-6\tsrc 를 고친다\t100\trunning' A scope → "src 를 고친다"`
- 예: `$'worker\tA\tP\t4-6\tsrc 를 고친다\t100\trunning' A start → "100"`
- 예: `$'worker\tA\tP\t4-6\tsrc 를 고친다\t100\trunning' B scope → ""`
- 예: `"" A scope → ""`

### scv_lead_dedicated
- 역할: 지휘 장부의 줄들에서 전용 세션에 맡겨야 할 범위를 "계획<탭>단계 묶음<탭>까닭"으로 낸다 — 에이전트의 화면 조작이 막힌 범위(screen), 에이전트 둘이 끝 보고 없이 끝난 범위(retry). 에이전트마다 마지막 끝만 보고, 결과를 말하고 끝났거나 다시 깨워 도는 에이전트는 세지 않는다. 닫힌 범위와 이미 전용 세션에 맡긴 범위(띄움 줄의 메모가 session)는 내지 않는다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'launch\t1\ts1\tA\tP\t4-6\t범위\t-\tauto\nblock\t2\ts1\tA\tP\t4-6\tscreen\t-\tClickTool' → $'P\t4-6\tscreen'`
- 예: `$'launch\t1\ts1\tA\tP\t4\t-\t-\t-\nend\t2\ts1\tA\tP\t4\t-\t-\tauto\nlaunch\t3\ts1\tB\tP\t4\t-\t-\t-\nend\t4\ts1\tB\tP\t4\t-\t-\tauto' → $'P\t4\tretry'`
- 예: `$'launch\t1\ts1\tA\tP\t4\t-\t-\t-\nend\t2\ts1\tA\tP\t4\t-\t-\tauto' → ""`
- 예: `$'end\t2\ts1\tA\tP\t4\t-\t-\tauto\nreport\t3\ts1\tA\tP\t4\t-\te.png\t-\nend\t4\ts1\tB\tP\t4\t-\t-\tauto' → ""`
- 예: `$'end\t2\ts1\tA\tP\t4\tauto\t-\t원인을 찾았습니다.\nend\t4\ts1\tB\tP\t4\tauto\t-\tauto' → ""`
- 예: `$'end\t2\ts1\tA\tP\t4\tauto\t-\tauto\nend\t4\ts1\tB\tP\t4\tauto\t-\tauto\nresume\t5\ts1\tA\tP\t4\tresumed\t-\t이어서' → ""`
- 예: `$'block\t2\ts1\tA\tP\t4-6\tscreen\t-\tClickTool\nlaunch\t3\ts1\tS\tP\t4-6\t-\t-\tsession' → ""`
- 예: `$'block\t2\ts1\tA\tP\t4-6\tscreen\t-\tClickTool\nclose\t3\ts1\tA\tP\t4-6\t-\t-\t-' → ""`
- 예: `"" → ""`

### scv_lead_end_note
- 역할: 에이전트의 마지막 말에서 끝남 줄의 까닭으로 적을 한 줄을 꺼낸다 — 글이 있는 첫 줄에서 앞의 제목 · 목록 · 굵게 표시를 뗀 것. 120자를 넘으면 그 안의 마지막 빈칸에서 자르고 "…"을 붙인다. 글이 없으면 "auto"
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'\n## 화면 조작이 필요해 멈춤\n남은 것: 4단계' → "화면 조작이 필요해 멈춤"`
- 예: `"- **끝냄**: 4단계" → "끝냄: 4단계"`
- 예: `"aaaaaaaaa aaaaaaaaa aaaaaaaaa aaaaaaaaa aaaaaaaaa aaaaaaaaa aaaaaaaaa aaaaaaaaa aaaaaaaaa aaaaaaaaa aaaaaaaaa aaaaaaaaa bbbb" → "aaaaaaaaa aaaaaaaaa aaaaaaaaa aaaaaaaaa aaaaaaaaa aaaaaaaaa aaaaaaaaa aaaaaaaaa aaaaaaaaa aaaaaaaaa aaaaaaaaa aaaaaaaaa…"`
- 예: `$'  \n' → "auto"`
- 예: `"" → "auto"`

### scv_lead_given
- 역할: 장부의 줄들에서 한 에이전트가 마지막으로 띄워질 때 맡은 계획과 단계 묶음을 "계획<탭>묶음"으로 꺼낸다 — 지금 돌지 않아도 낸다. 띄움 줄이 없으면 빈 글
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'launch\t1\ts1\tA\tP\t4-6\t일\t-\tauto\nend\t2\ts1\tA\tP\t4-6\tauto\t-\t끝' A → $'P\t4-6'`
- 예: `$'launch\t1\ts1\tA\tP\t4-6\t일\t-\tauto' B → ""`
- 예: `"" A → ""`

### scv_lead_given_at
- 역할: 장부의 줄들에서 한 에이전트가 마지막으로 일을 받은 시각(띄움 · 다시 맡김 · 전달 줄 가운데 가장 늦은 것)을 꺼낸다. 없으면 빈 글
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'launch\t10\ts1\tA\tP\t4\t일\t-\tauto\nresume\t30\ts1\tA\tP\t4\tresumed\t-\t말\nend\t40\ts1\tA\tP\t4\tauto\t-\t끝' A → "30"`
- 예: `$'launch\t10\ts1\tA\tP\t4\t일\t-\tauto' B → ""`
- 예: `"" A → ""`

### scv_lead_launch_guess
- 역할: 에이전트를 띄운 글에서 맡긴 계획 이름과 단계 묶음을 찾아 낸다 — 계획 목록의 이름이 맡긴 꼴로 적힌 첫 자리만 본다: "계획 이름" · "계획: 이름" · "scv/promote/이름" 이거나, 이름 바로 뒤에 "의 4~6단계"가 온다. 단계는 그 이름 바로 뒤의 것만("4~6단계" · "4 · 6단계" · "7단계", 없으면 -). 스쳐 나온 이름과 다른 자리의 "N단계"는 맡은 것이 아니다. 맡긴 꼴이 없거나 단계가 없으면 기록 명령 꼴("이름 --step 10")을 본다 — 그런 계획이 하나뿐이면 그 계획과 단계, 둘 이상이거나 맡긴 꼴의 계획과 다르면 정하지 않는다(아무것도 내지 않는다)
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `"준비한다. 기록: progress 20261215-a-b --step 10" "20261215-a-b" → $'20261215-a-b\t10'`
- 예: `"20261215-a-b --step 1 또는 20261215-c-d --step 2" $'20261215-a-b\n20261215-c-d' → ""`
- 예: `"계획 scv/promote/20261215-a-b 의 4~6단계를 끝까지" "20261215-a-b" → $'20261215-a-b\t4-6'`
- 예: `"20261215-a-b 의 7단계" $'20261215-a\n20261215-a-b' → $'20261215-a-b\t7'`
- 예: `"계획 20261215-c-d 의 4 · 6단계. 참고: 20261130-a-long-name/PROMPTS.md" $'20261130-a-long-name\n20261215-c-d' → $'20261215-c-d\t4,6'`
- 예: `"계획: 20261215-a-b. 끝나면 7단계를 알린다" "20261215-a-b" → $'20261215-a-b\t-'`
- 예: `"장부에 made(20261215-a-b) 줄이 있고 화면에는 7단계라고 나온다" "20261215-a-b" → ""`
- 예: `"그림 경로를 찾아라" "20261215-a-b" → ""`

### scv_lead_ledger_state
- 역할: 지휘 장부의 줄들에서 지금 상태를 읽어 낸다 — 도는 에이전트(worker, 끝난 뒤 다시 맡긴 것도 처음 맡은 계획 · 단계 · 시각으로) · 답을 기다리는 일(wait) · 아직 쓰지 않은 허가(permit) · 계획마다 마지막으로 닫힌 단계(closed) · 아직 쓰지 않은 지울 허가(grant)
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'launch\t1\ts1\tA\tP\t1-3\t범위\t-\t-\ngrant\t2\ts1\tA\tP\t1-3\tnotes/c.txt\t-\t지워' → $'worker\tA\tP\t1-3\t범위\t1\trunning\ngrant\tA\tnotes/c.txt'`
- 예: `$'launch\t1\ts1\tA\tP\t1-3\t범위\t-\t-\ngrant\t2\ts1\tA\tP\t1-3\tnotes/c.txt\t-\t지워\nuse\t3\ts1\tA\t-\t-\tgrant\t-\tnotes/c.txt' → $'worker\tA\tP\t1-3\t범위\t1\trunning'`
- 예: `$'launch\t100\ts1\tA\tP\t4-6\t범위\t-\t-' → $'worker\tA\tP\t4-6\t범위\t100\trunning'`
- 예: `$'launch\t100\ts1\tA\tP\t4-6\t범위\t-\t-\nend\t130\ts1\tA\tP\t4-6\t-\t-\tauto' → ""`
- 예: `$'launch\t100\ts1\tA\tP\t4-6\t범위\t-\t-\nend\t130\ts1\tA\tP\t4-6\tauto\t-\t끝\nresume\t140\ts1\tA\tP\t4-6\tresumed\t-\t말' → $'worker\tA\tP\t4-6\t범위\t100\trunning'`
- 예: `$'launch\t100\ts1\tA\tP\t4-6\t범위\t-\t-\nreport\t120\ts1\tA\tP\t4-6\t-\te.png\t-' → $'worker\tA\tP\t4-6\t범위\t100\trunning\nwait\tA\tlook\tP\t4-6'`
- 예: `$'launch\t100\ts1\tA\tP\t4-6\t범위\t-\t-\nclose\t140\ts1\tA\tP\t4-6\t-\t-\t-' → $'closed\tP\t6'`
- 예: `$'launch\t1\ts1\tA\tP\t4-6\t범위\t-\t-\nstop\t2\ts1\tA\tP\t4-6\tpr\t-\t-\npermit\t3\ts1\tA\tP\t4-6\tpr\t-\t됨' → $'worker\tA\tP\t4-6\t범위\t1\trunning\npermit\tA\tpr'`
- 예: `"" → ""`

### scv_lead_left_scopes
- 역할: 지휘 장부의 줄들에서 아직 닫히지 않은 채 끝난 에이전트(단계를 맡고, 마지막 줄이 끝남인 것)를 "left<탭>에이전트<탭>계획<탭>단계<탭>마지막으로 일을 받은 시각<탭>끝난 시각<탭>끝 글"로, 그 끝 뒤에 같은 계획에 새로 띄워져 이미 끝난 에이전트를 "next<탭>앞 에이전트<탭>에이전트<탭>끝난 시각<탭>끝 글"로 바로 밑에 낸다. 임시 계획과, 마지막 말이 다 마친 말이 아닌 끝(증거 칸이 said:…)은 내지 않는다
- 위치: scripts/lib/lead.sh · @deterministic · sh
- 예: `$'launch\t1\ts1\tA\tP\t4\t일\t-\tauto\nend\t2\ts1\tA\tP\t4\tauto\tsaid:ask\t안을 그림' → ""`
- 예: `$'launch\t1\ts1\tA\tP\t4\t일\t-\tauto\nend\t2\ts1\tA\tP\t4\tauto\t-\t다 함\nlaunch\t3\ts1\tB\tP\t-\t일\t-\tauto\nend\t5\ts1\tB\tP\t-\tauto\t-\t이어서 함' → $'left\tA\tP\t4\t1\t2\t다 함\nnext\tA\tB\t5\t이어서 함'`
- 예: `$'launch\t1\ts1\tA\tP\t4\t일\t-\tauto\nend\t2\ts1\tA\tP\t4\tauto\t-\t다 함\nresume\t3\ts1\tA\tP\t4\tresumed\t-\t더' → ""`
- 예: `$'launch\t1\ts1\tA\tP\t4\t일\t-\tauto\nend\t2\ts1\tA\tP\t4\tauto\t-\t다 함\nclose\t3\ts1\tA\tP\t4\t-\t-\t-' → ""`
- 예: `$'launch\t1\ts1\tA\tP\t-\t일\t-\tauto\nend\t2\ts1\tA\tP\t-\tauto\t-\t다 함' → ""`
- 예: `"" → ""`

### scv_lead_lex
- 역할: 셸 명령 글을 셸이 읽는 대로 낱말로 나눈다 — 줄마다 "깊이<탭>갈래<탭>글". 따옴표 안의 글 · 여기 문서의 몸통 · 주석이 뒤의 명령을 삼키지 않고, 괄호와 명령 치환 안은 한 칸 깊은 명령으로 낸다. 빈칸이 든 글은 빈칸을 ? 로 바꾼 한 낱말이다. 갈래: w 낱말 · q 셸이 다시 읽을 글(-c · eval) · i 셸에 먹이는 글 · + 앞 글의 이어지는 줄 · ; 명령의 끝 · & 뒤와 && 로 이어진 끝 · ( 안으로 · ) 밖으로. 둘째 값으로 이름을 주면 그 이름이 어디에 쓰였는지 놓치지 않게 더 낸다 — | 파이프로 이어진 끝 · o 적는 파일 · n 읽어 들이는 파일 · m 셸에 먹이지 않는 여기 문서가 그 이름을 말함 · x 여기 문서 안에서 도는 명령이 그 이름을 말함, 긴 글에 그 이름이 있으면 ?이름? 으로 남기고 <(…) 는 $ 한 낱말로 남긴다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `'a "b c" 2>&1 && d' → $'0\tw\ta\n0\tw\tb?c\n0\t&\t\n0\tw\td\n0\t;\t\n0\t;\t\n'`
- 예: `'sh -c "a b"' → $'0\tw\tsh\n0\tw\t-c\n0\tq\ta b\n0\t;\t\n0\t;\t\n'`
- 예: `'x=$(git push) # it'"'"'s' → $'0\t(\t\n1\tw\tgit\n1\tw\tpush\n1\t;\t\n0\t)\t\n0\tw\tx=$\n0\t;\t\n0\t;\t\n'`
- 예: `$'bash <<E\ngit push\nE' → $'0\tw\tbash\n0\ti\tgit push\n0\t;\t\n0\t;\t\n'`
- 예: `"" → $'0\t;\t\n0\t;\t\n'`
- 예: `'cat x.sh > a | b' x.sh → $'0\tw\tcat\n0\tw\tx.sh\n0\to\ta\n0\t|\t\n0\tw\tb\n0\t;\t\n0\t;\t\n'`
- 예: `$'cat <<E\nx.sh\nE' x.sh → $'0\tw\tcat\n0\tm\tx.sh\n0\t;\t\n0\t;\t\n'`

### scv_lead_message_fact
- 역할: 본 세션이 에이전트에게 보낸 말에서 장부에 적을 것을 꺼낸다 — "에이전트<탭>갈래<탭>제목". 갈래는 넘기는 명령 · 허가를 전하는 글이면 routed(이미 적힌 말이다), 끝난 에이전트를 깨웠으면 resumed, 도는 에이전트에게 갔으면 queued. 제목이 없으면 글의 첫 줄. 보내지 못했거나 받은 에이전트를 모르면 아무것도 내지 않는다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `true A1 builder yes "시험도 고쳐라" "시험까지" → $'A1\tresumed\t시험까지'`
- 예: `true "" A1 "" $'- 시험도 고쳐라\n둘째 줄' "" → $'A1\tqueued\t시험도 고쳐라'`
- 예: `true A1 A1 yes "[SCV 지휘 · 추가] 하던 단계를 마친 뒤 이어서 한다: 색" "색" → $'A1\trouted\t색'`
- 예: `false A1 A1 yes "말" "제목" → ""`
- 예: `true "" "" "" "말" "제목" → ""`

### scv_lead_plan_section
- 역할: 계획 글에서 "## 이름" 절의 본문만 꺼낸다 — 다음 "## " 줄 앞까지, 앞뒤의 빈 줄은 뺀다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'## A\n\n- x\n\n- y\n\n## B\n- z' "A" → $'- x\n\n- y'`
- 예: `$'## A\n- x' "C" → ""`
- 예: `"" "A" → ""`

### scv_lead_script_calls
- 역할: 셸 명령이 이름 붙은 스크립트를 부르는 곳마다, 그 스크립트에 넘긴 첫 낱말(무엇을 하라는 말)을 한 줄에 하나씩, 같은 말은 한 번만 낸다 — 스크립트 경로가 변수에 담겼으면 같은 명령 글의 대입 값으로 본다. 따옴표 안의 글과 다른 명령의 인자는 부르는 것이 아니다. 셋째 인자로 찾는 말들(공백 구분)을 주면 그중 처음 나온 말 하나만 낸다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `'cd /x && bash "/p/scripts/lead.sh" route a --kind add' lead.sh → $'route\n'`
- 예: `'S=/p/scripts/lead.sh; echo x | bash "$S" brief a; bash "$S" row b' lead.sh → $'brief\nrow\n'`
- 예: `'bash /p/scripts/lead.sh brief a; bash /p/scripts/lead.sh row b' lead.sh 'route row' → "row"`
- 예: `'grep -n "lead.sh route" docs/a.md' lead.sh → ""`
- 예: `'cat /p/scripts/lead.sh' lead.sh → ""`

### scv_lead_sessions
- 역할: 이 세션과, 비우기를 거치며 이 세션이 이어받은 앞 세션들의 이름을 빈칸으로 이어 낸다 — 장부의 adopt 줄을 따라간다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'launch\t1\ts1\tA\tP\t1-3\t-\t-\t-\nadopt\t300\ts3\t-\t-\t-\t-\t-\ts2\nadopt\t200\ts2\t-\t-\t-\t-\t-\ts1' s3 → "s3 s2 s1"`
- 예: `$'launch\t1\ts1\tA\tP\t1-3\t-\t-\t-' s1 → "s1"`
- 예: `"" "" → ""`

### scv_lead_step_names
- 역할: 글에서 기록 명령 꼴("이름 --step 번호", 사이에 "--state doing" 같은 다른 값이 있어도 된다)로 적힌 계획을 모두 모아 "계획<탭>단계" 줄로 낸다 — 한 계획의 단계가 여럿이면 쉼표로 잇는다. 번호가 없는 보기("--step <번호>")와 이름이 더 긴 다른 계획은 세지 않는다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `"기록: progress 20261215-a-b --step 10" "20261215-a-b" → $'20261215-a-b\t10'`
- 예: `"20261215-a-b --state doing --step 3 · 20261215-c-d --step=1 · 20261215-a-b --step 4" $'20261215-a-b\n20261215-c-d' → $'20261215-a-b\t3,4\n20261215-c-d\t1'`
- 예: `"progress 20261215-a-b --step <번호>" "20261215-a-b" → ""`
- 예: `"계획 20261215-a-b 의 4단계" "20261215-a-b" → ""`

### scv_lead_step_records
- 역할: 에이전트 기록 파일의 줄들(JSON)에서 그 계획의 단계 기록이 정말 적힌 것(기록 명령이 낸 PROGRESS 줄)을 "시각(초)<탭>단계<탭>상태" 줄로 낸다 — 상태는 doing · done · review · blocked. 명령만 부르고 적히지 않은 것과 다른 계획의 기록은 세지 않는다
- 위치: scripts/lib/lead.sh · @deterministic · sh
- 예: `'{"type":"user","timestamp":"1970-01-01T00:00:20.5Z","message":{"content":[{"type":"tool_result","content":"PROGRESS: P (4단계 review: 다 함)"}]}}' P → $'20\t4\treview'`
- 예: `'{"type":"user","timestamp":"1970-01-01T00:00:20.5Z","message":{"content":[{"type":"tool_result","content":"PROGRESS: Q (4단계 review: 다 함)"}]}}' P → ""`
- 예: `"" P → ""`

### scv_lead_stop_time
- 역할: 지휘 장부의 줄들에서 한 에이전트가 한 일로 마지막에 멈춘 시각(초)을 꺼낸다 — 그런 멈춤 보고가 없으면 빈 글(사람의 답이 멈춘 뒤에 왔는지 볼 때 쓴다)
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'stop\t120\ts1\tA\tP\t4-6\tpr\t-\t-\nstop\t150\ts1\tA\tP\t4-6\tpr\t-\t-' A pr → "150"`
- 예: `$'stop\t120\ts1\tA\tP\t4-6\tpr\t-\t-' A push → ""`
- 예: `"" A pr → ""`

### scv_lead_wait_of
- 역할: 장부 상태에서 한 에이전트가 기다리는 일 하나의 계획과 단계 묶음을 "계획<탭>묶음"으로 꺼낸다 — 기다리는 일이 아니면 빈 글(허가를 적어도 되는지 볼 때 쓴다)
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'wait\tA\tpr\tP\t4-6' A pr → $'P\t4-6'`
- 예: `$'wait\tA\tpr\tP\t4-6' A push → ""`
- 예: `"" A pr → ""`
