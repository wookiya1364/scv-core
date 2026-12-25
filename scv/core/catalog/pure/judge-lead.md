# 판정/lead — 입력을 보고 예/아니오나 판정 이름 하나를 낸다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 17개.

### scv_lead_call_kind
- 역할: 본 세션의 이 도구 사용이 무엇인지 가른다 — 맡김(handed: 에이전트나 세션을 뒤에서 띄움 · 이어 말함. 끝까지 기다리는 부름 foreground 는 맡김이 아니다), 쓰기(wrote: 파일 내용을 바꿈), 명령(shell), 그 밖의 일(call: 파일 · 찾기 · 주소를 봄). 화면 조작 도구는 칸과 상관없이 그 밖의 일(call)이다. SCV 자신의 스크립트 · 장부 도구(| 로 이은 이름들) · 일하는 칸이 없는 도구면 아무것도 내지 않는다. 종류는 도구 이름이 아니라 입력 칸의 이름들로 본다(이름은 호스트마다 다르다)
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `Agent "description,prompt" "" "Agent,start" "" "" → "handed"`
- 예: `SendMessage "message,to" "" "Agent" "" "" → "handed"`
- 예: `Agent "description,prompt,foreground" "" "Agent" "" "" → ""`
- 예: `Edit "file_path,new_string,old_string" "" "Agent" "" "" → "wrote"`
- 예: `Read "file_path" "" "Agent" "" "" → "call"`
- 예: `Bash "command" "ls -la" "Agent" "" "" → "shell"`
- 예: `Bash "command" 'bash "/p/scv/0.127.0/vendor/scv-core/core/scripts/lead.sh" state' "Agent" "" "" → ""`
- 예: `ToolSearch "query" "" "Agent" "ToolSearch|TodoWrite" "" → ""`
- 예: `ScreenTap "app,path" "" "Agent" "" "Screen*" → "call"`
- 예: `PickTool "questions""" "Agent" "" "" → ""`

### scv_lead_end_fact
- 역할: 에이전트가 방금 끝났을 때 장부에 적을 끝을 "계획<탭>묶음<탭>까닭"으로 정한다 — 띄움 줄이 있는 에이전트면 끝날 때마다 적는다(다시 맡긴 뒤의 끝도). 바로 앞의 끝 뒤로 아무 일이 없고 까닭도 같으면 같은 끝이 두 번 온 것이고, 이미 닫힌 에이전트의 끝도 적지 않는다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'launch\t1\ts1\tA\tP\t4\t일\t-\tauto' A "- 끝냄" → $'P\t4\t끝냄'`
- 예: `$'launch\t1\ts1\tA\tP\t4\t일\t-\tauto\nend\t2\ts1\tA\tP\t4\tauto\t-\t끝냄' A "끝냄" → ""`
- 예: `$'launch\t1\ts1\tA\tP\t4\t일\t-\tauto\nend\t2\ts1\tA\tP\t4\tauto\t-\t끝냄' A "또 끝냄" → $'P\t4\t또 끝냄'`
- 예: `$'launch\t1\ts1\tA\tP\t4\t일\t-\tauto\nend\t2\ts1\tA\tP\t4\tauto\t-\t끝냄\nresume\t3\ts1\tA\tP\t4\tresumed\t-\t말' A "끝냄" → $'P\t4\t끝냄'`
- 예: `$'launch\t1\ts1\tA\tP\t4\t일\t-\tauto\nclose\t2\ts1\tA\tP\t4\t-\t-\t-' A "끝냄" → ""`
- 예: `"" A "끝냄" → ""`

### scv_lead_forward_done
- 역할: 에이전트가 넘겨받은 일 가운데 아직 끝 줄이 없는 것을 고른다 — 갈래를 주면 그 갈래의 열린 전달이 있을 때만 그 갈래를, 주지 않으면 가장 먼저 넘겨받은 열린 전달의 갈래를 낸다. 없으면 아무것도 내지 않는다(끝 줄을 두 번 적지 않게 한다)
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'forward\t1\ts1\tA\tP\t1-3\tdelete\t-\t지워' A delete → "delete"`
- 예: `$'forward\t1\ts1\tA\tP\t1-3\tdelete\t-\t지워\nfinish\t2\ts1\tA\tP\t1-3\tdelete\t-\t-' A delete → ""`
- 예: `$'forward\t1\ts1\tA\tP\t1-3\tadd\t-\tx\nforward\t2\ts1\tA\tP\t1-3\tchange\t-\ty' A "" → "add"`
- 예: `$'forward\t1\ts1\tA\tP\t1-3\tadd\t-\tx' A delete → ""`
- 예: `$'forward\t1\ts1\tA\tP\t1-3\tadd\t-\tx' B add → ""`
- 예: `"" A add → ""`

