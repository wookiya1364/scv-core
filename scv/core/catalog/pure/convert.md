# 변환 — 한 표기를 다른 표기로 바꾼다 — 경로 · 날짜 · 단위 · 인코딩

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 47개.

### below_raw_root
- 역할: 경로에서 원자료 폴더 뿌리까지를 떼어 낸다 — 뿌리 아래 마디만 연결 검사를 하려고
- 위치: scripts/readpath.sh · @pure · sh
- 예: `"scv/raw/sub/a.md" "scv/raw" → "sub/a.md"`
- 예: `"scv/raw" "scv/raw" → ""`
- 예: `"x/y" "scv/raw" → "x/y"`

### key_of
- 역할: 폴더 경로를 사진 파일 이름으로 바꾼다 — 슬래시 · 빈칸을 밑줄로
- 위치: scripts/turn-check.sh · @pure · sh
- 예: `"/Users/a/b c" → "_Users_a_b_c"`

### pb_scale_args
- 역할: 예시의 인자 글에서 여러 줄 값은 줄을, 여러 줄 값이 없으면 낱말이 여럿인 값은 낱말을 N번 되풀이한다(늘릴 값이 없으면 그대로 내고 1)
- 위치: scripts/lib/pure-bench.sh · @pure · sh
- 예: `$'$\'a\\nb\' "x y"' 2 → $'$\'a\\nb\\na\\nb\' "x y"'`
- 예: `'"x y" k' 2 → '"x y x y" k'`
- 예: `'"1.2.3" k' 2 → '"1.2.3" k' [1]`

### pb_times_secs
- 역할: 셸의 times 출력 글(분 · 초 꼴 네 값)을 모두 더한 초로 낸다
- 위치: scripts/lib/pure-bench.sh · @deterministic · sh
- 예: `$'0m0.010s 0m0.020s\n0m1.000s 0m0.500s' → "1.530"`
- 예: `$'1m2.000s 0m0.000s\n0m0.000s 0m0.000s' → "62.000"`

### pb_to_milli
- 역할: 소수 글을 천분의 일 단위 정수로 바꾼다(소수 셋째 자리까지, 숫자가 아니면 빈 글과 1)
- 위치: scripts/lib/pure-bench.sh · @pure · sh
- 예: `22.286 → "22286"`
- 예: `0.5 → "500"`
- 예: `3 → "3000"`
- 예: `- → "" [1]`

### scv_card_rows
- 역할: "이름=값" 줄들을 읽어 가장 큰 값에 맞춘 막대 길이를 붙인다 — 줄마다 "이름<탭>값<탭>길이". 값이 숫자가 아닌 줄과 빈 줄은 뺀다
- 위치: scripts/lib/evidence-card.sh · @pure · sh
- 예: `$'통과=124\n실패=2' 300 → $'통과\t124\t300\n실패\t2\t4'`
- 예: `$'전=6.2\n뒤=4.3' 200 → $'전\t6.2\t200\n뒤\t4.3\t138'`
- 예: `$'메모=없음' 300 → ""`
- 예: `"" 300 → ""`

### scv_cut_bytes
- 역할: 글을 바이트 수 한도에서 자르되 글자 중간에서는 자르지 않는다 — 걸친 글자는 통째로 뺀다. 깨진 글자가 든 줄은 맥의 sed 가 읽지 못한다
- 위치: scripts/lib/text.sh · @pure · sh
- 예: `"가나다" 7 → "가나"`
- 예: `"가나다" 6 → "가나"`
- 예: `"a가" 3 → "a"`
- 예: `"abc" 2 → "ab"`
- 예: `"가" 10 → "가"`
- 예: `"" 5 → ""`

