# 꺼내기/lead — 글 · JSON · 표에서 값이나 필드를 뽑는다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 7개.

### scv_lead_agent_field
- 역할: 장부 상태에서 한 에이전트의 것 하나를 꺼낸다 — 무엇(scope · start · plan · steps)을 주면 도는 그 에이전트의 범위 · 띄운 시각 · 계획 · 단계 묶음. 도는 에이전트가 아니면 빈 글
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'worker\tA\tP\t4-6\tsrc 를 고친다\t100\trunning' A scope → "src 를 고친다"`
- 예: `$'worker\tA\tP\t4-6\tsrc 를 고친다\t100\trunning' A start → "100"`
- 예: `$'worker\tA\tP\t4-6\tsrc 를 고친다\t100\trunning' B scope → ""`
- 예: `"" A scope → ""`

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
