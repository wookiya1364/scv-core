# 꺼내기 — 글 · JSON · 표에서 값이나 필드를 뽑는다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 63개.

### pc_extract_entries
- 역할: 소스 글에서 표식(어떤 주석 모양이든 '@pure 이름', 셸은 이름 없이도) 달린 함수마다 역할 · 종류 · 예시를 뽑아 항목 줄로 낸다
- 위치: scripts/lib/pure-catalog.sh · @deterministic · sh
- 예: `"lib/a.sh" <<< $'# @pure\n# 역할: 센다\n# 종류: 세기\n# 예: "a" → "1"\nf() {\n}' → $'lib/a.sh\tpure\tf\t센다\t세기\t"a" → "1"'`
- 예: `"src/a.ts" <<< $'// @pure add\n// 역할: 더한다\n// 종류: 세기\n// 예: 1 2 → 3\nexport const add = (a, b) => a + b' → $'src/a.ts\tpure\tadd\t더한다\t세기\t1 2 → 3'`
- 예: `"A.java" <<< $'/**\n * @deterministic clamp\n * 역할: 범위로 자른다\n * 종류: 다듬기\n * 예: 5 0 3 → 3\n */\nint clamp(int v, int lo, int hi)' → $'A.java\tdeterministic\tclamp\t범위로 자른다\t다듬기\t5 0 3 → 3'`

### pc_kinds_from_contract
- 역할: 계약 문서의 종류 표에서 종류 · 파일 이름 · 하는 일을 탭으로 뽑는다
- 위치: scripts/lib/pure-catalog.sh · @deterministic · sh
- 예: `<<< $'x\n| 종류 | 파일 | 하는 일 |\n|---|---|---|\n| 세기 | count | 센다 |\n\ny' → $'세기\tcount\t센다'`

### pc_lang_of
- 역할: 파일 경로의 확장자로 언어 표시를 낸다 — 언어 목록 없이, 확장자가 없으면 파일 이름
- 위치: scripts/lib/pure-catalog.sh · @pure · sh
- 예: `"src/date.ts" → "ts"`
- 예: `"lib/a.b/Makefile" → "Makefile"`
- 예: `"x.tar.gz" → "gz"`

### pc_split_example
- 역할: 예시 한 줄을 인자 · 기대 출력 · 기대 종료 코드 · 파이프 여부(1/0) 네 칸(탭)으로 나눈다
- 위치: scripts/lib/pure-catalog.sh · @pure · sh
- 예: `'"a" "b" → "ab"' → $'"a" "b"\t"ab"\t0\t0'`
- 예: `'"0.9" "1.0" → [1]' → $'"0.9" "1.0"\t\'\'\t1\t0'`
- 예: `'<<< "x" → "1" [2]' → $'<<< "x"\t"1"\t2\t0'`
- 예: `'"a|b" x | head → "a"' → $'"a|b" x | head\t"a"\t0\t1'`

### plan_title
- 역할: 계획 글의 제목(title 칸)을 낸다 — 없으면 대신 받은 이름(폴더 이름)
- 위치: scripts/plan-link.sh · @pure · sh
- 예: `$'---\ntitle: 로그 정리\n---' "b" → "로그 정리"`
- 예: `"# b" "b" → "b"`

### record_index_fields
- 역할: 색인 레코드 한 줄을 표시 · 키 · 파일 · 오프셋 · 길이 · 시각 · 요약 일곱 줄로 푼다
- 위치: scripts/lib/record-index.sh · @pure · sh
- 예: `$'decision\tk1\tf.md\t0\t5\tt\ts' → $'decision\nk1\nf.md\n0\n5\nt\ns'`

### scv_added_comment_lines
- 역할: 통합 diff 글에서 새로 들어간 주석 줄만 "파일<탭>줄 번호<탭>주석 글"로 뽑는다 — 표식 주석 덩어리는 뺀다
- 위치: scripts/lib/comment-flag.sh · @deterministic · sh
- 예: `$'+++ b/a.sh\n@@ -1,0 +2,2 @@\n+# TODO: 나중에 제거\n+echo hi' → $'a.sh\t2\t# TODO: 나중에 제거'`
- 예: `$'+++ b/a.sh\n@@ -0,0 +1,3 @@\n+# \x40pure foo\n+# 역할: 나중에 쓸 값\n+foo() { :; }' → ""`
- 예: `$'+++ b/x.ts\n@@ -3,1 +3,1 @@\n-// old\n+// 일반 설명' → $'x.ts\t3\t// 일반 설명'`

