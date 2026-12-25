# 고르기/lead — 여럿 중 일부를 골라내거나 순서를 매긴다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 9개.

### scv_lead_bundles
- 역할: 남은 단계 번호들을 에이전트 한 명에게 줄 묶음으로 나눈다 — 한 줄에 한 묶음, 크기가 숫자가 아니면 3
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `"4 5 6 7 8 9 10" 3 → $'4-6\n7-9\n10'`
- 예: `"4 5 7 8" 3 → $'4,5,7\n8'`
- 예: `"1 2 3 4" many → $'1-3\n4'`
- 예: `"" 3 → ""`

### scv_lead_ledger_rows
- 역할: 지휘 장부에서 주어진 세션들의 줄만 고른다 — 에이전트 이름을 주면 그 에이전트의 줄만
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'launch\t1\ts1\tA\tP\t1-3\t-\t-\t-\nlaunch\t2\ts2\tB\tQ\t1-3\t-\t-\t-' "s1" "" → $'launch\t1\ts1\tA\tP\t1-3\t-\t-\t-'`
- 예: `$'launch\t1\ts1\tA\tP\t1-3\t-\t-\t-\nlaunch\t2\ts1\tB\tQ\t1-3\t-\t-\t-' "s1 s0" "B" → $'launch\t2\ts1\tB\tQ\t1-3\t-\t-\t-'`
- 예: `"" "s1" "" → ""`

### scv_lead_minus
- 역할: 빈칸으로 이은 번호들에서, 둘째 목록에 든 번호를 뺀 나머지를 차례대로 낸다 — 에이전트에게 맡길 단계에서 전용 세션 단계를 뺄 때 쓴다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `"1 2 3 4 6" "4 6" → "1 2 3"`
- 예: `"1 2" "" → "1 2"`
- 예: `"" "1" → ""`

### scv_lead_others_files
- 역할: 도는 다른 에이전트들이 고친 파일을 한 줄에 하나씩 고른다 — 고친 파일 목록("이름<탭>파일" 줄들)에서 장부 상태에 도는 에이전트(worker)로 나오고 나 자신이 아닌 것
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'worker\tA\tP\t1\t일\t1\trunning\nworker\tB\tQ\t1\t일\t1\trunning' $'A\t/t/a\nB\t/t/b\nC\t/t/c' A → "/t/b"`
- 예: `"" $'B\t/t/b' A → ""`

### scv_lead_real_rows
- 역할: 지휘 장부의 줄에서 임시 계획뿐인 에이전트의 자취를 거른다 — 임시 계획(temp-<날짜>-<번호>)의 줄과, 마지막 띄움이 임시 계획인 에이전트가 만든 새 계획의 줄을 뺀다. 이어받은 줄만 남으면 아무것도 내지 않는다(임시 계획은 창에 보이기 위한 것이라 매 턴 글 · 범위 · 막기를 바꾸지 않는다)
- 위치: scripts/lib/lead.sh · @deterministic · sh
- 예: `$'launch\t1\ts1\tA\tP\t1-3\t-\t-\t-' → $'launch\t1\ts1\tA\tP\t1-3\t-\t-\t-'`
- 예: `$'launch\t1\ts1\tA\tP\t1-3\t-\t-\t-\nlaunch\t2\ts1\tB\ttemp-20261216-1\t-\t일\t-\tauto\nmade\t3\ts1\tB\tp-new\t-\t-\t-\t-' → $'launch\t1\ts1\tA\tP\t1-3\t-\t-\t-'`
- 예: `$'launch\t1\ts1\tB\ttemp-20261216-1\t-\t일\t-\tauto\nlaunch\t2\ts1\tB\tP\t2\t-\t-\t-' → $'launch\t2\ts1\tB\tP\t2\t-\t-\t-'`
- 예: `$'launch\t1\ts1\tB\ttemp-20261216-1\t-\t일\t-\tauto\nadopt\t2\ts2\t-\t-\t-\t-\t-\ts1' → ""`
- 예: `"" → ""`

### scv_lead_related
- 역할: 그 계획의 그 단계에 연관된 에이전트 하나를 고른다 — 묶음에 그 단계가 든 에이전트면 own, 없으면 같은 계획에서 가장 나중에 띄운 에이전트를 plan 으로 낸다. 그 계획의 에이전트가 없으면 아무것도 내지 않는다(다른 계획의 에이전트는 고르지 않는다)
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'worker\tA\tP\t1-3\t범위\t1\trunning\nworker\tB\tQ\t1-3\t범위\t2\trunning' P 2 → $'A\town'`
- 예: `$'worker\tA\tP\t1-3\t범위\t1\trunning' P 5 → $'A\tplan'`
- 예: `$'worker\tA\tP\t1-3\t범위\t1\trunning' Q 2 → ""`
- 예: `"" P 2 → ""`

### scv_lead_remaining
- 역할: 단계 줄("번호<탭>표시<탭>글")에서 아직 끝나지 않은 단계의 번호를 빈칸으로 이어 낸다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'1\tdone\tA\n2\t\tB\n3\tdoing\tC' → "2 3"`
- 예: `$'1\tdone\tA' → ""`
- 예: `"" → ""`

### scv_lead_rows_before_call
- 역할: 장부의 줄들에서 이 도구 부름이 허가를 쓴 줄(use)만 뺀다 — 한 부름을 두 번 검사해도 허가는 한 번만 쓴 것이 된다. 부름 번호가 없으면 그대로다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'permit\t1\ts1\tA\tP\t1\tpush\t-\t됨\nuse\t2\ts1\tA\t-\t-\tpush\tc1\t-' c1 → $'permit\t1\ts1\tA\tP\t1\tpush\t-\t됨'`
- 예: `$'use\t2\ts1\tA\t-\t-\tpush\tc1\t-' c2 → $'use\t2\ts1\tA\t-\t-\tpush\tc1\t-'`
- 예: `$'use\t2\ts1\tA\t-\t-\tpush\t-\t-' "" → $'use\t2\ts1\tA\t-\t-\tpush\t-\t-'`

### scv_lead_step_dedicated
- 역할: 단계 줄("번호<탭>표시<탭>글")에서 전용 세션 표시("[전용 세션]" · "[dedicated]")가 든, 아직 끝나지 않은 단계의 번호를 빈칸으로 이어 낸다 — 뒤에서 도는 에이전트에게 맡기지 않을 단계
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'1\tdone\tA [전용 세션]\n2\t\tB [전용 세션]\n3\t\tC\n4\tdoing\t[dedicated] D' → "2 4"`
- 예: `$'1\t\tA' → ""`
- 예: `"" → ""`