### scv_lead_handed_turn
- 역할: 이 턴이 맡기고 끝나는 턴인지 본다 — 맡긴 표시가 있고, 본 세션이 파일을 쓰거나 명령을 돌렸다면 바뀐 파일이 0개일 때만 1, 아니면 0(그때는 턴 끝 검사가 그대로 돈다)
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'call\nhanded' 2 → "1"`
- 예: `$'shell\nhanded' 0 → "1"`
- 예: `$'shell\nhanded' 1 → "0"`
- 예: `$'wrote\nhanded' 1 → "0"`
- 예: `"call" 0 → "0"`
- 예: `"" "" → "0"`

### scv_lead_irreversible_kind
- 역할: 셸 명령이 되돌릴 수 없는 일인지 본다 — 릴리스(release) · PR(pr) · 푸시(push) · 지우기(delete) 중 가장 무거운 것 하나, 아니면 빈 글. 따옴표 안의 글과 임시 폴더만 지우는 명령은 세지 않는다. 둘째 값으로 rest 를 주면 rm 은 세지 않는다(rm 이 지울 곳은 scv_lead_rm_targets 로 따로 본다)
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `'rm -rf src/old && git clean -fd' rest → "delete"`
- 예: `'rm -rf src/old' rest → ""`
- 예: `$'cat > /tmp/a.md\n- 글머리표 줄' rest → ""`
- 예: `'gh pr create --title "x" --body "y"' → "pr"`
- 예: `'cd /x && git -C /x push origin main' → "push"`
- 예: `'git push origin main && gh release create v2' → "release"`
- 예: `'rm -rf src/old' → "delete"`
- 예: `'rm -rf /tmp/scv-x/a "/private/tmp/b"' → ""`
- 예: `'git stash push -m wip' → ""`
- 예: `'echo "git push 는 나중에"' → ""`
- 예: `'git branch -D old-work' → "delete"`
- 예: `'timeout 9 bash core/scripts/pr-helper.sh demo' → "pr"`
- 예: `'sed -n 1,9p core/scripts/pr-helper.sh' → ""`

### scv_lead_left_end
- 역할: 에이전트 기록 파일의 끝부분(JSON 줄들)을 보고, 그 에이전트가 정말 끝나 있으면 "끝난 시각(초)"과 다음 줄부터 마지막 말을 낸다. 끝났다고 보는 때: 마지막 말이 스스로 마친 글(end_turn)이고, 그 뒤에 새 말 · 되돌림 · 새 부름이 없고, 마지막으로 일을 받은 시각보다 뒤이고, 끝난 지 60초가 넘었다(끝 훅이 아직 대조하는 중일 수 있다). 하나라도 아니거나 모르면 아무것도 내지 않는다. 받는 값은 끝부분 · 지금 시각 · 마지막으로 일을 받은 시각
- 위치: scripts/lib/lead.sh · @deterministic · sh
- 예: `'{"type":"assistant","timestamp":"1970-01-01T00:00:20.5Z","message":{"stop_reason":"end_turn","content":[{"type":"text","text":"끝냄"}]}}' 100 10 → $'20\n끝냄'`
- 예: `'{"type":"assistant","timestamp":"1970-01-01T00:00:20.5Z","message":{"stop_reason":"end_turn","content":[{"type":"text","text":"끝냄"}]}}' 70 10 → ""`
- 예: `'{"type":"assistant","timestamp":"1970-01-01T00:00:20.5Z","message":{"stop_reason":"end_turn","content":[{"type":"text","text":"끝냄"}]}}' 100 30 → ""`
- 예: `'{"type":"assistant","timestamp":"1970-01-01T00:00:20Z","message":{"stop_reason":"tool_use","content":[{"type":"text","text":"고친다"}]}}' 100 10 → ""`
- 예: `"" 100 10 → ""`

### scv_lead_made_seen
- 역할: 지휘 장부에 그 에이전트가 그 계획을 만들었다는 줄(made)이 이미 있는지 본다 — 있으면 "yes", 없으면 아무것도 내지 않는다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'launch\t1\ts1\tA\tP\t1-3\t-\t-\t-\nmade\t2\ts1\tA\tp-new\t-\t-\t-\t-' A p-new → "yes"`
- 예: `$'made\t2\ts1\tA\tp-new\t-\t-\t-\t-' B p-new → ""`
- 예: `$'made\t2\ts1\tA\tp-new\t-\t-\t-\t-' A p-other → ""`
- 예: `"" A p-new → ""`