### scv_choice_q_after
- 역할: 줄에서 사용자에게 묻는 마지막 문장 끝 물음표 뒤의 글을 꺼낸다 (그런 물음표가 없으면 아무것도 내지 않고 실패 1)
- 위치: scripts/lib/choices.sh · @pure · sh
- 예: `"할까요? 추천은 예." → " 추천은 예."`
- 예: `"끝났다." → [1]`

### scv_dash_marks
- 역할: 대화 기록 줄들에서 도구 목록이 바뀐 줄만 차례로 읽어 그 도구가 더해짐(+) · 빠짐(-) · 목록에 없음(.) 의 글자 줄을 낸다 — 글 속에 같은 이름이 든 줄 · 하위 에이전트의 줄 · 깨진 줄은 세지 않는다
- 위치: scripts/lib/dash-dropped.sh · @deterministic · sh
- 예: `$'{"attachment":{"type":"deferred_tools_delta","addedNames":["a","t"]}}\n{"attachment":{"type":"deferred_tools_delta","removedNames":["t"]}}' t → "+-"`
- 예: `'{"attachment":{"type":"deferred_tools_delta","addedNames":["a"]}}' t → "."`
- 예: `'{"type":"user","message":{"content":"deferred_tools_delta removedNames t"}}' t → ""`
- 예: `$'broken\n{"attachment":{"type":"deferred_tools_delta","addedNames":[]}}' t → ""`

### scv_evidence_test_first
- 역할: 근거 목록에서 시험 파일을 바꾼 뒤 실패하는 시험 실행을 한 번도 보지 못한 시험 파일 이름을 꺼낸다
- 위치: scripts/lib/finish-report.sh · @pure · sh
- 예: `$'edit\x1ftest-a.sh\x1fok\x1fcore/tests/test-a.sh\ntest\x1f시험\x1fok\x1fbash core/tests/test-a.sh' → "test-a.sh"`
- 예: `$'edit\x1ftest-a.sh\x1fok\x1fcore/tests/test-a.sh\ntest\x1f시험\x1ffail\x1fbash core/tests/test-a.sh' → ""`
- 예: `"" → ""`

### scv_finish_scan
- 역할: 끝 답에서 확인 범위 줄(확인한 것 · 확인 못 한 것 · 제가 대신 정한 것 · 확인 범위 한 줄)을 찾아 칸과 내용으로 꺼낸다
- 위치: scripts/lib/finish-report.sh · @pure · sh
- 예: `$'**결과**\n- 확인한 것: 시험 실행 → 3개 통과\n- 확인 못 한 것: 없음 — 바꾼 갈래 모두 돌림\n- 제가 대신 정한 것: 이름' korean → $'verified\x1f시험 실행 → 3개 통과\nunverified\x1f없음 — 바꾼 갈래 모두 돌림\ndecided\x1f이름'`
- 예: `$'- Verification scope: records only' english → $'scope\x1frecords only'`
- 예: `"**이 답의 확인 범위**" korean → ""`
- 예: `$'**확인한 것**\n- 시험 실행 → 통과\n- 화면 확인\n\n**확인 못 한 것**\n- 폰' korean → $'verified\x1f시험 실행 → 통과 / 화면 확인\nunverified\x1f폰'`

### scv_graft_ask_summary
- 역할: ask JSON 에서 점수 높은 후보 n 개를 "경로:줄 US 이름" 줄로 낸다
- 위치: scripts/lib/graft.sh · @deterministic · sh
- 예: `'{"hits":[{"path":"a.py","line":3,"name":"foo","score":1},{"path":"b.py","line":9,"name":"bar","score":5}]}' → $'b.py:9\x1fbar\na.py:3\x1ffoo'`
- 예: `'{}' → ""`