### scv_evidence_build
- 역할: 사건 줄들을 근거 목록으로 바꾼다 — 실행을 시험 · SCV 기록 · 실행으로 가르고, 실패는 끝 코드 · 출력 표시 · 뒤 실행 알림으로 정한다
- 위치: scripts/lib/finish-report.sh · @pure · sh
- 예: `$'T\x1frun\x1f시험 실행\x1fbash tests/test-a.sh | tail\x1f0\x1f1\x1f\x1f' → $'test\x1f시험 실행\x1ffail\x1fbash tests/test-a.sh | tail'`
- 예: `$'T\x1frun\x1f읽기\x1fgrep -n x tests/test-a.sh\x1f0\x1f0\x1f\x1f' → $'run\x1f읽기\x1fok\x1fgrep -n x tests/test-a.sh'`
- 예: `"" → ""`

### scv_git_names
- 역할: git 이 따옴표로 바꿔 적은 파일 이름 줄들을 진짜 이름으로 되돌린다 — 이름 속 탭은 둘째 값으로 바꾼다(안 주면 탭 그대로). 커밋 기록의 줄(: 로 시작)은 첫 탭 뒤가 이름이다. 줄바꿈이 든 이름은 한 줄로 적을 수 없어 그대로 둔다
- 위치: scripts/lib/text.sh · @deterministic · sh
- 예: `$'a.js\n"t\\tb.js"' → $'a.js\nt\tb.js'`
- 예: `'"t\tb.js"' " " → "t b.js"`
- 예: `'"q\"u\\x.js"' → 'q"u\x.js'`
- 예: `$':100644 100644 aa bb M\t"q\\"u.js"' → $':100644 100644 aa bb M\tq"u.js'`
- 예: `'"a\nb"' → '"a\nb"'`
- 예: `"" → ""`

### scv_graph_normpath
- 역할: 경로의 "./" 와 "a/../" 를 접고 겹친 슬래시를 하나로 줄인다 (앞의 "/" 는 유지하지 않는다)
- 위치: scripts/lib/graph.sh · @pure · sh
- 예: `"./a/b/../c.md" → "a/c.md"`
- 예: `"a/./b//c" → "a/b/c"`

### scv_hstate_advance
- 역할: 상태 · 세션 번호 · 사건(prompt|reset)으로 다음 상태를 낸다 — 턴 수를 세고, 맥락이 바뀌면 지문을 비운다
- 위치: scripts/lib/help-state.sh · @pure · sh
- 예: `$'s1\x1f3\x1fab12\x1f09:30\x1fdeadbeef' s1 prompt → $'s1\x1f4\x1fab12\x1f09:30\x1fdeadbeef'`
- 예: `$'s1\x1f3\x1fab12\x1f09:30\x1fdeadbeef' s2 prompt → $'s2\x1f1\x1f\x1f\x1f'`
- 예: `$'s1\x1f3\x1fab12\x1f09:30\x1fdeadbeef' s1 reset → $'s1\x1f3\x1fab12\x1f09:30\x1f'`
- 예: `$'s1\x1f3\x1fab12\x1f09:30\x1fdeadbeef' "" prompt → $'s1\x1f4\x1fab12\x1f09:30\x1fdeadbeef'`

### scv_hstate_with_nonce
- 역할: 상태에 맥락 지문이 없을 때만 새 지문을 끼운다(있으면 그대로)
- 위치: scripts/lib/help-state.sh · @pure · sh
- 예: `$'s1\x1f3\x1fab12\x1f09:30\x1f' cafe0000 → $'s1\x1f3\x1fab12\x1f09:30\x1fcafe0000'`
- 예: `$'s1\x1f3\x1fab12\x1f09:30\x1fdeadbeef' cafe0000 → $'s1\x1f3\x1fab12\x1f09:30\x1fdeadbeef'`