### scv_lead_report_check
- 역할: 에이전트의 끝 보고에 딸린 증거 파일들을 판정한다 — 모두 있고, 사람이 볼 수 있는 종류이고, 묶음을 띄운 뒤에 만든 것이면 ok, 아니면 "back:이유"(사람에게 묻기 전에 에이전트에게 돌려보낸다)
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `100 $'evidence/a.png\t1\tpng\t150' → "ok"`
- 예: `100 $'evidence/none.png\t0\tpng\t0' → "back:증거 파일이 없음 — evidence/none.png"`
- 예: `100 $'src/a.js\t1\tjs\t150' → "back:증거가 아닌 종류(js) — src/a.js. 사람이 볼 수 있는 그림 · 영상 · 페이지여야 함"`
- 예: `100 $'evidence/old.png\t1\tpng\t50' → "back:묶음 전의 파일 — evidence/old.png. 이 묶음에서 만든 증거여야 함"`
- 예: `100 "" → "back:증거 파일이 없음 — 끝 보고에 증거가 하나도 없음"`

### scv_lead_route
- 역할: 일하는 중에 온 추가 · 변경 · 삭제를 어디로 보낼지 정한다 — 그 단계를 맡은 에이전트가 있으면 그 에이전트에게(추가는 after: 하던 뒤 이어서, 변경 · 삭제는 first: 내려놓고 먼저). 맡은 에이전트가 없고 아직 시작 전 단계면 plan(계획 글만 고침). 같은 계획의 에이전트만 있으면 그 에이전트에게, 아무도 없으면 launch(새 에이전트를 뒤에서 띄움)
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `add own todo → "after"`
- 예: `delete own done → "first"`
- 예: `change plan todo → "plan"`
- 예: `change plan done → "first"`
- 예: `add "" "" → "launch"`
- 예: `delete "" todo → "plan"`
- 예: `rename own todo → ""`