### scv_graft_blast_summary
- 역할: blast JSON 을 "파일수 US 심볼수 US 상위" 한 줄로 줄인다
- 위치: scripts/lib/graft.sh · @deterministic · sh
- 예: `'{"files":[{"path":"a.py","symbols":[1,2]},{"path":"b.py","symbols":[1]}]}' → $'2\x1f3\x1fa.py:2 b.py:1'`
- 예: `'{}' → $'0\x1f0\x1f'`
- 예: `'not json' → ""`

### scv_graph_decision_refs
- 역할: DECISIONS.md 에서 결정 제목과 그 결정이 참조한 계획 slug 쌍을 "제목\x1fslug" 줄들로 뽑는다
- 위치: scripts/lib/graph.sh · @pure · sh
- 예: `$'## [2026-10-01 09:00] me — Do thing\n- refs: scv/promote/foo/PLAN.md, scv/archive/bar/PLAN.md\n' → $'Do thing\x1ffoo\nDo thing\x1fbar'`

### scv_graph_doc_links
- 역할: 마크다운 본문에서 상대 .md 링크만 뽑아 "문서\x1f대상(정규화)" 줄들로 낸다 (앵커 · URL · 이미지 제외)
- 위치: scripts/lib/graph.sh · @pure · sh
- 예: `"docs/a.md" $'see [b](b.md) and [c](../c.md#top) and [x](http://e.com/y.md) ![i](p.md)\n' → $'docs/a.md\x1fc.md\ndocs/a.md\x1fdocs/b.md'`

### scv_graph_plan_records
- 역할: awk 가 뽑은 T/E/S/B 레코드에서 경로 모양 토큰만 걸러 중복 없이 "slug\x1fepic\x1ftitle\x1ffiles" 한 줄로 낸다
- 위치: scripts/lib/graph.sh · @pure · sh
- 예: `s1 $'T\x1fTitle\nE\x1fep\nS\x1fcore/a.sh\nB\x1flib/z.sh\nB\x1fnoslash.md\nB\x1flib/z.sh\n' → $'s1\x1fep\x1fTitle\x1fcore/a.sh lib/z.sh'`

### scv_graph_plan_touches
- 역할: PLAN.md 본문에서 건드리는 파일(scope 항목 · 백틱 속 경로)을 뽑아 "slug\x1fepic\x1ftitle\x1ffiles" 한 줄로 낸다
- 위치: scripts/lib/graph.sh · @deterministic · sh
- 예: `s1 $'---\ntitle: "T one"\nepic: e1\nscope:\n  - core/a.sh\n  - b.md\n---\nbody `core/a.sh` and `x.md` and `lib/z.sh`\n' → $'s1\x1fe1\x1fT one\x1fcore/a.sh b.md lib/z.sh'`

### scv_graph_plans_batch
- 역할: 여러 계획의 awk 레코드(F 줄로 경계)를 계획마다 "slug\x1fepic\x1ftitle\x1factive\x1ffiles" 줄로 낸다 (경로에 /promote/ 가 있으면 active=1)
- 위치: scripts/lib/graph.sh · @pure · sh
- 예: `$'F\x1fscv/promote/20261101-a-x/PLAN.md\nT\x1fTitle\nE\x1fep\nB\x1flib/z.sh\n' → $'20261101-a-x\x1fep\x1fTitle\x1f1\x1flib/z.sh'`

### scv_hstate_nonce
- 역할: 상태에서 맥락 지문(nonce) 필드만 꺼낸다
- 위치: scripts/lib/help-state.sh · @pure · sh
- 예: `$'s1\x1f3\x1fab12\x1f09:30\x1fdeadbeef' → "deadbeef"`

### scv_hstate_parse
- 역할: 표식 JSON 한 줄(깨져도 됨)을 \x1f 로 구분한 상태 필드 다섯 개(세션 · 턴 · 진단 해시 · 진단 시각 · 지문)로 풀어 낸다
- 위치: scripts/lib/help-state.sh · @pure · sh
- 예: `'{"session":"s1","turn":3,"diag":"ab12","diag_at":"09:30","nonce":"deadbeef"}' → $'s1\x1f3\x1fab12\x1f09:30\x1fdeadbeef'`
- 예: `'{"session":"s1","protocol":1,"turn":3,"diag":"ab12","diag_at":"09:30","nonce":"deadbeef"}' → $'s1\x1f3\x1fab12\x1f09:30\x1fdeadbeef'`
- 예: `'garbage' → $'\x1f0\x1f\x1f\x1f'`