### scv_mp_effort_state_next
- 역할: 물은 조건 파일 글에서 이 조건의 줄을 새 상태로 바꿔 낸다 — shown 은 실은 횟수를 하나 올리고, asked 는 '물었다'로 올린다(줄은 50개까지)
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `"" "m|high|medium" shown → "m|high|medium|shown:1"`
- 예: `"m|high|medium|shown:1" "m|high|medium" shown → "m|high|medium|shown:2"`
- 예: `$'a|low|high|asked\nm|high|medium|shown:2' "m|high|medium" asked → $'a|low|high|asked\nm|high|medium|asked'`
- 예: `"m|high|medium|asked" "m|high|medium" shown → "m|high|medium|asked"`

### scv_mp_guides_dir
- 역할: 프로필 값이 절대 경로면 그대로, 상대 경로면 코어 루트 아래 경로로 바꾼다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `/root guides → "/root/guides"`
- 예: `/root /abs/g → "/abs/g"`
- 예: `/root "" → ""`

### scv_mp_principle_lang
- 역할: SCV_LANG 값을 원칙 구역 이름(korean · english · japanese)으로 바꾼다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `ko → "korean"`
- 예: `"" → "english"`
- 예: `FR → "fr"`

### scv_mx_civil_to_minutes
- 역할: "YYYY-MM-DD HH:MM" 을 1970-01-01 00:00 기준 분 수로 바꾼다 (형식이 아니면 빈 값)
- 위치: scripts/lib/metrics.sh · @pure · sh
- 예: `"1970-01-02 00:30" → "1470"`
- 예: `"nope" → ""`

### scv_mx_fmt10
- 역할: 10배 한 정수를 소수 한 자리 "d.d" 로 바꾼다 (빈 값이면 "—")
- 위치: scripts/lib/metrics.sh · @pure · sh
- 예: `25 → "2.5"`
- 예: `"" → "—"`

### scv_mx_resolve_conv_path
- 역할: 계획서에 적힌 대화 경로를 SCV_DIR 기준 후보 경로 두 줄(그대로 · archive 아래)로 바꾼다
- 위치: scripts/lib/metrics.sh · @pure · sh
- 예: `"scv/conversations/c1.md" → $'conversations/c1.md\nconversations/archive/c1.md'`

### scv_obsolete_frontmatter
- 역할: PLAN.md 글의 앞머리에서 세 칸(status · obsoleted_at · obsoleted_by)만 폐기로 바꾼다 — 이미 obsolete 면 글을 그대로 돌려준다
- 위치: scripts/lib/obsolete.sh · @pure · sh
- 예: `$'---\ntitle: a\nstatus: done\n---\n# a' "2026-11-02" "new-x" → $'---\ntitle: a\nstatus: obsolete\nobsoleted_at: 2026-11-02\nobsoleted_by: new-x\n---\n# a'`
- 예: `$'---\nstatus: obsolete\nobsoleted_at: 2026-10-01\n---' "2026-11-02" "new-x" → $'---\nstatus: obsolete\nobsoleted_at: 2026-10-01\n---'`
- 예: `"" "2026-11-02" "new-x" → ""`

