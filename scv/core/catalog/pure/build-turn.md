# 조립/turn — 조각을 받아 정해진 모양의 글을 만든다 — 줄 · 표 · 메시지

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 8개.

### scv_dash_project_files
- 역할: 홈 아래 호스트 설정 파일 경로에서 같은 이름의 프로젝트 설정 파일 둘(공유용 · 개인용)의 상대 경로를 만든다 — 홈 아래가 아니면 빈 글
- 위치: scripts/lib/dash-dropped.sh · @pure · sh
- 예: `"~/.host/settings.json" → $'.host/settings.json\n.host/settings.local.json'`
- 예: `"~/.host/conf" → ".host/conf"`
- 예: `"/etc/host/settings.json" → ""`

### scv_light_turn_line
- 역할: 가벼운 턴에 싣는 안내 한 줄을 만든다(언어에 따라)
- 위치: scripts/lib/light-turn.sh · @pure · sh
- 예: `korean → "[SCV 가벼운 턴] 질문 · 진행 확인으로 보인다 — 도움말 호출 · 요청 등록 · 대화 기록 없이 글로 바로 답하고 턴을 끝내라(선택 창으로 되묻지 않는다). 파일을 바꿔야 하는 일이면 그때 도움말 액션과 등록부터 하라."`
- 예: `english → "[SCV light turn] This reads as a question or a progress check — answer in text right away and end the turn, with no help call, no registration and no conversation record (do not answer with the choice tool). If it turns out to need a file change, call the help action and register first."`

### scv_rec_frontmatter
- 역할: 새 기록 파일의 머리말(slug · started_at · status: active · promoted_to: null)을 만든다
- 위치: scripts/lib/turn-record.sh · @pure · sh
- 예: `add-refund-button 2026-11-30T17:00:00+09:00 → $'---\nslug: add-refund-button\nstarted_at: 2026-11-30T17:00:00+09:00\nstatus: active\npromoted_to: null\n---'`

### scv_rec_label
- 역할: 기록 글에 쓰는 고정 글(다시 쓴 요청 이름 · 자동 알림 · 멈춤 · 잘림 표시)을 언어에 맞춰 낸다
- 위치: scripts/lib/turn-record.sh · @pure · sh
- 예: `korean rewrite → "다시 쓴 요청"`
- 예: `korean auto → "(자동 알림 — 사용자 입력 아님)"`
- 예: `korean stopped → "(멈춤)"`
- 예: `english rewrite → "Rewritten request"`
- 예: `"" cut → "(the answer is cut here — longer than the record limit)"`

### scv_rec_miss_line
- 역할: 턴을 기록하지 못했을 때 남길 한 줄을 만든다 — 다음 턴에 실을 알림(next) 또는 저널에 남길 줄(journal), 이유와 언어에 따라
- 위치: scripts/lib/turn-record.sh · @pure · sh
- 예: `write korean → "[SCV 기록] 지난 턴을 기록하지 못함(기록 파일에 쓰지 못함) — 대화 기록에 그 턴이 없다. 사용자에게 한 줄로 알려라."`
- 예: `filter korean → "[SCV 기록] 지난 턴을 기록하지 못함(비밀 값 가리기 실패) — 대화 기록에 그 턴이 없다. 사용자에게 한 줄로 알려라."`
- 예: `write english → "[SCV record] The last turn could not be recorded (could not write the record file) — it is missing from the conversation record. Tell the user in one line."`
- 예: `filter korean journal → "[SCV 기록] 이 턴의 대화 기록을 쓰지 못함 — 비밀 값 가리기 실패"`