### scv_lang_first_other
- 역할: 글에서 설정 언어가 아닌 첫 줄을 꺼내 앞 60바이트로 줄인다 — 교정 문구에 그대로 보여 주려고
- 위치: scripts/lib/lang-enforce.sh · @pure · sh
- 예: `$'결과를 봄\nNext I will run the tests now.' korean → "Next I will run the tests now."`
- 예: `$'```\nconst value = computeSomething();\n```\n모두 통과함' korean → ""`
- 예: `"모두 한국어로 씀" korean → ""`

### scv_lang_last_notes
- 역할: 이번 턴 차례 목록(도구 호출 T · 글 N)에서 마지막으로 쓴 글 묶음(이어진 N)을 항목마다 한 줄로 낸다(항목 안 줄바꿈은 \x1e 그대로)
- 위치: scripts/lib/lang-enforce.sh · @pure · sh
- 예: `$'N\x1f가\nT\nN\x1f나\nN\x1f다\nT\nT' → $'나\n다'`
- 예: `$'T\nT' → ""`
- 예: `"" → ""`

### scv_lang_new_text
- 역할: 이번 턴 어시스턴트 글 목록에서 지난 검사 id 뒤에 쓴 글만 잇고, 마지막 id 와 함께 낸다
- 위치: scripts/lib/lang-enforce.sh · @pure · sh
- 예: `$'a\x1fold\nb\x1fnew' a → $'b\x1fnew'`
- 예: `$'a\x1fone\nb\x1ftwo' zz → $'b\x1fone\ntwo'`
- 예: `"" a → ""`

### scv_mp_common
- 역할: 색인에서 모든 모델에 붙는 공통 원문의 파일과 날짜를 꺼낸다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `$'*\tcommon\tc.md\tu\t2026-01-01' → $'c.md\t2026-01-01'`
- 예: `$'m-1\tk1\tf1.md\tu\t2026-01-01\nm-2\tk2\tf2.md\tu\t2026-02-02' → ""`

### scv_mp_common_key
- 역할: 색인에서 공통(*) 행의 키를 꺼낸다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `$'*\tcommon\tc.md' → "common"`
- 예: `$'m-1\tk1\tf1.md\tu\t2026-01-01\nm-2\tk2\tf2.md\tu\t2026-02-02' → ""`

### scv_mp_guide_fold
- 역할: 대화 기록의 사건 줄들을 접어, 모델에게 간 원문 줄을 그 줄을 실은 메시지마다 쌓는다(요약 경계는 남긴 메시지의 것만 둔다)
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `'' $'O\x1fu1\x1fg.md=1-9' → 'm:u1:g.md=1-9'`
- 예: `'m:u1:g.md=1-9 m:u2:c.md=1-5' $'B\x1fu2+u7' → 'm:u2:c.md=1-5'`
- 예: `'m:u1:g.md=1-9' 'B' → ""`

### scv_mp_guide_missing
- 역할: 필요한 가이드 파일 중 모델에게 간 칸이 원문 칸의 90% 에 못 미친 것의 이름을 고른다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `'m:u1:g.md=1-9' 'g.md=10 c.md=5' → 'c.md'`
- 예: `'m:u1:g.md=1-8' 'g.md=10' → 'g.md'`
- 예: `'m:u1:g.md=1-5 m:u2:g.md=4-8+10' 'g.md=10' → ""`

### scv_mp_harm_line
- 역할: 구역에서 통로(choice|text|none)에 맞는 "harm-" 줄의 값을 꺼낸다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `$'tag: t\nharm-choice: C\nharm-text: T' choice → "C"`
- 예: `$'harm-text: T' none → ""`

### scv_mp_lookup
- 역할: 색인에서 모델 id 가 정확히 맞는 첫 행의 키 · 파일 · 날짜를 탭으로 잇는다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `"m-2" $'m-1\tk1\tf1.md\tu\t2026-01-01\nm-2\tk2\tf2.md\tu\t2026-02-02' → $'k2\tf2.md\t2026-02-02'`
- 예: `"zz" $'m-1\tk1\tf1.md\tu\t2026-01-01\nm-2\tk2\tf2.md\tu\t2026-02-02' → ""`