### scv_plan_accept_review
- 역할: 사람이 확인했다고 한 계획의 확인받을 단계(확인 기다림 · 끝 기록이 빠진 듯한 단계)마다 "끝" 진행 줄을 붙인다 — 그 단계가 끝으로 바뀐다
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'## Suggested path\n\n1. a\n2. b\n\n## 변경 이력\n\n- **d 진행** — 1단계 끝: x\n- **d 진행** — 2단계 확인 기다림: y' "2026-12-22" → $'## Suggested path\n\n1. a\n2. b\n\n## 변경 이력\n\n- **d 진행** — 1단계 끝: x\n- **d 진행** — 2단계 확인 기다림: y\n\n- **2026-12-22 진행** — 2단계 끝: 사람이 확인함'`
- 예: `$'## Suggested path\n\n1. a' "2026-12-22" → $'## Suggested path\n\n1. a'`

### scv_plan_first_step
- 역할: 단계가 하나도 없는 계획에 첫 단계를 적는다 — 비어 있는 Suggested path(옛 계획은 Steps) 절이 있으면 그 머리 바로 밑에, 없으면 절을 새로 만들어 `## 변경 이력` 앞(없으면 `## Links` 앞, 그것도 없으면 글 끝)에 둔다
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'# a\n\n## 변경 이력\n\n- 1\n\n## Links\n' "b" → $'# a\n\n## Suggested path\n\n1. b\n\n## 변경 이력\n\n- 1\n\n## Links\n'`
- 예: `$'# a\n\n## Suggested path\n\n## Links\n' "b" → $'# a\n\n## Suggested path\n\n1. b\n\n## Links\n'`
- 예: `"# a" "b" → $'# a\n\n## Suggested path\n\n1. b'`

### scv_plan_fm_drop
- 역할: PLAN.md 글의 앞머리에서 한 칸의 줄을 지운다 — 칸이 없으면 글을 그대로 돌려준다
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'---\nstatus: paused\npaused_by: b\n---\n# a' "paused_by" → $'---\nstatus: paused\n---\n# a'`
- 예: `$'---\nstatus: paused\n---' "paused_by" → $'---\nstatus: paused\n---'`
- 예: `"# a" "status" → "# a"`

### scv_plan_fm_set
- 역할: PLAN.md 글의 앞머리에서 한 칸을 바꾼다 — 칸이 없으면 앞머리 끝(닫는 --- 바로 앞)에 새로 둔다
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'---\nstatus: planned\n---\n# a' "status" "paused" → $'---\nstatus: paused\n---\n# a'`
- 예: `$'---\nstatus: paused\n---\n# a' "paused_by" "b" → $'---\nstatus: paused\npaused_by: b\n---\n# a'`
- 예: `"# a" "status" "paused" → "# a"`

### scv_plan_insert_step
- 역할: Suggested path 의 after 번 단계 뒤에 새 단계를 끼우고 뒤 단계 번호를 하나씩 민다 — after 가 마지막 번호 이상이면 맨 끝, 0 이면 맨 앞. 단계가 하나도 없는 계획이면 첫 단계로 적는다(절이 없으면 만든다)
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'## Suggested path\n\n1. [x] a\n2. b\n\n## Links' 1 "c" → $'## Suggested path\n\n1. [x] a\n2. c\n3. b\n\n## Links'`
- 예: `$'## Suggested path\n1. a' 5 "c" → $'## Suggested path\n1. a\n2. c'`
- 예: `$'## Suggested path\n1. a' 0 "c" → $'## Suggested path\n1. c\n2. a'`
- 예: `$'# a\n\n## Links' 2 "c" → $'# a\n\n## Suggested path\n\n1. c\n\n## Links'`

### scv_plan_link_origin
- 역할: 새 계획 B 에 나온 곳(하던 계획 A)을 적는다 — came_from 칸과 변경 이력 "연결" 사건 하나(나온 곳의 제목 · 이유). A 는 멈추지 않는다
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'---\nstatus: planned\n---\n# b' "a" "결제 화면" "2026-12-16" "함께 돈다" → $'---\nstatus: planned\ncame_from: a\n---\n# b\n\n## 변경 이력\n\n- **2026-12-16 연결** — 나온 곳: 결제 화면\n  - 이유: 함께 돈다'`
- 예: `"# b" "a" "a" "2026-12-16" "x" → $'# b\n\n## 변경 이력\n\n- **2026-12-16 연결** — 나온 곳: a\n  - 이유: x'`

### scv_plan_link_return
- 역할: 새 계획 B 에 끝나면 돌아갈 계획 A 를 적는다 — return_to 칸과 변경 이력 "연결" 사건 하나(돌아갈 계획 제목 · 이유)
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'---\nstatus: planned\n---\n# b' "a" "결제 화면" "2026-11-09" "다른 목표" → $'---\nstatus: planned\nreturn_to: a\n---\n# b\n\n## 변경 이력\n\n- **2026-11-09 연결** — 끝나면 돌아갈 계획: 결제 화면\n  - 이유: 다른 목표'`
- 예: `"# b" "a" "a" "2026-11-09" "x" → $'# b\n\n## 변경 이력\n\n- **2026-11-09 연결** — 끝나면 돌아갈 계획: a\n  - 이유: x'`