### scv_rec_turn_block
- 역할: 턴 블록 글을 만든다 — 제목, **User** 줄, 선택 답 줄들, 다시 쓴 요청 줄(사람의 턴만), 호스트 이름 줄에 답(없으면 멈춤 표시)
- 위치: scripts/lib/turn-record.sh · @pure · sh
- 예: `4 2026-11-30T17:00:00+09:00 person "버튼 추가" "버튼을 추가한다" "" "추가함" "Host" korean → $'## Turn 4 — 2026-11-30T17:00:00+09:00\n\n**User**: 버튼 추가\n\n**다시 쓴 요청**: 버튼을 추가한다\n\n**Host**: 추가함'`
- 예: `5 t light "지금 뭐 해" "" "" "시험 중" "Host" korean → $'## Turn 5 — t\n\n**User**: 지금 뭐 해\n\n**Host**: 시험 중'`
- 예: `6 t auto "" "" "" "알림 받음" "Host" korean → $'## Turn 6 — t\n\n**User**: (자동 알림 — 사용자 입력 아님)\n\n**Host**: 알림 받음'`
- 예: `7 t light "멈춰" "" "" "" "Host" korean → $'## Turn 7 — t\n\n**User**: 멈춰\n\n**Host**: (멈춤)'`
- 예: `8 t person "골라" "고른다" $'어느 것?\x1f첫째\n언제?\x1f지금' "함" "Host" english → $'## Turn 8 — t\n\n**User**: 골라\n→ (어느 것?) 첫째\n→ (언제?) 지금\n\n**Rewritten request**: 고른다\n\n**Host**: 함'`
- 예: `9 t light "a" "" "" $'x\n## Turn 99 — y' "Host" "" → $'## Turn 9 — t\n\n**User**: a\n\n**Host**: x\n\\## Turn 99 — y'`

### scv_rules_plan_lines
- 역할: 세션에 한 번 싣는 계획 안내 세 줄을 만든다 — 고치기 전에 계획 쓰기로 넘기기, 계획 밖 요청을 계획에 남기기, 지난 작업을 계획에서 찾기
- 위치: scripts/lib/rules-plan.sh · @pure · sh
- 예: `korean ends "action:promote" → $'[SCV 계획] 목표 · 범위 · 확인 방법이 분명한 일은 코드를 고치기 전에 계획부터 쓴다 — action:promote 에 넘긴다(되묻지 않는다).\n[SCV 계획] 진행 중인 계획 밖의 요청은 계획에 남긴다 — 작은 변경은 한 줄, 같은 목표면 그 계획에 덧붙이고, 다른 목표면 새 계획. 흔적 없이 고치지 않는다.\n[SCV 계획] 지난 작업은 보관된 계획(scv/archive)과 진행 중인 계획(scv/promote)에서 직접 찾는다.'`
- 예: `korean all "action:promote" → $'[SCV 계획] 목표 · 범위 · 확인 방법이 분명한 일은 코드를 고치기 전에 action:promote 에 넘길지 먼저 묻는다.\n[SCV 계획] 진행 중인 계획 밖의 요청은 계획에 남긴다 — 작은 변경은 한 줄, 같은 목표면 그 계획에 덧붙이고, 다른 목표면 새 계획. 흔적 없이 고치지 않는다.\n[SCV 계획] 지난 작업은 보관된 계획(scv/archive)과 진행 중인 계획(scv/promote)에서 직접 찾는다.'`
- 예: `english ends "" → $'[SCV plan] When goal, scope and a way to check are clear, hand the work to the plan-writing action before editing code (do not ask back).\n[SCV plan] A request outside the plan in progress is recorded in a plan — one line for a small change, appended to that plan for the same goal, a new plan for another goal. Never done without a trace.\n[SCV plan] Look up past work directly in the archived plans (scv/archive) and the plans in progress (scv/promote).'`

### scv_tc_snap_merge
- 역할: 가른 줄과 새로 읽은 지문을 합쳐 사진("경로<TAB>지문") 또는 지문책("경로<TAB>모습<TAB>지문")의 줄들을 만든다 — 아직 읽지 않은 파일은 싣지 않는다
- 위치: scripts/lib/turn-check.sh · @deterministic · sh
- 예: `photo <<< $'b\tbb\nc\tcc\n\036\n#\t1\t1\n=\ta\tA\taa\n+\tb\tB\t1\n-\tc\t\t1' → $'a\taa\nb\tbb\nc\tcc'`
- 예: `book <<< $'b\tbb\nc\tcc\n\036\n#\t1\t1\n=\ta\tA\taa\n+\tb\tB\t1\n-\tc\t\t1' → $'a\tA\taa\nb\tB\tbb'`