### scv_mp_meta
- 역할: 색인의 "@이름" 행(예: refresh)의 값을 꺼낸다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `$'@refresh\tr.sh' refresh → "r.sh"`
- 예: `$'@refresh\tr.sh' other → ""`

### scv_mp_principle_pick
- 역할: 원칙 파일 본문에서 이름이 맞는 구역의 전문을 꺼낸다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `$'<!-- principle:english -->\nEN text\n<!-- principle:korean -->\nKO text' korean → "KO text"`
- 예: `$'<!-- principle:english -->\nEN text' korean → ""`
- 예: `$'<!-- ste:korean -->\nKO list' korean ste → "KO list"`

### scv_mp_principle_section
- 역할: 원칙 파일 본문에서 언어에 맞는 구역을 꺼낸다(없으면 english 구역)
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `$'<!-- principle:english -->\nEN text\n<!-- principle:korean -->\nKO text' ko → "KO text"`
- 예: `$'<!-- principle:english -->\nEN text' ja → "EN text"`

### scv_mp_quote_rewrite
- 역할: 답 맨 위의 다시 쓴 요청 인용('> **다시 쓴 요청**: …' 또는 영어 '> **Rewritten request**: …')에서 인용 글을 꺼낸다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `$'> **다시 쓴 요청**: 버튼을 고친다.\n\n**주제**' → "버튼을 고친다."`
- 예: `$'\n> **Rewritten request**: fix it\n' → "fix it"`
- 예: `$'**주제**\n> **다시 쓴 요청**: x' → ""`

### scv_mp_read_parse
- 역할: 읽음 기록 한 줄을 "지문 모델id" 두 칸으로 나눠 다듬는다(깨졌으면 빈 칸)
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `$'abc\x1fm-1' → $'abc\x1fm-1'`
- 예: `abc → $'\x1f'`

### scv_mp_reg_seq
- 역할: 등록 첫 줄에서 세 번째 칸(차례)을 꺼낸다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `$'t\x1fm\x1f7' → "7"`
- 예: `$'t\x1fm' → ""`

### scv_mp_register_rewrite
- 역할: 제출 텍스트에서 rewrite 행의 값(다시 쓴 요청)을 꺼낸다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `$'a\tmsg\tv\nrewrite\t-\t다시 쓴 글' → "다시 쓴 글"`
- 예: `$'a\tmsg\tv' → ""`

### scv_mp_register_value
- 역할: 제출 텍스트(탭 구분)에서 항목 id 의 값을 꺼낸다
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `$'a\tmsg\tv1\nb\tna\tv2' b → "v2"`
- 예: `$'a\tmsg\tv1' z → ""`

### scv_mp_turn_parse
- 역할: 이번 턴 기록 한 줄을 "지문 모델 결정 키" 로 나눈다(결정이 load|loaded 가 아니면 빈 값)
- 위치: scripts/lib/model-prompting.sh · @pure · sh
- 예: `$'n\x1fm\x1fload\x1fk' → $'n\x1fm\x1fload\x1fk'`
- 예: `$'n\x1fm\x1fnone\x1fk' → ""`

### scv_mx_parse_decisions
- 역할: DECISIONS.md 에서 (slug, verdict, 분 단위 시각) 결정 레코드를 탭 구분 줄로 뽑는다
- 위치: scripts/lib/metrics.sh · @pure · sh
- 예: `$'## [2026-10-01 09:00] me — t\n- verdict: adopted | x\n- refs: scv/promote/foo/PLAN.md\n' → $'foo\tadopted\t29847420'`

### scv_mx_parse_index
- 역할: INDEX.yaml 텍스트에서 slug · status · obsoleted_by 를 탭 구분 줄로 뽑는다
- 위치: scripts/lib/metrics.sh · @pure · sh
- 예: `$'- slug: a\n  status: adopted\n- slug: b\n  status: archived\n  obsoleted_by: a\n' → $'a\tadopted\t\nb\tarchived\ta'`