### scv_plan_mark_join
- 역할: 계획 글에 합침을 적는다 — split_* 칸을 지우고 joined_with · joined_on 칸(달라진 결과가 있으면 joined_changed, 가른 단계가 있던 계획에는 joined_at 칸도)과 변경 이력 "합침" 사건 하나(함께 한 일 제목 · 같은 줄 충돌 없음 · 달라진 결과)를 둔다
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'---\nstatus: in_progress\nsplit_with: b\nsplit_on: 2026-11-09 10:30\nsplit_at: 2\nsplit_dir: /w\nsplit_branch: s\nsplit_base: abc\n---\n# a' "b" "피해" "2026-11-09 11:00" "보스 10 → 5" → $'---\nstatus: in_progress\njoined_with: b\njoined_on: 2026-11-09 11:00\njoined_changed: 보스 10 → 5\njoined_at: 2\n---\n# a\n\n## 변경 이력\n\n- **2026-11-09 합침** — 함께 한 일: 피해\n  - 합친 때: 11:00\n  - 같은 줄 충돌 없음\n  - 달라진 결과 1개: 보스 10 → 5'`
- 예: `$'---\nstatus: planned\nsplit_with: a\nsplit_on: 2026-11-09 10:30\n---\n# b' "a" "체력" "2026-11-09 11:00" "" → $'---\nstatus: planned\njoined_with: a\njoined_on: 2026-11-09 11:00\n---\n# b\n\n## 변경 이력\n\n- **2026-11-09 합침** — 함께 한 일: 체력\n  - 합친 때: 11:00\n  - 같은 줄 충돌 없음\n  - 달라진 결과 없음'`

### scv_plan_mark_pause
- 역할: 계획 A 를 보류로 바꾼다 — status: paused · paused_by · resume_at 칸과 변경 이력 "보류" 사건 하나(먼저 할 계획 제목 · 다시 시작 단계 · 이유)
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'---\nstatus: in_progress\n---\n# a' "b" "로그 정리" 2 "2026-11-09" "다른 목표" → $'---\nstatus: paused\npaused_by: b\nresume_at: 2\n---\n# a\n\n## 변경 이력\n\n- **2026-11-09 보류** — 먼저 할 계획: 로그 정리\n  - 다시 시작: 2단계부터\n  - 이유: 다른 목표'`
- 예: `"# a" "b" "b" 1 "2026-11-09" "x" → $'# a\n\n## 변경 이력\n\n- **2026-11-09 보류** — 먼저 할 계획: b\n  - 다시 시작: 1단계부터\n  - 이유: x'`

### scv_plan_mark_resume
- 역할: 보류였던 계획 A 를 진행 중으로 되돌린다 — paused_by · resume_at 칸을 지우고 변경 이력 "재개" 사건 하나(끝난 계획 제목 · 다시 시작 단계)
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'---\nstatus: paused\npaused_by: b\nresume_at: 2\n---\n# a' "로그 정리" "2026-11-10" → $'---\nstatus: in_progress\n---\n# a\n\n## 변경 이력\n\n- **2026-11-10 재개** — 끝난 계획: 로그 정리\n  - 다시 시작: 2단계부터'`
- 예: `$'---\nstatus: paused\n---\n# a' "b" "2026-11-10" → $'---\nstatus: in_progress\n---\n# a\n\n## 변경 이력\n\n- **2026-11-10 재개** — 끝난 계획: b\n  - 다시 시작: 1단계부터'`

### scv_plan_mark_settled
- 역할: 계획을 완료로 넘긴다 — status 를 done 으로 바꾸고 변경 이력에 "완료" 한 줄을 붙인다(보관은 하지 않는다). 셋째 값은 그 줄에 적을 까닭이고, 비면 모든 단계가 끝난 것이다
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'---\nstatus: in_progress\n---\n# a' "2026-12-22" → $'---\nstatus: done\n---\n# a\n\n## 변경 이력\n\n- **2026-12-22 완료** — 모든 단계가 끝나 완료로 넘김'`
- 예: `"# a" "2026-12-22" "사람이 확인해" → $'# a\n\n## 변경 이력\n\n- **2026-12-22 완료** — 사람이 확인해 완료로 넘김'`