### scv_lead_said_kind
- 역할: 에이전트의 마지막 말이 다 마친 말이 아니면 어떤 말인지 낸다 — 아직 도는 것이나 때를 기다리면 "said:wait", 사람의 답 · 고름 · 허락을 기다리면 "said:ask", 남았거나 못 했거나 멈췄으면 "said:left". 마친 말이거나 글이 없으면 아무것도 내지 않는다. 보는 곳은 첫 줄의 앞 세 문장, "다음" · "정해야 할 것" 줄, 마지막 줄뿐이다(그 사이의 덧붙임은 끝남을 막지 않는다). 확인 · 시험 · 배포 · 커밋을 하지 않았다는 말은 남은 일로 세지 않는다. 창의 leadSaid 와 같은 낱말을 쓴다
- 위치: scripts/lib/lead.sh · @deterministic · sh
- 예: `"그림 셋을 넣고 화면으로 확인했습니다. 배포는 아직 하지 않았습니다." → ""`
- 예: `"앞의 둘을 넣었습니다. 나머지는 아직입니다." → "said:left"`
- 예: `"절반만 했습니다." → "said:left"`
- 예: `"녹화가 뒤에서 돌고 있습니다." → "said:wait"`
- 예: `$'안 셋을 그렸습니다.\n다음 행동: 어느 안으로 할지 정해 주세요.' → "said:ask"`
- 예: `"" → ""`

### scv_lead_scope_over
- 역할: 끝난 에이전트의 맡은 단계가 계획에는 "시작"이나 없음으로 남아 있을 때, 그 일에 "끝" 기록이 있었는지 본다(그 뒤에 남이 다시 연 단계다) — 단계마다 계획에서 끝이거나, 그 에이전트가 마지막에 스스로 끝으로 적었거나, 그 에이전트가 끝난 뒤 다른 에이전트가 마지막에 끝으로 적었어야 한다. 시작 · 확인 기다림 기록은 끝이 아니다. 모두 그러면 까닭 한 줄, 하나라도 아니면 아무것도 내지 않는다. 계획이 이미 다 끝이어도 내지 않는다(닫을 것이 없다). 받는 값은 맡은 단계 번호들(빈칸으로 이음) · 계획의 단계 상태 줄 · 그 에이전트의 기록 줄 · 뒤에 온 에이전트들의 기록 줄("에이전트<탭>시각<탭>단계<탭>상태")
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `"4" $'4\t시작' $'20\t4\tdoing' $'B\t30\t4\tdone' → "4단계의 끝은 B 가 적음"`
- 예: `"4" $'4\t시작' $'20\t4\tdone' "" → "4단계의 끝을 스스로 적음"`
- 예: `"4" $'4\t시작' $'20\t4\tdoing' $'B\t30\t4\tdoing' → ""`
- 예: `"4" $'4\t시작' $'20\t4\treview' "" → ""`
- 예: `"4" $'4\t확인 기다림' $'20\t4\tdone' "" → ""`
- 예: `"4" $'4\t시작' "" $'B\t30\t4\tdone\nB\t40\t4\tdoing' → ""`
- 예: `"4 5" $'4\t시작\n5\t없음' $'20\t4\tdone' "" → ""`
- 예: `"4" $'4\t막힘' $'20\t4\tdone' $'B\t30\t4\tdone' → ""`
- 예: `"4" $'4\t시작' "" $'B\t30\t4\tdone\nC\t40\t4\tblocked' → ""`
- 예: `"4" $'4\t끝' "" "" → ""`

### scv_lead_screen_tool
- 역할: 도구 이름이 호스트의 화면 조작 도구인지 본다 — 무늬는 쉼표로 나눈 이름들이고, 끝의 * 는 "그 앞 글로 시작"을 뜻한다. 맞으면 "yes", 아니면 빈 글
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `"mcp__screen__click" "mcp__screen__*" → "yes"`
- 예: `"ScreenTool" "mcp__screen__*,ScreenTool" → "yes"`
- 예: `"Bash" "mcp__screen__*,ScreenTool" → ""`
- 예: `"ScreenToolX" "ScreenTool" → ""`
- 예: `"x" "" → ""`

### scv_lead_should_delegate
- 역할: 계획의 단계를 에이전트에게 맡길지 정한다 — 스위치가 켜져 있고 호스트에 뒤에서 도는 에이전트 도구가 있고 남은 단계가 2개 이상일 때만 맡긴다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `on Agent 3 → "delegate"`
- 예: `off Agent 3 → "direct"`
- 예: `on "" 3 → "direct"`
- 예: `on Agent 1 → "direct"`