### scv_mx_parse_plan
- 역할: PLAN.md 프런트매터에서 대화 경로 · supersedes 개수 · 순수함수 절 유무를 한 줄로 뽑는다
- 위치: scripts/lib/metrics.sh · @pure · sh
- 예: `$'---\nraw_sources:\n  - scv/conversations/c1.md\n  - docs/x.md\nsupersedes: [a, b]\n---\n## 순수함수 · 파이프라인\n' → $'scv/conversations/c1.md\t2\t1'`

### scv_mx_reply_gaps
- 역할: 저널 머리줄에서 답 바로 다음에 온 사람의 글까지 걸린 초를 모은다 — 같은 날 안에서만, 자동 알림은 빼고
- 위치: scripts/lib/metrics.sh · @pure · sh
- 예: `$'### [10:00:00] assistant · m1\n### [10:01:30] user\n### [10:05:00] assistant\n### [10:06:00] assistant\n### [10:16:00] user\n### [10:17:00] user\n' → $'90\n600'`
- 예: `$'# Journal — 2026-12-01 — a\n### [23:50:00] assistant\n# Journal — 2026-12-02 — a\n### [00:10:00] user\n' → ""`
- 예: `$'### [09:00:00] assistant\n### [09:01:00] user\t\x3cnote\x3e\n### [09:02:00] user\n### [09:10:00] assistant\n### [09:10:40] user\tok\n' note → "40"`
- 예: `$'# Journal — 2026-12-01 — a\n### [09:00:00] assistant\n### [09:00:11] user\n# Journal — 2026-12-08 — a\n### [09:00:00] assistant\n### [09:00:33] user\n' "" 2026-12-08 7 → "33"`

### scv_pd_declared
- 역할: 본문에서 순수 · 부수효과 선언(@pure · @deterministic · @effect)이 붙은 함수 이름들을 낸다
- 위치: scripts/lib/pure-declare.sh · @pure · sh
- 예: `sh $'# @pure\n# 역할: x\na() {' → "a"`
- 예: `js $'/** @effect save\n * 이유: 파일을 쓴다 */\nfunction save() {' → "save"`
- 예: `py $'# @pure\n\ndef f(x):\n    pass\ndef g(): pass' → "f"`
- 예: `sh $'a() {' → ""`

### scv_pd_functions
- 역할: 본문에서 이름 있는 함수 선언의 이름들을 나온 순서대로 낸다
- 위치: scripts/lib/pure-declare.sh · @pure · sh
- 예: `sh $'a() {\n  :\n}\nb() { :; }' → $'a\nb'`
- 예: `py $'def f(x):\n    return x' → "f"`
- 예: `js "" → ""`

### scv_pd_line_function
- 역할: 본문 한 줄이 이름 있는 함수 선언이면 그 이름을 낸다(아니면 빈 값)
- 위치: scripts/lib/pure-declare.sh · @pure · sh
- 예: `sh "foo_bar() {" → "foo_bar"`
- 예: `js "export async function loadMap(id) {" → "loadMap"`
- 예: `js "const pick = (a, b) => a" → "pick"`
- 예: `py "    def _helper(self, x):" → "_helper"`
- 예: `go "func (s *S) Run() error {" → "Run"`
- 예: `rs "    pub fn grade_affixes(g: u8) -> u8 {" → "grade_affixes"`
- 예: `js "return fn(x)" → ""`

### scv_plan_fm_get
- 역할: PLAN.md 글의 앞머리에서 한 칸의 값을 꺼낸다 — 칸이 없거나 앞머리가 없으면 빈 값
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'---\nstatus: paused\npaused_by: b\n---\n# a' "paused_by" → "b"`
- 예: `$'---\nstatus: paused\n---' "return_to" → ""`
- 예: `"# a" "status" → ""`

### scv_plan_goal_items
- 역할: `## Goals / Non-Goals` 절에서 Goals 또는 Non-Goals 아래 항목들을 한 줄씩 꺼낸다
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'## Goals / Non-Goals\n\n- **Goals**\n  - 가\n- **Non-Goals**\n  - 나\n  - 다\n\n## X' "Non-Goals" → $'나\n다'`
- 예: `$'## Goals / Non-Goals\n- **Goals**\n  - 가' "Goals" → "가"`
- 예: `"# a" "Goals" → ""`

### scv_plan_result_code
- 역할: 적어 둔 확인 결과 글의 첫 줄("# 확인 명령 끝 코드 N · …")에서 끝 코드를 꺼낸다 — 그 줄이 없으면 빈 값
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'# 확인 명령 끝 코드 0 · 2026-11-09 10:30\n보스: 10' → "0"`
- 예: `$'# 확인 명령 끝 코드 12 · x' → "12"`
- 예: `"보스: 10" → ""`