### scv_plan_mark_split
- 역할: 계획 글에 가름을 적는다 — split_with · split_on 칸과 변경 이력 "가름" 사건 하나. 따로 만든 폴더로 가는 계획(자리를 넘겨받음)에는 split_at · split_dir · split_branch · split_base 칸도 적는다
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'---\nstatus: in_progress\n---\n# a' "b" "피해" 2 "2026-11-09 10:30" "다른 목표" "/w/r.split-a" "scv-split/a" "abc" → $'---\nstatus: in_progress\nsplit_with: b\nsplit_on: 2026-11-09 10:30\nsplit_at: 2\nsplit_dir: /w/r.split-a\nsplit_branch: scv-split/a\nsplit_base: abc\n---\n# a\n\n## 변경 이력\n\n- **2026-11-09 가름** — 함께 하는 일: 피해\n  - 가른 단계: 2단계\n  - 갈라진 때: 10:30\n  - 이 일의 자리: 따로 만든 폴더 /w/r.split-a\n  - 이유: 다른 목표'`
- 예: `$'---\nstatus: planned\n---\n# b' "a" "체력" 2 "2026-11-09 10:30" "다른 목표" → $'---\nstatus: planned\nsplit_with: a\nsplit_on: 2026-11-09 10:30\n---\n# b\n\n## 변경 이력\n\n- **2026-11-09 가름** — 함께 하는 일: 체력\n  - 갈라진 때: 10:30\n  - 이 일의 자리: 원래 폴더\n  - 이유: 다른 목표'`

### scv_plan_note_offshoot
- 역할: 하던 계획 A 에 여기서 나온 계획 B 를 변경 이력 "갈래" 사건 하나로 적는다 — 상태와 머리 칸은 그대로 둔다
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `"# a" "로그 정리" "2026-12-16" "x" → $'# a\n\n## 변경 이력\n\n- **2026-12-16 갈래** — 여기서 나온 계획: 로그 정리\n  - 이유: x'`

### scv_plan_shift_progress
- 역할: 단계를 after 번 뒤에 끼운 뒤, 변경 이력의 진행 줄("- **날짜 진행** — M단계 …")에서 M 이 after 보다 크면 M+1 로 민다 — 옛 진행 기록이 새 단계에 붙지 않게(0.87.4). 진행 줄이 아닌 줄은 그대로
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'- **d 진행** — 3a단계 막힘: k\n- **d 진행** — 2단계 끝: j' 2 → $'- **d 진행** — 4a단계 막힘: k\n- **d 진행** — 2단계 끝: j'`
- 예: `$'- **d 추가** — 1단계 뒤에 새 단계' 0 → $'- **d 추가** — 1단계 뒤에 새 단계'`
- 예: `$'# a\n본문 3단계' 1 → $'# a\n본문 3단계'`

