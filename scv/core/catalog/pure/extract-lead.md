# 꺼내기/lead — 글 · JSON · 표에서 값이나 필드를 뽑는다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 10개.

### scv_lead_agent_field
- 역할: 장부 상태에서 한 에이전트의 것 하나를 꺼낸다 — 무엇(scope · start · plan · steps)을 주면 도는 그 에이전트의 범위 · 띄운 시각 · 계획 · 단계 묶음. 도는 에이전트가 아니면 빈 글
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'worker\tA\tP\t4-6\tsrc 를 고친다\t100\trunning' A scope → "src 를 고친다"`
- 예: `$'worker\tA\tP\t4-6\tsrc 를 고친다\t100\trunning' A start → "100"`
- 예: `$'worker\tA\tP\t4-6\tsrc 를 고친다\t100\trunning' B scope → ""`
- 예: `"" A scope → ""`

### scv_lead_dedicated
- 역할: 지휘 장부의 줄들에서 전용 세션에 맡겨야 할 범위를 "계획<탭>단계 묶음<탭>까닭"으로 낸다 — 에이전트의 화면 조작이 막힌 범위(screen), 에이전트가 끝 보고 없이 두 번 끝난 범위(retry). 닫힌 범위와 이미 전용 세션에 맡긴 범위(띄움 줄의 메모가 session)는 내지 않는다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'launch\t1\ts1\tA\tP\t4-6\t범위\t-\tauto\nblock\t2\ts1\tA\tP\t4-6\tscreen\t-\tClickTool' → $'P\t4-6\tscreen'`
- 예: `$'launch\t1\ts1\tA\tP\t4\t-\t-\t-\nend\t2\ts1\tA\tP\t4\t-\t-\tauto\nlaunch\t3\ts1\tB\tP\t4\t-\t-\t-\nend\t4\ts1\tB\tP\t4\t-\t-\tauto' → $'P\t4\tretry'`
- 예: `$'launch\t1\ts1\tA\tP\t4\t-\t-\t-\nend\t2\ts1\tA\tP\t4\t-\t-\tauto' → ""`
- 예: `$'end\t2\ts1\tA\tP\t4\t-\t-\tauto\nreport\t3\ts1\tA\tP\t4\t-\te.png\t-\nend\t4\ts1\tB\tP\t4\t-\t-\tauto' → ""`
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

### scv_lead_launch_guess
- 역할: 에이전트를 띄운 글에서 맡긴 계획 이름과 단계 묶음을 찾아 낸다 — 계획 이름은 계획 목록 중 글에 가장 먼저 나온 것(같은 자리면 긴 것: 맡긴 계획이 앞에 오고 참고 문서의 계획은 뒤에 온다), 단계는 "4~6단계" · "4-6단계" · "4 · 6단계" · "7단계" 모양(없으면 -), 계획이 없으면 아무것도 내지 않는다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `"계획 scv/promote/20261215-a-b 의 4~6단계를 끝까지" "20261215-a-b" → $'20261215-a-b\t4-6'`
- 예: `"20261215-a-b 의 7단계" $'20261215-a\n20261215-a-b' → $'20261215-a-b\t7'`
- 예: `"계획 20261215-c-d 의 4 · 6단계. 참고: 20261130-a-long-name/PROMPTS.md" $'20261130-a-long-name\n20261215-c-d' → $'20261215-c-d\t4,6'`
- 예: `"그림 경로를 찾아라" "20261215-a-b" → ""`

### scv_lead_ledger_state
- 역할: 지휘 장부의 줄들에서 지금 상태를 읽어 낸다 — 도는 에이전트(worker) · 답을 기다리는 일(wait) · 아직 쓰지 않은 허가(permit) · 계획마다 마지막으로 닫힌 단계(closed) · 아직 쓰지 않은 지울 허가(grant)
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'launch\t1\ts1\tA\tP\t1-3\t범위\t-\t-\ngrant\t2\ts1\tA\tP\t1-3\tnotes/c.txt\t-\t지워' → $'worker\tA\tP\t1-3\t범위\t1\trunning\ngrant\tA\tnotes/c.txt'`
- 예: `$'launch\t1\ts1\tA\tP\t1-3\t범위\t-\t-\ngrant\t2\ts1\tA\tP\t1-3\tnotes/c.txt\t-\t지워\nuse\t3\ts1\tA\t-\t-\tgrant\t-\tnotes/c.txt' → $'worker\tA\tP\t1-3\t범위\t1\trunning'`
- 예: `$'launch\t100\ts1\tA\tP\t4-6\t범위\t-\t-' → $'worker\tA\tP\t4-6\t범위\t100\trunning'`
- 예: `$'launch\t100\ts1\tA\tP\t4-6\t범위\t-\t-\nend\t130\ts1\tA\tP\t4-6\t-\t-\tauto' → ""`
- 예: `$'launch\t100\ts1\tA\tP\t4-6\t범위\t-\t-\nreport\t120\ts1\tA\tP\t4-6\t-\te.png\t-' → $'worker\tA\tP\t4-6\t범위\t100\trunning\nwait\tA\tlook\tP\t4-6'`
- 예: `$'launch\t100\ts1\tA\tP\t4-6\t범위\t-\t-\nclose\t140\ts1\tA\tP\t4-6\t-\t-\t-' → $'closed\tP\t6'`
- 예: `$'launch\t1\ts1\tA\tP\t4-6\t범위\t-\t-\nstop\t2\ts1\tA\tP\t4-6\tpr\t-\t-\npermit\t3\ts1\tA\tP\t4-6\tpr\t-\t됨' → $'worker\tA\tP\t4-6\t범위\t1\trunning\npermit\tA\tpr'`
- 예: `"" → ""`

### scv_lead_plan_section
- 역할: 계획 글에서 "## 이름" 절의 본문만 꺼낸다 — 다음 "## " 줄 앞까지, 앞뒤의 빈 줄은 뺀다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'## A\n\n- x\n\n- y\n\n## B\n- z' "A" → $'- x\n\n- y'`
- 예: `$'## A\n- x' "C" → ""`
- 예: `"" "A" → ""`

### scv_lead_script_calls
- 역할: 셸 명령이 이름 붙은 스크립트를 부르는 곳마다, 그 스크립트에 넘긴 첫 낱말(무엇을 하라는 말)을 한 줄에 하나씩 낸다 — 스크립트 경로가 변수에 담겼으면 같은 명령 글의 대입 값으로 본다. 따옴표 안의 글과 다른 명령의 인자는 부르는 것이 아니다. 셋째 인자로 찾는 말들(공백 구분)을 주면 그중 처음 나온 말 하나만 낸다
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
