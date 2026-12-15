# 고르기/lead — 여럿 중 일부를 골라내거나 순서를 매긴다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 3개.

### scv_lead_bundles
- 역할: 남은 단계 번호들을 일꾼 한 명에게 줄 묶음으로 나눈다 — 한 줄에 한 묶음, 크기가 숫자가 아니면 3
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `"4 5 6 7 8 9 10" 3 → $'4-6\n7-9\n10'`
- 예: `"4 5 7 8" 3 → $'4,5,7\n8'`
- 예: `"1 2 3 4" many → $'1-3\n4'`
- 예: `"" 3 → ""`

### scv_lead_ledger_rows
- 역할: 지휘 장부에서 주어진 세션들의 줄만 고른다 — 일꾼 이름을 주면 그 일꾼의 줄만
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'launch\t1\ts1\tA\tP\t1-3\t-\t-\t-\nlaunch\t2\ts2\tB\tQ\t1-3\t-\t-\t-' "s1" "" → $'launch\t1\ts1\tA\tP\t1-3\t-\t-\t-'`
- 예: `$'launch\t1\ts1\tA\tP\t1-3\t-\t-\t-\nlaunch\t2\ts1\tB\tQ\t1-3\t-\t-\t-' "s1 s0" "B" → $'launch\t2\ts1\tB\tQ\t1-3\t-\t-\t-'`
- 예: `"" "s1" "" → ""`

### scv_lead_remaining
- 역할: 단계 줄("번호<탭>표시<탭>글")에서 아직 끝나지 않은 단계의 번호를 빈칸으로 이어 낸다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'1\tdone\tA\n2\t\tB\n3\tdoing\tC' → "2 3"`
- 예: `$'1\tdone\tA' → ""`
- 예: `"" → ""`