### scv_plan_status_up
- 역할: 단계를 시작했거나 끝냈는데 계획이 아직 planned 면 in_progress 로 바꾼다 — 진행 줄도 단계 표시도 없으면(시작도 안 한 계획) 그대로 두고, 다른 상태도 그대로
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'---\nstatus: planned\n---\n# a\n\n- **d 진행** — 1단계 시작: x' → $'---\nstatus: in_progress\n---\n# a\n\n- **d 진행** — 1단계 시작: x'`
- 예: `$'---\nstatus: planned\n---\n## Steps\n1. [x] a\n2. b' → $'---\nstatus: in_progress\n---\n## Steps\n1. [x] a\n2. b'`
- 예: `$'---\nstatus: planned\n---\n## Steps\n1. a\n2. b' → $'---\nstatus: planned\n---\n## Steps\n1. a\n2. b'`
- 예: `$'---\nstatus: paused\n---\n- **d 진행** — 1단계 시작: x' → $'---\nstatus: paused\n---\n- **d 진행** — 1단계 시작: x'`
- 예: `"# a" → "# a"`

### scv_reg_rewrite_line
- 역할: 시험 줄이면 그 명령을 기록된 종료 코드 '( exit N )' 로 바꾸고 앞 공백 · 꼬리는 남긴다 — 표에 없으면 그대로
- 위치: scripts/lib/regression-memo.sh · @pure · sh
- 예: `"  bash t/a.sh >/dev/null || fail a" $'bash t/a.sh\t1' → "  ( exit 1 ) >/dev/null || fail a"`
- 예: `"bash t/b.sh" $'bash t/a.sh\t0' → "bash t/b.sh"`
- 예: `"bash t/a.sh && bash t/b.sh" $'bash t/a.sh\t0\nbash t/b.sh\t1' → "( exit 0 ) && ( exit 1 )"`

### scv_show_real_lines
- 역할: \x1e 로 이은 글을 줄바꿈으로 나눈 글로 바꾼다
- 위치: scripts/lib/show-real.sh · @pure · sh
- 예: `$'a\036b' → $'a\nb'`
- 예: `"" → ""`

### scv_show_real_local_date
- 역할: 기록 시각(UTC 또는 ±시간대)과 지역 오프셋(분)으로 그 지역의 날짜 YYYYMMDD 를 낸다
- 위치: scripts/lib/show-real.sh · @pure · sh
- 예: `"2026-10-01T20:30:00Z" 540 → '20261002'`
- 예: `"2026-03-01T00:30:00+09:00" 0 → '20260228'`
- 예: `"nope" 0 → ""`

### scv_show_real_merge
- 역할: 분류된 턴 줄들에서 답이 yes 인 턴의 보여 줌 칸만 1 로 바꾼다
- 위치: scripts/lib/show-real.sh · @deterministic · sh
- 예: `$'s1\t2026-10-01T01:00:00Z\t1\t0\t1\t0\t0' $'A\tk\ts1\t2026-10-01T01:00:00Z\tb\tyes' → $'s1\t2026-10-01T01:00:00Z\t1\t1\t1\t0\t0'`

### scv_show_real_offset
- 역할: +HHMM · -HHMM 모양의 오프셋을 분으로 바꾼다(모양이 다르면 0)
- 위치: scripts/lib/show-real.sh · @pure · sh
- 예: `+0900 → '540'`
- 예: `-0530 → '-330'`
- 예: `abc → '0'`

### scv_show_real_range
- 역할: 기간 글 YYYY-MM-DD..YYYY-MM-DD 를 "시작 끝" YYYYMMDD 두 값으로 바꾼다(잘못된 기간은 빈 값)
- 위치: scripts/lib/show-real.sh · @pure · sh
- 예: `"2026-10-01..2026-10-11" → '20261001 20261011'`
- 예: `"2026-10-11..2026-10-01" → ""`

### scv_stop_notice
- 역할: 막는 이유들을 다음 턴 안내 줄들로 바꾼다
- 위치: scripts/lib/stop-gates.sh · @pure · sh
- 예: `$'[SCV 확인 범위] 줄이 빠졌다\n[SCV 선택지] 선택 창으로' → $'[SCV 직전 답] [SCV 확인 범위] 줄이 빠졌다\n[SCV 직전 답] [SCV 선택지] 선택 창으로\n[SCV 직전 답] 이번 답부터 지켜라 — 직전 답을 다시 쓰거나 고쳐 쓰지 말 것.'`
- 예: `"" → ""`

### scv_tc_abs_paths
- 역할: 저장소 맨 위 경로와 그 안의 상대 경로 줄들을 이어 절대 경로 줄들로 바꾼다
- 위치: scripts/lib/turn-check.sh · @deterministic · sh
- 예: `"/r" $'a.ts\nsrc/b.ts' → $'/r/a.ts\n/r/src/b.ts'`
- 예: `"/r" "" → ""`

### scv_tc_plan_lines
- 역할: 계획 글 여러 개의 이력 · 단계 줄을 모아 정렬한 묶음으로 만든다 — 시작 · 끝 묶음의 차이가 '새로 생긴 줄'
- 위치: scripts/lib/turn-check.sh · @deterministic · sh
- 예: `$'# a\n- **2026-11-09 진행** — 1단계: x\n본문\n  - 요청: y (요청 ab)' → $'  - 요청: y (요청 ab)\n- **2026-11-09 진행** — 1단계: x'`
- 예: `"본문만" → ""`

### scv_tc_record_globs
- 역할: 기록 폴더의 실제 경로들 중 이 저장소 뿌리 아래에 있는 것을 '뺄 글롭'(: 로 이음)으로 바꾼다 — 기록 폴더를 다른 저장소로 연결해 둔 프로젝트에서 그 안 파일을 '일'로 세지 않으려고
- 위치: scripts/lib/turn-check.sh · @pure · sh
- 예: `"/b" $'/b/core/raw\n/b/core/journal\n/x/y' → "core/raw/*:core/journal/*"`
- 예: `"/b" "/b" → "*"`
- 예: `"/b" "" → ""`

### scv_tc_req_tag
- 역할: 기록 줄에 붙일 요청 꼬리를 만든다 — 사용자 원문 앞부분(줄바꿈은 빈칸, 80자) + "(요청 <번호>)"
- 위치: scripts/lib/turn-check.sh · @pure · sh
- 예: `"ab12cd34" "전사 체력 87로 수정해" → "요청: 전사 체력 87로 수정해 (요청 ab12cd34)"`
- 예: `"ab12cd34" $'두 줄\n요청' → "요청: 두 줄 요청 (요청 ab12cd34)"`
- 예: `"" "x" → ""`

### scv_tc_shell_resolve
- 역할: 경로 앞의 변수를 같은 명령 글의 대입 값으로 바꾼다 — 대입이 없거나 값이 명령 치환이면 그대로 낸다
- 위치: scripts/lib/turn-check.sh · @pure · sh
- 예: `'$F' "F=src/a.ts; sed -i '' 's/a/b/' \"\$F\"" → "src/a.ts"`
- 예: `'$D/out.json' 'D=/tmp/w; echo 1 > "$D/out.json"' → "/tmp/w/out.json"`
- 예: `'${D}/out.json' 'D="src"; echo 1 > "${D}/out.json"' → "src/out.json"`
- 예: `'$D/out.json' 'D="$(mktemp -d)"; echo 1 > "$D/out.json"' → '$D/out.json'`
- 예: `'$U/out.json' 'echo 1 > "$U/out.json"' → '$U/out.json'`
- 예: `'src/a.ts' 'cat src/a.ts' → "src/a.ts"`

### settings_merge_defaults
- 역할: 사용자 JSON 에 기본값 JSON 을 깔아 병합한다 — 사용자 값이 이긴다
- 위치: scripts/lib/settings.sh · @deterministic · sh
- 예: `'{"a":1}' '{"a":0,"b":2}' → $'{\n  "a": 1,\n  "b": 2\n}'`
