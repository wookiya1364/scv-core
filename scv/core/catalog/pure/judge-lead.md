# 판정/lead — 입력을 보고 예/아니오나 판정 이름 하나를 낸다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 3개.

### scv_lead_irreversible_kind
- 역할: 셸 명령이 되돌릴 수 없는 일인지 본다 — 릴리스(release) · PR(pr) · 푸시(push) · 지우기(delete) 중 가장 무거운 것 하나, 아니면 빈 글. 따옴표 안의 글과 임시 폴더만 지우는 명령은 세지 않는다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `'gh pr create --title "x" --body "y"' → "pr"`
- 예: `'cd /x && git -C /x push origin main' → "push"`
- 예: `'git push origin main && gh release create v2' → "release"`
- 예: `'rm -rf src/old' → "delete"`
- 예: `'rm -rf /tmp/scv-x/a "/private/tmp/b"' → ""`
- 예: `'git stash push -m wip' → ""`
- 예: `'echo "git push 는 나중에"' → ""`
- 예: `'git branch -D old-work' → "delete"`

### scv_lead_report_check
- 역할: 일꾼의 끝 보고에 딸린 증거 파일들을 판정한다 — 모두 있고, 사람이 볼 수 있는 종류이고, 묶음을 띄운 뒤에 만든 것이면 ok, 아니면 "back:이유"(사람에게 묻기 전에 일꾼에게 돌려보낸다)
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `100 $'evidence/a.png\t1\tpng\t150' → "ok"`
- 예: `100 $'evidence/none.png\t0\tpng\t0' → "back:증거 파일이 없음 — evidence/none.png"`
- 예: `100 $'src/a.js\t1\tjs\t150' → "back:증거가 아닌 종류(js) — src/a.js. 사람이 볼 수 있는 그림 · 영상 · 페이지여야 함"`
- 예: `100 $'evidence/old.png\t1\tpng\t50' → "back:묶음 전의 파일 — evidence/old.png. 이 묶음에서 만든 증거여야 함"`
- 예: `100 "" → "back:증거 파일이 없음 — 끝 보고에 증거가 하나도 없음"`

### scv_lead_should_delegate
- 역할: 계획의 단계를 일꾼에게 맡길지 정한다 — 스위치가 켜져 있고 호스트에 뒤에서 도는 에이전트 도구가 있고 남은 단계가 2개 이상일 때만 맡긴다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `on Agent 3 → "delegate"`
- 예: `off Agent 3 → "direct"`
- 예: `on "" 3 → "direct"`
- 예: `on Agent 1 → "direct"`
