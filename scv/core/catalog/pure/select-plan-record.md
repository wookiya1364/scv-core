# 고르기/plan-record — 여럿 중 일부를 골라내거나 순서를 매긴다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 4개.

### scv_pr_attach_scores
- 역할: 임시 계획의 일이 코드를 고쳤을 때 붙일 만한 계획을 "점수 탭 이름" 줄로 낸다 — 후보 줄("이름 탭 계획 글")마다 고친 파일의 이름이 글에 나오면 3점, 말의 낱말(두 글자 이상)이 나오면 1점(같은 이름 · 낱말은 한 번만). 셋 이상의 계획에 나오는 이름 · 낱말과 어느 프로젝트에나 있는 파일 이름(CHANGELOG · README · VERSION · package.json · index 등)은 세지 않는다. 파일이 하나도 안 맞으면 낱말이 아무리 많이 맞아도 내지 않고, 4점 이상만 낸다. 후보 줄의 셋째 칸(탭 뒤)은 변경 이력에만 나온 파일 이름들이다 — 이력에는 지나간 남의 일의 파일도 쌓이므로, 말의 낱말이 둘 이상 계획 글에 나올 때(주제가 같을 때)만 센다
- 위치: scripts/lib/plan-record.sh · @pure · sh
- 예: `$'p-a\t로그인 화면 login.js 를 고친다\np-b\t결제 pay.js' "src/login.js" "로그인 버튼" → $'4\tp-a'`
- 예: `$'p-a\t로그인 화면 login.js\np-b\t로그인 login.js' "src/login.js" "로그인 화면" → $'5\tp-a\n4\tp-b'`
- 예: `$'p-a\t릴리스 준비 도구 원인' "src/x.js" "릴리스 준비 도구 원인" → ""`
- 예: `$'p-a\t릴리스 CHANGELOG.md' "CHANGELOG.md" "릴리스" → ""`
- 예: `$'p-a\t릴리스 a.js\np-b\t릴리스\np-c\t릴리스' "a.js" "릴리스" → ""`
- 예: `$'p-a\t서버에 올리기\tlook.js view.js' $'src/look.js\nsrc/view.js' "주문 목록 새로" → ""`
- 예: `$'p-a\t주문 목록 그리기\tlook.js' "src/look.js" "주문 목록 고치기" → $'5\tp-a'`
- 예: `"" "a.js" "x" → ""`

### scv_pr_commits
- 역할: 커밋 기록(깃 log 의 --raw 줄들)에서 일이 시작된 뒤 만들어진 커밋의 파일을 "이름 탭 내용 번호 탭 커밋 탭 커밋 시각" 줄로 낸다 — 새 커밋이 먼저 온다. 지운 파일의 내용 번호는 gone. 합침 커밋은 부모 어느 쪽과도 다른 파일만 줄이 있으므로 합쳐 들어온 것은 여기 안 나온다. 셋째 값(저장소 안에서 프로젝트의 자리)을 주면 그 아래 파일만 그 자리 기준 이름으로 낸다. 기준 시각보다 오래된 커밋(받아 온 옛 커밋)은 뺀다
- 위치: scripts/lib/plan-record.sh · @deterministic · sh
- 예: `$'@c1 200\n\n:100644 100644 aa bb M\ta.js\n@c0 50\n\n:100644 100644 aa cc M\tb.js' 100 → $'a.js\tbb\tc1\t200'`
- 예: `$'@c1 200\n\n:100644 000000 aa 00 D\ta.js' 100 → $'a.js\tgone\tc1\t200'`
- 예: `$'@c2 200\n\n::100644 100644 100644 aa bb cc MM\ta.js' 100 → $'a.js\tcc\tc2\t200'`
- 예: `$'@c1 200\n\n:100644 100644 aa bb M\tsub/a.js\n:100644 100644 aa cc M\tb.js' 100 "sub/" → $'a.js\tbb\tc1\t200'`
- 예: `"" 100 → ""`

### scv_pr_inside
- 역할: 이름들 가운데 이 프로젝트 안의 것만 남긴다 — 전체 경로로 남은 것(프로젝트 밖 · 임시 폴더)과 윗폴더로 나가는 것(../)은 이 저장소로는 바뀌었는지 말할 수 없으므로 뺀다
- 위치: scripts/lib/plan-record.sh · @pure · sh
- 예: `$'src/a.js\n/tmp/s/run.sh\n../other/b.js\nc.js' → $'src/a.js\nc.js'`
- 예: `"/tmp/x" → ""`
- 예: `"" → ""`

### scv_pr_own_commits
- 역할: 에이전트가 스스로 한 커밋을 가려 커밋 번호 줄로 낸다 — 도구 줄 K(커밋 명령 · 번호 · 시각)와 R(그 결과 · 번호 · 시각 · 결과 글에 찍힌 커밋 번호들)을 짝지어, 결과에 커밋 번호가 찍혔으면 그것, 안 찍혔으면(조용한 커밋) 명령이 돌던 사이(120초 이하)에 생긴 커밋. 커밋 목록은 "커밋 탭 시각"
- 위치: scripts/lib/plan-record.sh · @deterministic · sh
- 예: `$'K\tt1\t100\nR\tt1\t103\tabc1234' $'abc1234ff\t102\ndef5678aa\t102' → "abc1234ff"`
- 예: `$'K\tt1\t100\nR\tt1\t103\t' $'abc1234ff\t102\ndef5678aa\t300' → "abc1234ff"`
- 예: `$'K\tt1\t100\nR\tt1\t900\t' $'abc1234ff\t102' → ""`
- 예: `$'R\tt1\t103\tabc1234' $'abc1234ff\t102' → ""`
