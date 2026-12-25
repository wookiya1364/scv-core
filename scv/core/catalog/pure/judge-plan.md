# 판정/plan — 입력을 보고 예/아니오나 판정 이름 하나를 낸다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_tc_plan_handled
- 역할: 계획 하나가 이번 턴에 다뤄졌는지 가린다. 받는 값은 "글 길이 탭 일의 길이 탭 상태" 둘(턴 시작 때 · 지금 — turn-check.sh 의 plan_sizes 가 센 것)과 턴 시작보다 새것인가(1|0). 일의 길이는 스크립트가 스스로 적은 줄을 뺀 것이고, 저절로 만든 계획이면 앞에 a 가 붙는다. 턴 시작 때 없던 계획이거나, 일의 길이가 달라졌거나, 상태가 바뀌었거나(완료로 닫힌 것 · 다른 계획으로 옮긴 것 · 자동 계획이 draft 로 다시 열린 것은 스크립트가 한 일이라 뺀다), 글 길이가 같은 채 새것이면 다룬 것이다. 스크립트가 스스로 적은 줄만 늘었으면 다룬 것이 아니다 — 묻는 일과 상관없는 계획에 선택 답이 적혔다(2026-12-25)
- 위치: scripts/lib/turn-check.sh · @pure · sh
- 예: `$'100\t80\tplanned' $'100\t80\tplanned' 0 → "no"`
- 예: `$'100\t80\tplanned' $'130\t110\tplanned' 1 → "yes"`
- 예: `$'100\t80\tplanned' $'130\t80\tplanned' 1 → "no"`
- 예: `$'100\t80\ttesting' $'130\t80\tdone' 1 → "no"`
- 예: `$'100\t80\tplanned' $'99\t80\tpaused' 1 → "yes"`
- 예: `$'100\t80\tplanned' $'100\t80\tplanned' 1 → "yes"`
- 예: `"" $'50\t40\tplanned' 1 → "yes"`
- 예: `"" $'50\ta0\tdraft' 1 → "no"`
- 예: `$'100\ta0\tdone' $'130\ta0\tdraft' 1 → "no"`
- 예: `$'100\ta0\tdraft' $'130\ta0\tsuperseded' 1 → "no"`
- 예: `$'100\ta0\tdraft' $'130\ta0\tpaused' 1 → "yes"`
- 예: `"@none" $'100\t80\tplanned' 1 → "yes"`
- 예: `"100" $'130\t110\tplanned' 0 → "no"`
