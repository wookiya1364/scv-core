# 조립/release — 조각을 받아 정해진 모양의 글을 만든다 — 줄 · 표 · 메시지

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 3개.

### scv_precheck_pass_line
- 역할: PR 전 검사의 통과를 알리는 한 줄을 만든다 — 셋째 인자가 reused 면 같은 내용으로 이미 통과해 다시 돌지 않았다고 적는다
- 위치: scripts/lib/pr-precheck.sh · @pure · sh
- 예: `korean 54 → "PR 전 검사 통과 — 54초"`
- 예: `korean 54 reused → "PR 전 검사 건너뜀 — 같은 내용으로 이미 통과함(그때 54초)"`
- 예: `english 54 → "PR precheck passed — 54s"`
- 예: `'' 54 reused → "PR precheck skipped — already passed on the same content (54s then)"`

### scv_precheck_start_line
- 역할: PR 전 검사의 시작을 알리는 한 줄을 만든다 — 지난 통과 기록에 걸린 초가 있으면 그 값을, 없으면 측정한 적 없다고 적는다
- 위치: scripts/lib/pr-precheck.sh · @pure · sh
- 예: `korean 'bash t.sh' $'k1\t54\tbash t.sh' → "PR 전 검사 시작 — 지난번 54초 걸림 · 명령: bash t.sh"`
- 예: `korean 'bash t.sh' '' → "PR 전 검사 시작 — 걸린 시간을 아직 측정한 적 없음 · 명령: bash t.sh"`
- 예: `english 'bash t.sh' $'k1\t54\tbash t.sh' → "PR precheck started — took 54s last time · command: bash t.sh"`
- 예: `'' 'bash t.sh' $'k1\tx\tbash t.sh' → "PR precheck started — no time measured yet · command: bash t.sh"`

### wrapper_notes_of
- 역할: 본체 릴리스 글(표준 입력)로 래퍼 릴리스 글을 만든다 — 제목, "Core <번호> 을 싣습니다." 한 문장, 본체 글이 있으면 빈 줄 뒤에 그 본문 그대로
- 위치: scripts/wrapper-release.sh · @pure · sh
- 예: `1.2.3 1.2.3-host.1 <<< "" → $'# 1.2.3-host.1\n\nCore 1.2.3 을 싣습니다.'`
- 예: `1.2.3 1.2.3 <<< $'## 바뀐 것\n- 하나' → $'# 1.2.3\n\nCore 1.2.3 을 싣습니다.\n\n## 바뀐 것\n- 하나'`
- 예: `'' 1.2.3 <<< "x" → [1]`