### scv_plan_result_values
- 역할: 확인 명령의 출력에서 값 줄("이름: 숫자로 시작하는 값")을 "이름<탭>값" 줄로 꺼낸다 — '#' 로 시작하는 줄과 이름이 60자를 넘는 줄은 건너뛰고, 같은 이름이 여러 번이면 마지막 값만 남긴다
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'보스: 10\n시험 통과' → $'보스\t10'`
- 예: `$'# 확인 명령 끝 코드 0 · 2026-11-09 10:30\n체력: 1,000\n체력: 900 남음' → $'체력\t900 남음'`
- 예: `$'12:30 시작\n상태: 통과' → ""`

### scv_plan_steps
- 역할: PLAN.md 글의 Suggested path(옛 계획은 Steps) 단계를 "번호<탭>표시<탭>글" 줄로 꺼낸다 — 표시는 done · doing · blocked · 빈 값
- 위치: scripts/lib/plan-link.sh · @pure · sh
- 예: `$'## Suggested path\n\n1. [x] 준비 — a\n2. 만들기 — `b`\n\n## Links' → $'1\tdone\t준비 — a\n2\t\t만들기 — `b`'`
- 예: `$'## Steps\n1. 🔄 하기' → $'1\tdoing\t하기'`
- 예: `"# a" → ""`

### scv_reg_line_key
- 역할: 실행 줄이 '시험 파일 하나를 bash 로 부르는 줄'이면 그 명령(키)을 낸다 — 아니면 빈 값
- 위치: scripts/lib/regression-memo.sh · @pure · sh
- 예: `"  bash core/tests/test-a.sh >/dev/null || fail a" → "bash core/tests/test-a.sh"`
- 예: `"bash tests/run.sh --quick" → "bash tests/run.sh --quick"`
- 예: `"bash core/tests/test-a.sh | tail -1" → ""`
- 예: `"bash -euo pipefail -c '" → ""`

### scv_reg_split_chain
- 역할: 한 줄을 &&, ||, ; 로 이은 조각들로 나눠 '조각<US>뒤 구분자' 줄들로 낸다 — 따옴표가 든 줄은 나누지 않는다
- 위치: scripts/lib/regression-memo.sh · @pure · sh
- 예: `"bash t/a.sh && bash t/b.sh || exit 1" → $'bash t/a.sh \x1f&&\n bash t/b.sh \x1f||\n exit 1\x1f'`
- 예: `"echo 'a && b'" → $'echo \'a && b\'\x1f'`

### scv_show_real_entries
- 역할: 세션 기록 JSONL(표준입력)에서 사용자 메시지 · 편집 · 실행 · 출력 · 확인 창 · 모델 글을 기록 항목 줄(U E R O X C Z T)로 뽑는다
- 위치: scripts/lib/show-real.sh · @deterministic · sh
- 예: `"" <<< $'{"type":"user","timestamp":"2026-10-01T01:00:00Z","message":{"role":"user","content":"hi there"}}\n{"type":"assistant","message":{"content":[{"type":"text","text":"ok"}]}}\n' → $'U\t2026-10-01T01:00:00Z\thi there\thi there\nT\tok\tok'`

### scv_show_real_judge_parse
- 역할: 판정자 답 글에서 길이가 n 인 yes · no JSON 배열을 찾아 한 줄씩 낸다(깨진 답은 빈 값)
- 위치: scripts/lib/show-real.sh · @deterministic · sh
- 예: `"Answer: [\"yes\",\"No\"]" 2 → $'yes\nno'`
- 예: `"[\"yes\"]" 2 → ""`

### scv_show_real_split
- 역할: 기록 항목 줄들을 사람 턴 줄들(시각 · 사건 글자 · 메시지 · 끝 글 · 보인 출력 줄)로 나눈다
- 위치: scripts/lib/show-real.sh · @pure · sh
- 예: `s1 $'U\t2026-10-01T01:00:00Z\tfix it\tfix it\nE\nR\nX\t5 passed\nT\tdone\tAll 5 passed.' "" "" "" → $'s1\t2026-10-01T01:00:00Z\tERTq\tfix it\tdone\tAll 5 passed.\t5 passed'`

### scv_turn_group
- 역할: 원본 줄들에서 마지막 사람 글 뒤의 이번 턴 사건(도구 호출과 그 결과 · 알림 끝 코드)을 꺼낸다 — 알림 · 안내로 열린 턴은 앞 사람 턴에 묶는다
- 위치: scripts/lib/finish-report.sh · @deterministic · sh
- 예: `$'{"type":"user","message":{"content":"고쳐 줘"}}\n{"type":"assistant","message":{"content":[{"type":"tool_use","id":"a","name":"X","input":{"command":"ls","description":"목록 보기"}}]}}\n{"type":"user","message":{"content":[{"type":"tool_result","tool_use_id":"a","content":"ok"}]}}' → $'T\x1frun\x1f목록 보기\x1fls\x1f0\x1f0\x1f'`
- 예: `"" → ""`
- 예: `"not json" → ""`

### scv_turn_slice
- 역할: 턴 스트림에서 마지막 사람 프롬프트 뒤의 어시스턴트 텍스트만 줄바꿈으로 이어 낸다
- 위치: scripts/lib/help-state.sh · @pure · sh
- 예: `$'U\nA\x1fold\nU\nA\x1fnew1\x1esub\nA\x1fnew2\n' → $'new1\nsub\nnew2'`

### scv_writing_paragraphs
- 역할: 마크다운에서 코드 블록 · 제목 · 표 · HTML 밖 문단을 한 줄씩(줄바꿈은 공백으로) 꺼낸다 — 목록 항목은 따로
- 위치: scripts/lib/writing.sh · @deterministic · sh
- 예: `$'첫 줄\n둘째 줄\n\n# 제목\n- 항목 하나\n  이어짐' → $'첫 줄 둘째 줄\n- 항목 하나 이어짐'`
- 예: `$'```\n코드\n```' → ""`
- 예: `"" → ""`

### scv_writing_pass_criteria
- 역할: 시험서에서 통과 기준 줄('Pass criterion:' 줄과 '## Pass criteria' 절의 목록)만 꺼낸다
- 위치: scripts/lib/writing.sh · @deterministic · sh
- 예: `$'- **Pass criterion**: 잘 된다\n- **Run**: x' → "잘 된다"`
- 예: `$'## Pass criteria\n\n- 종료 코드 0\n## Next' → "종료 코드 0"`
- 예: `"" → ""`

### scv_writing_table_cells
- 역할: 마크다운에서 코드 블록 밖 표 칸을 꺼낸다 — 링크는 글자만, 백틱은 벗기고, 코드만 든 칸 · 구분 줄은 뺀다
- 위치: scripts/lib/writing.sh · @deterministic · sh
- 예: `$'| a | `x` |\n|---|---|\n| [링크](u) 글 | b |' → $'a\n링크 글\nb'`
- 예: `$'```\n| 코드 | 안 |\n```' → ""`
- 예: `"" → ""`

### settings_index_json
- 역할: JSON 객체의 모든 최상위 키를 "키 탭 값" 줄들로 꺼낸다(셸 이름으로 못 쓰는 키는 뺌)
- 위치: scripts/lib/settings.sh · @deterministic · sh
- 예: `'{"a":"x","b":2}' → $'a\tx\nb\t2'`

### settings_lookup_json
- 역할: JSON 객체에서 키 하나의 값을 문자열로 꺼낸다 — 없으면 빈 값
- 위치: scripts/lib/settings.sh · @deterministic · sh
- 예: `'{"a":"x","n":3}' a → "x"`
- 예: `'{"a":"x","n":3}' n → "3"`
- 예: `'{"a":"x"}' z → ""`

### settings_lookup_many_json
- 역할: JSON 객체에서 공백으로 나눈 키 여럿의 값을 "키 탭 값" 줄들로 꺼낸다
- 위치: scripts/lib/settings.sh · @deterministic · sh
- 예: `'{"a":"x","b":2}' 'a b' → $'a\tx\nb\t2'`