### scv_lead_step_state
- 역할: 계획의 그 단계가 끝났는지 본다 — 그 계획의 닫힌 단계 번호가 그 단계 이상이거나 단계 줄에 끝 표시가 있으면 done, 단계 줄이 있고 끝나지 않았으면 todo, 단계를 모르면 아무것도 내지 않는다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'1\tdone\tA\n2\t\tB' "" P 1 → "done"`
- 예: `$'1\t\tA\n2\t\tB' $'closed\tP\t3' P 2 → "done"`
- 예: `$'1\t\tA\n2\tdoing\tB' "" P 2 → "todo"`
- 예: `$'1\t\tA' "" P 9 → ""`
- 예: `"" "" P "" → ""`

### scv_lead_stop_at
- 역할: 맡기지 않고 도구를 쓰는 본 세션을 지금 멈춰 세울지 정하고 그때 줄 글을 만든다 — 이 턴의 표시 줄들(call · shell · wrote · handed · stopped)에서 일한 횟수가 기준에 닿았고, 아직 맡기지도 멈춘 적도 없을 때만. 기준이 0이거나 숫자가 아니면 멈추지 않는다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'call\nshell' 3 → ""`
- 예: `$'call\nwrote\nshell' 3 → "[SCV 지휘] 이 세션이 맡기지 않고 도구를 3번째 쓰려 한다 — 사람은 이 세션이 풀려나기를 기다린다. 지금 에이전트를 뒤에서 띄워 받은 말과 여기까지 알아낸 것을 넘기고, 한 줄로 답하고 턴을 끝내라. 이번 한 번으로 끝나거나 사람의 답이 있어야 하는 일 · 사람이 직접 하라고 한 일이면 같은 것을 다시 부르면 지나간다(한 턴에 한 번만 멈춘다)."`
- 예: `$'handed\ncall\ncall\ncall' 3 → ""`
- 예: `$'call\ncall\ncall\nstopped\ncall' 3 → ""`
- 예: `$'call\ncall\ncall' 0 → ""`

### scv_lead_temp_plan
- 역할: 계획 이름 없이 띄운 에이전트를 넣을 임시 계획의 이름(temp-<날짜>-<번호>)을 정한다 — 장부에서 그날의 가장 큰 번호를 보고, 그 번호에 든 에이전트가 한도보다 적으면 그 번호, 한도에 닿았으면 다음 번호, 그날의 것이 없으면 1번. 날짜(2026-12-16 모양)가 그 모양이 아니면 아무것도 내지 않는다
- 위치: scripts/lib/lead.sh · @deterministic · sh
- 예: `"" 2026-12-16 10 → "temp-20261216-1"`
- 예: `$'launch\t1\ts1\tA\ttemp-20261216-1\t-\t일\t-\tauto' 2026-12-16 10 → "temp-20261216-1"`
- 예: `$'launch\t1\ts1\tA\ttemp-20261216-1\t-\t일\t-\tauto' 2026-12-16 1 → "temp-20261216-2"`
- 예: `$'launch\t1\ts1\tA\ttemp-20261216-3\t-\t일\t-\tauto' 2026-12-17 1 → "temp-20261217-1"`
- 예: `"" "" 10 → ""`

### scv_lead_told_result
- 역할: 끝남 줄의 까닭이 결과를 말한 글인지 본다 — 글이 있고, 멈췄다 · 막혔다 · 못 끝냈다로 시작하거나 끝나지 않으면 "yes", 아니면 아무것도 내지 않는다. 글 가운데의 그 말은 세지 않는다(고친 것을 말한 글이다)
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `"실패하던 시험 둘을 고쳤습니다." → "yes"`
- 예: `"화면 조작이 필요해 멈춤" → ""`
- 예: `"멈춤. 도구가 끊겼습니다." → ""`
- 예: `"auto" → ""`
- 예: `"" → ""`
