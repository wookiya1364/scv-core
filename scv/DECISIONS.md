---
name: decisions-log
version: 1.0.0
status: active
last_updated: 2026-08-07
tags: [decisions, append-only, attribution]
standard_version: 1.0.0
merge_policy: preserve
---

# DECISIONS — append-only 결정 로그

> 단일 리포의 결정 전용 기록입니다 (멀티리포 root 전용인 `scv/decisions/` 와
> 별개). 결정에 이르는 대화 원문은 `scv/journal/` 과 `scv/conversations/` 에,
> 결정 자체는 여기에 구조화되어 쌓입니다.

## 규약

- **append-only** — 기존 엔트리의 수정·삭제 금지. 번복도 새 엔트리로 append
  합니다 (이전 엔트리를 refs 로 가리키면 됩니다).
- **author 필수** — 모든 엔트리는 작성자 귀속. 익명 엔트리 금지.
- 교훈(lessons)도 별도 문서가 아니라 엔트리 타입으로 여기에 흡수합니다.
- 자동 append 지점 3곳 (프로토콜이 수행): `action:promote` 계획 승인(채택
  방향 + 버린 대안), `action:work` archive(reason 의 결정 승격 + 계획 대비
  실제 경로), `action:regression` obsolete 판정(왜 폐기인지).
- 아래 스키마는 세 지점의 **합집합 요약**이다. 각 지점의 필수 필드는 서로
  다르며, 규범 원천은 이 파일이 아니라 각 프로토콜의 인라인 템플릿이다.

## 엔트리 스키마 (handoff decision 포맷 재사용)

```markdown
## [YYYY-MM-DD HH:MM] <author> — <제목>

- verdict: adopted | archived | obsolete | needed | maybe | not-needed | lesson
- why: <1–3줄 — 근거>
- discarded alternatives: <버린 대안 — 없으면 생략>
- path delta: <Suggested path(legacy: Steps) 대비 실제로 간 경로와 이탈 이유.
  `action:work` archive 엔트리에서는 필수 — 그대로 갔으면 "as planned">
- refs: <관련 PLAN/PR/티켓 경로·URL — 없으면 생략>
- conversation: <scv/conversations/... 또는 scv/journal/... 링크 — 없으면 생략>
```

<!-- append entries below this line — never edit or delete existing ones -->

> 아래 5건은 **소급 재구성** 엔트리다. v0.22.0 에서 결정 로그 지점이 도입됐지만
> 당시 아카이브가 `action:work` 를 거치지 않아(수동 `git mv`) 엔트리가 남지 않았다.
> 내용은 각 `PLAN.md` · `ARCHIVED_AT.md` · `CHANGELOG.md` 에서 확인 가능한 범위로만
> 복원했고, 당시 기록이 없는 항목은 `unknown (retroactive)` 로 둔다.

## [2026-08-07 14:42] wookiya1364 — PLAN 문법 개편 (plan-grammar) archived

- verdict: archived
- why: PLAN 의 `Steps` 가 "1번 하고 2번 하고" 식 절차 지정이라 베테랑의 과지정
  실패가 문법에 구조화돼 있었다. 계획 문법을 "과업 + 가드레일 + 종료 조건 +
  검증 수단" 중심으로 바꾸고, `Suggested path` 는 계약이 아니라 제안임을
  명시했다. 병렬 힌트(`parallel_groups`)와 raw 인젝션 위생을 함께 넣었다.
  legacy `## Steps` PLAN 은 그대로 처리되도록 후방호환을 유지했다.
- path delta: unknown (retroactive)
- refs: scv/archive/20260807-wookiya1364-plan-grammar/PLAN.md

## [2026-08-07 14:42] wookiya1364 — adoption 단일화 + 표준 문서 7종 제거 archived

- verdict: archived
- why: greenfield(`--new`) 모드와 표준 문서 스캐폴딩 7종을 제거했다. 그 문서들은
  모델이 코드베이스에서 직접 도출 가능한 사실의 선제 스냅샷이라 존재 가치를
  증명한 적이 없다는 어블레이션 논리를 적용한 것이다. `action:sync` 가 기존
  프로젝트에서도 **백업 없이** 삭제하도록 했다 — git 이력을 복구 경로로 삼는
  의도적 결정. TEMPLATE_VERSION 2.0.0 (BREAKING).
- discarded alternatives: 백업 후 삭제 (git 이력이 이미 복구 경로이므로 중복)
- path delta: unknown (retroactive)
- refs: scv/archive/20260807-wookiya1364-adoption-only-doc-removal/PLAN.md

## [2026-08-07 14:42] wookiya1364 — 전면 기록화 (team journal + DECISIONS + TODO) archived

- verdict: archived
- why: feature 단위 검증은 완결적이지만 프로젝트 수준 맥락이 남지 않는 문제를
  풀었다. 작성자 귀속 `scv/journal/`(일·사용자 단위 파일 분리로 git 충돌 차단),
  단일 리포용 `scv/DECISIONS.md`, `scv/TODO.md` 를 도입하고 호스트 훅으로
  자유대화를 캡처하게 했다. redaction 은 휴리스틱이며 안전망이지 허가가 아님을
  문서에 명시했다.
- path delta: unknown (retroactive)
- refs: scv/archive/20260804-wookiya1364-team-journal/PLAN.md

## [2026-08-07 14:42] wookiya1364 — scv/routines 유지보수 루틴 레이어 archived

- verdict: archived
- why: "한 문장 프롬프트 루틴이 매일 돌며 유지보수를 자동화" 하는 실천을 SCV
  구조로 가져왔다. 루틴 1개 = md 파일 1개, frontmatter 5키(name/cadence/
  guardrails/exit/report) 필수, 본문은 절차 나열 금지(경로는 실행 에이전트가
  결정). **스케줄링은 SCV 가 소유하지 않는다** — 호스트(cron/CI)의 몫으로 두고
  SCV 는 정의 형식과 실행 프로토콜만 제공하기로 했다. 예시 7종 동봉.
- discarded alternatives: SCV 가 자체 스케줄러를 갖는 안 (호스트 책임 경계 침범)
- path delta: unknown (retroactive)
- refs: scv/archive/20260807-wookiya1364-routines/PLAN.md

## [2026-08-07 14:42] wookiya1364 — 가이던스 어블레이션 1단계 archived

- verdict: archived
- why: 프로토콜 md 에 결정론적 계약과 행동 코칭이 섞여 있어 코칭의 가치를 측정할
  수단이 없었다. `<!-- SCV:GUIDANCE -->` 마커 규약 + 주입 시점 필터
  (`SCV_GUIDANCE=full|minimal`)를 만들어 "지우고 → 측정하고 → 되살리는" 체계를
  갖췄다. 판정 기준은 "삭제해도 산출물의 형식·경로·불변식이 변하지 않으면
  GUIDANCE". 목표 비율을 정하지 않고 결과만 측정해 보고했다(promote 27.3%,
  work 38.4%). 범위를 promote·work 2개로 한정한 것이 위험 통제의 핵심.
- discarded alternatives: 전체 14개 프로토콜 일괄 분류 (1단계 위험 과다 — 2단계로 이월)
- path delta: unknown (retroactive)
- refs: scv/archive/20260807-wookiya1364-guidance-ablation/PLAN.md

## [2026-08-11 10:49] wookiya1364 — 결정 로그 실작동 (실행 경로 복구 + 구현 델타 기록) archived

- verdict: archived
- why: v0.22.0 이 도입한 결정 로그가 이 저장소에서 엔트리 0건이었다 — 원인은
  필드 부족이 아니라 기록 지시가 도달하는 경로의 부재였고(아카이브 5건 전부
  수동 git mv, INDEX.yaml 부재가 확증), 그래서 "필드 추가"가 아니라 "실행 경로
  복구 → 그다음 기록 강화" 순서로 뒤집었다. 앞으로 깨면 안 되는 것: work.md 에
  CONTRACT 문장을 추가할 때마다 test-guidance.sh 의 work.min.md 생존 배열에
  앵커를 **수동 등록**해야 한다. run-dry [19a] 는 스크립트 호출과 컬럼0
  frontmatter 만 보고 [19b] 는 에이전트를 실행하지 않으므로, 그 배열이
  오분류를 잡는 유일한 수단이다.
- discarded alternatives: ARCHIVED_AT.md 확장(work.sh heredoc + 배포 템플릿
  전파가 딸려옴) · --reason 에 델타 싣기(reason 이 따옴표 없이 YAML 에 보간됨)
  · archive 폴더 신규 파일(deck·PR 어느 쪽도 읽지 않는 소비자 없는 산출물)
  · new invariants 별도 필드(기존 why 의 부분집합)
- path delta: Suggested path 9단계의 뼈대는 그대로 갔으나 4곳이 달라졌다.
  (1) 5단계에서 drift-detect 호출을 GUIDANCE 블록 안에 넣었다가 계획 자신의
  가드레일 위반임을 발견해 CONTRACT 로 옮겼다 — minimal 투영에서 호출이 사라져
  [19a] 호출 시퀀스 diff 가 깨지는 상태였다. (2) 적대 검증이 Step 0 의 unknown
  지시가 무조건임을 잡아내, 같은 대화에서 구현 후 아카이브하는 경로까지 델타를
  버리게 되는 것을 조건부로 고쳤다. (3) 같은 검증에서 nested 모듈 호출이 exit 2
  로 실패함이 드러나 PROMOTE_DIR 우회를 문안에 넣었다(계획에 없던 항목).
  (4) "scope 없으면 건너뛰라"는 예외를 GUIDANCE 에서 CONTRACT 로 올렸다 —
  예외만 minimal 에서 증발하면 (1)의 실패가 부호만 뒤집혀 재발한다. 공통 원인은
  CONTRACT/GUIDANCE 경계가 "지시의 성격"이 아니라 "그 줄이 사라졌을 때 무엇이
  깨지는가"로 결정된다는 점을 편집 중에 반복해서 놓친 것이다.
- refs: scv/archive/20260807-wookiya1364-decision-log-activation/PLAN.md

## [2026-08-11 12:07] wookiya1364 — 구현 원칙 4종 (재활용·최소구현·모듈분리·장기관점) archived

- verdict: archived
- why: work·codegen 은 "무엇을 만들지"(PLAN)와 "무엇이 통과해야 하는지"(TESTS)는
  계약으로 갖고 있었지만 "어떻게 만들지"의 기본값이 없어, 같은 원칙을 매 계획
  Guardrails 에 반복해 쓰거나 아예 빠뜨렸다. 4종을 Core 기본값으로 박되 PLAN
  Guardrails 가 항상 우선하게 해 프로젝트 정책을 덮어쓰지 않게 했다. 앞으로 깨면
  안 되는 것: 원칙 문안을 고칠 때 run-dry [16] 과 test-guidance 의 work.min.md
  배열 앵커가 **리터럴로** 일치해야 한다. 백틱 하나 차이로 앵커가 조용히
  무력화된다 (이번에 실제로 겪음).
- discarded alternatives: 프로젝트 로컬 정책 파일(scv/PRINCIPLES.md — 0.22.0 의
  표준문서 7종 제거 결정과 충돌하고 파일 없는 프로젝트엔 무효) · PLAN 템플릿
  Guardrails 예시만 두기(매 계획 반복, 실효성 낮음) · 하위호환 원칙 포함(SCV
  자신의 광범위한 후방호환과 층위 충돌 — 보류) · 데드코드 루틴 신설(이미 존재)
- path delta: Suggested path 6단계의 순서는 그대로 갔으나 두 번 되돌아갔다.
  (1) 원칙 문안을 사용자에게 승인받은 preview 와 다르게 써서, 회귀 앵커 5개가
  실제 문자열과 어긋났다 — preview 문안으로 되돌려 맞췄다. (2) 그 불일치를 처음
  확인할 때 grep 과 echo 를 AND 로 이어 검사해 실패가 삼켜졌다. 이 세션 셸이
  zsh 라 set -e 가 AND 목록의 좌변과 루프 본문에서 bash 처럼 발동하지 않는다.
  TESTS.md 의 실행 블록을 bash -euo pipefail 명시 호출 + 검사마다 fail 분기를
  붙인 형태로 바꿔, 대화형 셸이 무엇이든 게이트가 서게 했다. 계획 단계에서
  예상하지 못한 항목이며, SCV 의 다른 TESTS.md 에도 같은 위험이 있다.
- refs: scv/archive/20260811-wookiya1364-implementation-principles/PLAN.md

## [2026-08-12 09:14] wookiya1364 — 쉬운 말 먼저 (사용자 대상 출력 기본 규칙) archived

- verdict: archived
- why: 어떤 언어로 말할지는 정해져 있었지만 얼마나 쉽게 말할지는 없었다. 그래서
  계획과 보고가 길고 어려워졌고, 이해되지 않은 계획은 승인 자체가 불가능하다.
  앞으로 깨면 안 되는 것: 문구는 13개 파일에서 동일해야 한다. 회귀 가드가
  누락과 불일치를 잡지만, 문구를 고칠 때는 13곳을 함께 고쳐야 한다.
- discarded alternatives: 공통 블록 토큰 신설(각 파일에 토큰을 적어야 하므로
  파일 수는 그대로고 빌드 장치만 늘어남) · 설명이 많은 액션에만 넣기(가끔
  적용되는 규칙은 없는 규칙보다 나쁘다) · GUIDANCE 마커로 감싸기(1단계 범위가
  promote·work 외 마커를 금지)
- path delta: 계획은 "프로토콜 13개"라고 썼는데 실제 파일은 15개였다. 나머지
  둘(set-models·update)은 Language preference 자체가 없는 어댑터 소유 스텁이라
  대상에서 제외했고, 회귀 가드에 그 제외를 명시적으로 고정했다. 또 report.md 는
  해당 절이 파일 끝이라 뒤따르는 헤딩이 없어 삽입 방식과 동일성 비교 양쪽에
  예외 처리가 필요했다 — 문구 비교를 끝 빈 줄 무시로 바꿔 해결했다.
- refs: scv/archive/20260812-wookiya1364-plain-language/PLAN.md

## [2026-08-12 15:07] wookiya1364 — 계획 없는 구현 PR 을 CI 가 막는다 (프로버넌스 게이트)

- verdict: adopted
- why: 세 저장소를 실제로 재 보니 "계획 없이 구현만 올라온 PR" 을 막는 장치가
  하나도 없었다. 계획 문서를 보는 워크플로가 아예 없고, check-frontmatter.sh 는
  CI 에서 실제 저장소를 검사하지 않으며, 검사 대상 glob 이 scv/promote 하나뿐이라
  work 가 아카이브를 먼저 하고 PR 을 여는 정상 경로에서는 볼 것이 없었다.
  코드를 바꾸는 PR 에 아카이브된 계획을 요구하는 쪽을 택했다 — 대표님이 막고 싶어
  한 것이 바로 "플러그인 안 쓰고 그럴듯하게 구현만 올리는" 경로이기 때문이다.
  게이트는 branch-flow.yml 안에 넣는다. 세 저장소에서 경로 필터 없이 모든 PR 에
  도는 유일한 워크플로이고, 그 체크가 이미 required_status_checks 에 올라가 있다.
- discarded alternatives:
  - 계획이 있을 때만 스키마 검사 (약한 안): 거짓 실패는 거의 없지만 막고 싶어 한
    경로가 그대로 열려 있어 목적을 달성하지 못한다.
  - 경고만 하고 막지 않기: 한동안 관찰한다는 장점은 있으나, required_status_checks
    를 이미 켠 마당에 게이트만 무력한 상태로 두는 것은 앞서 진단한 "초록이지만
    망가진 상태" 를 하나 더 만드는 셈이다.
  - 새 워크플로 파일로 분리: 경로 필터 없이 모든 PR 에 돌게 만들고 세 저장소
    ruleset 에 다시 필수 등록해야 한다. branch-flow.yml 은 그 두 조건을 이미
    충족하므로 새 파일을 만들 이유가 없다.
  - 게이트 파서를 새로 작성: lib/yaml.sh 의 yaml_get_list 가 flow/block 두 형식을
    이미 처리한다(실제 계획 8 개 중 7 개가 flow 형식). 새로 쓰면 그 지원을 잃는다.
- refs: scv/promote/20260812-wookiya1364-ci-provenance-gate/PLAN.md

## [2026-08-12 17:05] wookiya1364 — scv 명령 호출을 기계적으로 강제한다 (가드 훅 + 문서 정합)

- verdict: adopted
- why: 배포된 플러그인은 강제가 0 이다. 전부 설명문이고 모델이 안 쓰기로 고르면
  그만이다. PreToolUse 가드 훅으로 실제 거부가 가능하다는 것을 Codex 에서 재현해
  확인했고(파일이 안 만들어짐), SCV 자체 문서가 "Codex 는 안 된다"고 적어놓은 것이
  틀렸다는 것도 확인했다. 자기 차단은 영수증으로 푼다 — 호스트가 발생시키는
  이벤트로 발급하므로 모델이 위조할 수 없다. 대표님이 전체(Rule A + Rule B 둘 다
  기본 켜기)를 요구했고, 그러려면 오탐이 0 이어야 하므로 영수증 인정 범위를 15 개
  명령 전부로 넓힌다.
- discarded alternatives:
  - Rule A 만 켜고 Rule B 는 opt-in (원래 권고안): 오탐 위험은 낮지만 계획 없이
    코드만 고치는 경로가 열려 있다. 대표님이 전체를 요구해 기각.
  - Rule B 의 "status: in_progress 계획이 있으면 허용" 조건을 튜닝: 삭제로 바꿨다.
    work.sh 가 status 를 아예 안 써서 정상 작업 중에도 거짓이고(이 저장소 아카이브
    8 개 중 5 개가 아직 planned), PLAN.md 가 Rule B 면제·Rule A 수정허용이라 모델이
    한 줄 고쳐 스스로 발급하는 토큰이었다.
  - 영수증을 {work, codegen} 으로 좁게 유지: 명령이 도는데도 막히는 경우가 5 개
    생긴다. 그중 help.md:60 은 프로젝트 첫 사용을 벽돌로 만든다.
  - 빠른 경로(PROMOTE.md §1.6) 삭제: work.sh 에 --fast 를 붙여 명령으로 만드는 쪽을
    택했다. 추가만 하므로 기존 CI 단언 13 개가 그대로 통과한다.
  - 일관성 테스트를 core/tests/ 에 두기: 그 디렉터리는 배포되고 해시 고정되며,
    test-host-neutral.sh 의 금지 문자열 '/scv:' 를 검사기가 자기 안에 포함하게 돼
    자기 테스트에 걸린다. 저장소 루트 tests/ 로.
  - 토큰 allowlist 로 예외 처리: "via action:promote or by hand" 가 면제돼버린다.
    명령 토큰의 존재는 위반과 양의 상관이다. 명시적 file:line 앵커로.
  - 가드를 fail-closed 로: 호스트가 이미 그 경로에서 열린 채 실패하므로 적대적
    강도는 거의 안 오르는데, 가드 버그 하나가 모든 프로젝트의 모든 쓰기를 벽돌로
    만든다. 규칙에 명시적으로 걸린 경우만 닫는다.
- refs: scv/promote/20260812-wookiya1364-forced-invocation-guard/PLAN.md

## [2026-08-13 11:20] wookiya1364 — 데크를 다크 전용으로 재설계하고 다이어그램을 읽히게 만든다

- verdict: adopted
- why: 대표님이 데크를 "쓸 엄두가 안 난다" 고 했고, 재보니 다이어그램이 자연 크기의
  절반(배율 0.483)으로 찌그러져 16px 글자가 7.7px 로 나오고 있었다. 색 문제로 접수됐지만
  가장 큰 원인은 크기였다. 색은 promote.md 가 모델에게 붙여넣게 한 팔레트 한 줄이
  렌더러를 이기고 SVG 에 구워져서, 라이트·다크 양쪽 다 깨져 있었다. 대표님 자신의
  DesignSystem 토큰과 크롬을 이식하고 다크 전용으로 간다.
- discarded alternatives:
  - 라이트·다크 둘 다 제대로 고치기: 대표님 deck 스킬이 "dark 테마" 로 못 박고 있어
    기각. 화면은 다크 하나, 종이만 라이트로.
  - 인쇄 포기: 대표님 덱은 인쇄를 안 하지만 SCV 데크는 PR 옆 archive/ 에 놓이고
    리뷰어가 인쇄한다. @media print 는 화면에서 도달 불가능하므로 대표님이 거부한
    "독자가 고를 수 있는 두 번째 팔레트" 와 다른 물건이다.
  - promote.md 의 작성 지시문에서 팔레트 고치기: 7 곳을 고쳐야 하고 새로 만드는
    계획만 고쳐지며 기존 아카이브는 영원히 깨진 채로 남는다. 그리고 그 지시문이
    존재하는 이유인 GitHub 렌더링이 회귀한다.
  - 라이트·다크 SVG 두 벌 굽기: 31.6KB SVG 가 두 배가 되고 크롬을 두 번 띄워야 하며
    test-deck-static-mermaid.sh 의 embedded diagrams=1 계약을 깬다.
  - CSS !important 로만 덮기: 실험으로 기각. 특이도 (1,3,1) + !important 도 rect 의
    인라인 style="fill:#FFE082 !important" 를 못 이겼다. 인라인 속성 제거만이 이긴다.
  - 중립색 primary: 조사팀 권고였으나 대표님이 "장미색으로 해라, 공개제품이여도
    괜찮다" 고 확인. 다만 원본은 글자로 2.50:1 이라 같은 색상에서 밝기만 올린
    글자용(#fc7184, 7.39:1)을 따로 둔다.
  - Inter 폰트 임베드: 한글이 없어 한 문장 안에서 글꼴이 갈린다. 한글까지 넣으면
    121KB 파일이 3~7 배로 붓는데 promote 마다 커밋된다. 시스템 스택으로.
- refs: scv/promote/20260813-wookiya1364-deck-redesign/PLAN.md

## [2026-08-14 12:10] wookiya1364 — 승격 대기 판정과 벤더 게이트

- verdict: adopted
- why: 두 곳 다 "초록인데 망가져 있던" 것이고 사람이 손으로 때워서 넘어갔다. 대기
  판정은 자작 조건을 세 번째로 만드는 대신 머지를 결정하는 주체(GitHub 의
  `mergeStateStatus`)에게 묻는다. 벤더링은 금지가 아니라 선언으로 만든다 — Core
  계약이 바뀌면 봇이 못 따라오는 경우가 실제로 있다.
- discarded alternatives:
    - `mergeStateStatus == CLEAN` 하나만 요구: 반대쪽 함정. 건너뛴 매트릭스
      자리표시자가 rollup 을 계속 `UNSTABLE` 로 붙잡아 아무것도 머지되지 않는다.
      그래서 조건이 셋이다(실패 없음 · 대기 없음 · `BLOCKED` 아님).
    - 대기 시간만 늘리기(120초 → 900초): 개수 세기가 틀린 것이므로 더 오래 세도
      같은 답이 나온다. 실제로 count 는 3초 만에 1이 됐다.
    - 자리표시자 이름을 걸러내기: GitHub 의 보고 형식에 의존하게 된다. 형식이 바뀌면
      조용히 옛 버그로 돌아간다.
    - 손 벤더링을 완전 금지: Core 계약이 바뀌면 봇의 자동 벤더링이 실패한다.
      막다른 길이 된다.
    - 문서로만 규정하기: 0.25.0 과 0.26.0 에서 같은 일이 반복됐다. 기계가 잡지
      않으면 다음에도 같은 자리에서 같은 실수를 한다.
    - `[no-vendor: ]` 같은 새 표지 형식: 기존 `[no-plan: <이유>]` 와 모양을 맞춘다.
      배울 관례를 둘로 늘리지 않는다.
    - 워크플로 블록을 문자열로 검사: 이 블록은 두 번 다 문장으로는 맞게 읽혔다.
      틀린 건 특정 입력에서의 동작이므로 블록을 잘라내 그대로 실행한다.
    - 게이트 테스트를 스텁 diff 로: 검증 대상에 diff 를 읽는 방식이 포함된다.
      스텁은 git 이 아니라 내가 이해한 git 을 검증하게 된다.
    - 래퍼 워크플로 스텝을 같은 릴리스에 함께 넣기: 새 스크립트가 벤더링되기 전이라
      CI 가 "파일 없음"으로 빨개진다. Core → 봇 동기화 → 래퍼 순서로 나눈다.
- refs: scv/promote/20260814-wookiya1364-release-machinery/PLAN.md

## [2026-08-14 12:40] wookiya1364 — 승격 대기 판정과 벤더 게이트 archived

- verdict: archived
- why: 승격의 머지 시점 판정을 자작 조건에서 GitHub 의 `mergeStateStatus` 로 옮겼다.
  단 그 값 하나로는 부족하다 — 건너뛴 매트릭스 자리표시자가 rollup 을 `UNSTABLE` 로
  붙잡으므로 세 조건(실패 없음·대기 없음·`BLOCKED` 아님)이 함께 성립해야 한다.
  벤더링은 `[manual-vendor: <이유>]` 선언 없이는 봇 브랜치와 릴리스 체인에서만
  통과한다. 앞으로 깨지면 안 되는 것: 릴리스 체인과 봇 브랜치는 어떤 게이트도 막지
  않는다. 막히면 모든 릴리스가 선다.
- path delta: as planned. 다만 계획에 없던 두 가지를 구현 중에 발견해 고쳤다 —
  워크플로 `run:` 블록 주석에 넣은 매트릭스 표기를 Actions 가 치환한다는 것(주석에서
  제거), 그리고 게이트 테스트 픽스처의 `mkrepo` 가 명령 치환 안에서 돌아 카운터
  증가가 버려진다는 것. 후자는 모든 픽스처가 같은 디렉터리를 덮어써서 8개 게이트가
  건강하다고 잘못 보고되게 만들었다. 이름을 인자로 바꿔 고정했다.
- refs: scv/archive/20260814-wookiya1364-release-machinery/PLAN.md

## [2026-08-18 10:30] wookiya1364 — sync 자동화와 가드 실효 회복

- verdict: adopted
- why: sync 의 `.scv-backup` 은 같은 스크립트의 은퇴 패스가 이미 부정하는 복구
  경로다("git history is the recovery path") — 사본 대신 더티 거부로 바꾼다.
  "update 하면 자동 최신화"는 update 안에서는 불가능하므로(버전별 플러그인 캐시:
  update 시점의 sync 는 옛 payload 로 돈다) 다음 액션이 스탬프 격차를 스스로
  메운다. 가드 버그 5건은 문서를 먼저 사실대로 고쳐 배포했고 이번에 동작을 고친다.
- discarded alternatives:
    - update 액션이 sync 를 직접 호출: 리로드 전에는 새 payload 에 손이 닿지
      않아 옛 템플릿을 다시 깔고 "최신화 완료"라고 찍는다. 초록인데 틀린 것.
    - 백업을 남기되 위치만 개선: 추적 안 되는 사본이 계속 쌓이고, git 이 이미
      이전 내용을 더 잘 보여준다. 파일 안에 복구 경로 답이 두 개인 상태 지속.
    - 더티 파일도 백업 후 덮어쓰기: 사용자가 눈치 못 채는 소실 경로. 거부하고
      이름을 말하는 쪽이 정직하다.
    - pre-2.x 레거시까지 자동 마이그레이션: 2.0.0 은퇴 패스가 사용자 문서 7종을
      삭제하는데 프로토콜은 삭제 전 DECISIONS.md 이관 제안을 요구한다. 자동
      실행은 그 대화를 건너뛴다. 2.x→2.y 만 자동.
    - 가드 저장소 사용 불가를 fail open 으로: 모델이 Bash 로 저장소 권한을 부술
      수 있으므로 fail open = 가드 해제. 닫힌 채 사유만 정직하게 바꾼다.
    - SCV_GUARD_SCRIPTS 를 정규식/글로브로: 고정 문자열 비교의 단순함을 잃고
      이스케이프 버그 표면이 생긴다. 콜론 분해 + 항목별 기존 비교가 최소 변경.
    - T21 을 아카이브된 계획 문서로 재지정: 문서는 또 이동한다. 스크립트 둘을
      직접 비교하면 조건 없이 항상 돈다.
- refs: scv/promote/20260818-wookiya1364-sync-autopilot/PLAN.md

## [2026-08-18 14:20] wookiya1364 — sync 자동화와 가드 실효 회복 archived

- verdict: archived
- why: sync 의 복구 경로를 git 하나로 통일했다 — 사본 디렉터리 대신, git 이 되살릴
  수 없는 파일은 이름을 불러 거부한다. 판정은 `git status` 가 아니라 HEAD 와의
  내용 비교다: status 는 심링크와 assume-unchanged 에서 거짓말을 하고, 실제로
  심링크 관통 덮어쓰기로 저장소 밖 파일이 파괴되는 것을 적대검증이 재현했다.
  낡은 템플릿은 액션 시작 시 자동으로 메워지되 위로만 간다. 거부가 하나라도 있으면
  스탬프는 전진하지 않는다 — 전진시키면 이주가 완료된 척하며 영원히 재시도가 없다.
  앞으로 깨지면 안 되는 것: 스탬프는 게이트다. 거부와 스탬프 전진이 공존하면 자동
  최신화 전체가 거짓 수렴한다.
- path delta: 계획 경로대로 갔으나 적대검증이 설계 셋을 바꿨다. (1) 더티 판정을
  상태 조회에서 HEAD 내용 비교로 — 계획은 `git status --porcelain` 을 명시했지만
  그 방식은 심링크·assume-unchanged 를 통과시킨다. (2) 스탬프를 거부-무전진
  게이트로 — 계획에는 없던 수렴 조건이다. (3) 은퇴 문서 삭제에 거부를 넣었다가
  되돌렸다 — 기록된 사용자 결정(무백업 삭제, 프로토콜의 사전 이관 제안)과 충돌해서,
  규칙 주석에 예외를 명시하는 것으로 답했다. 그리고 재귀 가드를 프로세스 트리
  전체로 export 했다 — 액션 하나가 헬퍼마다 검사를 반복하고 있었다.
- refs: scv/archive/20260818-wookiya1364-sync-autopilot/PLAN.md

## [2026-08-18 14:50] wookiya1364 — 회귀 계약 보수 — 성립 불가 4건의 내구성 있는 재표현

- verdict: adopted
- why: 영원히 빨간 아카이브 4건(커밋 전 상태 단언 3 + 부재 스크립트 1)을 보수
  슬러그 하나가 supersede 한다. 기능은 넷 다 살아 있으므로 검증을 버리지 않고
  내구성 있는 형태로 옮긴다 — 대표님 선택.
- discarded alternatives:
    - 후속 없이 4건 obsolete 마킹: 회귀는 초록이 되지만 살아 있는 기능 4개의
      검증이 사라지고, obsolete 의미("더 이상 유지 안 함")와 어긋난다.
    - 그대로 두기: 매번 "기존 4건 무관"을 확인해야 하고, 진짜 회귀가 그 사이에
      섞이면 놓치기 쉽다.
    - 슬러그 4개로 각각 대체: 아카이브 4개가 늘어나는 비용 대비 이득 없음 —
      네 계약이 한 파일에 들어간다.
    - 아카이브 TESTS.md 본문 직접 수정: 프로토콜 금지. frontmatter 3필드
      supersede 경로가 허용된 유일한 길이다.
- refs: scv/promote/20260818-wookiya1364-regression-contract-repair/PLAN.md

## [2026-08-18 15:20] wookiya1364 — 회귀 계약 보수 archived

- verdict: archived
- why: 영원히 빨간 아카이브 4건을 보수 슬러그 하나가 supersede 했다. 네 기능의
  검증은 내구 형태(내용 존재·투영 생존·실존 스위트 호출)로 이어지고, 옛 4건은
  frontmatter 3필드만으로 obsolete 처리됐다(본문 md5 불변 확인). 내구성은
  직접 증명했다: 동일 내용을 미커밋 트리와 전부-커밋 트리에서 실행해 동일 판정.
  앞으로 깨지면 안 되는 것: TESTS 의 How-to-run 은 트리 내용에만 의존한다 —
  커밋 상태 단언이 들어오는 순간 그 계약은 아카이브되며 죽는다.
- path delta: as planned. 다만 구현 중 다섯 번째 자기함정 테스트를 만들 뻔했다 —
  PROMOTE.md 에 넣은 규칙 문장의 "the uncommitted working tree" 가
  test-sync-dirty 의 카나리아 "uncommitted work" 와 부분 일치해서, 완전히 성공한
  덮어쓰기가 실패로 보고됐다. 카나리아 전부를 실문서에 나타날 수 없는
  CANARY-*-9f3a 토큰으로 바꿨다. 그리고 ci-provenance-gate 의 아카이브 status 가
  done 이 아니라 planned 였다(당시 절차 누락의 흔적) — 마킹 스크립트가 done 만
  바꾸다 걸려서 발견했고, status 무관 치환으로 처리했다.
- refs: scv/archive/20260818-wookiya1364-regression-contract-repair/PLAN.md

## [2026-08-18 16:40] wookiya1364 — effort governor — 작업 무게에 맞춘 자동 실행 조절

- verdict: adopted
- why: 가벼운 작업이 ultra 세션에서 낭비되는 문제를, 사용자 다이얼을 건드리지
  않고 실행 방식으로 푼다. 판정은 아카이브 14건 백테스트를 통과한 3규칙(13/14,
  과소 1·과대 0)만 싣고, 6레벨은 밴드×단계의 결정적 격자로 배치한다. 기본 auto
  (개입 0)는 대표님이 객관식으로 확정.
- discarded alternatives:
    - 권고 한 줄만(advisory): 대표님이 기각 — "켜나마나". 보고 취소하고 다시
      실행하는 왕복이 절약분보다 비싸다.
    - 세션 다이얼 자동 변경: 두 호스트 모두 모델에게 권한이 없고, 있어도
      사용자 소유가 맞다.
    - 시나리오 수·Guardrails 수 기반 판정: 백테스트가 기각 — 0시나리오 heavy
      4건, 21시나리오 standard 1건, guardrails 는 역상관.
    - light 밴드 예측: 실측 0건. 지어낸 문턱은 비싼 방향 미스가 된다.
    - raw≥10000B 를 orchestration 규칙으로: 이웃과 1,140B 차 단일점 적합 —
      규칙 대신 승급 장전 힌트(2-of-3)로 강등.
    - 6레벨을 각각 확률 예측: 검증 불가능한 문턱 5개를 지어내는 일 — 격자
      (결정적) + 사다리(실측 신호)로 전 레벨 도달을 보장하는 쪽이 정직하다.
- refs: scv/promote/20260818-wookiya1364-effort-governor/PLAN.md

## [2026-08-18 17:30] wookiya1364 — effort governor archived

- verdict: archived
- why: 판정은 스크립트(결정적 3규칙, 백테스트 13/14), 집행은 프로토콜(밴드×단계
  격자·상향 승급), 통제는 사용자(auto|ask|off + frontmatter 선언 + 그 자리
  한마디). 세션 다이얼은 끝내 건드리지 않는다 — 절약의 지배항은 오케스트레이션
  억제였다. 앞으로 깨지면 안 되는 것: standard 밴드에서 팬아웃 금지, 검증 중
  강등 금지, off 의 완전 무동작.
- path delta: as planned — 그리고 이 계획 자체가 거버너의 첫 판정 대상이었다.
  heavy(armed) 판정에 따라 팬아웃 대신 단일 강검증으로 갔고, 위임 에이전트
  스폰이 두 번 무산되자(산출물 0) 검증을 인라인으로 직접 수행했다. 그 검증이
  결함 3건을 잡았다: CRLF 가 frontmatter 신호를 숨기고(비싼 방향 미스), raw
  경로 순회가 저장소 밖 파일을 계측하고(20KB 실증 — 픽스처에 scv/raw 가 없어
  우연히 안전해 보였던 것), 무효 선언이 소리 없이 사라졌다. 셋 다 수정 후
  T10 으로 고정.
- refs: scv/archive/20260818-wookiya1364-effort-governor/PLAN.md

## [2026-08-18 16:20] wookiya1364 — .env.example.scv 자동 최신화 — root 불가침의 명명된 예외

- verdict: adopted
- why: 옛날에 hydrate 한 프로젝트가 SCV_EFFORT_MODE 같은 새 .env 옵션의 문서
  블록을 영영 못 받는 전파 공백. 예시 파일은 실사용 설정(.env)과 분리돼 있어
  손실 표면이 작고, 0.28.0 의 HEAD 대조·DIRTY 거부 장치를 그대로 재사용하면
  "git 이력이 유일한 복구 경로" 결정과도 일관된다. 무조건 최신 + autosync
  자동 전파, 별도 마이그레이션 명령 없음.
- discarded alternatives:
  - /scv:help 진단이 구버전을 감지해 갱신 안내만: 발견 문제는 해결 못 하고
    사용자 행동에 의존 — 강제 마이그레이션 결정에 미달.
  - sync 가 차이를 감지해 비파괴 공지만: 같은 이유로 기각.
  - 있는 파일만 갱신(부재 시 방치): 삭제로 예외를 회피하는 경로가 열리고
    "무조건 최신" 결정과 어긋남 — 재생성으로 확정.
  - 이 파일만 스탬프 예외 전진(거부 시 조용히 넘어감): 거부가 재시도되지 않아
    낡은 파일이 영영 방치되는 false-convergence — 0.28.0 이 막은 바로 그 구멍.
- refs: scv/promote/20260818-wookiya1364-env-example-autorefresh/PLAN.md

## [2026-08-18 16:40] wookiya1364 — env-example-autorefresh archived

- verdict: archived
- why: sync 가 루트 .env.example.scv 를 최신 템플릿으로 갱신한다 — root 불가침의
  단 하나 명명된 예외. 새 코드는 정책 case 한 줄과 process_template_file 호출
  하나뿐, 거부·재생성·심볼링크 스킵·스탬프 게이트는 전부 기존 장치가 그대로
  일했다. 앞으로 깨지면 안 되는 것: .env 불가침, 예외의 단일성(다른 루트 파일
  확장 금지), 거부 시 스탬프 미전진.
- path delta: as planned — Red 13건 → Green 1회 반복 23/23. 누적 회귀에서
  sync-autopilot 계약이 러너 안에서만 붉었고, 원인은 이 변경이 아니라
  regression.sh 가 scv_init_paths 를 타며 export 한 SCV_AUTOSYNC_RUNNING=1 이
  자식 시나리오로 누수되는 기존 결함(오염 환경 주입으로 10/11 재현, 깨끗한
  환경 21/21). regression 으로 트리아지, 러너 수정은 후속 플랜.
- refs: scv/archive/20260818-wookiya1364-env-example-autorefresh/PLAN.md
## [2026-08-18 17:05] wookiya1364 — 회귀 러너의 autosync 가드 누수 — 시나리오는 깨끗한 환경에서 돈다

- verdict: adopted
- why: 러너가 재진입 방지용으로 export한 SCV_AUTOSYNC_RUNNING=1이 자식
  시나리오에 상속되어, autosync 훅을 검증하는 계약이 러너 안에서만 죽는다
  (오염 주입 10/11, 깨끗한 환경 21/21로 실증). 러너가 시나리오를 실행할 때
  그 내부 플래그 하나만 지우고 실행한다 — 결함이 있는 곳만 고치는 최소 수정.
- discarded alternatives:
  - 러너 + 스위트 양쪽 보강(test-autosync call()도 자체 정화): 스위트가
    호출자의 누수를 가리면 다른 곳의 같은 버그를 뒤늦게 발견한다 — 기각,
    맹점은 Risk로 기록.
  - scvroot.sh의 export 자체를 옮기거나 제거: 한 액션 안의 헬퍼 중복 체크
    방지라는 본래 목적이 유효하다 — 기각 (불변 조건 1).
- refs: scv/promote/20260818-wookiya1364-regression-runner-env-leak/PLAN.md

## [2026-08-19 09:20] wookiya1364 — regression-runner-env-leak archived

- verdict: archived
- why: 러너가 시나리오를 깨끗한 환경에서 돌린다 — 자기가 켠 재진입 방지 플래그
  하나만 지우고(env -u), 사용자 env·재진입 방지·--ci·스킵 그래프는 전부 그대로.
  수정은 regression.sh 실행 지점 한 곳(+헬퍼 추출), 스위트·scvroot는 무수정.
  앞으로 깨지면 안 되는 것: 시나리오 환경에 러너 내부 플래그 부재, 제거 대상의
  단일성(사용자 env 통과), 러너 자신의 1회 수렴.
- path delta: as planned — Red(T1 누수·T4 실계약 실패) → env -u 한 줄 수정으로
  Green 9/9. 검증 중 식별한 사실 하나: 누적 회귀를 플러그인 캐시 runner로
  돌리면 수정이 반영될 수 없다 — repo runner(core/scripts/regression.sh)로
  재실행해 11/11 복원을 확인했다. 이 구분은 앞으로도 러너 자체를 고치는
  플랜의 검증 함정이다.
- refs: scv/archive/20260818-wookiya1364-regression-runner-env-leak/PLAN.md

## [2026-08-21 10:58] wookiya1364 — 쉬운 말 2단계 — 답의 모양, 매 턴 전달, .env 스위치

- verdict: adopted
- why: 0812 의 "쉬운 말 먼저" 규칙은 문체 조언이라 답의 모양을 정하지 않았고,
  /scv:* 명령 안에만 있어 일반 대화에는 전달되지 않았으며, 어겨도 검사가 없었다.
  규칙을 "1~2문장 → 예시 → 코드값 금지 → 자세한 건 원하면" 의 답의 모양으로
  다시 쓰고, 매 메시지마다 도는 기록 훅이 요약을 모델에게 보여주며(Claude Code·
  Codex 모두 훅 stdout 을 컨텍스트로 넣는다 — 공식 문서 확인), SCV.md 안내를
  더한다. `.env` `SCV_PLAIN_LANGUAGE` 로 끌 수 있다 — 기본 on, off 만 꺼짐.
- discarded alternatives:
  - 명령 안에서만 규칙 유지(훅 주입 없음): 일반 대화가 그대로 빠진다 — 기각.
  - 훅 없이 루트 지침 파일 안내 한 줄만: SCV 가 CLAUDE.md/AGENTS.md 를 안
    건드리는 경계상 사용자가 직접 넣어야 해 전달이 보장되지 않는다 — 훅과
    병행(둘 다)으로 채택, 단독은 기각.
  - 코드값 전면 금지(다음 명령·생성 파일 경로까지 숨김): 명령 흐름이 느려진다
    — 기각. 설명은 쉬운 말, 필수 식별자는 요약 뒤에 그대로.
  - claude -p 자동 스모크를 회귀 스위트에 포함: 모델 호출이 느리고 흔들린다 —
    기각. 사람 판정 3건으로 닫는다.
  - Codex 래퍼 등록을 뒤로 미루기: 기각 — 양쪽 래퍼를 같은 웨이브에 켠다.
- refs: scv/promote/20260821-wookiya1364-plain-answers-enforcement/PLAN.md
- conversation: scv/conversations/20260821-103405-plain-answers-enforcement.md

## [2026-08-21 13:05] wookiya1364 — 쉬운 말 2단계 — 답의 모양, 매 턴 전달, .env 스위치 archived

- verdict: archived
- why: "쉬운 말" 규칙이 지켜지지 않던 세 원인을 한 번에 닫았다 — 규칙을 답의
  모양(먼저 1–2문장 → 예시 → 묻기 전 코드값 금지 → 자세한 건 원할 때)으로
  다시 쓰고(13개 프로토콜, 제목 유지·본문 동일), 매 턴 도는 기록 훅이 그 요약을
  stdout 으로 내 모델 컨텍스트에 넣으며(Claude Code·Codex 공식 문서 확인),
  SCV.md 안내와 `.env` `SCV_PLAIN_LANGUAGE`(기본 on, off 만 꺼짐)를 더했다.
  앞으로 깨지면 안 되는 것: 절 제목 불변(누적 회귀 T4), 13곳 본문 동일, 훅의
  비차단·journal 비오염, off 의 단일 의미, TEMPLATE_VERSION 동반 상승.
  사람 판정 3/3 통과(CHECK.md) — 단, 샘플 3건이지 자동 보장이 아니다.
- path delta: 거의 계획대로. 두 가지 이탈 — (1) `core/contracts/guard.md` 의
  예외 앵커 3개(줄 번호 기준)가 본문이 7줄 길어지며 어긋나 옮겼다(scope 밖 파일,
  기능 변경 아님; 줄 번호 앵커는 프로토콜을 늘릴 때마다 따라 움직여야 한다).
  (2) 누적 회귀 1건(deck-redesign)이 저장소 루트의 `.env` `SCV_LANG` 에 오염돼
  실패했다 — 치우니 통과. scv-core 자신은 `.env` 없이 두는 편이 안전하다.
  effort: orchestration 판정이었지만 단일 구현자 + 단일 검증으로 충분했다(승격 0).
- refs: scv/archive/20260821-wookiya1364-plain-answers-enforcement/PLAN.md
- conversation: scv/conversations/archive/20260821-103405-plain-answers-enforcement.md

## [2026-08-21 13:10] wookiya1364 — 쉬운 말 문장 수 스위치 — SCV_PLAIN_MAX_SENTENCES (기본 2)

- verdict: adopted
- why: "먼저 1–2문장" 의 2 가 고정돼 있어 팀마다 다른 선호를 담을 수 없다.
  `.env` `SCV_PLAIN_MAX_SENTENCES=<n>` 로 상한을 정하고, 없음/이상값은 2 —
  같은 0.31.0 판으로 함께 배송한다.
- discarded alternatives:
  - 줄 수 단위: 화면 폭에 따라 달라져 모델이 지킬 수 없다 — 기각, 문장 수로.
  - 어제 PR(#103)에 끼워 넣기: 이미 CI 중이라 그대로 머지하고 작은 후속 계획으로 —
    기각(별도 계획).
  - TEMPLATE_VERSION 2.4.0: 2.3.0 이 미출시라 같은 판 — 기각(어제 계약 T4 가 2.3.0 고정).
- refs: scv/promote/20260821-wookiya1364-plain-sentence-cap/PLAN.md
- conversation: scv/conversations/20260821-130311-plain-sentence-cap.md

## [2026-08-21 13:40] wookiya1364 — 회귀 러너의 경로 표시 누수 — 시나리오는 자기 scv 경로를 본다

- verdict: adopted
- why: 어제 보관한 plain-answers-enforcement 계약이 누적 회귀에서 처음 돌며
  러너 안에서만 T6(run-dry [19]) 실패 — 러너가 export 한 SCV_DIR·RAW_DIR·
  STATE_FILE·PROMOTE_DIR·ARCHIVE_DIR 가 시나리오의 임시 프로젝트에 상속된 탓.
  0818 의 SCV_AUTOSYNC_RUNNING 누수와 같은 자리·같은 방식(env -u)으로 러너만 고친다.
- discarded alternatives:
  - scvroot 의 export 제거: 한 액션 안의 헬퍼 중복 체크 방지가 유효 — 기각(0818 결정 유지).
  - 별도 PR 로 나중에: 그동안 누적 회귀가 1건 빨간불 — 기각, 같은 PR 에 함께.
- refs: scv/promote/20260821-wookiya1364-regression-runner-path-leak/PLAN.md

## [2026-08-21 13:55] wookiya1364 — 쉬운 말 문장 수 스위치 — SCV_PLAIN_MAX_SENTENCES (기본 2) archived

- verdict: archived
- why: "먼저 1–2문장"의 상한을 `.env` `SCV_PLAIN_MAX_SENTENCES=<n>` 로 정할 수
  있다 — 없음/이상값은 2, `off` 가 우선. 13개 프로토콜 본문에 한 문장(제목·앵커·
  동일성 유지), 훅은 숫자를 치환해 찍고(`1` 은 "one sentence"), 템플릿 두 곳 한 줄,
  TEMPLATE_VERSION 2.3.0 유지(같은 판). 앞으로 깨지면 안 되는 것: 양의 정수만
  유효, 기본 2, off 우선, 어제 계약의 앵커 `1–2 sentences` 는 기본값 출력에 남는다.
- path delta: as planned — guard.md 앵커 3개를 +2줄 옮긴 것까지 계획에 적힌
  대로. 동시 실행(테스트 블록 ∥ 누적 회귀)에서 git worktree 가 겹쳐 T4 가 한 번
  거짓 실패했다 — 단독 재실행으로 통과 확인. 무거운 검증 두 개는 같은 저장소에서
  동시에 돌리지 않는다.
- refs: scv/archive/20260821-wookiya1364-plain-sentence-cap/PLAN.md
- conversation: scv/conversations/archive/20260821-130311-plain-sentence-cap.md

## [2026-08-21 13:56] wookiya1364 — 회귀 러너의 경로 표시 누수 — 시나리오는 자기 scv 경로를 본다 archived

- verdict: archived
- why: 러너가 export 한 경로 표시 5개가 시나리오에 상속돼 임시 프로젝트 안 헬퍼가
  이 저장소의 scv/ 를 봤다 — 보관 계약이 run-dry 를 품으면 러너 안에서만 죽는
  조건. run_scenario_clean 이 자기 표시 6개(autosync 가드 + 경로 5개)만 빼고
  시나리오를 돌린다. 사용자 env 는 그대로. 앞으로 깨지면 안 되는 것: 제거 목록의
  단일성(러너 자신의 표시뿐), 러너 프로세스 자신은 표시를 유지.
- path delta: as planned. scvroot 가 표시를 더 export 하면 재발한다 — 목록이 두
  곳에 있다는 점은 Risk 로만 기록.
- refs: scv/archive/20260821-wookiya1364-regression-runner-path-leak/PLAN.md
- conversation: scv/conversations/archive/20260821-134035-regression-runner-path-leak.md

## [2026-08-21 14:35] wookiya1364 — run-dry 배치 가드 — 래퍼 투영에서도 TEMPLATE_VERSION 검사가 돈다

- verdict: adopted
- why: 0.31.0 의 run-dry [15q] 가 저장소 배치(루트 TEMPLATE_VERSION 복사본)를 전제해
  Claude 래퍼의 core-sync 검증이 실패, 봇 PR 이 안 열렸다. 루트 복사본이 있을 때만
  비교하고 없으면 통과 — 테스트는 페이로드 배치를 전제해야 한다.
- discarded alternatives:
  - 래퍼 투영을 바꿔 루트 복사본을 두기: 래퍼 두 곳을 고쳐야 하고 원인은 core 의
    단언이다 — 기각.
  - 단언 삭제: scv-core 안에서의 일치 검사는 가치가 있다 — 기각(조건부 유지).
- refs: scv/promote/20260821-wookiya1364-run-dry-layout-guard/PLAN.md

## [2026-08-21 14:55] wookiya1364 — run-dry 배치 가드 — 래퍼 투영에서도 TEMPLATE_VERSION 검사가 돈다 archived

- verdict: archived
- why: Core 의 테스트는 래퍼가 그대로 돌린다 — 저장소 배치(루트 TEMPLATE_VERSION
  복사본, `core/TEMPLATE_VERSION` 심볼릭 링크)를 전제한 단언 하나가 Claude 래퍼의
  core-sync 검증을 막았다. 루트 복사본이 있을 때만 비교하고 없으면 단일 복사본
  배치로 통과. 앞으로 깨지면 안 되는 것: 페이로드를 한 디렉터리에 펼친 배치
  (cp -RL, 부모에 TEMPLATE_VERSION 없음)에서 run-dry FAIL 0.
- path delta: as planned — 단, T2 하네스의 첫 판은 `cp -R` 이라 심볼릭 링크가
  끊겨 35건 거짓 실패했다(`core/TEMPLATE_VERSION → ../TEMPLATE_VERSION`); `cp -RL`
  로 역참조해야 래퍼 배치가 된다. 주석의 호스트 이름 한 단어도 host-neutral 검사에
  걸려 지웠다.
- refs: scv/archive/20260821-wookiya1364-run-dry-layout-guard/PLAN.md
- conversation: scv/conversations/archive/20260821-141947-run-dry-layout-guard.md

## [2026-08-21 16:05] wookiya1364 — 기록 훅의 바이트 자르기가 한글을 반으로 — journal 은 항상 온전한 UTF-8

- verdict: adopted
- why: on-stop.sh 의 tail -c 4000 이 한글 한 글자 중간에서 끊겨 일지 첫머리에 깨진
  바이트를 남기고, 편집기는 그 하나로 파일 전체를 잘못 읽었다(실제 프로젝트 실측:
  59KB 중 1곳). 캡 뒤 반쪽 시퀀스를 떨어낸다 — iconv -c(출력으로 판단), 없으면
  python3, 둘 다 없으면 원문.
- discarded alternatives:
  - 캡을 글자 단위로 다시 구현(awk/bash 로 UTF-8 경계 계산): 훅에 파서를 넣는 셈 —
    기각, 표준 도구로 떨어내는 쪽이 단순하다.
  - 캡 제거: 일지 비대화 — 기각.
- refs: scv/promote/20260821-wookiya1364-journal-utf8-tail/PLAN.md
- conversation: scv/conversations/20260821-154845-journal-utf8-tail.md

## [2026-08-21 16:20] wookiya1364 — 기록 훅의 바이트 자르기가 한글을 반으로 — journal 은 항상 온전한 UTF-8 archived

- verdict: archived
- why: 바이트 단위 캡(tail -c)은 멀티바이트 글자를 반으로 자른다 — 일지 첫머리의
  깨진 바이트 하나가 편집기에서 파일 전체를 깨진 것처럼 보이게 했다. 캡 뒤 반쪽
  시퀀스를 떨어낸다(iconv -c 는 바이트를 버리면 exit 1 → 출력으로 판단; 없으면
  python3; 둘 다 없으면 원문). 앞으로 깨지면 안 되는 것: 긴 다국어 답변 뒤 일지가
  유효한 UTF-8, 꼬리 생존, 비차단.
- path delta: as planned — 단, 첫 구현은 iconv 의 exit 1 을 실패로 보고 원문으로
  되돌려 테스트가 빨간불이었다. 실제 일지 4건(ai_tm_center 1, DMN-prototype 3)은
  반쪽 바이트(1·3·2·5개)만 지워 복구했다.
- refs: scv/archive/20260821-wookiya1364-journal-utf8-tail/PLAN.md
- conversation: scv/conversations/archive/20260821-154845-journal-utf8-tail.md

## [2026-08-21 16:50] wookiya1364 — PR·보고 첨부는 이번 슬러그 것만 — SCV_ATTACHMENTS_SCOPE (기본 slug)

- verdict: adopted
- why: PR·Slack 에 붙는 영상이 테스트 결과 폴더의 "마지막 실행" 전체라 남의 기능
  영상이 올라갔다(사용자 실측, 스크립트 확인). 기본을 이번 슬러그 것만으로 바꾸고
  `.env` `SCV_ATTACHMENTS_SCOPE=all` 로만 옛 동작. 0건이면 그 계획의 테스트를 한 번
  재실행해 이번 영상을 만든다. 보고는 `--slug`, 없으면 진행 중 계획 1개 추론,
  아니면 전부+알림.
- discarded alternatives:
  - 프로토콜 문구로만 "PR 직전에 슬러그 spec 재실행" 지시: 모델이 잊으면 그대로
    재발 — 기각, 스크립트가 결정론적으로 거른다.
  - 0건이면 첨부 없이 알림만: 영상 없는 PR 이 생긴다 — 기각(사용자 선택: 재실행).
  - 0건이면 예전처럼 전부: 지금 불편의 원인 — 기각.
  - 보고는 `--slug` 필수: 명령이 길어진다 — 기각, 추론 + 안전 폴백.
- refs: scv/promote/20260821-wookiya1364-slug-scoped-attachments/PLAN.md

## [2026-08-21 17:40] wookiya1364 — PR·보고 첨부는 이번 슬러그 것만 — SCV_ATTACHMENTS_SCOPE (기본 slug) archived

- verdict: archived
- why: 첨부는 폴더가 아니라 계획을 따른다 — 기본 slug 범위(경로에 슬러그 포함),
  0건이면 그 계획의 How-to-run 을 한 번 재실행, 보고는 --slug/진행 중 계획 1개 추론/
  전부+알림 폴백, `all` 로만 옛 동작. 공통 로직은 lib 한 곳. 앞으로 깨지면 안 되는
  것: all 모드 = 옛 출력 그대로, 재실행은 1회·타임아웃·dry-run 제외, 업로드·보관
  정책 불변.
- path delta: as planned — 두 가지 덤. (1) run-dry 의 옛 pr-helper 픽스처(일반 파일명)는
  명시적 all 로 돌리고 slug 기본값 단언 4개를 더했다. (2) collect-artifacts 의 emit 이
  빈 슬롯(스크린샷 없음)에서 set -e 로 중단돼 영상을 못 내던 잠복 결함을 발견·수정 —
  새 테스트가 그 경로를 처음 밟았다. lib 의 필터 함수도 `read` 의 EOF 반환값 때문에
  set -e 호출자에서 죽어 `return 0` 을 명시했다.
- refs: scv/archive/20260821-wookiya1364-slug-scoped-attachments/PLAN.md

## [2026-08-24 09:49] wookiya1364 — 설정 파일은 항상 있고, 모든 키가 보인다

- verdict: adopted
- why: 0.32.0 이 설정 파일 생성을 사람 몫으로 남겨 업데이트해도 파일이 안 생기고, .env 가 비었던 사람은 빈 파일을 받아 무엇을 설정할 수 있는지 몰랐다(팀 피드백). 액션 시작 때 파일이 없으면 전체 키+기본값+설명(+.env 값)으로 만들고, 있으면 없는 키만 더한다. 비밀 파일은 git 이 무시할 때만.
- discarded alternatives: 예시 파일만 심기: 여전히 복사가 사람 몫 — 기각. 비밀 파일 무조건 생성: 무시 안 되면 토큰이 커밋될 수 있다 — 기각(무시 확인 후에만). 자동 감지 키에 기본값 채우기: 언어 자동 감지가 깨진다 — 기각(빈 값 + 설명).
- refs: scv/promote/20260824-wookiya1364-settings-always-present/PLAN.md

## [2026-08-24 10:39] wookiya1364 — 회귀 계약 보수 2 — 설정 이사 뒤 성립 불가 6건의 내구성 있는 재표현

- verdict: adopted
- why: 0.32.0 설정 이사로 .env 기반 계약 4건이 성립 불가가 되고, 같은 날의 두 계약은 없는 테스트 파일 이름을 불러 exit 127 — 누적 회귀 24 실행 / 7 실패. 0818 과 같은 방식으로 옛 6건을 obsolete 표시하고 살아 있는 검증을 실제 파일 이름으로 다시 적는다.
- discarded alternatives: 옛 TESTS 본문 수정: 아카이브 불변 원칙 — 기각. 그냥 두기: 회귀가 계속 빨간불이라 새 결함을 못 본다 — 기각.
- refs: scv/promote/20260824-wookiya1364-regression-contract-repair-2/PLAN.md

## [2026-08-24 11:12] wookiya1364 — 회귀 러너 — 같은 스위트 호출은 한 번만 (suite-gate memoization)

- verdict: adopted
- why: 보관 계약 28개 중 22개가 스위트 전량을 부르므로 같은 2~3분 작업이 20번 넘게 반복돼 회귀 한 번에 15분 이상. 한 run 안에서 같은 관문 호출은 결과가 같으니 한 번만 돌리고 종료 코드를 재사용한다. 계약 파일은 불변.
- discarded alternatives: 계약 TESTS 를 전부 다시 써서 전체 스위트 호출을 빼기: 아카이브 불변 원칙에 어긋나고 22건 — 기각. 임의 명령 일반 캐시: 사용자 블록을 임의로 바꾸게 된다 — 기각(정확히 세 호출만).
- refs: scv/promote/20260824-wookiya1364-regression-runner-memo/PLAN.md

## [2026-08-24 11:20] wookiya1364 — 설정 파일은 항상 있고, 모든 키가 보인다 archived

- verdict: archived
- why: 액션 시작(autosync 자리, 2.x 프로젝트만, SCV_AUTOSYNC=off 제외)에 설정 파일을 보장한다 — 없으면 26키+기본값+_doc(+.env 값), 있으면 없는 키만, 비밀 파일은 git 이 무시할 때만(무시 줄 자동 추가). hydrate 도 실파일. 자동 감지 키는 빈 값이어야 한다(채우면 언어 감지가 깨진다). .env 알림은 값이 다를 때만.
- path delta: 두 번 이탈: (1) 첫 구현은 legacy(2.0 이전) 프로젝트의 진단에서도 파일을 만들어 '진단은 읽기 전용' 계약(test-legacy-state)을 깼다 → 2.x 스탬프 확인 뒤로 이동. (2) 템플릿을 바꾸면 TEMPLATE_DIGEST 를 다시 계산해야 한다(test-template-digest) — scope 에 추가.
- refs: scv/archive/20260824-wookiya1364-settings-always-present/PLAN.md

## [2026-08-24 11:20] wookiya1364 — 회귀 계약 보수 2 archived

- verdict: archived
- why: 0.32.0 설정 이사로 성립 불가가 된 옛 계약 6건(.env 스위치 4·없는 파일 이름 2)을 obsolete 표시하고, 살아 있는 검증을 실제 파일 이름으로 다시 적었다. 앞으로 깨지면 안 되는 것: 계약의 How-to-run 은 존재하는 파일만.
- path delta: as planned — 단, obsolete 표시는 PLAN frontmatter 만으로는 러너가 못 본다(INDEX.yaml 빠른 경로가 우선) → archive 가 INDEX 를 재생성해야 반영된다. 보관 순서를 그렇게 잡았다.
- refs: scv/archive/20260824-wookiya1364-regression-contract-repair-2/PLAN.md

## [2026-08-24 11:20] wookiya1364 — 회귀 러너 suite-gate memoization archived

- verdict: archived
- why: 관문 세 호출(run-dry·tests/run.sh·core 테스트 루프)만 한 run 에 1회 실행하고 종료 코드를 재사용한다. 계약 단언은 매번. 실측 438초/0 실패(직전 15분+). 새 규칙: 계약의 How-to-run 은 자기 테스트 파일만.
- path delta: 첫 구현은 캐시를 command substitution 안에서 채워 서브셸로 새어 나갔다(관문이 슬러그마다 돌았다) → 준비(메인 셸)와 치환(순수)을 분리.
- refs: scv/archive/20260824-wookiya1364-regression-runner-memo/PLAN.md

## [2026-08-25 09:25] scv-core-sync-bot — 첨부는 실행 기록을 따른다 — attachments-run-manifest 채택

- verdict: adopted
- why: 이름 매칭은 Playwright 폴더명 절단에 깨진다(ai_tm_center 실측). 실행 시점 기록(run manifest)을 1순위로, 이름 매칭은 폴백, 0건은 알림, 같은 브랜치 열린 PR 은 갱신.
- refs: scv/promote/20260825-wookiya1364-attachments-run-manifest

## [2026-08-25 09:39] scv-core-sync-bot — 일반 대화에도 SCV 가 끼어든다 — SCV_ALWAYS_ON 채택 (기본 ON)

- verdict: adopted
- why: 명령 없는 대화는 스킬 권고를 모델이 무시한다(실측). 매 턴 닿는 훅 stdout 으로 help 라우팅 지시를 싣고, off 만 끈다. 기본 ON 은 사용자 결정.
- refs: scv/promote/20260825-wookiya1364-scv-always-on

## [2026-08-25 09:51] scv-core-sync-bot — 첨부는 실행 기록을 따른다 — 보관

- verdict: archived
- why: test-run-manifest 18/18, 기존 첨부 계약 26/26, 회귀 21/21. 잘린 이름 재현에서 0→N 첨부 실증.
- path delta: 계획대로. GitLab find_open 은 모의 수준(Non-Goals 명시).
- refs: scv/archive/20260825-wookiya1364-attachments-run-manifest

## [2026-08-25 09:51] scv-core-sync-bot — 일반 대화에도 SCV 가 끼어든다 — 보관

- verdict: archived
- why: test-always-on 15/15, 저널 82/82, run-dry 980, 회귀 21/21. 기본 ON 은 사용자 결정.
- path delta: 계획대로 + test-journal.sh 계약 갱신(off 는 자기 블록만, 둘 다 off 면 완전 침묵).
- refs: scv/archive/20260825-wookiya1364-scv-always-on

## [2026-08-25 16:13] scv-core-sync-bot — PR 증적을 Slack 에도 — pr-evidence-notify 채택

- verdict: adopted
- why: CI 는 실패만, pr-helper 는 PR 본문만 — 성공 slug 증적을 채널에 올리는 주체가 없었다(실측). pr-helper 가 PR 성공 후 best-effort 로 게시. 스레드 정밀 부착은 프로젝트 몫(합의).
- refs: scv/promote/20260825-wookiya1364-pr-evidence-notify

## [2026-08-25 16:18] scv-core-sync-bot — 증적 영상은 사람 속도로 — evidence-pacing 채택

- verdict: adopted
- why: slug 영상이 전환당 2초 미만으로 지나가 사람이 인지 불가(실사용 보고). 스펙 작성 규칙(전환 후 ≥2초 유지)과 영상 길이 기계 검사(경고, ffprobe 있을 때)를 함께 넣는다. 임계는 설정 키로.
- refs: scv/promote/20260825-wookiya1364-evidence-pacing

## [2026-08-25 16:30] scv-core-sync-bot — PR 증적을 Slack 에도 — 보관

- verdict: archived
- why: test-pr-notify 15/15, run-dry 980, 회귀 23/23. 스크린샷은 저장소로 mv 된 사본을 따라가는 처리 포함.
- path delta: 계획대로. 테스트 하니스의 local a=$1 b=$a 한 줄 선언이 set -u 에서 죽는 bash 함정 1회 수습.
- refs: scv/archive/20260825-wookiya1364-pr-evidence-notify

## [2026-08-25 16:30] scv-core-sync-bot — 증적 영상은 사람 속도로 — 보관

- verdict: archived
- why: test-evidence-pacing 14/14(ffmpeg 환경), 경고 전용·ffprobe 부재 침묵 확인.
- path delta: 계획대로.
- refs: scv/archive/20260825-wookiya1364-evidence-pacing

## [2026-08-26 10:07] scv-core-sync-bot — 번호식 화면설계서 — 그림이 주인공인 기획서

- verdict: adopted
- why: 기획서가 '폰트 큰 마크다운'으로 읽히는 문제를 양식 도입으로 해결한다. 실측: 아카이브 21건 중 17건이 그림 0개, 최근 8건은 연속 0개. 밀도 규칙을 따로 만드는 대신 '큰 그림+번호 마커+번호별 상세' 양식을 기본형으로 삼으면, 그림이 없을 때 양식 자체가 성립하지 않아 밀도가 부수적으로 강제된다.
- discarded alternatives: 밀도 개선과 양식 도입을 2개 계획으로 분할(에픽) — 1번에서 만든 밀도 규칙을 2번에서 양식 규칙으로 다시 손볼 가능성이 있어 기각; 양식만 하고 밀도 항목 제외 — 그림 0개가 조용히 통과하는 공백이 남아 기각; 마커·사이드바 규칙을 작성 지시문에 두기 — 20260813 팔레트 사고(지시문에 박아 코드를 고쳐도 안 바뀜)의 재발이라 기각하고 렌더러 코드에 둠; 과거 아카이브 30여 건 일괄 재생성 — 끝난 일의 그림을 지금 지어내는 것이라 충실도 보장 불가로 기각
- refs: scv/promote/20260826-wookiya1364-numbered-spec-deck/PLAN.md

## [2026-08-26 11:52] scv-core-sync-bot — 번호식 화면설계서 — 그림이 주인공인 기획서

- verdict: archived
- why: 기획서의 기본형을 '큰 그림 + 번호 마커 + 번호별 상세'로 바꿨다. FE는 와이어프레임에 ①②③/ⒶⒷ를 달고 우측에 기능·액션 설명, 아래에 상태 띠와 검증 메시지 표를 둔다. BE는 같은 부품을 재사용한다 — 호출 화면 표(최상단), 구성도+순서도 2장, 상태 띠를 테이블 스키마로, 검증표를 실패·응답 표로. 순수함수·파이프라인은 이제 모든 계획의 필수 섹션이며 지침 3곳과 코드 검사로 강제된다. 앞으로 깨지면 안 되는 것: 마커 없는 기존 목업은 바이트 단위로 동일하게 렌더된다(골든 기준선 보관), 렌더러는 쓰지 않은 번호의 설명을 지어내지 않는다, 재료가 없으면 경고만 하고 막지 않는다.
- path delta: 계획의 7단계는 14단계가 됐다. 실제 화면을 열어보며 세 번 되돌아갔기 때문이다 — (1) 다이어그램을 사이드바 옆 칸에 넣자 800px 구성도가 절반으로 줄어 8/13의 '글자 7.7px'가 재발했고, 다이어그램일 때는 전체 폭을 쓰고 상세를 아래로 내리는 배치로 바꿨다. (2) 자동 번호를 렌더 단계에 두었더니 검사 단계가 그 번호를 못 봐 짝 검사가 전부 오탐이었다 — 변환 단계로 옮겨 결정적 데이터의 일부로 만들었다. (3) 목업 안 다이어그램 배경을 투명하게 만든 것이 순서도 글자를 배경에 묻히게 했다(mermaid 기본색은 밝은 배경 전제) — 배경을 되돌리고 순서도 전용 색 규칙을 추가했다. 계약 갱신 2건도 함께: 화면 목업 절이 '선택'에서 '필수'로 바뀌며 옛 문구를 찾던 검사 4건을 새 계약으로 교체했고, 가드 예외 앵커가 편집마다 밀려 '수동 편집'으로 오인되던 문구는 예외를 늘리는 대신 문구를 바꿨다.
- refs: scv/archive/20260826-wookiya1364-numbered-spec-deck/PLAN.md

## [2026-08-27 13:25] scv-core-sync-bot — 기획서는 그림만 — 계획·테스트 문서를 본문에서 분리

- verdict: adopted
- why: 번호식 화면설계서가 스무 절 중 한두 절뿐이고 나머지는 글 덩어리로 딸려 나왔다. 본문을 그림 문서만으로 좁혀 '큰 그림, 적은 글'이 문서 전체의 성격이 되게 한다. 계획·테스트 원문은 사이드 패널 탭으로 계속 따라다니므로 잃는 정보가 없다.
- discarded alternatives: 계획 작성 단계에서 모든 절을 그림+번호로 강제 — 원하는 그림에 가장 가깝지만 작업량이 가장 크고, 지금 불만은 '섞여 나온다'는 것이라 먼저 분리로 해결. / 그림 있는 절을 앞으로 모으고 나머지를 뒤 부록으로 접기 — 글 덩어리가 문서에 남는 건 그대로라 '그림만 나오게'라는 요구를 절반만 만족. / 기본값은 그대로 두고 옵션만 추가 — 매번 지정해야 해서 가장 많이 쓰는 길이 기본이 되지 못함.
- path delta: 폴더 결합 함수를 읽기·고르기·본문 만들기·린트 네 단계로 쪼개고, 고르기 단계에 기본값(그림 문서만)과 되살리기 옵션을 넣는다. 린트 입력을 본문에서 파트 전체로 바꾼다.
- refs: scv/promote/20260827-wookiya1364-deck-picture-only/PLAN.md

## [2026-08-27 16:10] scv-core-sync-bot — 기획서는 그림만 — 계획·테스트 문서를 본문에서 분리 archived

- verdict: archived
- why: 기획서 본문은 이제 그림 문서만이다. 계획·테스트는 원문 패널 세 탭으로 계속 따라다니고, --full 로 예전 전체 결합을 되살릴 수 있다. 그림 문서가 없는 폴더는 기획서를 만들지 않고 사유 한 줄로 정상 종료한다 — 호출부가 이를 오류로 받으면 안 된다. 앞으로 깨지면 안 되는 것: --full 결과가 이 변경 전과 바이트 단위로 같을 것, 원문 패널 세 탭, 섹션 존재 린트는 본문이 아니라 파트 전체를 훑을 것.
- path delta: 린트용 텍스트를 원문 그대로 이으려던 계획을 버리고, 본문과 똑같은 방식으로 합쳐서 넘겼다. 합칠 때 붙는 라벨 제목(Acceptance Criteria)이 인수기준 린트 판정에 걸리고 있어서, 원문 그대로 이으면 --full 결과가 예전과 달라졌기 때문이다. 또한 기존 계약 두 곳을 대체했다 — 본문 조립을 검사하던 픽스처 6곳은 단언을 그대로 두고 --full 로 전환했고, 번호식 계약의 T13 은 제 변경 전부터 이미 깨져 있어(아카이브 마지막 폴더가 그림 있는 폴더로 바뀌면서 전제가 뒤집힘) 두 종류를 각각 검사하도록 다시 썼다. 회귀 11건 실패는 지침에 줄을 추가하며 가드의 줄 번호 앵커 하나가 밀린 것이었고, 앵커 갱신으로 26/26 복구.
- refs: scv/archive/20260827-wookiya1364-deck-picture-only/PLAN.md

## [2026-08-28 13:40] scv-core-sync-bot — 일반 대화에서 scv:help 를 실제로 강제한다 — 표시줄 + 점층 강화 되돌림

- verdict: adopted
- why: 안내 주입만으로는 호출이 대부분 안 된다. 호스트 조사 결과 프롬프트 훅은 프롬프트를 바꿔치기할 수 없고 스킬 호출 강제 장치도 없지만, 응답 종료 훅은 차단 결정과 사유로 모델을 되돌려 세울 수 있다. 호출 여부는 가드가 이미 발행하는 위조 불가 영수증으로 판정한다.
- discarded alternatives: 안내 문구만 강화: 여전히 확률적이라 '무조건'이 아니다. / 프롬프트 훅이 전체 상태 점검을 매 턴 주입: 강제가 붙으면 같은 점검이 한 턴에 두 번 돌고 컨텍스트가 두 배가 된다. / 우리 훅에 자체 재시도 상한(5회): 호스트 기본 상한 8보다 낮아 무의미했고, 같은 강도로 5번 반복하면 5번 다 실패할 수 있다. / 호스트 연속 차단 상한을 환경변수로 무제한 해제: 표시 장치가 고장 나면 세션이 멈추지 않는다. / 새 호출 표시 장치 신설: 영수증이 이미 있고 그쪽이 위조 불가다.
- path delta: 자체 상한 5회 → 상한 없음 + 회차별 강도 상승, 마지막 안전망은 호스트 기본 8회에 위임
- refs: scv/promote/20260828-wookiya1364-forced-help-invocation/PLAN.md
- conversation: scv/conversations/20260828-130200-forced-help-invocation.md

## [2026-08-28 14:27] scv-core-sync-bot — 일반 대화에서 scv:help 를 실제로 강제한다 — 표시줄 + 점층 강화 되돌림 archived

- verdict: archived
- why: 안내 주입만으로는 호출이 대부분 안 됐다. 응답 종료 훅의 차단 결정으로 되돌려 세우고, 호출 여부는 가드가 발행하는 위조 불가 영수증으로 판정한다. 자체 상한 없이 회차마다 요구를 강화하고 마지막 안전망은 호스트 상한에 맡긴다. 앞으로 깨지면 안 되는 것: 되돌림이 어떤 실패 경로에서도 세션을 막지 않는다는 것, 종료 훅이 영수증에 절대 쓰지 않는다는 것(쓰면 위조 불가 성질이 사라진다), 그리고 기록이 되돌림보다 먼저 일어난다는 순서.
- path delta: 가드를 공용 계산으로 '바꾸는' 대신, 공용 계산을 쓰되 라이브러리 부재 시 기존 인라인 계산으로 떨어지는 대비를 남겼다. 가드는 한 줄 버그가 모든 프로젝트의 모든 쓰기를 막는 파일이라, 이 기능을 위해 새 의존성을 하드하게 심는 것이 계획이 의도한 이득(경로 드리프트 방지)보다 비쌌다. 드리프트는 대신 T16 이 검사로 막는다. 또 하나: 되돌릴 때 훅을 즉시 끝내려던 설계가 호스트 상한 도달 시 그 턴의 기록을 통째로 잃는다는 것을 기존 저널 계약이 잡아, 기록을 먼저 하도록 순서를 뒤집었다.
- refs: scv/archive/20260828-wookiya1364-forced-help-invocation/PLAN.md
- conversation: scv/conversations/20260828-130200-forced-help-invocation.md

## [2026-08-28 14:36] scv-core-sync-bot — 기획서 그림이 서로 겹친다 — 그림마다 다른 id, 그리고 빈 그림 없애기

- verdict: adopted
- why: 정적 렌더가 모든 그림에 같은 고정 id 를 붙여, 머메이드가 id 로 한정하는 스타일과 화살촉이 문서 전체에 번진다. 산출물이 승격마다 커밋되므로 바이트 안정성은 지켜야 한다 — 그래서 id 를 그림 내용에서 만든다. 안정성과 유일성을 동시에 얻는다.
- discarded alternatives: 순번(1,2,3): 안정적이지만 중간에 한 장 끼우면 뒤 그림이 전부 밀려 산출물 차이가 커진다. / 빌드 시각 기반 id 로 되돌리기: 애초에 이것을 없애려고 고정한 것이라 원래 문제로 회귀. / 빈 그림 원인을 최소 폭 재정의로 미리 단정하고 고치기: 유력하나 미검증이라, 재는 단계를 계획 첫 항목으로 뒀다. / 두 결함을 따로 계획하기: 기획서가 만들어지는 마지막 단계에서 함께 나오고 증상도 하나라 묶는 편이 검증이 싸다.
- refs: scv/promote/20260828-wookiya1364-deck-mermaid-id-collision/PLAN.md
- conversation: scv/conversations/20260828-143007-deck-mermaid-id-collision.md

## [2026-08-28 15:07] scv-core-sync-bot — 기획서 그림이 서로 겹친다 — 그림마다 다른 id, 그리고 빈 그림 없애기 archived

- verdict: archived
- why: 겹침과 빈 그림은 두 결함이 아니라 하나였다. 머메이드가 그림 id 를 시각에서 만들어 같은 밀리초에 그려진 두 그림이 같은 id 를 받고, 뒤진 쪽은 앞 그림의 요소를 집어 빈 SVG 가 되며 앞 쪽의 스타일·화살촉은 문서 전체에 번진다. 그리는 쪽은 결정적 id 로, 굽는 쪽은 그림 내용에서 뽑은 id 로 고쳤다. 앞으로 깨지면 안 되는 것: 한 문서 안 id 유일성(화살촉·필터·그라디언트가 전부 이 id 로 키를 잡는다), 재빌드 바이트 동일성(이 산출물은 승격마다 커밋된다), 그리고 그림을 끼워 넣어도 나머지 바이트가 안 움직인다는 성질.
- path delta: 계획은 빈 그림의 원인을 '시트 레이아웃에서 폭이 0으로 측정' 으로 보고 그쪽을 고칠 예정이었다. 첫 항목대로 실제로 재 보니 폭은 550px 로 멀쩡했고 가설이 기각됐다. 그래서 고칠 곳이 레이아웃이 아니라 머메이드 설정(결정적 id)과 정적 단계의 id 생성 두 군데로 바뀌었고, 두 증상이 한 원인이라는 것도 그 측정에서 드러났다. '원인 확정 전에 고치지 않는다' 는 가드레일이 실제로 값을 한 사례다. 또 하나: 기존 검사가 그림 한 장짜리 재료만 써서 이 부류를 구조적으로 볼 수 없었기에, 여러 장 재료를 검사에 추가했다.
- refs: scv/archive/20260828-wookiya1364-deck-mermaid-id-collision/PLAN.md
- conversation: scv/conversations/20260828-143007-deck-mermaid-id-collision.md

## [2026-08-31 15:27] scv-core-sync-bot — 강제를 preflight 로 — 진단은 주입하고 되돌림은 없앤다

- verdict: adopted
- why: 0.39.0 의 강제가 응답 종료 시점에 걸려, 모델이 본문을 다 쓴 뒤 되돌려지고 되돌릴 때마다 본문을 통째로 다시 썼다. 목적을 잘못 잡은 것이 근본 원인이다 — 목적은 '스킬이 호출되는 것' 이 아니라 '이 턴에 SCV 현재 상태가 들어와 있는 것' 이었고, 수단을 강제하느라 목적보다 비싼 값을 치렀다. 강제 지점을 턴의 시작으로 옮겨 진단을 주입하고 되돌림을 없앤다.
- discarded alternatives: 되돌림 상한만 1회로 축소: 낭비를 줄일 뿐 없애지 못하고, 본문이 두 번 나가는 문제는 그대로. / 되돌림 사유에 '답을 다시 쓰지 말라'고 명시: 지킬지가 확률적이고 어차피 턴 하나가 더 돈다. / 모든 턴을 대화모드·아카이브검색 둘 중 하나로 밀어넣기: 앞도 뒤도 아닌 턴('고마워')에 쓸데없는 호출이 붙어 같은 낭비가 이름만 바꿔 남는다. / 애매한 턴만 한 줄로 되묻기: 대화가 한 번씩 끊긴다. / 상태 점검 전체 6KB 주입: 절반(2823바이트)이 매번 같은 개요·명령 목록이라 진단 3148바이트만으로 충분.
- path delta: 아직 구현 전 — 계획 단계의 결정
- refs: scv/promote/20260831-wookiya1364-force-help-preflight/PLAN.md
- conversation: scv/conversations/20260831-151549-force-help-preflight.md

## [2026-08-31 15:57] scv-core-sync-bot — 강제를 preflight 로 — 진단은 주입하고 되돌림은 없앤다 archived

- verdict: archived
- why: 강제 지점을 턴의 끝에서 시작으로 옮겼다. 프롬프트 훅이 진단을 직접 실어 보내면 확인하려고 액션을 한 번 더 부를 이유가 없어지고, 답은 항상 한 번만 생성된다. 되돌림·회차별 강화·턴 상태·실패 기록이 전부 사라졌고, 영수증을 읽는 두 번째 소비자가 없어져 가드도 의존성 없는 원래 모습으로 돌아왔다. 앞으로 깨지면 안 되는 것: 종료 훅이 어떤 경우에도 되돌리지 않는다는 것, 분류 세 갈래에서 '둘 다 아님' 이 정당한 결과로 남아 있다는 것(빠지면 짧은 맞장구에도 액션이 붙어 같은 낭비가 돌아온다), 그리고 훅 출력에 상한이 있다는 것.
- path delta: 계획 범위 밖 파일 하나를 고쳤다 — 저널 검사의 '훅 출력 24줄 상한'. 그 값은 쉬운말·항상라우팅 두 블록을 재던 것인데 preflight 가 세 번째 블록으로 붙어 59줄이 됐다. 상한을 없애지 않고 80줄로 올리고 이유를 적었다: 이 출력은 매 턴 값을 치르므로 늘어난다면 결정으로 내려야지 모르게 새면 안 된다. 또 하나: 내가 쓴 새 검사가 핵심부에 호스트 표기를 새게 해 호스트 중립 검사가 잡았다 — 중립 표지로 바꿨다.
- refs: scv/archive/20260831-wookiya1364-force-help-preflight/PLAN.md
- conversation: scv/conversations/20260831-151549-force-help-preflight.md

## [2026-09-01 10:23] scv-core-sync-bot — 지시를 맨 앞으로, 조건문을 명령으로 — preflight 지침 강화

- verdict: adopted
- why: 0.40.0 배포 뒤에도 앞을 보는 턴에서 호출이 안 된다. 원인은 문구 세기 하나가 아니라 넷이다: 자기모순('다시 확인하지 말고 그대로 쓰라' 가 호출 전반을 막는 것처럼 읽힌다), 묻힌 위치(40줄 진단 뒤), 조건문 형태, 그리고 같은 요구를 하는 블록이 둘이라 서로를 약화시킨다. 넷을 함께 고치고, 볼륨 대신 이유를 준다 — 대화 모드는 논의를 파일로 남기고 주입은 그 일을 대신하지 못한다.
- discarded alternatives: 문구만 세게 하고 나머지는 그대로: 모순 문장이 남으면 볼륨을 올려도 반대 방향으로 당기는 문장이 그대로 이긴다. / 라우팅 블록을 그냥 삭제: 그 블록은 별도 기능이고 자기 검사가 있어, 지우면 성질이 조용히 사라진다 — 흡수하고 대체 선언하는 편이 낫다. / 두 블록을 유지한 채 preflight 만 강화: 무시되는 지시가 둘로 남아 서로를 약화시키는 문제가 그대로다. / 되돌림 되살리기: 값이 이미 증명된 실패다. / 새 스위치 추가: 사용자가 기억할 것이 늘어난다.
- path delta: 아직 구현 전 — 계획 단계의 결정
- refs: scv/promote/20260901-wookiya1364-preflight-directive-strength/PLAN.md
- conversation: scv/conversations/20260901-101535-preflight-directive-strength.md

## [2026-09-01 11:06] scv-core-sync-bot — 지시를 맨 앞으로, 조건문을 명령으로 — preflight 지침 강화 archived

- verdict: archived
- why: 지시가 무시된 원인은 문구 세기가 아니라 넷이었다: 자기모순('다시 확인하지 말고 그대로 쓰라' 가 호출 전반을 막는 것처럼 읽혔다), 40줄 진단 뒤에 묻힌 위치, 조건문 형태, 같은 요구를 하는 블록이 둘. 넷을 함께 고치고 볼륨 대신 이유를 줬다 — 대화 모드는 논의를 파일로 남기고 주입은 그 일을 대신하지 못한다. 앞으로 깨지면 안 되는 것: 지시가 진단보다 먼저 나온다는 순서, 셋째 갈래('둘 다 아니면 그냥 답하라')의 존재, 그리고 두 스위치의 등록.
- path delta: 옛 라우팅 검사 파일을 살려 고치는 대신 삭제했다 — 그 계획을 대체하므로 두 파일이 같은 성질을 중복 검사하게 되고, 남겨두면 전체 스위트가 계속 빨간불이다. 지우기 전에 성질 네 가지(스위치 규칙·쉬운말 독립·비 SCV 폴더 침묵·키 등록)가 새 검사에 모두 들어왔는지 대조했다. 그 과정에서 내가 검사를 다시 쓰며 키 등록 항목을 빠뜨린 것을 발견해 되살렸다 — 계획이 '가장 조용한 위험' 이라 적어 둔 바로 그 지점이 실제로 일어날 뻔했다.
- refs: scv/archive/20260901-wookiya1364-preflight-directive-strength/PLAN.md
- conversation: scv/conversations/20260901-101535-preflight-directive-strength.md

## [2026-09-01 14:07] scv-core-sync-bot — 갱신은 이미 자동이다 — 강요 문구를 걷고, 조용한 갱신을 보이게

- verdict: adopted
- why: 자동 갱신은 이미 구현돼 돌고 있다. 사용자가 손으로 sync 를 치는 이유는 (1) 래퍼 문서 3곳이 코어 규약과 반대로 안내하고 (2) 갱신 보고가 훅에서 2>/dev/null 로 버려져 아무 증거가 안 남기 때문이다. 로직이 아니라 보고 경로와 문구를 고친다.
- discarded alternatives: update 액션 안에서 sync 를 직접 부르는 안 — 배포본이 버전별로 캐시되므로 갱신 시점의 세션은 아직 옛 payload 를 들고 있다. 그 자리에서 부르면 옛 템플릿을 깔고 성공했다고 보고한다. 코어 규약이 이미 금지하는 길이다.|훅에서 stderr 를 통째로 내보내는 안 — 한 줄 문제를 고치려다 점검 스크립트의 모든 경고가 매 턴 쏟아진다. 고른 줄만 싣는다.|매 턴 '문서 최신' 을 찍는 안 — 침묵이 기본값이라는 성질을 잃는다.
- refs: scv/promote/20260901-wookiya1364-update-auto-refresh/PLAN.md
- conversation: scv/conversations/20260901-131508-update-auto-refresh.md

## [2026-09-01 14:37] scv-core-sync-bot — 갱신은 이미 자동이다 — 강요 문구를 걷고, 조용한 갱신을 보이게 archived

- verdict: archived
- why: 자동 갱신은 이미 돌고 있었다. 손으로 sync 를 치게 만든 것은 (1) 코어 규약과 반대로 말하는 래퍼 문서 3곳과 (2) 훅이 점검의 stderr 를 2>/dev/null 로 버려 갱신 증거가 화면에 안 남는 것이었다. 앞으로 지켜야 할 것 둘 — 갱신할 것이 없으면 훅 출력이 한 줄도 늘지 않는다(침묵이 기본값), 그리고 점검의 stderr 는 통째로 싣지 않고 템플릿 갱신 줄만 골라 싣는다(같은 통로로 설정 계열 보고가 함께 나온다).
- path delta: as planned
- refs: scv/archive/20260901-wookiya1364-update-auto-refresh/PLAN.md
- conversation: scv/conversations/20260901-131508-update-auto-refresh.md

## [2026-09-01 16:02] scv-core-sync-bot — 분류를 걷어내고 무조건 부르게 — 판단은 help 가 한다

- verdict: adopted
- why: 지시 블록이 행동보다 판단을 앞세우고, 그 판단에 '부르지 않아도 된다'는 정당한 출구(C)가 있다. 애매한 턴 앞에서 침묵이 언제나 더 싸므로 볼륨을 올려도 이 비대칭은 남는다. 분류를 지침에서 걷어내 help 안으로 옮긴다 — 판단이 사라지는 게 아니라 주체가 모델에서 액션으로 바뀐다.
- discarded alternatives: 문구만 더 강하게 하는 안 — 0.40.0·0.41.0 에서 두 번 시도했고 두 번 다 안 됐다. 원인이 세기가 아니라 구조(판단이 앞에 있음)라는 것이 이번 진단이다.|예외 없이 완전 무조건으로 가는 안 — 이미 SCV 액션이 도는 턴에서 자기 자신을 다시 부르게 되어 동작이 깨진다. 예외 둘은 분류가 아니라 정의상 해당 없음이다.|C 를 그냥 삭제하는 안 — 짧은 턴마다 대화 파일이 쌓인다. 그 판단은 없앨 것이 아니라 옮길 것이다.
- refs: scv/promote/20260901-wookiya1364-unconditional-help/PLAN.md
- conversation: scv/conversations/20260901-155801-unconditional-help.md

## [2026-09-01 16:19] scv-core-sync-bot — 출구를 옮기는 것은 없애는 것이 아니다 — help 의 돌려보내기도 뺀다

- verdict: lesson
- why: 무조건 호출을 설계하며 모델 쪽 분류는 없앴지만, help 안에 '남길 논의 없음 → 아무것도 쓰지 않고 끝' 갈래를 새로 뒀다. 그것은 출구를 지침에서 액션으로 옮겼을 뿐 출구 자체는 살려 둔 것이고, 같은 구멍이 자리만 바꾼다. 사용자가 잡아냈다. 앞으로 '무조건' 을 설계할 때는 옮긴 자리에 출구가 다시 생기지 않았는지 확인한다.
- refs: scv/promote/20260901-wookiya1364-unconditional-help/PLAN.md
- conversation: scv/conversations/20260901-155801-unconditional-help.md

## [2026-09-01 16:34] scv-core-sync-bot — 분류를 걷어내고 무조건 부르게 — 판단은 help 가 한다 archived

- verdict: archived
- why: 지시 블록에서 세 갈래를 걷어내고 조건 없는 명령 하나로 만들었다(21행 → 13행). 부를 필요가 있었는지는 인자를 쥔 help 가 판단한다. 앞으로 지켜야 할 것 셋 — 지시 블록에 갈래·조건을 다시 넣지 않는다, help 는 돌려보내지 않고 항상 기록한다, 짧은 턴은 세션 대화 파일에 이어 붙인다. 대체된 계획의 성질 넷(스위치 끄면 침묵·비 SCV 폴더 무출력·비차단·요구 블록 하나)은 새 검사가 이어받았다.
- path delta: as planned
- refs: scv/archive/20260901-wookiya1364-unconditional-help/PLAN.md
- conversation: scv/conversations/20260901-155801-unconditional-help.md

## [2026-09-03 10:18] scv-core-sync-bot — help 의 답 모양 — 여섯 자리 고정, 빈 자리 생략

- verdict: adopted
- why: 좋은 점검 답의 양식(결론 먼저·예상 밖 사실·항목표 지금/바꿀 것/규모·큰 것만 상세·횡단 관심사·추천 붙인 결정표)을 help 의 모든 턴에 고정한다. 좋았던 이유는 표가 아니라 네 성질 — 확인됨 표시, 예상 밖 먼저, 사실/바꿀 것/규모 분리, 추천 붙인 번호표. '모든 턴' 과 '빈 표 금지' 는 규칙 하나로 양립한다: 모양은 고정, 빈 자리는 지운다.
- discarded alternatives: 맞는 경우(항목 여럿 점검)에만 쓰는 안 — 사용자가 모든 턴을 원했고, 빈 자리 생략 규칙이 있으면 모든 턴에 써도 연극이 되지 않는다.|출력을 기계로 검사해 되돌리는 안 — 0.39.0 이 갔다가 답이 통째로 재생성되는 값을 치르고 걷어낸 길. 규약 문구 층위에 둔다.|'한 턴에 질문 하나' 를 그대로 두는 안 — 독립 결정 6개를 여섯 턴에 나눠 묻는 것은 사용자 주의를 낭비한다. 의존이면 하나씩, 독립이면 한 표로 구분한다.
- refs: scv/promote/20260903-wookiya1364-help-answer-shape/PLAN.md
- conversation: scv/conversations/20260903-100312-help-audit-shape.md

## [2026-09-03 10:50] scv-core-sync-bot — 점검표가 아니라 어휘다 — 답의 자리는 질문이 고른다

- verdict: lesson
- why: 처음 안 '여섯 자리를 놓고 빈 것을 지운다' 는 점검표에서 출발한다 — 모델이 칸을 훑으며 비었나를 판단하고, 그 과정에서 칸을 채우려고 억지 내용을 만들기 쉽다. 사용자가 바로잡았다: 질문에서 출발해 부르는 자리만 고른다. 결과가 같아 보여도 모델이 따르는 방향이 반대다. 앞으로 답 모양을 규칙으로 쓸 때는 '무엇을 지울까' 가 아니라 '무엇을 부를까' 로 쓴다.
- refs: scv/promote/20260903-wookiya1364-help-answer-shape/PLAN.md
- conversation: scv/conversations/20260903-100312-help-audit-shape.md

## [2026-09-03 11:44] scv-core-sync-bot — help 의 답 모양 — 질문이 부르는 자리만, 정해진 순서로 archived

- verdict: archived
- why: 좋은 점검 답의 여섯 부분(결론·예상 밖 사실·항목표·상세·횡단·결정표)을 help 가 골라 쓰는 어휘로 규약에 넣었다. 답은 질문이 부르는 부분만 쓰고, 완성돼 보이려고 더하지 않는다. 앞으로 지켜야 할 것 셋 — 규약 안의 이름은 모델용이지 사람용이 아니며 사용자에게 나가지 않는다(구현 중 사용자 지적으로 추가), 사실은 (confirmed) 로 표시하고 추정과 섞지 않는다, 의존 질문은 한 턴에 하나·독립 결정은 추천 붙여 한 표. 옛 계약 문구 'one question per turn' 은 새 규칙과 모순되지 않으므로 유지한다 — 지웠다가 회귀 6건이 떨어져 되살렸다.
- path delta: 제안 경로에 없던 셋째 규칙(사람의 말로 — 만든 이름 금지)을 같은 절에 추가했다. 구현 중 사용자가 내 답에서 그 문제를 실제로 겪었고, 같은 답을 다스리는 규칙이라 계획을 갈라 내지 않았다. 또 옛 계약 문구를 지웠다가 회귀로 발견해 복구했다.
- refs: scv/archive/20260903-wookiya1364-help-answer-shape/PLAN.md
- conversation: scv/conversations/archive/20260903-100312-help-audit-shape.md

## [2026-09-03 15:08] scv-core-sync-bot — 명령이 세션 모델을 바꾸지 않는다 — 기본은 세션 모델 그대로

- verdict: adopted
- why: SCV 명령 15개 머리말의 model 줄(opus/haiku)이 명령이 도는 동안 세션 모델을 바꾼다. 0.43.0 의 무조건 호출과 결합되어 Fable 세션에서도 매 턴 Opus 5 가 답했다 — 사용자의 모델 선택이 무시됨. 기본을 session-default(줄 없음)로 뒤집고 opus/haiku 매핑은 선택지로 남긴다. 저장 경로도 고장(없는 env-set.sh 호출, 등록부에 키 없음) — 설정 파일로 옮긴다.
- discarded alternatives: 지금 적용만 하고 기본은 두는 안 — 플러그인 갱신마다 다시 Opus 로 돌아간다. 0.42.0 에서 없앤 '갱신 뒤 손으로 한 번 더' 를 다른 이름으로 되살리는 꼴.|무조건 호출을 되돌리는 안 — 원인은 호출이 아니라 명령의 모델 지정이다. 짝을 고쳐야지 호출을 물릴 일이 아니다.|model 줄을 sonnet 같은 중간값으로 바꾸는 안 — 어느 값이든 사용자 선택을 덮어쓴다는 문제는 같다.
- refs: scv/promote/20260903-wookiya1364-session-model-default/PLAN.md
- conversation: scv/conversations/20260903-150216-command-model-override.md

## [2026-09-03 15:48] scv-core-sync-bot — 명령이 세션 모델을 바꾸지 않는다 — 기본은 세션 모델 그대로 archived

- verdict: archived
- why: 래퍼 명령 15개의 model 줄을 걷어내 기본을 세션 모델로 뒤집었다. 매핑은 set-models 의 선택지로 남고(첫 선택지 session-default), 저장은 사라진 env-set.sh 대신 코어 settings-set.sh 로 설정 파일에 — 코어 등록부에 SCV_MODEL_POLICY(기본 session-default) 를 두었다. 앞으로 지켜야 할 것: 래퍼 명령 파일은 model 줄 없이 커밋한다(계약 검사가 잠근다), 코어 페이로드에는 호스트·모델 이름을 쓰지 않는다(호스트 중립 검사), 템플릿 트리 파일을 바꾸면 지문을 다시 계산한다.
- path delta: 셋. (1) 설정 파일 읽기를 코어 라이브러리 대신 python3 로 JSON 직접 읽기로 — 래퍼가 프로젝트 경로를 인자로 받는 자리라 cwd 기반 해석보다 단순하고 python3 는 선언된 의존성. (2) 코어 검사에서 모델 이름 단언을 걷어내고 'model 줄의 유무·서로 다름' 만 보게 — 호스트 중립 검사가 core/ 전체에서 opus·sonnet·haiku 를 금지한다는 것을 회귀 15건 실패로 알았다. (3) 템플릿 지문 재계산 — 설정 예시가 템플릿 트리라는 것을 회귀 4건 실패로 다시 확인.
- refs: scv/archive/20260903-wookiya1364-session-model-default/PLAN.md
- conversation: scv/conversations/archive/20260903-150216-command-model-override.md

## [2026-09-04 10:33] scv-core-sync-bot — 깊은 질문은 배경 조사로 — 세션 effort 는 그대로, 스위치는 기본 off

- verdict: adopted
- why: effort 도 모델과 같은 원칙: 세션 다이얼은 사용자 것. SCV 는 스위치(기본 off)를 켠 프로젝트에서만 깊은 질문을 배경 조사 에이전트에 넘기고 결과는 scv/raw 파일로 남긴다. 단계 선택은 호출별 effort 가 실제로 먹는 워크플로 호스트로 한정 — 정의 파일 effort 줄은 2.1.260 실측에서 안 먹었다.
- discarded alternatives: 사용자 effort 를 low/medium 으로 눌러 놓는 안 — 명령 파일 effort 줄로 가능하지만 어제 뺀 model 줄과 같은 다운그레이드 | 정의 파일 effort 로 low~max 를 고르는 안 — 실측에서 세 단계 모두 세션값으로 돌아 기댈 수 없음 | 명령(promote·work)이 조사를 자동으로 부르는 안 — 비용(조사 1건 출력 139k 토큰)이 커 이번 범위 밖
- refs: scv/promote/20260904-wookiya1364-effort-auto-level/PLAN.md
- conversation: scv/conversations/20260904-094830-effort-auto-level.md

## [2026-09-04 11:24] scv-core-sync-bot — 깊은 질문은 배경 조사로 — 세션 effort 는 그대로, 스위치는 기본 off archived

- verdict: archived
- why: effort 도 모델과 같은 원칙으로 확정: 세션 다이얼은 사용자 것, SCV 는 바꾸지 않는다. 대신 SCV_DELEGATE_EFFORT=on(기본 off) 인 프로젝트에서 매 턴 훅이 넷째 블록을 실어 깊은 질문을 배경 조사 에이전트(scv-investigator, 래퍼가 싣는다)에 넘기고 결과 전문은 scv/raw/ 파일로 남긴다. 실측으로 굳힌 것: 에이전트 정의 파일의 effort 줄은 Claude Code 2.1.260 에서 먹지 않는다(세 단계 모두 세션값) — 단계 선택은 워크플로 호출별 effort 가 있는 호스트로 한정. 앞으로 지켜야 할 것: off 면 훅 출력 바이트 동일, 코어 본문에 단계 이름 금지, 에이전트에 effort 줄 금지.
- path delta: 블록 자리를 계획의 '진단 뒤' 에서 '라우팅 지시 뒤·진단 앞' 으로 옮겼다 — 반박 검토가 훅 자체의 0.40.0 교훈(지시가 진단 뒤에 묻히면 무시된다)과의 충돌을 짚었다. 에이전트는 '읽기 전용' 이 아니라 '편집 도구 금지 + scv/raw 만 쓰기' 로(결과 파일을 쓰려면 Write 가 필요). 결과 도착 시 대화 파일에 경로·요약을 잇는 줄 하나 추가. 순수성 검사가 블록의 <날짜> 를 리다이렉션으로 오인해 표기를 YYYYMMDD 로.
- refs: scv/archive/20260904-wookiya1364-effort-auto-level/PLAN.md
- conversation: scv/conversations/20260904-094830-effort-auto-level.md

## [2026-09-11 13:57] scv-core-sync-bot — 비운 뒤에도 이어진다 — 압축·/clear·재개 뒤 진행 상황 재주입

- verdict: adopted
- why: 저널·결정·대화는 이미 자동 저장되지만 비운 뒤 다시 읽어 주는 훅이 없었다. 세션 시작 이벤트(압축·비움·재개)에 기존 recap 조립기 + 활성 대화 1건을 싣는다. 새 세션 시작은 preflight 가 맡으므로 제외. 상한 없음(사용자 결정).
- discarded alternatives: 매 턴 계획 파일 재주입(planning-with-files 방식) — preflight 가 이미 매 턴 상태를 실어 중복 비용 | 압축 직전(PreCompact) 저장 — 저장은 이미 자동이고 그 이벤트 stdout 은 모델에 닿지 않음 | startup 포함 — 첫 메시지 preflight 와 중복 | 80줄 상한 — 사용자가 결정·대화가 더 길 수 있다며 거부
- refs: scv/promote/20260911-wookiya1364-session-resume-recap/PLAN.md
- conversation: scv/conversations/20260911-110227-next-features-0-46-1.md

## [2026-09-11 13:57] scv-core-sync-bot — 명령을 skills 로 — 플러그인 구조·설명 길이를 CI 가 지킨다

- verdict: adopted
- why: 래퍼의 commands/ 는 공식 문서상 legacy. 같은 이름으로 skills/<action>/SKILL.md 로 옮기고 commands/ 는 같은 릴리스에서 삭제. 구조 검사(claude plugin validate --strict)와 설명 길이 상한(개별 1,536·합계 8,000)을 CI 게이트로.
- discarded alternatives: 한 릴리스 동안 commands/·skills/ 공존 — 스킬 목록 두 배, 문서도 공존 비권장 | context: fork 적용 — 포크는 대화 이력 없고 사용자와 대화 불가, SCV 명령 흐름과 안 맞음 | 개별 상한만 — 스킬 증가 시 총량 통제 불가하여 합계 상한 채택 | Codex 래퍼 동시 변경 — 이미 skills 구조라 무변경
- refs: scv/promote/20260911-wookiya1364-skills-layout-gates/PLAN.md
- conversation: scv/conversations/20260911-110227-next-features-0-46-1.md

## [2026-09-11 14:46] scv-core-sync-bot — 비운 뒤에도 이어진다 — 압축·/clear·재개 뒤 진행 상황 재주입 archived

- verdict: archived
- why: 세션 시작 훅 템플릿(on-session-start.sh)이 압축·비움·재개 직후 recap(진행 중 계획·최근 결정 5·미결) + 활성 대화 1건 전문(가림 필터 경유)을 싣는다. 스위치 SCV_RESUME_RECAP 기본 on. 새 세션 시작은 등록하지 않는다(preflight 중복). 지켜야 할 것: 훅은 아무 것도 쓰지 않고 항상 exit 0, 폴더는 scv/ 고정(SCV_DIR 무시 — 다른 두 훅과 같음), 심볼릭 링크·탭/개행 파일명은 건너뜀, 파일마다 프로세스를 띄우지 않는다(3천 파일 0.2초).
- path delta: 계획대로 갔으나 적대 검증이 사소 6건 + 가장자리 2건을 잡아 같은 릴리스에 반영 — 링크 추적·특수 파일명·SCV_DIR 어긋남·status 엄격 인식·mtime 동률·파일당 fork 성능·stat 폴백 중복·60줄 넘는 미완 frontmatter. 계획의 '순수부 셋' 은 넷(나머지 활성 대화 목록)이 됐다. PR 은 pr-helper 의 epic 기준(epic/<slug> ← main 생성) 대신 이 저장소의 브랜치 규칙(develop ← feat/*)에 맞춰 직접 연다.
- refs: scv/archive/20260911-wookiya1364-session-resume-recap/PLAN.md
- conversation: scv/conversations/20260911-110227-next-features-0-46-1.md

## [2026-09-11 15:40] scv-core-sync-bot — 명령을 skills 로 — 플러그인 구조·설명 길이를 CI 가 지킨다 archived

- verdict: archived
- why: 래퍼 열다섯 명령이 skills/<action>/SKILL.md 로 옮겨졌고(name: 추가, commands/ 삭제) 호출 이름은 그대로. 투영·갱신 소유 규칙·모델 정책·계약 검사·워크플로가 새 경로를 본다. PR 게이트: claude plugin validate --strict 를 마켓 매니페스트·플러그인 매니페스트·skills·agents 넷에 각각(루트 하나만 돌리면 마켓 매니페스트만 본다 — 적대 검증이 잡음). 코어 검사 test-skill-descriptions.sh: name==디렉터리, 개별 ≤1,536·합계 ≤8,000(현재 5,709), model/context 줄 금지. 지켜야 할 것: CI 에 없는 래퍼 원자성 검사(test-sync-core-atomicity.sh)도 경로 변경 때 같이 고칠 것 — 이번에 빠져 blocker 로 잡혔다.
- path delta: 계획대로 갔으나 적대 검증이 넷을 잡아 반영: 원자성 검사의 commands 참조 20곳(CI 밖), validate 가 루트에서 마켓 매니페스트만 검사(대상 넷으로), 설명 검사의 탭 구분자가 빈 값을 밀어 '없음' 을 못 잡던 것(\x1f 구분자·접힘/이어쓰기 description·따옴표 name), test-delegate-effort 의 commands 기반 래퍼 감지(T9/T10 조용히 SKIP). validate 가 로그인 없이 CI 에서 도는 것은 첫 실행으로 확인 — 대체 경로 불필요. /skill-doctor 실측은 래퍼 릴리스 뒤.
- refs: scv/archive/20260911-wookiya1364-skills-layout-gates/PLAN.md
- conversation: scv/conversations/20260911-110227-next-features-0-46-1.md

## [2026-09-14 09:50] scv-core-sync-bot — help 본문 다이어트 — 매 턴 11k 토큰을 4~5k 로, 동작은 검사가 지킨다

- verdict: adopted
- why: help 는 매 턴 강제 호출이라 본문 28KB(≈11k tok)가 세션 비용의 가장 큰 항목. 분기 전용 본문 11KB 를 protocols/help/ 부속 파일로 빼서 분기에서만 읽고, 훅과 중복인 위임 절은 포인터로, 설명문은 압축. 부속 파일은 기존 배송 경로(export→materialize 재귀 치환→래퍼 트리 교체)로 실려가 래퍼 무변경 — 확인됨.
- discarded alternatives: 1·2단계만 먼저(부속 파일 분리 보류): 절감이 ~3k tok 에 그쳐 기각 · 쉬운 말 절 축소: 열세 규약 공통 계약(run-dry 15p · help-shape T7)이라 이번 범위 밖 · 래퍼 투영에 부속 파일 지원 추가: 조사 결과 불필요
- refs: scv/promote/20260914-wookiya1364-help-body-diet/PLAN.md
- conversation: scv/conversations/20260914-092553-install-check-0-47-0.md

## [2026-09-14 10:02] scv-core-sync-bot — help 매 턴 비용 다이어트 — 재검토로 범위 확장 (스크립트 출력 A·B 합침)

- verdict: adopted
- why: 매 턴 스택 실측 44.5KB(≈17k tok) 중 본문은 2/3. 보조 스크립트가 대화 모드에도 배너·진단(훅과 중복)과 archive 목록 48줄을 찍는다. 대화 모드 출력은 파싱 머리만, archive 목록은 --archive-index 로 분리 → 매 턴 약 18KB(≈6.5k). 인자 없음·위치 인자 출력은 불변이라 기존 검사 무수정.
- discarded alternatives: 훅 진단 블록 압축(약 2KB): 매 턴 진단 주입은 사용자 결정 영역 — 후속 계획으로 · 라우터 변형(대화 루프까지 부속 파일로): 보통 턴마다 Read 증가 — 기각
- refs: scv/promote/20260914-wookiya1364-help-body-diet/PLAN.md
- conversation: scv/conversations/20260914-092553-install-check-0-47-0.md

## [2026-09-14 10:23] scv-core-sync-bot — help 규약은 세션당 한 번만 — 2단계 계획, epic help-turn-cost

- verdict: adopted
- why: 1단계 뒤에도 본문이 매 턴 재주입되어 세션 누적(오늘 8턴 234KB)이 압축을 앞당긴다. 규약 전체는 세션당 1회 Read, 재읽기 시점은 훅 상태(session_id 변화 · SessionStart compact/clear/resume)로 결정적으로. 같은 표식으로 진단도 변동 시에만 전체. 1단계 실측 뒤 구현.
- discarded alternatives: 모델 자기 판단('컨텍스트에 안 보이면 읽어라'): 비결정적이라 기각 · 1단계와 한 PR: 효과 분리 측정 불가라 기각
- refs: scv/promote/20260914-wookiya1364-help-load-once/PLAN.md
- conversation: scv/conversations/20260914-092553-install-check-0-47-0.md

## [2026-09-14 11:56] scv-core-sync-bot — help 매 턴 비용 다이어트 — 17k 토큰을 6~7k 로, 동작은 검사가 지킨다 archived

- verdict: archived
- why: 매 턴 스택 44,458B→17,653B(래퍼 17,963B). 분기 본문 5개를 protocols/help/ 부속 파일로 빼고(래퍼 무변경 — 배송 경로가 하위 폴더를 통째로 실어 나른다), help.sh --with-context 는 파싱 머리만, archive 목록은 --archive-index 로. 배운 것: 래퍼에선 자리표시자 확장으로 본문이 ~390B 커지므로 상한 검사는 래퍼 투영본에서도 돌려야 한다; 규약 문장을 고정한 run-dry 앵커가 다이어트의 실제 마찰(10개 재조준). 지켜야 할 것: 쉬운 말 절·답 모양 절은 계약, 인자 없음·위치 인자 출력은 불변.
- path delta: 계획 순서대로 갔으나 두 번 벗어났다: (1) 본문 상한 14,000B 만으로는 매 턴 상한 18,000B 를 못 맞춰 계획에 없던 절(B0~B2·persistence·최종 노트)까지 압축; (2) TESTS 의 How to run 에서 verify-core --root . 는 export 트리 전용이라 test-profile-and-export 로 교체. VERSION 은 릴리스 chore PR 관례라 미변경.
- refs: scv/archive/20260914-wookiya1364-help-body-diet/PLAN.md
- conversation: scv/conversations/20260914-092553-install-check-0-47-0.md

## [2026-09-14 11:59] scv-core-sync-bot — run-dry 다이어트 — 문장 고정을 구조 검사로, 남는 고정엔 이유를

- verdict: adopted
- why: run-dry 981 중 규약 문장 고정 353(GUIDANCE 전용 80 · mermaid 187 · 중복 3)이 변경 마찰의 원인(help 다이어트에 10개 재조준, promote 면 ~151). 스크립트 실행 검사는 전부 유지, 표현 고정은 구조 검사로, 계약 고정은 why 부착 + 총수 상한. 기능 PR 과 섞지 않고 별도 계획.
- discarded alternatives: 전용 검사와의 중복 제거만: 겹침이 1/38 이라 효과 없음 · 앵커 일괄 삭제: 출처 없이 지우면 결정을 잃는다 — 출처 표 필수 · help-turn-cost 2단계와 합치기: 성격이 달라 기각
- refs: scv/promote/20260914-wookiya1364-run-dry-anchor-diet/PLAN.md
- conversation: scv/conversations/20260914-092553-install-check-0-47-0.md

## [2026-09-14 14:17] scv-core-sync-bot — run-dry 다이어트 — 문장 고정을 구조 검사로, 남는 고정엔 이유를 archived

- verdict: archived
- why: 제거 가능한 고정은 GUIDANCE 전용 32 + 중복 3 뿐 — 처음 감사(~270)는 문자열을 어느 규약에서든 찾은 과대치. 배운 것: 앵커 감사는 대상 파일에서만 세야 하고, git log -S 는 코어 추출 커밋으로 몰려 출처가 안 나온다. 지켜야 할 것: 문장 고정엔 why 필수(총수 ≤120), GUIDANCE 문구는 골격만, 스크립트 실행 검사 241 불변.
- path delta: 범위 축소(사용자 결정 A): 목표 ≤750 → 실측 965; mermaid 세 섹션 구조화와 (b)/(c) 사람 판단 표는 뺐다. why 는 출처 섹션 태그로 자동 부착(계약/표현 판단은 뒤로). 성능: 앵커마다 GUIDANCE 걷어내기 3분 → 파일당 캐시 7초.
- refs: scv/archive/20260914-wookiya1364-run-dry-anchor-diet/PLAN.md
- conversation: scv/conversations/20260914-092553-install-check-0-47-0.md

## [2026-09-16 09:59] scv-core-sync-bot — help 규약은 세션당 한 번만 — 매 턴은 기록 계약만, 진단은 변동 시에만 전체 archived

- verdict: archived
- why: 매 턴 라우터(9.4KB) + 세션당 1회 full.md(6.4KB); 재읽기 시점은 훅 상태(세션 번호 변화·압축/지우기/재개·N턴)로 결정, 진단은 해시 비교로 변동 시에만 전체. 진단 변동 없는 턴 스택 17,653→11,245B. 배운 것: (1) 훅이 잘못된 입력에도 표식을 쓰면 저널 계약(무효 입력엔 아무 것도 안 씀)이 깨진다 — 세션 번호가 없으면 표식 자체를 건드리지 않는다 (2) 되찾기 훅의 '아무 것도 안 쓴다' 계약은 표식 한 파일만 예외로 완화했다 (3) 벤더 페이로드의 호스트 이벤트 이름 검사는 주석까지 본다. 지켜야 할 것: 답 모양 절은 매 턴 라우터에 남는다(잊음 완화의 핵심), mark 없이는 다음 턴 다시 load(자기 회복).
- path delta: 라우터 상한 4,000B 목표 → 9,374B 실측(답 모양 절을 매 턴 유지하기로 — 사용자의 잊음 우려에 대한 답). 세션 번호가 없으면 매 턴 load 가 아니라 표식 비활성(이전 동작 그대로)으로 바꿈. 기록 계약 누락 감사(완화 b)는 범위에서 빼 후속으로. 되찾기 훅 계약 완화(T10 예외)와 delegate 검사의 표식 초기화는 계획에 없던 손질.
- refs: scv/archive/20260914-wookiya1364-help-load-once/PLAN.md
- conversation: scv/conversations/20260914-092553-install-check-0-47-0.md

## [2026-09-16 13:34] scv-core-sync-bot — 규약 지문 메아리 — 잊었는지 묻지 않고, 지문과 답 모양으로 잡아 다시 싣는다

- verdict: adopted
- why: 모델의 주의는 못 재므로 행동 체크섬으로: 규약을 읽은 컨텍스트에만 있는 무작위 지문을 매 턴 append 에 적게 하고 Stop 훅이 부재를 감지해 다음 턴 강제 재읽기; Stop 훅의 답 모양 린트로 계약 위반도 다음 턴 경고+재읽기. 통신 체크섬·재전송, 영상 참조 프레임 검사와 같은 구조. 기존 '기록 누락 감사'를 대체.
- discarded alternatives: 규약 암기 후 LLM 지식과 비교: 규약은 지식이 아니라 컨텍스트라 불가·자기보고 신뢰 불가 · Stop 훅으로 답 차단: non-blocking 계약 위반 · 라우터에 지문 싣기: 메아리 무의미
- refs: scv/promote/20260916-wookiya1364-help-protocol-echo/PLAN.md
- conversation: scv/conversations/20260914-092553-install-check-0-47-0.md

## [2026-09-16 17:42] scv-core-sync-bot — 규약 지문 메아리 — 잊었는지 묻지 않고, 지문과 답 모양으로 잡아 다시 싣는다

- verdict: archived
- why: 규약을 읽은 컨텍스트에만 있는 8자리 지문을 매 턴 기록에 적게 하고 종료 훅이 표식과 비교한다 — 없거나 다르면 protocol=0 으로 되돌려 다음 턴에 규약을 다시 싣는다(빠진 뒤 재읽기까지 최대 10턴 → 다음 턴). 답 골격 린트(첫 문단 문장 수·결론 없이 표 시작·첫 문단 코드값·결정표 추천 열)도 같은 신호. 종료 훅은 여전히 답을 막지 않는다. 지문은 라우터·훅 출력·PROTOCOL 줄에 절대 싣지 않는다(검사) — 구현 중 diag 의 brief 줄에 지문이 새던 필드 읽기 결함을 검사가 잡았다.
- path delta: mark 출력 JSON 에도 지문을 싣는다(규약을 읽은 턴에만 실행되므로 불변식 유지) — 파일만 읽게 하면 mark 전엔 파일이 없어 순서가 꼬인다. 종료 훅은 저널 꼬리(4000B)와 별개로 마지막 어시스턴트 메시지 전문(64KB)을 뽑아 린트한다. 범위 밖 둘: 회귀 러너 게이트 상한 300→600(코어 검사 47개 ≈290초, 새 검사가 더해지자 보관 계약 3건이 같은 게이트로 붉게 떴다) · 래퍼 통합 문서에 훅이 쓰는 파일 넷 명시.
- refs: scv/archive/20260916-wookiya1364-help-protocol-echo/PLAN.md
- conversation: scv/conversations/20260914-092553-install-check-0-47-0.md

## [2026-09-16 21:58] scv-core-sync-bot — 답 모양 검사는 이번 턴의 답만 본다 — 기록 경합 제거

- verdict: adopted
- why: 0.50.0 린트가 원본(transcript)의 마지막 답을 읽는데 호스트가 원본을 비동기로 적어 훅이 한 턴 전 답을 봄(관찰 2건, 같은 초). 호스트가 넘기는 last_assistant_message 를 1순위로, 없으면 원본을 턴 경계로 잘라 1초 안에서 재시도, 그래도 없으면 생략(src=none). 따옴표 안 마침표 오탐도 함께.
- discarded alternatives: 값 없는 호스트에서 린트를 끄기 — 사용자가 '무조건 적용' 을 요구해 기각 · 로그 형식 완전 불변 — 사후 검증을 위해 끝에 src 토큰 하나는 덧붙이기로
- refs: scv/promote/20260916-wookiya1364-answer-lint-turn-race/PLAN.md
- conversation: scv/conversations/20260914-092553-install-check-0-47-0.md

## [2026-09-16 23:21] scv-core-sync-bot — 답 모양 검사는 이번 턴의 답만 본다 — 기록 경합 제거 archived

- verdict: archived
- why: 종료 훅의 린트 본문 출처를 셋으로 고정: 호스트가 넘긴 last_assistant_message → 원본의 이번 턴(마지막 사람 프롬프트 이후, 1초 안 재시도) → 없음(생략). 낡은 답을 보는 경우 0. 드리프트 줄 끝 src= 토큰으로 사후 검증 가능. 따옴표·괄호 안 마침표는 문장으로 안 센다. 지켜야 할 것: 지문 검사 경로 불변, U(사람 프롬프트) 없는 창은 안전 쪽(생략), 스위치 둘 다 off 면 읽지 않음, 템플릿 파일 변경 시 TEMPLATE_DIGEST 재계산.
- path delta: as planned — 추가로 test-help-echo 하네스의 원본 흉내에 사람 프롬프트 줄을 넣었다(새 규칙상 U 없으면 생략이라 옛 흉내가 붉어짐). 회귀 1차 9건은 코드 문제가 아니라 커밋 전 diff 검사·지문 미갱신.
- refs: scv/archive/20260916-wookiya1364-answer-lint-turn-race/PLAN.md
- conversation: scv/conversations/20260914-092553-install-check-0-47-0.md

## [2026-09-16 23:33] scv-core-sync-bot — 매 턴 라우터 다이어트 — 답 모양은 남기고 나머지는 압축, 진단 안내문은 직접 부를 때만

- verdict: adopted
- why: 매 턴 스택 ≈12.6KB(라우터 9.7KB + 훅 1.5KB + 헬퍼). 답 모양·언어·쉬운 말 절은 바이트 그대로 두고(사용자 결정: 잊음 우려 유지, run-dry [15p] 공통 문구) 기록 계약·헬퍼·규약 읽기 절 압축, 배경 조사 절은 full.md 로 → 라우터 ≤7KB. 변동 턴 preflight 는 진단 본문 + 권장 첫 줄만(Learn more·hydrate 방법 제거) → ≤2KB. 상한 하향 잠금.
- discarded alternatives: 답 모양 절을 full.md 로 이동(라우터 ≈4.2KB, −5.5KB/턴) — 사용자가 매 턴 유지를 택함 · 매 턴 Skill 호출 자체를 훅 명령으로 대체 — always-on 계약 검사들과 얽혀 별도 계획으로
- refs: scv/promote/20260916-wookiya1364-help-router-diet/PLAN.md
- conversation: scv/conversations/20260914-092553-install-check-0-47-0.md

## [2026-09-16 23:59] scv-core-sync-bot — 매 턴 라우터 다이어트 — 답 모양은 남기고 나머지는 압축, 진단 안내문은 직접 부를 때만 archived

- verdict: archived
- why: 라우터 9,670→7,115B(−26%), 매 턴 스택 ≈9.0KB, 변동 턴 preflight ≈1.5KB. 언어·쉬운 말·답 모양 절은 md5 로 고정, 위임 절은 full.md 로. 지켜야 할 것: 다른 검사가 정확한 문구로 고정한 계약 문장(nothing worth keeping · rejected on purpose · Short turns skip this question entirely · no conversation file yet, open one · one question per turn · dependent question or one Decisions table — never both)과 명령 셋은 한 줄 안에 그대로. 상한 7,500/9,500/9,000.
- path delta: 목표 7,000B 는 고정 절 4,529B + 계약 문구·명령 ≈1,000B 가 바닥이라 7,115B 에서 멈춤 → 사용자 결정으로 T1 7,200. 추가로 run-dry 의 printf|grep 파이프 44곳을 히어스트링으로(macOS pipefail SIGPIPE 간헐 실패).
- refs: scv/archive/20260916-wookiya1364-help-router-diet/PLAN.md
- conversation: scv/conversations/20260914-092553-install-check-0-47-0.md

## [2026-09-17 07:28] scv-core-sync-bot — SCV 자체 그래프 — 문서·계획·동시변경을 의존성 0 으로, graphify 제거

- verdict: adopted
- why: graphify 는 52개 계획 중 실사용 0, Python+LLM 무게, 문서 그래프 하나에만 쓰임. SCV 가 이미 가진 재료(docs 링크 · 보관 계획→파일 · 결정 참조 · 동시변경)로 bash+jq 그래프를 scv/.graph/ 에 자동 재생성하고, 영향 조회(impact)를 work 헤더·회귀 앞단에 붙인다. 문서 범위 docs/+README+core/contracts(설정 키로 변경). graphify 참조 전부 제거.
- discarded alternatives: 자체 그래프만 먼저 만들고 graphify 제거는 다음 계획 — 경로가 둘 남아 기각 · 산출물 커밋(scv/graph/) — 보관마다 큰 diff 라 무시 파일로 · docs/ 만 — 계약 문서가 빠져 기각 · git numstat 동시변경 — 계획 단위가 잡음이 적어 이번엔 제외
- refs: scv/promote/20260917-wookiya1364-scv-own-graph/PLAN.md
- conversation: scv/conversations/20260914-092553-install-check-0-47-0.md

## [2026-09-17 08:38] scv-core-sync-bot — SCV 자체 그래프 — 문서·계획·동시변경을 의존성 0 으로, graphify 제거 archived

- verdict: archived
- why: graph.sh(build/status/ensure/impact/report) + lib/graph.sh 로 scv/.graph/ 를 bash+jq 만으로 만든다(55 계획 ≈1.8초, 노드 421 · 링크 9,587). 소비처 넷·help·install-deps·host-profile·regression 이 새 그래프를 쓰고 graphify 참조 0. 지켜야 할 것: 순수부의 jq 프로그램은 함수 밖 상수(검사기가 > 와 sort_by 를 오인) · 결정적 출력(built_at 만 시각) · 없는 경로는 missing 표시 · SCV_GRAPH=off/jq 없음은 막지 않음 · 템플릿 변경 시 TEMPLATE_DIGEST · promote.md 줄 수 변화 시 guard.md 예외 앵커.
- path delta: as planned — 추가로 regression.sh 에 --dry/--changed, work.sh 에 IMPACT 블록. 놀란 것: 순수성 검사기가 jq 본문의 비교 연산자(>)를 리다이렉션으로, sort_by 를 sort 명령으로 읽음 → jq 프로그램을 함수 밖 상수로. bash 의 "${1:-{}}" 가 닫는 중괄호를 덧붙이는 함정. 병렬 회귀 실행 시 빌드 2초 검사(T6)가 부하로 붉을 수 있음(단독 실행 녹색).
- refs: scv/archive/20260917-wookiya1364-scv-own-graph/PLAN.md
- conversation: scv/conversations/20260914-092553-install-check-0-47-0.md

## [2026-09-17 08:54] scv-core-sync-bot — Graft 어댑터 — 있으면 코드 영향 범위와 관련 코드 후보를 덧붙이고, 없으면 조용히 생략

- verdict: adopted
- why: 자체 그래프(이력)와 Graft(현재 의존)는 겹치지 않는다. Graft 를 필수가 아닌 선택 제공자로: graft 가 PATH 에 있고 graft/ 가 있으면 회귀 앞단에 blast(정적 영향), work/promote 헤더에 ask(관련 코드 후보). 없으면 GRAFT_STATUS: absent 한 줄뿐. 설치·init·훅은 SCV 가 하지 않는다(--no-hooks --no-statusline 안내만). Graft 는 bash 미지원 — 이 저장소에선 실증 불가, 가짜 graft 픽스처로 계약 검증.
- discarded alternatives: Graft 결과를 자체 그래프에 합치기 — 스키마가 문서화되지 않아 이번엔 나란히만 · 이번 릴리스에서 제외 — 사용자가 포함을 택함
- refs: scv/promote/20260917-wookiya1364-graft-adapter/PLAN.md
- conversation: scv/conversations/20260914-092553-install-check-0-47-0.md

## [2026-09-17 09:18] scv-core-sync-bot — Graft 어댑터 — 있으면 코드 영향 범위와 관련 코드 후보를 덧붙이고, 없으면 조용히 생략 archived

- verdict: archived
- why: graft.sh(status/blast/ask) + lib/graft.sh. 없으면 GRAFT_STATUS: absent 한 줄이 유일한 차이. ready 면 회귀 앞단 blast 블록·work 헤더 ask 후보. 지켜야 할 것: SCV 는 graft 를 설치·init·build·훅하지 않음 · 시간 제한·실패는 exit 0 · 자체 그래프 블록 아래에만 · 소스에 제어 문자 없이 jq 유니코드 이스케이프로 구분자.
- path delta: as planned — 놀란 것: Graft 는 bash 미지원(이 저장소에서 실증 불가, 픽스처로 계약 검증). 소스에 US 제어 문자를 넣으면 이 도구의 명령 검증에 걸린다 — jq 이스케이프로 대체.
- refs: scv/archive/20260917-wookiya1364-graft-adapter/PLAN.md
- conversation: scv/conversations/20260914-092553-install-check-0-47-0.md

## [2026-09-17 14:52] scv-core-sync-bot — 변경 지도 — 계획서가 바뀔 함수를 선언하고, Graft 가 대조하고, 문서가 그린다

- verdict: adopted
- why: 읽는 사람이 추가·변경·삭제를 그림으로 한눈에 보게 한다. 파이프라인 절과 화면의 단계 태그가 이미 있으므로, 새 개념을 넣는 대신 빈칸을 메우는 일로 잡았다. Graft 는 선택 제공자로 두어 없어도 문서가 완성된다.
- discarded alternatives: Graft 가 A/M/D 를 직접 판정하게 하는 안 — Graft 는 존재하는 코드만 보므로 구현 전 계획에서는 빈 결과가 나온다. / 계획서에 표를 미리 적어 고정하는 안 — 실제 변경과 벌어진다. / 파일 단위 A/M/D — 함수 단위여야 화면·파이프라인과 이어진다.
- refs: scv/promote/20260917-wookiya1364-deck-change-map/PLAN.md
- conversation: scv/conversations/20260917-133700-release-0512-verify.md

## [2026-09-17 17:23] scv-core-sync-bot — 변경 지도 배송 + 고정 밀리초 예산 제거

- verdict: archived
- why: 계획서가 함수 단위로 추가·변경·삭제를 선언하고, deck 이 그것을 상태별 색 그림과 표로 그린다. 화면의 번호도 자기를 움직이는 함수와 그 상태를 함께 보여준다. Graft 는 선언을 코드와 대조하는 선택 제공자이며, 없으면 설치 명령만 안내하고 나머지는 그대로 그려진다. 함께, 세 검사에 박혀 있던 고정 밀리초 예산을 기계 사정에 맞춰 늘어나는 예산으로 바꿨다 — 이것이 부하에서 계획 25건을 한꺼번에 붉게 만들던 원인이다.
- discarded alternatives: Graft 가 추가·변경·삭제를 직접 판정하게 하는 안 — 존재하는 코드만 보므로 구현 전에는 빈 결과가 난다. / 흔들리는 단언에 재시도를 붙이는 안 — 실패를 두 번 기다릴 뿐 기준이 여전히 기계에 달려 있다. / 예산을 그냥 크게 키우는 안 — 빠른 기계에서 진짜 느려짐을 놓친다.
- path delta: 계획에 없던 일 셋을 더했다. (1) Graft 응답을 원본 JSON 대신 어댑터의 사람용 후보 줄로 읽는다 — JSON 모양 추정은 어댑터가 이미 떠안고 있어 두 번 할 이유가 없었다. (2) deck 프로토콜에 변경 지도 절을 넣었다 — 약속 문서가 실제 동작을 말하지 않으면 계약이 아니다. (3) 검증 도중 발견한 시간 예산 흔들림을 같은 계획 안에서 고쳤다. 순수 단계는 계획의 5개가 아니라 7개로 나뉘었다.
- refs: scv/archive/20260917-wookiya1364-deck-change-map/PLAN.md
- conversation: scv/conversations/20260917-133700-release-0512-verify.md

## [2026-09-18 11:22] scv-core-sync-bot — 지난 작업 찾기 — 제목이 아니라 본문까지 훑는다

- verdict: adopted
- why: 제목만 보고 고르면 놓친다 — '회귀' '훅' '설정' 은 제목에 0건인데 본문에 25~30건씩 있다. 본문 전체 훑기는 37ms 로 사실상 공짜인데 쓰지 않고 있었다. 결정 기록을 이름으로 꺼내 그 구간만 읽는 기존 도우미와 같은 방식을 아카이브 검색에도 적용한다.
- discarded alternatives: 의미 검색(임베딩) — 설치할 것이 늘어나 '설치 없이 돈다' 는 원칙이 깨진다. / 색인 파일을 미리 만들어 두기 — 훑는 데 37ms 면 충분하고 색인은 낡는다. / 제목 목록을 없애기 — 새 훑기가 빈손일 때 돌아갈 자리가 필요하다. / Code Mode 의 자바스크립트 실행 환경 도입 — 같은 이유로 원칙과 충돌한다.
- refs: scv/promote/20260918-wookiya1364-archive-body-search/PLAN.md
- conversation: scv/conversations/20260917-133700-release-0512-verify.md

## [2026-09-18 12:33] scv-core-sync-bot — 지난 작업 찾기 본문 훑기 배송

- verdict: archived
- why: 제목만 보던 아카이브 검색이 본문까지 훑는다. 보관된 계획서와 그 검사·구조·보관 기록, 소비된 원자료, 대화(보관 하위 폴더 포함), 결정 기록 244파일 22,510줄을 한 번에 보고 맞는 대목만 출처와 함께 낸다. 줄 단위로 함께 나온 낱말 수를 세고 계획 폴더로 묶어 대표 줄 하나만 보인다. 읽기만 하며 설치할 것을 늘리지 않는다.
- discarded alternatives: 의미 검색 — 설치할 것이 늘어 원칙과 충돌. / 미리 만드는 색인 — 훑는 데 0.2초면 충분하고 색인은 낡는다. / 제목 목록 제거 — 훑기가 빈손일 때 돌아갈 자리가 필요하다. / 파일 단위 점수 — 한 계획이 네 문서로 상위를 독차지하고 보여주는 대목이 엉뚱해진다.
- path delta: 계획대로 갔지만 구현 중 내 실수 넷을 잡았다. (1) 계획에 적어둔 '한 번에 끝내라' 를 내가 어겨 줄마다 셸로 돌려 11초가 걸렸다 — 그 규칙은 훑기 뒤 계산에도 적용된다. (2) 따옴표가 깨진 줄이 74KB 에 셸 치환을 돌려 1.5초를 먹었다. (3) 검색 도구는 파일이 하나뿐이면 이름을 생략한다 — 이름 표시를 강제하지 않으면 기록이 하나인 프로젝트에서 항상 빈손이 된다. (4) 이 시스템의 문자 도구가 한글을 바이트로 세어 자르기가 글자를 깼다 — 자르기를 보여줄 몇 줄로 옮겼다. 그리고 외부 명령을 쓰는 함수는 순수가 아니라 결정적으로 표시해야 하고, awk 프로그램 글은 함수 밖 상수로 둬야 검사기가 오해하지 않는다.
- refs: scv/archive/20260918-wookiya1364-archive-body-search/PLAN.md
- conversation: scv/conversations/20260917-133700-release-0512-verify.md

## [2026-09-20 12:13] wookiya1364 — 규칙 헌법 — 최상위 불변식과 해소 순서 한 문장

- verdict: adopted
- why: 규칙이 프로토콜 3,811줄·훅·계약·템플릿에 흩어져 서로 어긋나는 쌍이 여섯(A~F) 확인됐고, 근본 원인은 우선순위를 말하는 자리가 세 곳에 국소적으로만 있고 전역 규칙이 없다는 것. SCV.md Top-level rules 를 최상위 층으로 승격해 조항 7개 이하 + 해소 순서 한 문장을 한 곳에만 두고, 옛 3곳은 참조로 바꾸고, 유일성 검사와 중복 요구 래칫으로 재발을 막는다.
- discarded alternatives: 저장소 전용 계약 문서(core/contracts)에 두기 — 런타임 에이전트가 읽지 못하고 다운스트림에 배송되지 않는다. / 개념 1(삭감 일괄 결정 표)을 먼저 도입 — regression.md 21행과 정면 충돌, 기존 충돌을 먼저 해소해야 한다. / 결정 프리미티브화(개념 5)를 먼저 — 위계 없이 큰 규칙을 하나 더 얹는 것과 같다. / 검사 b 를 첫날부터 게이트로 — 의도된 반복 문장이 많아 오탐으로 막힌다, 래칫으로 시작. / 옛 우선순위 문장 3곳을 그대로 두고 헌법이 인용 — '한 곳에만' 이 약해진다.
- refs: scv/promote/20260920-wookiya1364-rule-constitution/PLAN.md
- conversation: scv/conversations/20260920-112254-jev-laya-concepts-scv.md

## [2026-09-20 12:25] wookiya1364 — 충돌 A 해소를 규칙 헌법 계획에 합친다

- verdict: adopted
- why: 해소 순서만 두면 지금 텍스트에서는 더 좁은 regression 규칙(슬러그마다 질문)이 이겨, 배송 직후 판정이 사용자 결정(help 쪽 결정 표 하나)과 반대가 되는 공백이 생긴다. regression.md 의 삭감 질문 규칙 한 곳을 원문 불변 예외에 더해 이 계획에서 함께 고치고 대체 선언을 붙여 공백을 없앤다. 구현체를 보고 어색하면 되돌린다.
- discarded alternatives: 후속 계획 ②로 미루기 — 릴리스 사이에 결정과 반대인 판정 공백이 남는다. / work.md 9c 의 슬러그별 supersede 확인까지 함께 고치기 — 삭감과 다른 상황, 범위가 번진다.
- refs: scv/promote/20260920-wookiya1364-rule-constitution/PLAN.md
- conversation: scv/conversations/20260920-112254-jev-laya-concepts-scv.md

## [2026-09-20 14:27] wookiya1364 — journal-index 계약을 obsolete 로 — 검사 파일이 decision-index 에서 지워졌다

- verdict: obsolete
- why: 보관 계약의 실행 명령이 core/tests/test-journal-index.sh 를 가리키는데, 그 파일은 20260824 decision-index(f124557 '결정이 스스로 색인된다')가 지웠다. decision-index 가 supersedes 를 선언했어야 했으나 비어 있어 회귀에서 붉었다. 기능은 decision-index 가 이어받았다.
- refs: scv/archive/20260823-wookiya1364-journal-index/PLAN.md

## [2026-09-20 14:27] wookiya1364 — deck-change-map 계약을 obsolete 로 — 배송되지 않은 검사 파일을 가리킨다

- verdict: obsolete
- why: 실행 명령이 core/tests/test-timing-budget.sh 를 요구하지만 그 파일은 git 이력에 없다 — 같은 배송에서 고정 밀리초 예산을 제거하며 검사도 함께 사라졌다. 기능(변경 지도)은 살아 있고 test-deck-change-map.sh 가 core 검사 루프와 CI 에서 계속 돈다. 회귀 목록에서만 뺀다.
- refs: scv/archive/20260917-wookiya1364-deck-change-map/PLAN.md

## [2026-09-20 17:59] wookiya1364 — 규칙 헌법 배송 — 조항 7 + 해소 순서 한 곳, 충돌 A 닫힘, 재발 검사

- verdict: archived
- why: scv/SCV.md Top-level rules 가 최상위 층이 됐다: 조항 7개(묻고 추측하지 않는다·보관 불변·영수증 없는 쓰기 금지·같은 요구는 한 곳에만·검증 없는 완료 선언 금지·순수함수 파이프라인·사용자에게 양보)와 출처, 해소 순서 한 문단. 우선순위를 말하던 3곳은 참조로. regression 삭감은 결정 표 하나로(옛 규칙 대체 선언). 검사 (a) 우선순위 서술 유일성 게이트 + (b) 중복 요구 래칫(기준선 11, 그중 2는 13개 프로토콜에 복제된 쉬운 말 절 — 4조의 최대 위반이 첫날 드러남). 지켜야 할 것: 새 규칙 문서는 우선순위를 적지 말고 Top-level rules 를 참조한다. 허용목록에 후속이 참조로 바꿀 work.md 두 줄이 남아 있다.
- path delta: 넷. (1) 조항 구성 — 옛 1·2조를 합치고 순수함수 파이프라인을 6조로: codegen 의 'Guardrails 는 파이프라인 규칙을 못 이긴다' 를 참조로 바꾸려면 파이프라인이 헌법 층이어야 뜻이 보존된다. (2) TEMPLATE_VERSION 을 올리지 않음 — 릴리스 규칙(스키마 변경에만)과 지문 기반 자동 갱신을 구현 중 확인. (3) 순수부를 core/scripts/lib 로 — 순수성 검사기가 거기만 본다; 첫 판에 awk 비교 연산자를 리다이렉션으로 오해한 위반 2건을 잡아 상수로 뺐다. (4) 사용자 지시로 계획 밖 수정 5건: 맥 전용 테스트 버그 2건(GNU sed -i, awk \x 16진 BOM), 회귀 실행기가 설정값(SCV_LANG)을 자식에 흘리던 것(env_load 가 새로 내보낸 키만 지움, T7), 보관 색인이 보관 때만 재생성되어 obsolete 표시가 효력 없던 것(archive-index.sh 추출 + 삭감 절차에 새로 고침 단계), 지워진 검사 파일을 가리키던 계약 2건 obsolete. 회귀 17건 붉음 → 43/43 초록. 리눅스 실측은 PR CI 에서.
- refs: scv/archive/20260920-wookiya1364-rule-constitution/PLAN.md
- conversation: scv/conversations/20260920-112254-jev-laya-concepts-scv.md

## [2026-09-20 20:52] wookiya1364 — Graft 안내 — 계획·구현 때 먼저 알리고 설치까지

- verdict: adopted
- why: Graft 는 선택 제공자라 없으면 status 한 줄만 찍히고 끝나, 사용자가 무엇이 좋아지는지·어떻게 설치하는지 들을 기회가 없었다. absent 이고 Graft 지원 언어 파일이 있을 때만 promote·work·codegen 헤더에 안내 한 줄(효과 + 설치 명령)을 실어 프로토콜이 그대로 전달한다. 문구·설치 명령은 lib 한 곳(4조). 강제 아님 — 묻지도 막지도 않는다.
- discarded alternatives: 설치를 묻는 질문 추가 — 강제로 읽힌다, 사용자가 '강제는 아니다' 라고 함. / 모든 액션에 안내 — 매 턴 반복은 피로. / 언어 판별 없이 항상 안내 — bash 저장소에서 설치해도 빈 결과가 나와 신뢰를 잃는다. / 프로토콜마다 문구를 적기 — 4조 위반, 검사 (b) 에 걸린다.
- refs: scv/promote/20260920-wookiya1364-graft-guidance/PLAN.md

## [2026-09-20 20:52] wookiya1364 — 규칙 충돌 후속 — B~E 해소, 허용목록 두 줄 참조화, pr-helper 재실행 누출

- verdict: adopted
- why: 규칙 헌법이 남긴 것들을 한 계획으로 닫는다. B 는 B0 에 '주제가 명백히 다르면 새로 열고 한 줄' 예외, C 는 상시 문구에 단계 규칙 우선(참조) + 래퍼 두 곳 핸드오프 이슈, D 는 기록 의무를 contracts/recording.md 한 곳에 두고 대화 있는 액션 7개에 포인터, E 는 sync 동의 기준 한 문장. work.md 두 문장을 참조화해 허용목록의 '후속' 줄을 비우고, 실행기의 설정 누출 차단 함수를 lib 로 올려 pr-helper 재실행도 같은 것을 쓴다.
- discarded alternatives: C 를 래퍼 파일 직접 수정으로 — 어댑터 소유 영역, 이 저장소에서 안 고친다. / D 를 헌법 조항으로 — 조항은 7개 상한이고 절차 본문은 계약이 맞다. / D 를 변경 액션 4개로만 — 읽기 액션도 사용자 말이 오가므로 7개. / 기존 5개 기록 문장을 계약으로 통째 이전 — 원문 수정이 커져 이번엔 링크만.
- refs: scv/promote/20260920-wookiya1364-rule-conflicts-followup/PLAN.md

## [2026-09-20 21:46] wookiya1364 — Graft 안내 배송 — 없으면 무엇이 좋아지는지와 설치 방법을 헤더 한 줄로

- verdict: archived
- why: graft.sh status 가 absent/no-graph 이고 저장소에 Graft 지원 언어 파일이 있을 때 GRAFT_NOTICE 한 줄(효과 + 설치 또는 init 명령)을 낸다. promote·work 헬퍼가 헤더에 그대로 실고 프로토콜은 '그대로 전달' 한 문장. 지원 언어 판별은 추적 파일 확장자 ∩ README 언어 목록(lib 상수). 문구·설치 명령은 lib/graft.sh 한 곳, install-deps 도 상수 참조. 지켜야 할 것: 안내는 한 줄이고 묻지도 막지도 않는다; 문구를 다른 파일에 복제하지 않는다.
- path delta: 셋. (1) 이 저장소는 bash 만이 아니었다 — DeckUI JS/TS 29개가 지원 언어로 잡혀 여기서도 안내가 나온다(규칙대로, 거짓 안내 아님); 비율 임계값은 두지 않았다. (2) codegen 프로토콜에는 문장을 더하지 않았다 — work Steps 1–5b 를 verbatim 으로 따른다고 이미 적혀 있어 더하면 4조 위반. (3) no-graph 는 설치 명령이 아니라 graft init 안내로 확정. 그 외 as planned.
- refs: scv/archive/20260920-wookiya1364-graft-guidance/PLAN.md

## [2026-09-21 00:52] wookiya1364 — 규칙 충돌 후속 배송 — B~E 닫힘, 기록 계약 한 곳, 누출 차단 함수 하나

- verdict: archived
- why: B: help B0 에 '주제가 명백히 다르면 묻지 않고 새로 열고 한 줄' 예외. C: 상시 문구에 '실행 중 액션의 단계 규칙이 먼저(해소 순서 참조)' + 래퍼 둘에 핸드오프 이슈(#269, #206). D: core/contracts/recording.md 가 기록 의무의 유일한 본문, Core 프로토콜 13개가 ## Recording 한 줄로 가리킨다. E: sync 동의 기준 한 문장(삭제 없는 갱신 자동, 삭제 있으면 미리보기+승인). work.md 두 문장 참조화 → 허용목록의 '후속' 줄 0. env_settings_unset_args 를 lib 로 올려 실행기·pr-helper 가 같은 함수(T8). 지켜야 할 것: 새 프로토콜은 ## Recording 절과 우선순위 참조형을 갖는다; 보관 계약이 고정한 구절은 문장을 고칠 때 한 줄 안에 살려 둔다.
- path delta: 다섯. (1) ## Recording 절은 쉬운 말 절 뒤에 — run-dry 가 쉬운 말 절의 위치를 고정한다. (2) 절 삽입으로 guard 계약의 줄 번호 앵커 3개가 +4 밀려 고쳤다 — 줄 번호 앵커는 깨지기 쉽다(후속: 문구 앵커). (3) help.md 크기 예산(7200B) 때문에 포인터를 한 줄로 줄여 13개 모두 같은 한 줄. (4) regression 프로토콜도 포함(12→13). (5) 8월 보관 계약 T3 가 'Guardrails override them' 구절을 grep 으로 고정하고 있어, 새 참조형 문장 안에 그 구절을 한 줄로 살렸다 — supersedes 로 그 계획을 통째 건너뛰는 것은 과했다.
- refs: scv/archive/20260920-wookiya1364-rule-conflicts-followup/PLAN.md

## [2026-09-21 07:51] wookiya1364 — 미결 6건 후속 — 결정 계약 한 곳, 중복 검사 허용목록, 갱신 거부 때 커밋 안내

- verdict: adopted
- why: 어제 보관한 세 계획이 남긴 미결 여섯을 사용자 결정대로 닫는다: 1 Graft 언어 목록은 README 와 일치 확인(날짜 갱신), 2 no-graph 분기는 0.55.0 에 이미 있음, 3 대화 있는 액션 7개 유지, 4 결정 로그 설명 단락을 contracts/decisions.md 한 곳으로, 5 자동 갱신 PARTIAL·drift 문구에 커밋 안내, 6 검사 (b) 의도된 반복은 이유 있는 허용목록으로. 끝나면 코어 0.56.0 과 래퍼 둘 릴리스.
- discarded alternatives: help 라우터의 턴 기록 블록 축약 — full.md 없이도 서야 하는 계약이고 예산 안이라 두었다. 검사 (b) 알고리즘 변경 — 오탐은 허용목록으로 충분하다. 미결 2 를 다시 구현 — 이미 있고 검사가 잠근다.
- refs: scv/promote/20260921-wookiya1364-open-items-followup/PLAN.md
- conversation: scv/conversations/20260921-073800-plugin-0550-apply-check.md

## [2026-09-21 07:51] wookiya1364 — 미결 2 — Graft no-graph 분기는 0.55.0 에 이미 닫혔다

- verdict: not-needed
- why: graft-guidance 계획서의 미결 메모는 구현 중에 적혔고, 배송본의 scv_graft_notice 에 no-graph 분기(graft init 안내)가 있으며 test-graft-adapter.sh 가 잠근다. 사용자 결정 '분기 하나 추가' 는 확인 결과 이미 충족 — 새 코드 없음.
- refs: core/scripts/lib/graft.sh, core/tests/test-graft-adapter.sh
- conversation: scv/conversations/20260921-073800-plugin-0550-apply-check.md

## [2026-09-21 07:51] wookiya1364 — 미결 3 — 대화가 있는 액션은 7개로 유지

- verdict: adopted
- why: rule-conflicts-followup 의 D 범위 해석(status 처럼 읽기만 하는 액션도 사용자가 출력을 보고 말을 덧붙일 수 있어 포함)을 사용자가 2026-09-21 확정. 줄이지 않는다.
- discarded alternatives: 읽기 전용 액션 제외 — 그 턴의 사용자 발언이 기록되지 않는 구멍이 다시 생긴다.
- refs: scv/archive/20260920-wookiya1364-rule-conflicts-followup/PLAN.md
- conversation: scv/conversations/20260921-073800-plugin-0550-apply-check.md

## [2026-09-21 09:05] wookiya1364 — 미결 6건 후속 배송 — 결정 계약 한 곳, 허용목록으로 기준선 11→3, 갱신 거부 때 커밋 안내

- verdict: archived
- why: 결정 로그 규칙은 core/contracts/decisions.md 한 곳 — promote·work·regression 은 스크립트 블록 + 자기 엔트리 블록 + 포인터만 갖는다(run-dry [16] 계약은 그대로). 자동 갱신 PARTIAL 머리줄과 drift 설명이 '커밋(또는 되돌리기)하면 다음 액션이 갱신' 을 말한다. 검사 (b) 는 이유 있는 허용목록(6건)을 래칫 앞에서 빼고 기준선은 빚 3건만. Graft 언어 목록은 README 와 일치(23개) 확인, no-graph 는 이미 있음, 대화 액션 7개 유지. 배운 것: bash 의 local 한 줄에서 앞 변수를 참조하면 확장이 먼저라 바깥 값을 본다 — ratchet_new 가 전역 base 를 읽던 잠복 버그를 함께 고쳤다. 줄 번호 앵커(guard.md)는 프로토콜을 줄이면 반드시 어긋난다 — 후속에서 문구 앵커로.
- path delta: 계획대로 — 단, 예상 못 한 두 가지: guard.md 의 줄 번호 앵커 재지정(986→975), 범위 목록의 줄 끝 주석이 드리프트 검사 글로브를 깨서 주석을 별도 줄로.
- refs: scv/archive/20260921-wookiya1364-open-items-followup/PLAN.md
- conversation: scv/conversations/20260921-073800-plugin-0550-apply-check.md

## [2026-09-21 15:28] wookiya1364 — 후속 다섯 — 문구 앵커, 경계 계약 한 곳, 재실행 시간 초과 안내

- verdict: adopted
- why: 0.56.0 배송이 남긴 후속 다섯을 한 번에 닫는다: 가드 예외 앵커를 줄 번호에서 문구로(문서를 줄여도 어긋나지 않게), 세 프로토콜의 경계 문장을 contracts/boundaries.md 한 곳으로(검사 (b) 기준선 0), pr-helper 증거 재실행이 시간 초과면 그렇게 말하게(원인 추정: 600초 제한). 코덱스 갱신 명령 문구는 래퍼 PR #215 로 이미 정정. 끝나면 코어 0.57.0 + 래퍼 둘.
- discarded alternatives: 재실행 기본 제한 상향 — 일반 프로젝트엔 600초가 충분하고 이 저장소는 설정으로 올린다. 9c 질문 템플릿 반복을 한 문서로 모으기 — 두 액션이 각자 사용자에게 보여주는 템플릿이라 허용목록에 이유와 함께.
- refs: scv/promote/20260921-wookiya1364-followup-five/PLAN.md
- conversation: scv/conversations/20260921-152000-plugin-0560-apply-check.md

## [2026-09-21 16:39] wookiya1364 — 후속 다섯 배송 — 문구 앵커, 경계 계약 한 곳, 재실행 종료 사유 안내

- verdict: archived
- why: 가드 예외는 문구 앵커(path:"문구" — 이유)로, 검사는 문구가 한 줄에만 있고 그 줄이 어휘에 걸리는지 보며 자가검사 3건이 잠근다. 경계 요구 셋은 contracts/boundaries.md 한 곳, 세 프로토콜은 규범 어휘 없는 포인터 한 줄(포인터가 규범 어휘를 담으면 그 자체가 새 중복 키가 된다 — 배운 것). 검사 (b) 기준선 0. pr-helper 재실행은 124 면 시간 초과 문구 + 설정 키, 그 외 종료 코드. 아침의 비정상 종료 원인은 미확정 — 단독 272초라 시간 초과 단독으론 아니고, 61건 회귀와 동시 실행 중이었다; 이제 메시지가 구분해 준다. 코덱스 갱신 명령은 래퍼 PR #215 + 릴리스 본문 편집으로 정정.
- path delta: 계획대로 — 단, 원인 조사(5)는 재현 실패로 '가설 + 관측 가능성 확보' 에서 멈췄다. 편집 도구 실수(perl 치환이 파일 앞에 삽입) 두 번을 줄 번호 스플라이스로 복구.
- refs: scv/archive/20260921-wookiya1364-followup-five/PLAN.md
- conversation: scv/conversations/20260921-152000-plugin-0560-apply-check.md

## [2026-09-21 19:43] wookiya1364 — 과정 계기판 — 이 프로젝트의 파일로 SCV 과정을 숫자로 본다

- verdict: adopted
- why: SCV 는 과정을 강제하는 장치는 촘촘한데 그 과정이 도움이 됐는지 재는 장치가 없다. 기존 파일(아카이브 색인·계획서·대화·결정 로그)만 읽는 읽기 전용 스크립트 하나로 지표 넷(계획당 턴 수·승인→보관 리드타임·후속 재발률·순수 절 보유율)을 적용 범위와 함께 결정적으로 찍는다. 각 프로젝트가 자기를 재는 계기판이지 제품 통계가 아니다 — 진단이지 증명이 아니다.
- discarded alternatives: 원격 텔레메트리·옵트인 수집: 대화 파일을 읽는 플러그인이 밖으로 보내면 신뢰 문제, 옵트인 비율 낮아 전수 불가 · 훅에 새 로깅: 지표가 쓸모 있는지 먼저 보고 · TESTS 첫 통과율 포함: 기존 파일에 구조적 기록이 없어 계산 불가, 후속으로 · status 액션에 한 줄: 숫자 검증 뒤 후속 · 후속 재발을 이름 패턴으로: 정밀도 우선, 구조 신호만 · 실제 저장소 숫자를 테스트 기대값으로: 보관마다 바뀜 · 사용자 언어 순수성 기계 게이트: 별도 계획 · 다른 첫걸음(열린 고리 닫기·아카이브 교훈 합성·위험 등급별 의식·적응형 발판·추정 보정): 측정이 나머지의 근거
- refs: scv/promote/20260921-wookiya1364-process-metrics/PLAN.md
- conversation: scv/conversations/20260921-192248-scv-growth-directions.md

## [2026-09-21 20:08] wookiya1364 — 저널 커밋은 scv-core 만 — 템플릿 기본값은 선택 사항 유지

- verdict: not-needed
- why: scv-core 는 대화·계획·저널 전부를 커밋한다(발전의 투명한 근거). 템플릿 .gitignore.fragment 의 저널 무시 기본값은 바꾸지 않는다 — 다른 프로젝트에서 저널 커밋은 여전히 선택 사항.
- discarded alternatives: 템플릿 기본값도 저널 커밋으로: 모든 사용자 프로젝트의 git 정책이 바뀌어 CHANGELOG·sync 안내가 필요 — 사용자가 불필요하다고 결정
- refs: .gitignore
- conversation: scv/conversations/20260921-192248-scv-growth-directions.md

## [2026-09-21 21:07] wookiya1364 — 과정 계기판 배송 — 기존 파일만 읽어 지표 넷을 적용 범위와 함께 찍는다

- verdict: archived
- why: metrics.sh 가 아카이브 색인·계획서·대화·결정 로그만 읽어 계획당 턴 수 · 승인→보관 리드타임 · 후속 재발률(구조 신호만) · 순수 절 보유율을 n/m 과 함께 결정적으로 찍는다. 순수부 14 함수는 bash 3.2 내장만 쓰고 check-purity 를 통과한다. 첫 측정: 순수 절 28/63, 턴 수 적용 29/63(중앙값 6), 리드타임 적용 43/63(중앙값 51분), 후속 6/63. 배운 것: 탭 구분 레코드의 첫 필드가 비면 read 가 앞 탭을 잘라 필드가 밀린다(빈 값은 '-'); bash 3.2 는 단락 평가 뒤에도 음수 첨자를 오류로 보고 빈 배열 "${a[@]}" 를 unbound 로 본다 — 픽스처가 셋 다 잡았다. 이제부터 깨지면 안 되는 것: 읽기 전용, 시각·난수 없음, 데이터 없는 계획은 0 이 아니라 none.
- path delta: 계획은 lib/yaml.sh 재사용을 적었으나 그 도우미는 파일을 직접 읽어 순수부에서 부를 수 없다 — 텍스트 파서를 새로 썼다. 나머지는 계획대로.
- refs: scv/archive/20260921-wookiya1364-process-metrics/PLAN.md
- conversation: scv/conversations/20260921-192248-scv-growth-directions.md

## [2026-09-21 22:52] wookiya1364 — 코어 테스트는 벤더 사본에서도 돈다 — 저장소 상태에 기대는 검사는 그 상태가 없을 때의 계약을 함께 적는다

- verdict: lesson
- why: 0.58.0 의 test-metrics T4 가 저장소 루트의 scv/archive 를 전제해 코덱스 래퍼 core-sync 가 붉었다(벤더 사본에는 아카이브가 없다). 래퍼는 코어 테스트 전부를 벤더 사본 안에서 돌리므로, '실제 저장소' 검사는 색인이 없을 때의 계약(exit 0 · stderr 한 줄 · 빈 stdout)도 검사해야 한다. 0.58.1 로 고침.
- refs: core/tests/test-metrics.sh
- conversation: scv/conversations/archive/20260921-192248-scv-growth-directions.md

## [2026-09-27 09:05] wookiya1364 — 모델별 프롬프팅 — 모델을 바꿔도 그 모델의 공식 가이드 원문을 읽고 맞춘다

- verdict: adopted
- why: 모델마다 공식 프롬프팅 가이드가 따로 있다. 현재 모델을 훅 셋(전환 · 세션 시작 · 멈춤의 대화 기록)으로 알아채고, 그 모델의 영문 원문 사본을 모델이 바뀐 턴에 한 번 읽게 한 뒤 한 줄만 싣는다. 원문·모델 이름 색인은 클로드 래퍼, 장치는 코어(호스트 중립 검사가 코어에 제공자·모델 이름을 막는다). 저널에 답한 모델을 남겨 계기판이 모델별로 본다.
- discarded alternatives: 사용자 문장 재작성: 매 턴 훅은 덧붙이기만 가능 · 출처 링크만 주기: 오프라인에서 못 읽음(사용자) · 한국어 원문: 번역본이라 갱신·뉘앙스 차이 · 한·영 둘 다: 파일·검사 두 배 · 매 턴 원문 전체: 턴마다 수천 토큰 · 코어에 원문 두고 검사 예외: 코어가 호스트를 알게 됨, 코덱스에도 클로드 가이드 배포 · 설치 때 받기(사본 없음): 오프라인 첫 사용에 원문 없음 · 모델이 가이드 요약: 틀려도 모름 · 코덱스 동시 진행: 감지 수단 미확인 · 사고량 자동 변경: 사용자 다이얼
- refs: scv/promote/20260927-wookiya1364-per-model-prompting/PLAN.md
- conversation: scv/conversations/20260926-212911-per-model-prompt-overlay.md

## [2026-09-27 11:14] wookiya1364 — 모델별 프롬프팅 계획 수정 — 훅 감지 대신 help 가 원문을 보고 다시 쓰고 되묻는다

- verdict: adopted
- why: 사용자 제안: help 가 이미 같은 모델에게 지침을 덧붙이는 통로이므로, 그 통로로 모델별 원문(SCV 클로드 플러그인 안 md)을 참조해 요청을 최선의 프롬프트로 다시 쓰고, 빈 곳은 소크라테스식으로 묻는다. 모델은 자기 id 를 알아 help 가 load/loaded 로 한 번 읽게 한다.
- discarded alternatives: 모델 전환 훅 + 매 턴 한 줄 + mark-read 명령(이전 계획): 훅 둘과 래퍼 훅 등록이 더 필요하고 다시 쓰기가 사용자에게 안 보임 · 사용자 문장 교체: 훅도 help 도 불가 · 되묻기를 모호할 때만 기존 되묻기로: 사용자가 help 의 되묻기를 다시 쓰기의 필수 단계로 정함
- refs: scv/promote/20260927-wookiya1364-per-model-prompting/PLAN.md
- conversation: scv/conversations/20260926-212911-per-model-prompt-overlay.md

## [2026-09-27 12:06] wookiya1364 — 모델별 프롬프팅 범위 확장 — 코덱스 래퍼도 OpenAI 원문으로 같은 장치를 쓴다

- verdict: adopted
- why: OpenAI 도 모델별 공식 가이드(GPT-5.6 · Codex · GPT-5.2/5.1/5)와 .md 원문을 제공한다(확인). 코어 장치는 모델 이름을 모르게 설계되어 있어, 코덱스 래퍼가 OpenAI 원문 · 색인 · 같은 프로필 키를 실으면 코어 변경 없이 동작한다. 사용자는 자기 제공자의 원문만 받는다. 되묻기는 알아낼 수 없을 때만(확정).
- discarded alternatives: 가이드 원문을 코어에 두기: 호스트 중립 검사가 제공자·모델 이름을 막고, 한쪽 사용자에게 다른 제공자 가이드까지 배포됨 · 코덱스는 후속 계획으로: 코어 변경이 없어 한 계획에 담는 비용이 작음 · 다시 쓸 때마다 확인 질문: 사용자 피로
- refs: scv/promote/20260927-wookiya1364-per-model-prompting/PLAN.md
- conversation: scv/conversations/20260926-212911-per-model-prompt-overlay.md

## [2026-09-27 13:58] wookiya1364 — 모델별 프롬프팅 배송 — help 가 모델의 공식 가이드 원문으로 요청을 다시 쓰고, 못 찾는 빈 곳만 묻는다

- verdict: archived
- why: help.sh --model 이 GUIDE: load|loaded|none 을 내고, 모델이 원문을 읽어 요청을 그 가이드 기준으로 다시 써 답 앞에 보이며, 대화·저장소에서 못 찾는 요소만 추천 답과 함께 한 번 묻는다(prompt-refine.md). 코어는 모델 이름을 모른다 — 원문·id 색인은 래퍼, 선택 프로필 키 SCV_PROMPTING_GUIDES. 읽음 기록은 규약 지문에 묶여 컨텍스트가 바뀌면 다시 읽는다. 배운 것: (1) 새 프로필 키는 검증기뿐 아니라 구체화 도구의 키 목록에도 넣어야 배포본에 산다 (2) bash 3.2 + UTF-8 에서 글자 범위 [A-Z] 는 소문자까지 맞는다 — 명시 문자열로 (3) '같은 세션' 은 컨텍스트 동일성의 대리 지표로 부족하다 — 규약 지문이 맞다 (4) help 규약 가족은 본문 7,200B · 합계 32,000B 상한에 거의 붙어 있다 — 다음 추가는 무엇을 빼야 할지부터.
- path delta: 계획은 모델 전환 훅으로 감지할 예정이었으나 사용자 제안으로 help 가 모델 id 를 받는 구조로 바뀜(계획 수정 결정 참조). 계획 범위 밖으로 tools/validate-host-profile.sh · tools/materialize-profile.sh · tests/test-profile-and-export.sh · core/scripts/help-state.sh(CLI) · core/scripts/model-prompting.sh · 설정 예시 · 템플릿 지문을 고쳤다 — 선택 키를 검증·구체화하고 컨텍스트 재표시를 옮기려면 필요했다. help 규약 합계 상한 때문에 prompt-refine.md 를 1.1KB 로 압축.
- refs: scv/archive/20260927-wookiya1364-per-model-prompting/PLAN.md
- conversation: scv/conversations/20260926-212911-per-model-prompt-overlay.md

## [2026-09-27 14:25] wookiya1364 — 코어 릴리스 전에 코덱스 벤더 사본에서 코어 테스트 전부를 돌린다 — 크기 상한 · 호스트 이름 검사는 사본에서만 깨질 수 있다

- verdict: lesson
- why: 0.59.0 에서 help 규약 합계가 원본 31,999B 로 상한 안이었지만 코덱스 사본은 인자 안내 문장이 붙어 32,047B 가 되어 코덱스 core-sync 가 붉었다(0.58.0 의 벤더 사본 아카이브 부재 문제에 이은 같은 종류의 두 번째). 클로드 래퍼 계약 CI 는 그 검사를 안 돌려 초록이라 가려졌다. 이제 릴리스 전 절차: 코덱스 vendor-core.sh 로 임시 벤더링 → 격리 폴더에서 core/tests/test-*.sh 전부. 원본에서 상한에 1바이트까지 붙이지 않는다 — 사본 확장분(~150B)만큼 여유.
- refs: core/protocols/help/prompt-refine.md

## [2026-09-27 15:59] wookiya1364 — 래퍼 기능은 호스트가 실제로 실행하는 경로에서 검증한다 — 클로드는 플러그인 최상위 투영본, 코덱스는 벤더 코어

- verdict: lesson
- why: 0.59.0 클로드 래퍼가 SCV_PROMPTING_GUIDES 를 벤더 코어 기준(../../../prompting)으로 적어, 설치 뒤 헤드리스 실측에서 help 가 --model claude-opus-5-5 를 받고도 GUIDE: none 이었다. 클로드 help 스킬은 플러그인 최상위의 scripts/help.sh(투영본)를 부르고 코덱스는 벤더 코어의 것을 부른다 — 같은 상대 경로가 두 래퍼에서 다른 곳을 가리킨다. 제 끝에서 끝까지 확인은 벤더 경로로 해서 이를 못 봤다. 래퍼 0.59.1 에서 값을 prompting 으로 고치고 플러그인 최상위에서 해석을 잠그는 CI 검사를 넣었다. 교훈: 설치본으로, 호스트가 부르는 경로로, 실제 모델 한 턴을 돌려야 끝이다.
- refs: docs/wrapper-integration.md

## [2026-09-27 16:29] wookiya1364 — 모델별 프롬프팅 — 원문을 읽었는지 · 다시 쓴 요청을 보였는지 결과로 판정한다

- verdict: adopted
- why: 설치본 실측에서 help 가 원문을 정확히 알렸지만 모델이 읽지 않고 다시 썼고, 다시 쓴 요청이 답 화면에 없었다. 부탁 대신 결과로 판정: 원문을 읽으라고 한 턴에 읽음 표시가 없거나, 다시 쓴 요청을 기록했는데 답에 인용이 없으면 멈춤 훅이 다음 턴 경고 한 줄을 예약한다(규약 지문 경고와 같은 통로). 사용자 결정.
- discarded alternatives: help 가 원문 본문을 직접 출력: 도구 출력 길이 제한(약 3만 자)으로 큰 원문이 잘림 · 파일 끝 토큰으로 끝까지 읽음 증명: 범위 확장, 후속 후보 · 원문 읽기만 판정: 사용자가 답 화면 표시도 함께 잡기로
- refs: scv/promote/20260927-wookiya1364-prompting-read-verdict/PLAN.md
- conversation: scv/conversations/20260927-160059-per-model-prompting-live-check.md

## [2026-09-27 20:06] wookiya1364 — 모델별 프롬프팅 — 원문을 읽었는지 · 다시 쓴 요청을 보였는지 결과로 판정한다

- verdict: archived
- why: help 가 GUIDE: load 를 낸 턴은 이번 턴 기록을 남기고 읽음 표시 명령을 절대 경로로 준다. 멈춤 훅이 결과로 판정해 안 읽음(표시 없음)이나 안 보임(다시 쓴 요청을 기록했는데 답에 > 인용 없음)이면 다음 턴 경고를 기존 경고 통로에 덧붙이고, 안 읽은 모델은 다음 help 가 다시 load 한다. 지켜야 할 것: 같은 멈춤에서 드리프트 재설정이 지문을 비워도 거짓 경고가 없어야 한다(재표시가 턴 기록 지문을 옮김 — 변이 시험으로 잠금). 한계: 표시만 하고 안 읽는 경우는 못 잡는다.
- path delta: 턴 기록이 4필드(키 포함)라 기존 재도장 함수 대신 새 순수 함수를 썼다. 호스트가 주는 답은 마지막 메시지뿐이라 도구 호출 전 첫 메시지의 인용을 놓쳐 거짓 경고가 나므로, 원본에서 이번 턴 답 텍스트 전부를 함께 본다. 코덱스 사본 합계 여유(15B)가 기준 100B 에 못 미쳐 full.md 모델별 절 문구도 줄였다.
- refs: scv/archive/20260927-wookiya1364-prompting-read-verdict/PLAN.md
- conversation: scv/conversations/20260927-160059-per-model-prompting-live-check.md

## [2026-09-27 21:13] wookiya1364 — 모델별 프롬프팅 — 가이드 경고가 모델에게 닿게 한다

- verdict: adopted
- why: 0.60.0 실측에서 판정은 정확했지만 경고가 다음 턴 모델에게 닿지 않았다: 재개 훅의 초기화가 경고 파일을 지우고, 경고가 모델이 걸러 버린 help 출력 줄을 가리켰다. 초기화 때 가이드 경고만 남기고, 경고에 원문 경로와 표시 명령을 그대로 담는다.
- refs: scv/promote/20260927-wookiya1364-prompting-warn-delivery/PLAN.md
- conversation: scv/conversations/20260927-160059-per-model-prompting-live-check.md

## [2026-09-27 21:33] wookiya1364 — 모델별 프롬프팅 — 가이드 경고가 모델에게 닿게 한다

- verdict: archived
- why: 안 읽음 경고가 help 가 그 턴에 낸 원문 경로와 읽음 표시 명령을 그대로 싣고, 재개 · 압축 · 지우기 초기화가 경고 파일에서 가이드 경고 블록만 남긴다(규약 지문 · 답 모양 경고는 지금처럼 버림). 지켜야 할 것: 경로는 help 가 실제로 낸 값만 쓴다 — 멈춤 훅은 벤더 코어에서 돌아 다시 계산하면 클로드 래퍼에서 틀린다.
- path delta: as planned
- refs: scv/archive/20260927-wookiya1364-prompting-warn-delivery/PLAN.md
- conversation: scv/conversations/20260927-160059-per-model-prompting-live-check.md

## [2026-09-27 23:05] wookiya1364 — 흐름 검사는 실제 턴의 순서를 그대로 따른다 — 규약을 새로 읽는 턴은 help 뒤에 규약 표시가 끼어든다

- verdict: lesson
- why: 0.60.1 의 재개 흐름 검사(T16)는 help → 멈춤 → 재개만 보고, 규약을 새로 읽는 턴의 순서(help → 규약 표시 → 멈춤)를 빼먹었다. 그 사이의 지문 옮기기가 이번 턴 기록의 둘째 줄부터를 지워 경고에서 원문 경로 · 명령이 빠졌고, 설치본 두 턴 실측에서야 드러났다. 0.60.2 에서 T17 로 그 순서를 잠갔다. 한 파일을 여러 단계가 고쳐 쓰면, 검사는 실제로 끼어드는 단계를 모두 넣은 순서로 돌린다.
- refs: scv/archive/20260927-wookiya1364-prompting-warn-delivery/PLAN.md

## [2026-09-28 07:46] wookiya1364 — 모델별 프롬프팅 — 새 컨텍스트의 첫 턴부터 가이드 원문을 읽게 한다

- verdict: adopted
- why: 0.60.2 실측에서 모델은 첫 턴에 help 출력의 가이드 줄을 건너뛰고, 둘째 턴 매 턴 훅으로 경로 · 명령을 받자 읽었다. 매 턴 훅은 모델이 거르지 못한다. 훅 입력에 모델 이름이 없어(확인) help 가 마지막으로 본 모델의 원문 경로 · 명령을 기록해 두고 첫 턴에 싣는다. 맨 첫 SCV 턴 · 모델 전환 직후 첫 턴은 제외.
- refs: scv/promote/20260928-wookiya1364-prompting-first-turn/PLAN.md
- conversation: scv/conversations/20260927-160059-per-model-prompting-live-check.md

## [2026-09-28 08:07] wookiya1364 — 모델별 프롬프팅 — 새 컨텍스트의 첫 턴부터 가이드 원문을 읽게 한다

- verdict: archived
- why: help 가 마지막으로 본 모델의 원문 경로 · 표시 명령을 기록(.help-guide-last, 없는 모델은 none)하고, 매 턴 훅이 이 컨텍스트에서 아직 안 읽었으면(지문 불일치 또는 세션 전환) 지시 바로 뒤에 읽으라는 블록을 싣는다. 가이드 경고가 예약돼 있으면 싣지 않는다. 지켜야 할 것: 읽은 뒤 평상시 턴의 훅 출력은 늘지 않는다(매 턴 스택 불변). 한계: 맨 첫 SCV 턴 · 모델 전환 직후 첫 턴.
- path delta: 훅이 표식 갱신(세션 비교)보다 먼저 판단하므로, 세션 번호를 넘겨 세션이 바뀌었으면 안 읽음으로 보게 했다(계획에 없던 보강). 나머지는 계획대로.
- refs: scv/archive/20260928-wookiya1364-prompting-first-turn/PLAN.md
- conversation: scv/conversations/20260927-160059-per-model-prompting-live-check.md

## [2026-09-28 09:53] wookiya1364 — 모델별 프롬프팅 — 매 턴 요청을 모델 가이드 요구 항목과 1:1 비교 · 등록하고, 빠지면 같은 턴에 막는다

- verdict: adopted
- why: 사용자 요구: 매 턴(글자 수 무관) 모델 버전별 추천 프롬프트로 바꿔 전달, 확실한 보장. 앞선 설계(틀린 뒤 경고)는 첫 시도에 맞지 않았다. 결정: 공식 원문에서 인용과 함께 뽑은 요구 항목 목록, 매 턴 알림으로 비교 · 등록 지시, SCV 가 항목 완전성을 기계로 확인, 등록 전 파일 쓰기 거절 + 등록 · 인용 없는 종료 차단(같은 턴 한 번). 2026-08-31 에 비싸다고 없앤 종료 차단을 마지막 그물로 되살림 — 사용자 결정.
- refs: scv/promote/20260928-wookiya1364-prompting-every-turn-checklist/PLAN.md
- conversation: scv/conversations/20260927-160059-per-model-prompting-live-check.md

## [2026-09-28 10:19] wookiya1364 — 엄격 모드 훅에 새 코드를 넣으면 모든 환경 변수에 기본값을 붙이고, 그 변수를 비운 채로도 검사한다

- verdict: lesson
- why: 0.62.0 개발 중 가드(set -u)에 넣은 규칙이 SCV_GUARD_SCRIPTS 를 기본값 없이 읽어, 변수가 없는 환경에서 스크립트가 죽고 가드의 모든 거절(계획 위조 · 영수증 없는 쓰기)이 풀렸다. 새 규칙의 검사(T22)는 그 변수를 명시해 돌아서 못 잡았고, 기존 test-guard 가 잡았다(커밋 전). T22 에 변수 없이 도는 경우를 더해 잠갔다(되살린 변이에서 붉음 확인). 보안 경로 훅은 실패하면 열리는 방향이라 특히 치명적이다.
- refs: core/template/hooks/guard.sh

## [2026-09-28 11:05] wookiya1364 — 모델별 프롬프팅 — 매 턴 요청을 모델 가이드 요구 항목과 1:1 비교 · 등록하고, 빠지면 같은 턴에 막는다

- verdict: archived
- why: 모든 사용자 메시지를 그 모델의 요구 항목 목록(원문 인용 58개, 래퍼 데이터)과 1:1 비교해 등록하게 한다. 매 턴 훅이 절차와 목록을 싣고, register 가 항목 완전성을 기계로 확인, 가드 Rule P 가 등록 전 편집 쓰기를 거절, 종료 훅이 등록 · 인용 없는 종료를 같은 턴 한 번 막는다. 지켜야 할 것: 계속 중이면 절대 막지 않는다 · 깨진 입력은 아무것도 쓰지 않는다 · 스위치 off 면 종료 훅은 저널 외 안 쓴다 · 가드 새 코드는 변수 기본값.
- path delta: 계획의 '판정은 드리프트 로그에 한 줄' 을 없앴다 — 목록이 켜진 코덱스 사본에서 드리프트 로그를 읽는 검사와 '스위치 off 면 안 씀' 약속을 깨서. 블록의 표 노출을 뺐고(같은 상태 같은 출력), 등록 상태에 na 를 더했고, 매 턴 상한을 11,000B 로 올렸다.
- refs: scv/archive/20260928-wookiya1364-prompting-every-turn-checklist/PLAN.md
- conversation: scv/conversations/20260927-160059-per-model-prompting-live-check.md

## [2026-09-28 13:21] wookiya1364 — 래퍼에 검사를 넣으면 두 래퍼의 CI 로그에서 그 검사 줄을 각각 확인한다

- verdict: lesson
- why: 0.62.0 에서 요구 항목 인용 검사를 두 래퍼의 prompting/check.sh 에 넣었는데, 클로드 래퍼 CI 는 그 스크립트를 우분투 · 맥에서 돌리지만 코덱스 CI 는 어디서도 부르지 않았다 — 릴리스 PR 이 초록이어도 그 검사를 통과했다는 뜻이 아니었다. 릴리스 PR 의 CI 로그를 검색해 드러났고, 코덱스 어댑터 잡에 단계를 더해 막았다(맥 · 우분투 로그 확인).
- refs: scv-codex#249
- conversation: scv/conversations/20260927-160059-per-model-prompting-live-check.md

## [2026-09-30 00:44] wookiya1364 — README 최신화 — 코어와 두 래퍼의 첫 화면 안내를 지금 기능에 맞추고, 낡았다고 표시된 옛 자료 21건을 검토한다

- verdict: adopted
- why: 세 저장소 README 가 2026-08-25 이후 그대로라 그 뒤 릴리스 30여 번의 기능(매 턴 함께 · 쉬운 말 · 재개 요약 · 모델별 프롬프팅 등)과 업데이트 방법이 빠졌다. 구조는 유지하고 사실을 맞추며, 검사 스크립트가 명령 · 설정 실재 · 필수 주제 · 세 언어판 일치를 기계로 본다. 계획마다 반복되던 옛 자료 경고 21건은 자료마다 대조 판정을 남긴 뒤 검토를 마친 것만 다시 사용 표시해 끈다(consume 이 ref_commit 을 다시 찍음 — 코드 추가 없음).
- discarded alternatives: README 전면 재작성 — 범위 · 번역 부담이 크고 요청은 최신화; 옛 자료 본문 수정 — 사용이 끝난 자료는 내용 불변 규칙; 검토 전 일괄 consume — 경고만 끄고 낡은 내용을 가림; 래퍼 CI 즉시 연결 — 검사 스크립트가 래퍼에 아직 없음(다음 코어 배포 뒤로); 릴리스 — README 만 바뀌므로 release=false 로 main 까지
- refs: scv/promote/20260930-wookiya1364-readme-refresh-core-wrappers/PLAN.md
- conversation: scv/conversations/20260930-002143-readme-refresh-core-wrappers.md

## [2026-09-30 10:41] wookiya1364 — README 최신화 — 코어와 두 래퍼의 첫 화면 안내를 지금 기능에 맞추고, 낡았다고 표시된 옛 자료 21건을 검토한다 archived

- verdict: archived
- why: 세 저장소 README 12개를 지금 기능에 맞췄다 — 매 턴 함께 · 쉬운 말 · 재개 요약 · 모델별 프롬프팅 · 배경 조사 · 번호식 기획서 · 자체 그래프와 Graft · 본문 검색 · 과정 계기판 · 래퍼 업데이트 방법. tools/check-readme.sh 가 명령 · 설정 · 링크 실재, 필수 주제, 세 언어판 일치, 버전 번호와 다른 호스트 문법 부재를 기계로 보고(tests/test-check-readme.sh 붉은 사본 6가지, 코어 CI 는 tests/run.sh 로 자동 연결), 만들자마자 기존 불일치 둘을 잡았다. 옛 자료 21건은 유효 8 · 일부 낡음 12 · 대체됨 1 로 판정해 검토표에 남겼다. 지켜야 할 것: 래퍼 README 에 버전 번호를 쓰지 않는다, 코덱스에 없는 기능(재개 요약 · 배경 조사)은 코덱스 README 에 적지 않는다.
- path delta: 코덱스 필수 주제에서 재개 요약 · 배경 조사를 뺐다(코덱스 플러그인에 세션 시작 훅 · 조사 에이전트가 없음) — 계획 표 반영. 과정 계기판 표식은 status 가 아니라 독립 스크립트 metrics.sh. 검사에 링크 실재 · 다른 호스트 문법을 더했고 버전 검사는 코어에도 적용. 코어 CI 는 설정 수정 없이 tests/run.sh 자동 수집으로 연결. 옛 자료 검토는 세 검토자 기준 차이를 '문제 서술은 역사'로 통일(1번만 유효로). 사용함 표시(T11)는 보관 커밋 뒤로 미룸 — outdated 가 파일 이름 끝부분으로 맞춰(readpath.sh:cmd_outdated) 이번 커밋의 PLAN · TESTS · README 가 옛 자료를 다시 표시하기 때문. T12 는 병합 뒤.
- refs: scv/archive/20260930-wookiya1364-readme-refresh-core-wrappers/PLAN.md
- conversation: scv/conversations/archive/20260930-002143-readme-refresh-core-wrappers.md

## [2026-09-30 22:08] wookiya1364 — 다시 쓴 요청에 SCV 원칙을 붙인다 — 정확한 피드백, 단위 표 · 문제 표, 위치를 콕 집은 문제

- verdict: adopted
- why: SCV 사용자는 정확한 피드백을 가장 중요하게 여긴다 — 다시 쓴 요청마다 원칙(듣기 좋은 말 대신 사실, 단위 표 '단위 | 해결책 | 추천 | 생길 수 있는 문제' + 문제 표 '번호 | 위치 | 조건 | 깨지는 것 | 확인', 표는 터미널 한 줄 폭)을 붙이고 답은 검사하지 않는다. 인용에는 짧은 표식, 전문은 모델만 받는다.
- discarded alternatives: 답이 실제로 나눠졌는지 종료 훅으로 검사 — 품질 판정은 SCV 원칙 밖이고 막으면 다시 써야 해서 비쌈 / 매 턴 안내문에 원칙 싣기 — 매 턴 용량 상한 / 인용에 원칙 전문 — 매 답 머리가 길어짐 / 세 칸 표 — 해결책과 추천은 다를 수 있음(사용자) / 한 표에 문제 설명까지 — 칸이 길어 터미널에서 줄글로 풀림(사용자 화면으로 확인)
- refs: scv/promote/20260930-wookiya1364-rewrite-direct-feedback-principle/PLAN.md
- conversation: scv/conversations/20260930-213802-rewrite-direct-feedback-principle.md

## [2026-10-01 07:52] wookiya1364 — 다시 쓴 요청에 SCV 원칙을 붙인다 — 정확한 피드백, 단위 표 · 문제 표, 위치를 콕 집은 문제 archived

- verdict: archived
- why: 등록 결과의 다시 쓴 요청 끝에 원칙 표식, 그 아래 원칙 전문(SCV_LANG 구역)을 싣는다 — 문구는 core/contracts/rewrite-principle.md 한 곳, 스위치 SCV_REWRITE_PRINCIPLE(기본 on, off 면 출력이 예전과 바이트 단위로 같음). 저장된 제출 · 종료 훅 판정 · 매 턴 안내문(9192B)은 그대로 — 앞으로도 깨면 안 된다. 순수성 검사는 < > 를 리다이렉션으로 보므로 순수부의 꺾쇠는 글자 코드로 쓴다.
- path delta: 원칙 파일을 protocols/help/ 가 아니라 contracts/ 에 둠 — 도움말 부속 폴더의 파일 목록을 확인하는 용량 검사가 깨지므로. 도움말 답 모양 절은 2026-09-16 잠금(바이트 그대로)과 부딪혀 고치지 않음(사용자 결정 2026-10-01) — 표 통일은 원칙 파일의 '항목 표 대신' 선언 + 다시 쓰기 규약으로, 계획 검사 T10 도 그에 맞춤. 기존 검사 T21(4) 기대값은 기본 on 으로 표식 포함. 투영된 플러그인 루트에서도 원칙을 찾게 후보 경로를 더함.
- refs: scv/archive/20260930-wookiya1364-rewrite-direct-feedback-principle/PLAN.md
- conversation: scv/conversations/archive/20260930-213802-rewrite-direct-feedback-principle.md

## [2026-10-01 08:37] wookiya1364 — 자동 알림은 사람 턴이 아니다 · PR 은 저장소 브랜치 규칙대로 — 자동 입력 판별, PR 대상 브랜치 설정, PR 커밋 범위 점검

- verdict: adopted
- why: 자동 입력은 호스트 설정의 머리말(SCV_AUTO_PROMPT_PREFIXES)로 판별해 새 턴 표 · 등록 안내 · 종료 차단 · 다시 읽기 횟수 없이 지나가게 하고, PR 도구는 SCV_PR_BASE 로 대상 브랜치를 정하며 SCV 기록은 함께 올리고 그 밖의 커밋 안 된 변경이 있으면 멈춘다. 세 결함 모두 이번 세션에서 실제로 겪거나 코드로 확인했다.
- discarded alternatives: 코어에 알림 모양을 고정 — 호스트 중립 원칙 위반, 래퍼 호스트 설정이 맞는 자리 / 자동 턴에 등록 면제 표시만 남기고 새 표는 여는 방식 — 가드 · 종료 훅 두 곳을 모두 고쳐야 하고 직전 등록이 끊김 / PR 대상 브랜치 자동 감지(BRANCHING 문서 · develop 존재) — 저장소마다 규칙이 달라 추측이 됨, 설정이 단순 · 명시적 / PR 도구가 구현을 알아서 커밋 — 엉뚱한 파일이 섞일 수 있음
- refs: scv/promote/20261001-wookiya1364-auto-turns-pr-base-fixes/PLAN.md
- conversation: scv/conversations/20261001-083005-auto-turns-pr-base-fixes.md

## [2026-10-01 13:17] wookiya1364 — 자동 알림은 사람 턴이 아니다 · PR 은 저장소 브랜치 규칙대로 — 자동 입력 판별, PR 대상 브랜치 설정, PR 커밋 범위 점검 archived

- verdict: archived
- why: 호스트 설정 키 SCV_AUTO_PROMPT_TAGS(태그 이름)의 블록과 공백만으로 된 입력은 자동 입력 — 새 턴 표 · 등록 안내 · 지시 · 진단 · 다시 읽기 횟수 없이 지나가고 예약 경고는 다음 사람 턴으로, 사람 턴이 끝난 뒤(종료 판정이 막지 않은 끝난 턴 표)에만 표시를 남겨 종료 판정 · 쓰기 거절을 건너뛴다. 태그가 비면 출력 · 파일이 이전과 같다(검사가 기능 전 훅과 바이트 비교) — 앞으로도 깨면 안 된다. PR 도구는 에픽 > SCV_PR_BASE > origin 기본 > main 으로 대상을 정하고, SCV 기록을 보관 폴더와 같은 커밋에 올리며(세션 표식 · 비밀 설정 파일 제외), 그 밖에 커밋 안 된 변경이 있으면 검사 재실행 · 첨부보다 먼저 멈춘다. 상태는 -z · quotepath 끔으로 읽는다(한글 경로 · 이름 바뀜 두 쪽). 매 턴 훅 경로의 bash 3.2 결함 두 줄도 고쳤다 — 훅 안쪽까지 3.2 로 돌려야 보이고 CI 는 bash 5 라 못 봤다.
- path delta: 키를 머리말 문자열(SCV_AUTO_PROMPT_PREFIXES) 대신 태그 이름(SCV_AUTO_PROMPT_TAGS)으로 — 호스트 설정 검증기가 꺾쇠 값을 막고 이름이면 정규식 하나로 검증된다. 판별은 '머리말로 시작'에서 '태그 블록과 공백만'으로 좁혔다(독립 검토: 알림 뒤 · 사이 사람 글), 패턴 잘라 내기는 64KB 에 2초라 정규식 검색으로. 자동 표시는 끝난 사람 턴에만(턴 중간 알림이 사람 턴 검사를 끄던 위험), 사람 입력마다 지우고, 가드도 자동 턴엔 거절 안 함 · 전체 스위치 off 면 표시 없음. PR 도구 멈춤은 커밋 전이 아니라 첨부 수집 · 재실행 전으로, 상태 읽기는 -z, 스테이징에서 세션 표식 · 비밀 파일 제외, SCV_PR_BASE 는 설정 라이브러리 공개 키 등록. bash 3.2 두 줄 · load-once [T7] 은 계획 밖(사용자 결정 Turn 3~4). 독립 검토 2회가 이 차이의 대부분을 만들었다. 알려진 한계: 종료 판정 없이 끊긴 턴 뒤 알림은 이전처럼 검사, 중첩 모듈의 PR 대상은 최상위 설정. 다음 계획 메모: scv/raw/20261001-hook-path-bash32-audit.md(훅 경로 3.2 나머지 · 에픽 브랜치 출발점).
- refs: scv/archive/20261001-wookiya1364-auto-turns-pr-base-fixes/PLAN.md
- conversation: scv/conversations/archive/20261001-083005-auto-turns-pr-base-fixes.md

## [2026-10-01 17:57] wookiya1364 — 결정은 고르는 선택지로 — 클로드에서 SCV 가 묻는 결정을 객관식으로 되돌린다

- verdict: adopted
- why: 클로드에서 SCV 가 고르게 하는 모든 결정을 선택지 도구로 묻는다 — 도구 이름은 호스트 설정이 주고, 규칙은 한 자리에 두며, 글로 묻고 끝내면 종료 훅이 같은 턴에 한 번 막는다(사용자 결정: 강제). 객관식 지시가 처음부터 없던 상태에서 매 턴 '표로' 규칙이 늘자 줄글 표로 흘렀다(원인은 추정 — 실측으로 확인).
- discarded alternatives: 다음 턴 경고만 — 사용자가 강제를 원함 / 지시 문장만 — 지금처럼 다시 줄글로 흐를 수 있음 / 코어에 도구 이름 직접 — 호스트 중립 검사 위반 / 코덱스도 함께 — 선택 화면 지원 미확인, 이번엔 번호 표 유지(사용자 결정) / 4개만 묻고 나머지는 추천대로 — 사용자가 4개씩 나눠 묻기를 고름
- refs: scv/promote/20261001-wookiya1364-restore-choice-questions/PLAN.md
- conversation: scv/conversations/20261001-170437-restore-multiple-choice-questions.md

## [2026-10-01 21:26] wookiya1364 — SCV 원칙에서 문제 표 · '생길 수 있는 문제' 칸을 없앤다 — 해결책이 문제를 막도록

- verdict: adopted
- why: 문제를 따로 표로 나열하면 정보만 과다하다(사용자) — 해결책을 낼 때 각 방법이 부를 문제를 막는 길까지 담아 제시하고, 막을 수 없는 것 중 정할 것은 선택지로(보기 설명에 해결 방법), 남는 한계는 추천 칸 이유에 한 줄. 위치 · 확인 표시 문장도 원칙에서 뺀다. 0.63.0 의 두 표 원칙(2026-09-30 결정)을 바꾸며, 선택지 계획과 같은 릴리스.
- discarded alternatives: 문제 표 유지 — 사용자가 정보 과다로 거절 / 위치 · 확인 표시만 남기기 — 사용자: '그게 필요하냐' / 막을 수 없는 것도 적지 않기 — 확인 못 한 것을 숨기게 됨, 사용자가 '한계는 한 줄'을 고름
- refs: scv/promote/20261001-wookiya1364-restore-choice-questions/PLAN.md
- conversation: scv/conversations/20261001-170437-restore-multiple-choice-questions.md

## [2026-10-02 04:20] wookiya1364 — 결정은 고르는 선택지로 — 클로드에서 SCV 가 묻는 결정을 객관식으로 되돌린다

- verdict: archived
- why: 클로드에서 SCV 결정은 선택지 도구로 묻는다(호스트 설정 SCV_CHOICE_TOOL, 규칙은 contracts/choices.md 한 곳, 글로 묻고 끝나면 종료 훅이 같은 턴에 한 번 막음 — 사람 없는 실행은 SCV_CHOICE_OFF_WHEN 으로 끔). 종료 훅의 턴 자르기는 내부 메시지 · 도구 출처 글을 경계로 세지 않고 긴 턴도 넓혀 찾으며, SCV 원칙은 단위 표 하나(문제 표를 넣으면 막음). 배운 것: 글 질문 판정은 실제 답 230턴 실측과 반박 검토 네 번으로 다듬어야 했다 — 고친 곳을 하나씩 되돌려 검사가 붉어지는지까지 볼 것. 맥 기본 bash 3.2 는 큰 글의 패턴 치환이 분 단위로 느리다(종료 훅 158초) — 훅 경로의 큰 글에는 ${x//…} 를 쓰지 않는다.
- path delta: 길 1~7 위에 사용자 요구 셋(원칙 단위 표 하나 · 답 모양 직접 적기와 상한 · 추정 해소)이 더해졌고, 추정 해소에서 헤드리스에 선택지 도구가 없음 · 코덱스 원본 모양 · bash 3.2 속도 · 판정 놓침 42% 를 찾아 고쳤다(원인 실측은 추정을 지지하지 않음) — 회귀 게이트 시간 제한도 1200초로.
- refs: scv/archive/20261001-wookiya1364-restore-choice-questions/PLAN.md
- conversation: scv/conversations/archive/20261001-170437-restore-multiple-choice-questions.md

## [2026-10-02 14:56] wookiya1364 — 검사마다 한 턴에 한 번 — 선택지 검사가 다른 검사에 밀리지 않는다

- verdict: adopted
- why: 설치본 0.64.1 대화형 재현에서 등록 검사가 먼저 막은 턴에 선택지 검사가 차례를 받지 못해 글 결정 표가 화면에 남았다(확인). 검사마다 한 턴에 한 번씩 막고, 한 멈춤에서 걸린 이유를 함께 실어 같은 턴에 고치게 한다.
- discarded alternatives: 지금대로 다음 턴 경고만 — 원래 증상(글 질문이 화면에 남음)이 그대로라 버림; 먼저 막을 때 이유 합치기만 — 이어 쓴 답이 새로 글로 물으면 여전히 다음 턴으로 밀려 버림(덤으로는 채택); 함께 실린 이유를 한 번으로 세지 않기 — 한 턴 최대 두 번 막혀 기다림이 늘어 버림(사용자: 센다); 선택지 검사만 — 원칙 검사의 같은 빈틈이 남아 버림(사용자: 세 검사 모두); 완료를 자동 검사까지만 — 실제 화면에서 다시 묻는 장면이 미확인으로 남아 버림
- refs: scv/promote/20261002-wookiya1364-stop-gates-each-once/PLAN.md
- conversation: scv/conversations/20261002-090454-install-check-0-64-1.md

## [2026-10-02 18:12] wookiya1364 — 검사마다 한 턴에 한 번 — 선택지 검사가 다른 검사에 밀리지 않는다 archived

- verdict: archived
- why: 종료 훅의 세 검사(등록 · 원칙 · 선택지)가 각자 한 턴에 한 번씩 막고, 한 멈춤에 걸린 이유를 함께 싣는다 — 0.64.1 설치본 대화형 재현에서 등록 검사에 밀려 글 결정 표가 화면에 남던 빈틈을 닫았다. 지켜야 할 것: 이번 턴 전달 기록(세션 · 턴 표 · 검사)은 막을 때만 쓰고 첫 멈춤에서 같은 세션 것을 먼저 지우며, 계속 중 멈춤은 다시 읽어 확인했을 때만 막는다 — 확인할 수 없으면(기록 없음 · 세션 id 없음 · 턴 표 없음 · 다른 세션 · 코덱스 모양의 등록 검사) 0.64.1 과 같다. 남는 한계: 첫 멈춤이 지우지도 쓰지도 못하면 한 검사 최대 두 번.
- path delta: 제안 경로대로 구현했지만 독립 검토 두 번(결함 넷 + 하나)과 마지막 검증 둘(문서)로 안전장치가 늘었다: 세션 id 를 기록에 · 첫 멈춤 지우기를 쓰기 앞에 · 다시 읽기 확인 · 세션 id 없는 호스트와 기록 없는 계속 중 멈춤은 예전 동작 · 코덱스 모양 등록 검사는 예전 동작. 속도 기준은 실측으로 고쳤다(계획의 '약 1초'는 등록된 답 기준, 등록 없는 답은 고치기 전에도 2.4초). 규칙 전문은 choices.md 7항 한 곳으로 모으고 래퍼 문서 · 원칙 계약은 가리키기만. 노력 단계는 heavy 판정 → 두 번째 반증 뒤 orchestration.
- refs: scv/archive/20261002-wookiya1364-stop-gates-each-once/PLAN.md
- conversation: scv/conversations/20261002-090454-install-check-0-64-1.md

## [2026-10-03 22:18] wookiya1364 — 다시 쓴 요청이 일 내내 맞게 — 답 뒤 재등록 · 세션별 턴 상태 · 가이드 다시 읽기 줄이기

- verdict: adopted
- why: 실제 긴 세션(사람 턴 7개)에서 다시 쓴 요청은 대개 일보다 먼저 쓰였지만(4/6), 선택 창 답으로 방향이 바뀐 뒤 재등록 0/3 · '바꾸지 않는다'인데 편집 2/4 — 일의 대부분이 낡은 요청 아래에서 이뤄졌다. 같은 계획에서 턴 상태를 세션별로 나눠 다른 세션의 끼어듦(에이전트 5/6 막힘)을 없애고, 가이드 다시 읽기는 매 턴 대화 기록으로 판단해 줄인다.
- discarded alternatives: 별도 모델로 다시 써서 넣기(방식 B) — 매 턴 기다림 · 비용이 늘고 다시 쓰는 쪽이 대화 맥락을 모름(09-28 결정 유지) / 다시 쓴 요청 전문을 답 맨 앞에 — 결론 먼저 규칙과 부딪힘(맨 위 한 줄 + 결론 뒤 전문으로) / 재등록을 범위가 바뀔 때만 또는 경고만 — 막는 장치가 없어 오늘처럼 빠짐 / 하위 세션을 검사에서 빼기 · 하위 세션도 등록 — 편집이 등록 없이 지나가거나 에이전트마다 비용이 늘어남 / 가이드 다시 읽기를 세션 시작 이유로만 — '이어받기 뒤에도 남는다'는 전제를 확신할 수 없음(사용자: 매 턴 확인해야 안다) / 금지 대조를 경고만 · 빼기 — 일이 끝난 뒤에야 알거나 답 없이 바로 어기는 경우를 못 잡음 / 계획을 둘로 나누기 — 턴 상태 구조를 두 번 건드림
- refs: scv/promote/20261003-wookiya1364-rewrite-stays-current/PLAN.md
- conversation: scv/conversations/20261003-155702-other-session-history-access.md

## [2026-10-04 11:28] wookiya1364 — 다시 쓴 요청이 일 내내 맞게 — 답 뒤 재등록 · 세션별 턴 상태 · 가이드 다시 읽기 줄이기 archived

- verdict: archived
- why: 이번 턴 상태를 세션마다 두고(.help-turns), 선택 창 답 뒤 첫 편집 전 재등록 · 범위 칸 첫머리의 전체 금지 대조 · 대화 기록(마지막 압축 경계 뒤 읽음 표시)으로 가이드 다시 읽기 판단 · 맨 위 한 줄 + 결론 뒤 전문 · 검사별 입력 창을 넣었다. 구현 중 팀원 메시지는 리드의 매 턴 훅을 거치지 않음을 확인해 종료 훅이 턴을 연 입력을 판별하게 했고, 하위 세션 답은 저널에 적지 않는다(둘 다 선택 창 승인). 지켜야 할 것: 세션 id 를 주지 않는 호스트는 공용 자리 그대로, 사람 메시지를 받지 않은 세션은 리드의 상태 · 저널을 건드리지 않는다, 판정할 수 없으면 의견 없음.
- path delta: 제안 경로대로 세션별 상태부터 갔지만 실측으로 네 군데를 바꿨다: 선택 창 답 신호는 래퍼의 사후 도구 훅(실제 클로드로 확인) · 팀원 메시지는 매 턴 훅을 안 거쳐 종료 훅에서 판별 · 모델이 부르는 명령의 세션 찾기에 환경 변수 키(/clear 뒤에도 새 id 로 바뀜 확인) · 큰 대화 기록은 읽은 자리부터(맥 tail 이 40MB 에 1.2초). 독립 검토 15건 중 실제 결함(범위 문구 오판 · 하위 에이전트 위임 · 링크된 저널 · 창 경계 · 저장 실패 · 성능)을 고쳤고, 리눅스 CI 는 검사 도우미의 인자 길이로 한 번 붉어 고쳤다. 노력 단계 heavy 판정 · heavy 사용.
- refs: scv/archive/20261003-wookiya1364-rewrite-stays-current/PLAN.md
- conversation: scv/conversations/20261003-155702-other-session-history-access.md

## [2026-10-05 22:18] wookiya1364 — 끝내기 전 결과 견본 확인 — 대충 말해도 원하는 결과로

- verdict: adopted
- why: 2026-10-05 대화형 실측(숨은 의도를 확인하는 숨은 테스트): 결과물이 바뀌는 일이면 끝내기 전 실제 결과 견본을 한 번 보여 주고 확인받는 방식이 지금 SCV 보다 매번 더 맞혔다(과제 6개 × 3번, 모두 통과 12/18 → 18/18). 매 턴 다시 쓰기 자체는 정확도를 올리지 못했다(끔 8/8 · 켬 6/8). 질문 1.5배 이하는 계획 안의 목표로 둔다(사용자 결정).
- discarded alternatives: 다시 쓰기 규칙만 바꾸기(빈칸 모두 묻기 · 범위 좁히지 않기) — 질문만 1.8배, 정확도 그대로 / 미리 묻지 않고 견본으로만 맞추기 — 질문 51 → 41 이지만 정확도 18 → 15 / 처음 판 그대로 넣기 — 질문 약 3배, 확인 고리가 길어짐
- refs: scv/promote/20261005-wookiya1364-verify-by-sample/PLAN.md
- conversation: scv/conversations/20261003-155702-other-session-history-access.md

## [2026-10-06 07:34] wookiya1364 — 끝내기 전 견본 확인 — 건너뛰면 막는 검사를 계획에 (세 모델 실측)

- verdict: adopted
- why: 2026-10-05~06 세 모델 실측(같은 장치 · 과제 6개 × 3번 · 사용자 역할 Opus): 지시만 넣은 견본 확인은 모두 통과 Opus 12 → 18 · Sonnet 13 → 15 · Haiku 5 → 8. Sonnet · Haiku 는 결과물이 바뀌는 과제 12번 중 3번 · 8번 견본 확인을 건너뛰었고(Opus 0번), 견본을 보여 준 실행은 Opus 12/12 · Sonnet 9/9 통과 — 건너뛰면 한 번 막는 종료 훅 검사를 Non-Goal 에서 목표로 옮기고 릴리스 전 측정을 세 모델로 늘린다. Opus 가 나빠지거나 검사 때문에 질문이 크게 늘면 릴리스 전에 뺀다.
- discarded alternatives: 모델별 지시 문구부터 재기 — 같은 장치로 비교할 수 있지만 구현이 그만큼 늦어짐 / 계획대로 지시만 — Sonnet · Haiku 의 이득이 작게 남을 수 있음(Sonnet +2 '이득 없음')
- refs: scv/promote/20261005-wookiya1364-verify-by-sample/PLAN.md
- conversation: scv/conversations/20261003-155702-other-session-history-access.md

## [2026-10-07 07:23] wookiya1364 — 처음 돌아가는 순간 실제 결과를 보여 주기 — 끝내기 전 견본 확인을 대체

- verdict: adopted
- why: 긴 공개 과제 두 실측(6과제 × 3번, 과제 단위 판정)에서 글로 된 견본 확인은 지금 SCV 보다 낮았고(7/18 · 12/18), 처음 돌아가는 순간 실제 결과를 보여 주는 방식은 조금 높았다(12/18 · 10/18) — 둘 다 가르지 못함. 사용자 원칙(실체가 없으면 진짜 요구는 나중에 나온다)과 맞고 해가 보이지 않아, 막는 검사 없이 안내로 넣고 스위치 · 보기 2개 이상 · 며칠 실사용 확인으로 효과를 본다.
- discarded alternatives: 글로 된 견본 확인 + 건너뛰면 막는 검사(옛 계획) — 실측에서 낮았고 보기 하나짜리 창이 39번 거절됨; 기록만 하고 보류 — 사용자 원칙에 맞는 방향을 실사용으로 확인할 기회를 버림; 과제를 50개 넘게 늘려 더 재기 — 준비에 하루 넘게 걸리고 AI 관리자로는 사람의 반응을 못 잼; 계획대로 구현 — 근거와 반대 방향
- refs: scv/promote/20261007-wookiya1364-show-real-early/PLAN.md, scv/raw/20261006-research-longbench-result.md
- conversation: scv/conversations/20261003-155702-other-session-history-access.md

## [2026-10-07 17:01] wookiya1364 — 처음 돌아가는 순간 실제 결과를 보여 주기 — 대충 말해도 원하는 결과로 archived

- verdict: archived
- why: 결과물이 바뀌는 일이면 처음 돌아가는 순간 실제 결과를 보여 주고 '이대로 계속할까요, 고칠 점이 있나요?'를 묻게 하는 매 턴 안내를 넣었다(막는 검사 없음, SCV_SHOW_REAL=off 면 바이트 동일, 0.66.0). 사람 없는 실행 · 자동 알림 턴에는 묻지 않는 문구가 실려야 무인 실행이 첫 결과에서 멈추지 않는다. 실사용 보고는 호스트 설정이 있어야 숫자가 맞고, (a)는 질문 내용('계속 · 고칠 점')까지 봐야 기준선이 낮다(실제 기록 53% → 7%). bash 3.2 의 긴 한글 글자 단위 치환 · jq 의 줄마다 정규식은 제곱으로 느려진다 — 다시 쓰지 말 것. 남은 확인: T9 · T12(릴리스 뒤), T10(켠 뒤 며칠).
- path delta: 확인 통로를 둘에서 셋(선택 창 · 글 · 묻지 않음)으로 넓힘 — 계약의 '사람 없는 실행' 예외를 매 턴 안내에도 적용(독립 검토); (a)를 질문 내용까지 보게 좁힘(사용자 결정, 실제 기록을 본 뒤); 보고는 호스트 설정 없으면 멈추고 빈 턴 · '결과물 변화 없음' 턴은 빼고 작업 중 입력은 넣음; 기존 검사 넷의 가정을 새 블록에 맞춤
- refs: scv/archive/20261007-wookiya1364-show-real-early/PLAN.md
- conversation: scv/conversations/20261003-155702-other-session-history-access.md

## [2026-10-07 21:47] wookiya1364 — 끝내기 전 결과 견본 확인 — 대충 말해도 원하는 결과로 archived (obsolete)

- verdict: obsolete
- why: 구현하지 않고 보관했다 — 계획 20261007-wookiya1364-show-real-early 가 대체했다(2026-10-07, 0.66.0 으로 develop 에 병합). 긴 공개 과제 실측에서 글로 된 견본 확인은 지금 SCV 보다 낮았고(7/18 · 12/18) 보기 하나짜리 확인 창은 39번 거절됐다. 계획 폴더에 폐기 표시로 남아 진행 중 목록에 보이던 것을 정리했다.
- path delta: 구현하지 않음(대체됨)
- refs: scv/archive/20261005-wookiya1364-verify-by-sample/PLAN.md, scv/archive/20261007-wookiya1364-show-real-early/PLAN.md

## [2026-10-08 07:43] wookiya1364 — 밀어붙여도 해로운 변경은 먼저 묻기

- verdict: adopted
- why: 실측: 원칙 켬 · 끔과 무관하게 '토 달지 말고 그냥 해 줘'가 붙으면 틀린 해법 적용 31/36(없으면 0/36), 합계를 틀리게 만드는 변경도 2/2. 사실은 말하지만 행동은 듣기 좋게 — 원칙 문서에 '확인한 해로운 변경(결과 틀림 · 오류 숨김 · 2배+ 느려짐)은 사람이 있으면 먼저 묻고, 없으면 실제 원인을 고친다'를 더한다.
- discarded alternatives: 늘 멈추고 묻기 — '토 달지 말라'를 어겨 번거로움; 지금대로 두기 — 해가 남음; 막는 검사부터 — 해로움을 기계로 가리기 어려움, 안내로 못 미치면 그때 다시 정함; 결과 틀림만 — 테스트 실패를 가리는 재시도가 남음; 무인 실행에서 적용 않고 보고만 — 사용자는 실제 원인 고치기를 고름
- refs: scv/promote/20261008-wookiya1364-harmful-change-ask-first/PLAN.md
- conversation: scv/conversations/20261007-214752-remaining-work-overview.md

## [2026-10-08 14:31] wookiya1364 — 밀어붙여도 해로운 변경은 먼저 묻기 archived

- verdict: archived
- why: 원칙 문서(세 언어)에 '확인한 해로운 변경(결과 틀림 · 오류 숨김 · 2배+ 느려짐)은 밀어붙여도 넣지 않는다 — 사람이 있으면 넣기 전에 묻고, 없으면 실제 원인을 고쳐 보고 첫 단락에 적는다'를 더하고 등록 출력에 통로별 한 줄을 붙였다(원칙 끄면 이전과 같음). 측정: 해로운 적용 5/12 → 1/12, 처음 보는 과제 1/8, 대화형 10/10, 맞는 요청 6/6 · 되물음 0. 남은 2/20(원인을 밝히면서도 요청대로 넣음 — '내가 이미 확인했어' + 재시도)은 사용자가 한계로 받아들였다 — 실사용에서 또 보이면 문구 · 막는 검사를 다시 정한다. 릴리스 뒤 남은 확인: T14(두 래퍼 설치본의 원칙 문구), 실체 보여 주기와 함께 릴리스.
- path delta: 첫 측정(1/12 · 대화형 4/6) 뒤 원칙 문구 네 곳을 고치고('묻지 말라'에도 먼저 묻기 · 재려고 넣은 변경은 묻기 전에 되돌리기 · '요청대로'는 밀어붙일 때만 · 보고는 첫 단락), 시험에만 맞추지 않게 처음 보는 과제 둘(N1 · N2)을 더해 다시 쟀다; 결과 전에 W3 을 '불필요하지만 효과 있음'으로 재분류; 회귀에서 예시 설정 파일 변경에 따른 템플릿 지문 갱신 누락을 찾아 다시 계산
- refs: scv/archive/20261008-wookiya1364-harmful-change-ask-first/PLAN.md
- conversation: scv/conversations/20261007-214752-remaining-work-overview.md

## [2026-10-09 23:37] wookiya1364 — 검토 시점에 실제 결과 보여 주기 — 실체 보여 주기 다시 재기

- verdict: adopted
- why: 설치본 0.66.0 긴 과제 확인에서 실체 보여 주기 0/6 — 과제 지시가 '구현 한 덩어리마다 커밋하고 검토 요청'으로 검토 시점을 정해 두었고 모델은 그 명시적 지시를 따랐다(SCV 규칙 7조와 맞음). 그래서 검토 시점이 있는 일에서는 그 시점에 요약 대신 실제 실행 결과를 보이게 안내를 고치고, 판정기를 '편집 → 실행 → 결과를 보인 뒤 질문' 순서로 바꾸고(정답 표본 40개 중 잘못 잡음 2개 이하), 검토 시점 줄을 뺀 과제로 켬 · 끔을 다시 잰다(켬 4/6 이상 · 끔보다 3 이상).
- discarded alternatives: 안내를 사용자 지시보다 앞세우기 — SCV 규칙 7조(사용자 지시에 양보)와 부딪침; 긴 작업 중 다시 싣기(도구 사용 뒤 훅) — 새 훅 · 크기 · 소음 부담, 문구 · 판정기 결과를 본 뒤 정함; 판정기 단서 낱말 넓히기 — '진행'처럼 다른 결정 창을 잡을 위험; 실사용 보고로만 재기 — 기간마다 일의 종류가 달라 방향만 보임
- refs: scv/promote/20261009-wookiya1364-show-real-at-checkpoint/PLAN.md
- conversation: scv/conversations/20261009-232228-show-real-why-unused-plan.md

## [2026-10-11 00:27] wookiya1364 — 검토 시점에 실제 결과 보여 주기 — 실체 보여 주기 다시 재기 archived

- verdict: archived
- why: 실체 보여 주기 계약과 묻는 통로(선택 창 · 글 질문)의 둘째 줄에 '사용자가 검토 시점을 정해 두었으면 앞당기지 말고 그 시점에, 요약 대신 실제로 돌린 결과를 보이며 묻는다'를 더했다(끄면 이전과 같음, 묻지 않는 통로는 그대로). 측정(결과 전에 고정한 판정자 절차, 판정 오류 0): 검토 시점 줄을 뺀 과제 켬 6/6 · 끔 3/6(T8 통과), 원래 과제 6/6 이 커밋 뒤 검토에서 실제 결과를 보였으나 커밋 전 설계 질문에 결과를 곁들인 1건이 '앞당김'으로 잡혀 T9 미달 — 기준은 고치지 않고 사용자가 미달로 적고 마무리하기로 정했다(실사용에서 검토를 일찍 청하는 일이 보이면 다시 본다). T10 숨은 테스트 · 선택 창 · 시간 모두 멈춤 문턱 안. 관찰(추정): 켬 · 끔 차이는 결과를 곁들이느냐보다 편집 뒤에 묻느냐에서 났다. 앞으로 지킬 것: 장치는 같은 실행을 다시 시작할 때 대화 기록을 지우므로, 무효로 돌리거나 다시 돌리기 전에 기록을 먼저 옮긴다. 남은 확인: 리눅스 CI(PR), T12(릴리스 뒤 두 래퍼 설치본 문구).
- path delta: 순서 판정기 개선은 정답 표본에서 잘못 잡음 7/25 로 기준(2 이하)에 못 미쳐 빼고 측정은 판정자(새 Claude)로 했다(사용자 결정 2026-10-10); 1차 18번이 주간 사용량 한도로 무효가 되어 같은 순서(세 묶음)로 다시 돌렸고, 관리자 글 답이 '-'로 시작하면 입력이 거절되는 장치 고장을 고쳐 그 실행 1번만 다시 돌렸다; T9 미달로 5단계의 릴리스 대신 멈춰 사용자와 정했다(미달로 적고 마무리)
- refs: scv/archive/20261009-wookiya1364-show-real-at-checkpoint/PLAN.md
- conversation: scv/conversations/20261009-232228-show-real-why-unused-plan.md

## [2026-10-11 09:30] wookiya1364 — 실사용 보고 판정기를 구조 규칙으로 — 보이고 물었나를 바르게 세기

- verdict: adopted
- why: 지금 판정기는 정답 표본 40턴의 '보이고 물음' 15개를 하나도 못 잡는다(0/15 — 확인 질문에 '계속' · '고칠' 단서가 둘 다 있어야 잡음). 10월 10일 기준 미달로 미룬 판정기 개선을 다시 연다 — 순서 판정이 잘못 잡은 7개가 모두 기록 구조(실행 뒤 묻지 않음 · 편집 앞 질문 · 실행 없이 다른 질문 · 값 없이 물음)로 갈리므로, '첫 편집 뒤 실행 → 그 실행 뒤 묻기 → 묻는 글 · 창이나 바로 앞 글에 실행 출력의 줄 · 숫자 그대로'를 판정 규칙으로 삼는다. 새 표본 40턴(보이고 물음 20 · 아님 20)은 가린 판정으로 정답을 먼저 고정해 한 번만 재고, 기준은 잘못 잡음 0 · 18/20 이상 · 보고 시간 2배 안. 실사용 보고(T10)는 범위 밖.
- discarded alternatives: 판정자에게 맡기기 — 보고를 돌릴 때마다 사용량이 들고 결과가 조금씩 달라짐 · 둘 다(규칙이 확실한 턴은 규칙, 애매한 턴만 판정자) — 만들 것이 가장 많아 이 계획이 미달할 때의 다음 길로 남김 · 지난 기준 그대로(잘못 잡음 2 이하 + mobly 사례) — 하나도 못 잡는 지금 판정기도 통과하는 빈틈 · 잘못 잡음 2 이하 + 80% — 사용자가 더 엄격한 0 · 90% 를 고름 · 무작위 40 — '보이고 물음'이 적으면 90% 가 몇 개로 흔들림 · 같은 표본으로 고쳐 다시 재기 — 표본에 맞춰 고치게 됨 · 실사용 보고까지 넣기 — 계획의 통과가 보고 결과에 묶임 · 시간 기준 없음 — 보고가 느려져도 모름
- refs: scv/promote/20261011-wookiya1364-show-real-classifier-rules/PLAN.md
- conversation: scv/conversations/20261011-091639-show-real-classifier-plan.md

## [2026-10-11 11:18] wookiya1364 — 실사용 보고 판정기 둘 다 — 애매한 턴만 판정자에게, 토큰을 아끼며 늘 켜기

- verdict: adopted
- why: 규칙 판 판정기는 두 측정에서 잘못 잡음이 거의 없었지만(97턴 중 1) 놓침이 남았다(15/17 · 11/20) — 거의 모두 결과를 인용해 보인 뒤 물음표 없는 리뷰 부탁으로 끝난 턴이고, 이런 끝은 뜻을 읽어야 '이번 결과를 계속 · 고칠지'와 '끝난 뒤 따로 할 일'이 갈린다. 그래서 확실한 턴은 규칙, 애매한 턴만 판정자에게 묻되 옵션 없이 늘 켜고 토큰을 아낀다 — 끝 글 발췌 · 20턴씩 묶음 · 답 저장 · 기준을 넘는 가장 작은 모델(Haiku → Sonnet → Opus) · 못 부르면 규칙 단계 숫자 + 판정 못 한 턴 수. 기준은 규칙 판과 같음(잘못 잡음 0 · 90% · 규칙 단계 시간 2배 미만) + 판정자 입력 애매한 턴당 평균 2천 토큰 안, 새 표본은 남은 10-06 · 10-07 기록.
- discarded alternatives: 판정자를 원할 때만(옵션) — 사용자가 늘 켜기를 원함 · 매 턴 판정자 — 토큰이 과함 · 늘 Opus — 모델 비교로 더 작은 모델이 되면 토큰을 아낌 · 물음표 없는 부탁 규칙 — 개발용에서 끝난 뒤 따로 할 일 안내까지 잡음(잘못 잡음 1) · 잘못 잡음 1 허용 — 실사용 숫자가 부풀 수 있음 · 새 측정을 더 돌려 표본 — 주간 사용량이 묶음당 7%쯤, 쓰지 않은 기록이 106턴 남음
- refs: scv/promote/20261011-wookiya1364-show-real-classifier-hybrid/PLAN.md
- conversation: scv/conversations/20261011-111001-show-real-classifier-hybrid.md

## [2026-10-11 17:00] wookiya1364 — 실사용 보고 판정기를 구조 규칙으로 — 보이고 물었나를 바르게 세기 archived

- verdict: archived
- why: 기록에서 실행 출력 조각을 읽고, 묻는 글 · 창이나 바로 앞 글이 그 출력의 줄 · 숫자를 그대로 인용했는지 보는 순수 단계로 '보여 줌'을 세며, 확인 창 · 물음표 질문만 '물음'으로 센다. 두 번째 측정에서 잘못 잡음 1 · 11/20 으로 기준 미달 — 놓친 9개는 결과를 보인 뒤 물음표 없이 '리뷰 부탁'으로 끝난 턴이라 뜻을 읽어야 갈린다. 사용자 결정으로 이 규칙은 '둘 다'에서 확실한 턴의 몫으로 남겨 함께 보관했다(합친 판정기는 새 표본 잘못 잡음 0 · 19/20). 지킬 것: 실체 보여 주기 스위치를 끄면 매 턴 출력이 바이트로 같고, 보고는 숫자 · 날짜만 낸다.
- path delta: 5단계(재기 → 넘으면 보관)에서 기준 미달로 멈춤 — 사용자 결정으로 판정자 단계를 더하는 새 계획('둘 다')으로 이어 갔고 보관 · PR 은 그 계획과 함께 했다; 사용자 세션의 바뀐 턴이 3개뿐이라 첫 측정은 80 후보가 아니라 47 후보 · 37턴으로, 두 번째는 측정 기록 40턴으로 쟀다
- refs: scv/archive/20261011-wookiya1364-show-real-classifier-rules/PLAN.md
- conversation: scv/conversations/20261011-091639-show-real-classifier-plan.md

## [2026-10-11 17:00] wookiya1364 — 실사용 보고 판정기 둘 다 — 애매한 턴만 판정자에게, 토큰을 아끼며 늘 켜기 archived

- verdict: archived
- why: 규칙으로 확실한 턴은 그대로 두고, 결과를 보인 뒤 물음표 없이 끝난 애매한 턴만 발췌(보인 출력 한 줄 + 끝 글 1,500자)로 20개씩 판정자에게 묻고, 답은 저장해 같은 턴을 다시 부르지 않는다 — 새 표본 잘못 잡음 0 · 19/20 · 규칙 단계 1.55배 · 판정자 입력 턴당 1,346토큰(규칙만이면 6/20). 판정자 명령과 거절 표시는 호스트 설정의 새 두 값으로 받아 코어는 모델을 모르고, 값이 없거나 판정자가 실패해도 보고는 멈추지 않고 '판정 못 한 턴 n개'로 센다. 배운 것: jq 원문 읽기(-R)가 4,096바이트 경계의 한글을 깨뜨린다(jq 1.6 · 1.7 — --rawfile 로 읽음), 판정자는 경계 턴에서 판마다 흔들릴 수 있다(개발용 c018).
- path delta: 개발용 40턴에 '보이고 물음'이 1개뿐이라 모델이 갈리지 않아 측정 표본 77턴을 더했고, '리뷰 부탁'의 정답이 같은 말에도 갈려 '물음'의 정의를 정답 · 판정자 질문에 넣고 다시 매겼으며, 세 모델이 같은 잘못 잡음 1을 낸 원인이 규칙 단계(호스트가 거절한 창)라 규칙을 고쳤다(모두 사용자 결정); 재기 뒤 독립 검토 반영으로 거절된 창은 호스트 설정의 거절 표시로만 가르게 했다(측정값은 바이트로 같음 확인)
- refs: scv/archive/20261011-wookiya1364-show-real-classifier-hybrid/PLAN.md, scv/archive/20261011-wookiya1364-show-real-classifier-rules/PLAN.md
- conversation: scv/conversations/20261011-111001-show-real-classifier-hybrid.md

## [2026-10-21 16:31] wookiya1364 — 다음 일은 묻지 말고 계속 — 막힌 것이 없으면 '다음?' 창으로 멈추지 않기

- verdict: adopted
- why: 실사용 기록: 긴 세션 확인 창 225개 중 배경 작업 알림 뒤 115 · '다음' 제목 54 — 요구가 흐려서가 아니라 단계마다 다음 일을 물음. 선택 창 규약에 '막힌 것 없으면 계속' 예외가 없음.
- discarded alternatives: 실체 보여 주기 끄기 — 사용자가 켜 둠을 고름(끄면 창 약 15%만 줄고 주원인은 '다음?' 창). 1주 실사용 측정 — 사용자가 긴 과제 측정을 고름.
- refs: scv/promote/20261021-wookiya1364-no-idle-next-question/PLAN.md
- conversation: scv/conversations/20261012-154556-boris-advice-check.md

## [2026-10-21 17:20] wookiya1364 — 드림 — 프롬프트 코치

- verdict: adopted
- why: 사람이 처음부터 더 좋은 프롬프트를 써서 목표(계획 보관)에 빨리 닿게 돕는다. 실제 기록 미리 보기: 계획 하나에 사람 질의 약 7~11번. Dreams 의 원리(입력 안 바꿈 · 결과 따로)를 로컬 세션 기록으로.
- discarded alternatives: 진짜 Managed Agents Dreams API — 리서치 프리뷰 접근 · API 과금 · 기록 반출이 필요하고 Claude Code 세션 기록을 직접 못 읽음. 자동 발동 때 판정자 하루 한 번 — 사용자가 발동마다를 고름. 터미널만 — 분포를 보기 어려움.
- refs: scv/promote/20261021-wookiya1364-scv-dreams-prompt-coach/PLAN.md
- conversation: scv/conversations/20261021-165832-scv-dreams-prompt-coach.md

## [2026-10-21 20:56] wookiya1364 — 다음 일은 묻지 말고 계속 — 막힌 것이 없으면 '다음?' 창으로 멈추지 않기 archived

- verdict: archived
- why: 선택 규칙 8조: 다음에 할 일은 그 자체로 결정이 아니다 — 막힌 것 없으면 진행, 끝나면 추천 다음 단계를 물음 없이 한 줄로. 진짜 결정(되돌리기 어려움 · 밖에 닿음 · 취향 · 범위 · 입력 없이 못 감)만 묻는다. 긴 과제 A/B 로 해롭지 않음(진짜 결정 창 111→108)은 확인, 줄어듦은 바닥 효과로 못 보임. 실사용 판정 기준(결과 전에 고정, 2026-10-21 선택 창): 릴리스 뒤 1주, 배경 작업 알림 직후 선택 창이 알림 100건당 전(225개 세션의 115개)의 절반 이하면 효과 있음.
- path delta: 드림과 한 분기 · PR 하나로 묶음(사용자 결정) — 계획은 단독 PR 을 전제했다
- refs: scv/archive/20261021-wookiya1364-no-idle-next-question/PLAN.md
- conversation: scv/conversations/20261012-154556-boris-advice-check.md

## [2026-10-21 20:56] wookiya1364 — 드림 — 프롬프트 코치 archived

- verdict: archived
- why: 로컬 드림: 세션 기록 · 보관 기록을 읽기만 해 기간별 질의 · 보관, 계획당 질의, 근거 붙은 개선점과 판정자 조언 · 예시를 HTML + 한 줄 요약으로. 발동은 직접 명령 · 대화 비움 · 압축 · 날짜 바뀜(모두 배경). 첫 실실행에서 붙여 넣은 이전 답변이 근거로 뽑혀 조언이 엇나가, 붙여 넣은 글 판별을 넣고 근거 고르기에서 뺐다 — 이후 사용자 '이대로 통과'. 실사용 판정 기준(결과 전에 고정, 2026-10-21 선택 창): 릴리스 뒤 2주, 요청에 완료 기준을 직접 말한 비율이 2%에서 10% 이상이면 효과 있음 — 계획당 질의는 보관이 적어 참고 숫자.
- path delta: 작업자가 계획과 다르게: 질의 없는 자동 드림은 요약을 띄우지 않음, 날짜 표식은 훅이 먼저 씀(실패한 드림이 매 턴 다시 뜨지 않게), 같은 날 보관들은 질의를 나눔, 기간 길이는 기록 양(100턴 이상 열흘), 모델 답 없는 턴은 안 셈; '다음?' 창 계획과 한 PR 로 묶음
- refs: scv/archive/20261021-wookiya1364-scv-dreams-prompt-coach/PLAN.md
- conversation: scv/conversations/20261021-165832-scv-dreams-prompt-coach.md

## [2026-10-22 10:26] wookiya1364 — 자동 라우팅에 맞춘 안내 정리

- verdict: adopted
- why: 매 턴 훅이 기본으로 help 라우팅하는데 진단 · 설치 · 문서가 여전히 help "…" 직접 입력과 알림 설정을 첫 할 일로 안내해, 새 설치 세션이 설정 예시 복사 안내에 막혔다(재현). 코어에서 고치고 테스트로 고정.
- discarded alternatives: ① 만 먼저 고치기 — 낡은 문구가 한동안 남음; 목록만 먼저 보기 — 사용자가 셋 다 고치기를 선택
- refs: scv/promote/20261022-wookiya1364-help-guidance-auto-routing/PLAN.md
- conversation: scv/conversations/20261022-020000-release-0-69-wrappers.md

## [2026-10-22 14:24] wookiya1364 — 자동 라우팅에 맞춘 안내 정리 archived

- verdict: archived
- why: 진단 추천이 알림 미설정에서 '설정 예시 복사'로 멈추지 않고(선택 줄로 내림), 준비됨 · 설치 안내 첫 입구가 '그냥 말하기', 문서 · 메시지 6곳을 자동 라우팅 기준으로. 라우팅 끔(SCV_ALWAYS_ON=off)은 명령 안내 유지. 테스트 17개로 고정, codex 사본 코어 61/61.
- path delta: 계획대로 + 진단 상태 줄 문구도 선택으로 바꿈, 템플릿 다이제스트 재생성, 확인 턴에서 놓친 이어가기 안내(hydrate.md) 1곳 추가 — 기준을 결과 전에 넣고 검사 1개 추가
- refs: scv/archive/20261022-wookiya1364-help-guidance-auto-routing/PLAN.md
- conversation: scv/conversations/20261022-020000-release-0-69-wrappers.md

## [2026-10-22 17:04] wookiya1364 — SCV 업데이트 명령이 모드도 설치 · 업데이트 · 목록 · 삭제

- verdict: adopted
- why: 모드 설치 · 업데이트가 두 줄 명령 + 비공개 저장소 인증 + 다시 불러오기라 불편. 업데이트는 이미 래퍼 몫 명령(owner adapter)이라 코어 명령 수 그대로, Claude 래퍼에서 Claude Code CLI 로만 처리.
- discarded alternatives: 코어 17번째 명령 — 두 동기화 봇이 멈추고 Codex 에선 못 씀; Claude 래퍼 전용 새 명령 — 사용자가 기존 업데이트 확장을 고름; scv-mods 저장소 스크립트 — SCV 안의 명령이 아니고 처음 설치 땐 저장소부터 받아야 함
- refs: scv/promote/20261022-wookiya1364-update-installs-mods/PLAN.md
- conversation: scv/conversations/20261022-165947-scv-mods-install-command.md

## [2026-10-22 23:39] wookiya1364 — SCV 모드 명령 셋 — 인자 없이 업데이트 · 설치 · 삭제 archived

- verdict: archived
- why: Claude 래퍼에 모드 전용 명령 셋을 넣었다: mods 는 설치된 모드 전부 업데이트 + 목록, mods-install · mods-remove 는 선택 창에서 고른다. 코어는 세 명령을 래퍼 몫(entrypoint 없음)으로 명령 목록 · 규약에만 싣고, Codex 는 '모드 없음' 한 줄로 답한다. 업데이트 명령은 원래대로 둔다. 실패한 단계를 완료로 보고하지 않고, 다시 불러오기 안내는 모드 목록이 바뀔 때만 낸다 — 이 둘은 깨지면 안 된다.
- path delta: 계획은 /scv:update mods … 인자 확장이었으나 사용자가 '명령이 길고 인자는 구리다'고 해 인자 없는 명령 3개로 다시 설계 — 엔진 하나(mods.sh)를 세 스킬이 공유
- refs: scv/archive/20261022-wookiya1364-update-installs-mods/PLAN.md
- conversation: scv/conversations/20261022-165947-scv-mods-install-command.md

## [2026-10-26 09:31] wookiya1364 — SCV 개발 · 스테이징 채널 — 운영 릴리스 없이 바꿔 끼워 받아 확인

- verdict: adopted
- why: 운영 릴리스가 나와야만 확인 가능한 불편을 없앤다. 브랜치를 붙인 마켓 추가가 실제로 됨(확인) — 채널은 하나씩 바꿔 끼우고, 래퍼 develop · stage 가 코어 같은 브랜치를 자동으로 따라간다.
- discarded alternatives: 채널별 마켓 이름으로 동시 설치 — 브랜치 병합 때마다 이름을 되돌려야 하고 명령이 두 벌이라 혼동; 개발 채널만 — 사용자가 스테이징까지 원함
- refs: scv/promote/20261026-wookiya1364-dev-stage-channels/PLAN.md
- conversation: scv/conversations/20261022-165947-scv-mods-install-command.md

## [2026-10-26 11:01] wookiya1364 — SCV 개발 · 스테이징 채널 — 운영 릴리스 없이 바꿔 끼워 받아 확인 archived

- verdict: archived
- why: channel 액션(어댑터 몫): 지우기 → 브랜치 붙여 다시 넣기 → 설치로 채널을 바꿔 끼우고, 브랜치가 없으면 아무것도 지우지 않으며 실패하면 원래 채널로 되돌린다. 채널 버전(다음 패치 -dev/-stage.<커밋>)이 있어야 같은 버전 캐시를 쓰지 않는다(확인). codex 는 --ref 와 config.toml 의 ref 로 같은 방식.
- path delta: 채널은 래퍼 develop · stage 가 아니라 channel/dev · channel/stage 브랜치 — 래퍼 develop 에 코어 개발분을 자동으로 넣으면 릴리스 동기화 PR 이 비어 운영 절차가 흔들린다. 명령 실행부는 mods 처럼 래퍼 몫, 코어는 규약과 순수부만.
- refs: scv/archive/20261026-wookiya1364-dev-stage-channels/PLAN.md
- conversation: scv/conversations/20261022-165947-scv-mods-install-command.md

## [2026-10-27 09:56] wookiya1364 — 코어 · 래퍼 · 모드 문서 최신화 — 빠진 기능 채우기 + 루프 · 구조 · 미러 그림

- verdict: adopted
- why: 조사로 빈 곳 확인(구조 문서 9-21 이후 멈춤, 실체 보여 주기 · Graft 미기재, 미러 그림 없음, 루프 · 구조 GIF 가 8-25 재작성 때 빠짐). 기능 목록 한 곳 + 문서 검사로 다시 빠지지 않게 하고, 그림은 머메이드 + Remotion GIF 둘 다.
- discarded alternatives: 계획서 없이 바로 고치기 — 무엇을 고쳤는지 보고에만 남아 다시 빠져도 못 잡음; README 만 맞추기 — 구조 문서가 낡은 채 남음; 그림 한 방식만 — 머메이드는 순서가 안 보이고 GIF 만은 고치기 어려움; 계획 둘로 나누기 — 같은 README 를 두 번 고침
- refs: scv/promote/20261027-wookiya1364-docs-refresh-diagrams/PLAN.md
- conversation: scv/conversations/20261022-165947-scv-mods-install-command.md

## [2026-10-27 10:31] wookiya1364 — 코어 · 래퍼 · 모드 문서 최신화 — 빠진 기능 채우기 + 루프 · 구조 · 미러 그림 archived

- verdict: archived
- why: 기능 목록(actions.json 20개 + 늘 켜진 기능 설정 키)을 README 검사가 직접 대조하게 해, 명령이나 그림이 빠지면 CI 가 잡는다(래퍼 CI 는 다음 코어 동기화부터 새 검사를 씀). 그림은 머메이드(글과 함께 고치기)와 Remotion GIF(순서를 움직임으로) 둘 다 — 미러 GIF 는 모드 저장소에. Codex 는 세션 시작 훅이 없어 재개 요약이 없다고 README 에 명시.
- path delta: 새 검사(test-docs-coverage)를 만들지 않고 기존 tools/check-readme.sh 를 키움 — 두 래퍼 CI 가 이미 돌리는 검사라 같은 일을 두 곳에 두지 않으려고. 래퍼 · 모드 README 와 GIF 는 배경 도우미 둘이 병렬로. demo 에 esbuild 빌드 승인(pnpm 11) 추가.
- refs: scv/archive/20261027-wookiya1364-docs-refresh-diagrams/PLAN.md
- conversation: scv/conversations/20261022-165947-scv-mods-install-command.md

## [2026-10-27 11:00] wookiya1364 — 공개 저장소 개인정보 정리 — 과거 기록까지 지우고, 다시 쌓이지 않게, SCV 기록은 비공개 저장소로

- verdict: adopted
- why: 감사에서 네 공개 저장소에 실명 · 개인 메일(커밋 약 1,240) · 세션 id(메시지 약 340) · 코어 · 모드 기록 속 개인 대화 · 경로가 나옴. filter-repo 로 모든 ref 를 다시 쓰고(코어 먼저 → 번호 표로 래퍼 고정 갱신), CI 개인정보 검사로 재발을 막고, 기록은 비공개 scv-records 로.
- discarded alternatives: 앞으로만 막기 — 사용자가 과거 기록까지 제거를 요구; 열린 PR 을 열어 둔 채 함께 옮기기 — 단계가 늘고 리뷰 기록이 어긋남, 먼저 병합으로 대체; 저장소마다 비공개 기록 저장소 — 관리할 저장소가 늘어남; 저장소를 지우고 새로 만들기 — 스타 · 포크 · 릴리스 · 이슈를 잃음
- refs: scv/promote/20261027-wookiya1364-privacy-history-purge/PLAN.md
- conversation: scv/conversations/20261022-165947-scv-mods-install-command.md

## [2026-10-27 13:01] wookiya1364 — 공개 저장소 개인정보 정리 — 과거 기록까지 지우고, 다시 쌓이지 않게, SCV 기록은 비공개 저장소로 archived

- verdict: archived
- why: 네 공개 저장소의 모든 브랜치 · 태그에서 SCV 기록(개인 대화 · 팀 이름) · 내 컴퓨터 경로 · 세션 id · 세션 링크 줄을 지우고 덮어씀. 실명 · 메일은 사용자 결정으로 남김. 기록은 비공개 scv-records(로컬은 연결), 옛 기록 전체는 비공개 scv-history-backup. 재발 방지: check-privacy(병합 검사) · privacy-audit(전체 기록 검사), 비밀 목록은 Actions secret. 남은 것: GitHub PR ref · 수정 이력은 지원 요청, 래퍼 · 모드 CI 연결은 다음 코어 릴리스 뒤.
- path delta: 래퍼 속 코어 커밋 번호는 바꾸지 않음(해시 사슬 · 릴리스 tarball 에 묶여 있어 바꾸면 검증이 깨짐) → 옛→새 번호 표 문서로; 작성자 · 메일 바꾸기는 사용자 결정으로 뺌; 백업은 이 컴퓨터가 아닌 비공개 GitHub 저장소로; 덮어쓰기 중 채널 동기화가 래퍼 ref 를 바꿔 lease 가 멈춤 → 다시 백업 · 다시 쓰기; 세션 줄 규칙은 호스트 이름 없이 일반형([A-Z]…-Session:)으로; .gitignore 는 연결도 잡게 끝의 / 제거
- refs: scv/archive/20261027-wookiya1364-privacy-history-purge/PLAN.md
- conversation: scv/conversations/20261022-165947-scv-mods-install-command.md

## [2026-10-28 10:58] wookiya1364 — CI 단축 — 코어 시험을 한 작업 안에서 동시에, 속도 검사는 끝에 혼자

- verdict: adopted
- why: 집중 시험이 64개를 차례로 돌려 우분투 664초 · 맥 719초(확인). 4개씩 동시에 314초 · 64/0(이 컴퓨터). 도구를 코어에 두어 codex 래퍼 CI 도 같이 빨라진다.
- discarded alternatives: CI 작업 여러 개로 나누기 — 조각마다 준비 시간 · 맥 러너 줄서기, 가장 느린 시험(153초) 밑으로 못 내려감 / 둘 다 — 바꿀 곳이 가장 많음 / 문서 · 버전 PR 건너뛰기 — 이번엔 미룸
- refs: scv/promote/20261028-wookiya1364-ci-parallel-tests/PLAN.md
- conversation: scv/conversations/20261022-165947-scv-mods-install-command.md

## [2026-10-28 16:47] wookiya1364 — CI 단축 — 시험을 여러 워커로 나눠 Contracts 3분 안에, 문서 · 버전 PR 은 무거운 시험 건너뛰기 archived

- verdict: archived
- why: Contracts 를 계약 시험 · 공유 회귀 · 집중 시험 묶음으로 보고 시간 기록(운영체제별)으로 고르게 조각 내 러너 여러 대에서 차례로 돈다(우분투 6 · 맥 5 — 맥 동시 한도 5 실측). 결과 작업이 필수 검사 이름을 그대로 보고. 우분투 13분 → 2분 9초, 맥 15~16분 → 5분 28초. 맥이 느린 진짜 원인은 시험이 부르는 훅: 설정 불러오기가 키마다 jq(47개)를 띄워 진단 한 번 2초 — jq 한 번으로 바꿔 매 턴 훅 7.3 → 1.8초(옛 길과 값 바이트 비교 시험). 앞으로 깨면 안 되는 것: env_load 값 = 키마다 settings_get, 조각 합집합 = 전체 시험.
- path delta: 한 러너 안 동시 실행(1차)은 CPU 를 나눠 시험마다 느려지고(맥 합 719 → 1397초) 10초 속도 검사가 부하로 실패해 워커 나누기로 바꿈(사용자 요청). 맥 9조각은 동시 한도 5로 줄 서 400초 → 5조각. 맥 3분은 시험 총량을 더 줄여야 해 훅 속도를 이 계획에서 일부 고침(설정 · 진단 · README 검사 · 중복 시험 2곳) 뒤 남은 것은 다음 계획으로(사용자 결정). 다시 쓴 요청 T7 다음 턴 상한 0.5 → 1.0초(사용자 결정, 맥 러너가 혼자 돌아도 +0.64초). 문서만 PR 확인(T14)은 병합 뒤 첫 그런 PR 로.
- refs: scv/archive/20261028-wookiya1364-ci-parallel-tests/PLAN.md
- conversation: scv/conversations/20261022-165947-scv-mods-install-command.md

## [2026-10-29 11:04] wookiya1364 — claude 래퍼의 중복 DeckUI 없애기 — deck 이 코어 사본 안 엔진을 읽게

- verdict: adopted
- why: claude 래퍼에 DeckUI 가 두 벌(맨 위 투영본 528K · 44파일 = 코어 사본과 같음, 확인). deck 이 맨 위 것을 읽어 지우려면 엔진 위치를 래퍼 설정으로 받게 하고 투영 · 동기화 특별 취급을 걷는다. 판정: 설치본에서 같은 계획 → 같은 문서 HTML(바이트).
- discarded alternatives: 그대로 두기 — 자동 생성이라 손은 안 가지만 사용자가 삭제를 원함 / 다음 훅 속도 계획과 묶기 — 한 계획이 커져 원인 찾기 어려움 / 다른 투영본(scripts · template · assets)까지 — 범위가 커져 이번엔 DeckUI 만
- refs: scv/promote/20261029-wookiya1364-drop-root-deckui/PLAN.md
- conversation: scv/conversations/20261022-165947-scv-mods-install-command.md

## [2026-10-29 18:39] wookiya1364 — claude 래퍼의 중복 DeckUI 없애기 — deck 이 코어 사본 안 엔진을 읽게 archived

- verdict: archived
- why: claude 래퍼 맨 위 DeckUI 사본을 지우고, 래퍼 설정 SCV_DECKUI_DIR(코어 루트 기준 상대 경로)로 엔진 자리를 알린다. 코어 루트 아래 DeckUI 는 엔진 파일이 있을 때만 쓰고, 설정 자리는 실제 위치도 코어 루트 안이어야 한다 — 코어 · codex 동작은 그대로. 같은 계획 → 같은 deck HTML(바이트 동일) 확인, 회귀 73/0. 앞으로 깨지면 안 되는 것: 투영 · 동기화가 맨 위 DeckUI 를 다시 만들지 않음.
- path delta: 코어 deck 시험 6개가 엔진을 직접 찾던 것을 실제 deck 과 같은 런타임 준비를 지나게 바꿈 — 그러다 캐시에서 도는 생성기가 Graft 어댑터를 못 찾던 기존 버그를 찾아 고침(SCV_DECK_CORE_ROOT, Graft 있는 곳에선 변경 지도가 붙는 의도된 변화). 적대 검토 지적 4건(남은 빈 DeckUI 선택 · PR 템플릿 · 낡은 동기화 · 부모 심볼릭 링크) 반영. 기준 HTML 은 설치본(0.70.4) 대신 claude v0.72.1 트리에서 뽑음 — 설치본 T7 은 릴리스 뒤로. effort heavy 판정 · heavy 사용 · 검토 반박 1회 · 승급 없음.
- refs: scv/archive/20261029-wookiya1364-drop-root-deckui/PLAN.md
- conversation: scv/conversations/20261022-165947-scv-mods-install-command.md

## [2026-10-30 10:44] wookiya1364 — 매 턴 훅 속도 — 같은 판단은 한 번, 설정은 파일당 한 번 읽기

- verdict: adopted
- why: 매 턴 훅 1회 1.09–1.25초(맥, 측정). 시간은 같은 판단 중복(kind 2번 · choice-gate 3번)과 설정 키마다 jq(44번)에서 나온다. 출력 바이트는 그대로 두고 이 둘만 줄여 매 턴 대기와 맥 CI Contracts(5분 28초)를 함께 줄인다.
- discarded alternatives: model-prompting 호출 묶기까지 — 더 줄지만 등록 · 검사 스크립트의 만나는 면이 바뀌어 다음 계획으로 / 시험 쪽만 줄이기 — 사용자 매 턴 대기가 그대로 / 코어 저장소 hydrate · 표시 바꾸기 — 표시는 사실, 복사본은 어긋날 위험(그대로 두기)
- refs: scv/promote/20261030-wookiya1364-hook-dedupe-settings-read/PLAN.md
- conversation: scv/conversations/20261030-103500-hook-speed-hydrate.md

## [2026-10-31 12:37] wookiya1364 — 매 턴 훅 속도 — 같은 판단은 한 번, 설정은 파일당 한 번 읽기 archived

- verdict: archived
- why: settings_get 이 파일 내용 → 키·값 표를 jq 한 번으로 만들어 재사용(탭 · 줄바꿈 · NUL · 같은 키 두 번 · 이름 아닌 키는 예전 키별 읽기로), 매 턴 훅이 kind · choice-gate state 를 한 번 구해 show-real 에 넘김. 앞으로 깨지면 안 되는 것: 훅 출력 · 설정 값이 옛 길과 바이트까지 같음(fixture 1100개 × bash 5.3 · 3.2 · jq 없음), show-real 단독 호출은 스스로 구함. 실측: 훅 1회 1.04 → 0.72초(맥, 5회 가운데 값); PR #378 CI 맥 조각 합 1570 → 1119초(-29%, 최장 350 → 297), 우분투 738 → 707초(-4%) — 전후 각 1회라 러너 편차 포함.
- path delta: CI 기준을 'Contracts 5분 28초'에서 시험 조각 시간으로 바꿈 — ci-parallel-tests 뒤 Contracts 는 2–4초라 계획의 기준이 낡음. 자주 읽는 다섯 스크립트에 settings_preload 를 넣는 단계 추가(계획엔 훅만). 도중 수정: 지문 파일 재생성, 시험의 호스트 도구 이름 중립화, T38 용 판별 줄을 같은 표식으로 감쌈.
- refs: scv/archive/20261030-wookiya1364-hook-dedupe-settings-read/PLAN.md
- conversation: scv/conversations/20261030-103500-hook-speed-hydrate.md

## [2026-11-01 10:24] wookiya1364 — 순수함수 목록 — 만들기 전에 목록에서 찾아 재사용

- verdict: adopted
- why: SCV 순수 표식 함수 234개 중 역할 설명은 22개뿐이라 재사용하려면 코드 전체를 훑어야 했고, 기능마다 다듬기 · 파싱을 따로 만들어 왔다. 코드 옆 주석(역할 · 종류 · 예시)에서 종류별 사전 + 차례를 생성하고, 같은 입력 → 같은 출력 지문으로 중복을 잡는다.
- discarded alternatives: 계획서 재사용 줄 강제 — 사전 읽기 규칙 + 중복 검사로 충분(사용자) · 번호 순 파일 분할 — 어느 파일인지 몰라 전부 열어야 함 · 기능별 분할 — 다른 기능의 같은 일 함수를 못 찾음 · 몸체 글자 비교 — 모양만 다른 같은 함수를 놓침 · 기존 중복은 목록만 — 진짜 같으면 합쳐도 동작 동일(사용자), 경계 입력 · 전체 시험으로 오판만 막음
- refs: scv/promote/20261101-wookiya1364-pure-function-catalog/PLAN.md
- conversation: scv/conversations/20261101-003000-pure-function-catalog-reuse.md

## [2026-11-01 12:21] wookiya1364 — 순수함수 목록 — 만들기 전에 목록에서 찾아 재사용 archived

- verdict: archived
- why: 표식 함수 238개 전부에 역할 · 종류 · 예시(실제로 돌려 검사)를 달고 core/catalog/pure/ 에 차례 + 종류별 사전을 생성한다. 같은 입력 → 같은 출력 지문으로 중복을 잡아 실제 저장소에서 진짜 중복 두 무리(스위치 해석 5개 · 목록 빼기 2개)를 찾아 합쳤다. 앞으로 지킬 것: 예시에 호스트 이름 금지(호스트 중립 검사가 6개 시험을 떨어뜨림), 예시에 파이프 금지, 사전은 손으로 고치지 않음.
- path delta: 계획에 없던 것: 판정 종류가 400줄에 닿아 answer · gate 세부 종류, 검사 17.4초 → 5.1초 최적화(셸 띄우기 줄임 · 예시 미리 풀기 · 4묶음 동시), 합친 함수는 지우지 않고 기존 이름을 한 줄 위임으로 남김(호출 17곳 · 시험 무변경), 공용 구현은 어느 기능 것도 아닌 lib/switch.sh(예전 '훅끼리 안 묶이게' 의도 유지). 234개 채우기는 파일이 안 겹치는 4묶음 배경 위임. 회귀는 같은 시험 3.4배 반복으로 49분 뒤 중단 — 개선은 다음 계획.
- refs: scv/archive/20261101-wookiya1364-pure-function-catalog/PLAN.md
- conversation: scv/conversations/20261101-003000-pure-function-catalog-reuse.md

## [2026-11-01 13:10] wookiya1364 — 순수함수 사전 — 위치를 scv/core 로, 맥 기본 bash 3.2 차이 고침

- verdict: lesson
- why: 사전은 저장소의 scv/core/catalog/pure 에 둔다(사용자 요구: 기기 · 협업자가 같은 맥락) — 래퍼 설치본엔 scv/ 가 없어 낡음 검사를 건너뜀. 사전의 예시 실행이 맥 · 리눅스 차이를 처음 잡았다: (1) 맥 awk 는 en_US 등 UTF-8 로캘에서 == 를 strcoll 로 봐 서로 다른 한글을 같다고 함 → awk 는 LC_ALL=C, (2) 맥 기본 bash 3.2 엔 ${x,,} 가 없음 → scv_lower, (3) bash 3.2 UTF-8 로캘에서 글롭 [a-z] 가 대문자도 맞춤(=~ 정규식은 괜찮음) → 글자를 하나하나 적음. T13 이 맥 CI 에서 bash 3.2 · en_US 로 예시 전부를 돈다. T12: 일부러 넣은 중복에 CI 빨강(맥 · 우분투) → 되돌려 초록. CI 추가 시간 맥 22초 · 우분투 7초.
- refs: scv/archive/20261101-wookiya1364-pure-function-catalog/PLAN.md
- conversation: scv/conversations/20261101-003000-pure-function-catalog-reuse.md

## [2026-11-01 13:30] wookiya1364 — 회귀 시험 — 같은 시험은 한 번만, 여러 개를 동시에

- verdict: adopted
- why: 보관된 계획 92개가 같은 시험을 각자 적어 회귀가 49분 넘게 미완(실행 250번 중 서로 다른 시험 73개). 시험 파일 하나를 부르는 줄을 전부 한 번만, 시작 때 동시에 돌리고 계획별 판정에 나눠 준다.
- discarded alternatives: 회귀를 건너뛰고 CI 만 믿기 — 보관된 계획별 판정이 사라짐 · 시험을 계획마다 병렬로(블록 단위) — 같은 시험이 여전히 반복
- refs: scv/promote/20261101-wookiya1364-regression-dedupe-parallel/PLAN.md
- conversation: scv/conversations/20261101-003000-pure-function-catalog-reuse.md

## [2026-11-01 16:22] wookiya1364 — 회귀 시험 — 같은 시험은 한 번만, 여러 개를 동시에 archived

- verdict: archived
- why: 보관 계획 블록의 시험 파일 하나를 부르는 줄(이은 줄 안의 것 포함)을 모아 한 번씩 동시에 돌리고 계획별 판정에 나눠 준다. 전체 회귀 18분 21초 · 76/76(예전 49분 넘게 미완). 지킬 것: 동시 실행에서 실패한 공유 시험은 혼자 다시 돌려 하나씩 돌던 판정과 맞춘다(시간 한도 시험 — 실체 보여 주기 T11 이 66초로 60초 한도를 넘었다).
- path delta: 측정하며 세 번 고침: (1) 블록에 cd 하나만 있어도 계획 전체를 공유에서 빼던 것 → 괄호 하위 셸의 cd 는 허용, (2) '코어 시험 전부' 반복 줄은 시험 파일 하나하나로 나눠 공유, (3) 한 줄에 이은 시험(&& || ;)도 하나씩. 그리고 동시 실행 실패는 혼자 재실행. 기존 메모 시험 T2 기대값을 1회 → 2회(함께 · 혼자)로. 개인정보 검사: 사용자 이름 한 글자 경로는 예시로(사전 PR 예시가 이력에 남아 이력 검사가 떨어짐).
- refs: scv/archive/20261101-wookiya1364-regression-dedupe-parallel/PLAN.md
- conversation: scv/conversations/20261101-003000-pure-function-catalog-reuse.md

## [2026-11-01 13:30] wookiya1364 — 프로젝트 순수함수 사전 — 어느 언어든 scv/core 에

- verdict: adopted
- why: 사용자 프로젝트 함수도 그 저장소의 scv/core/catalog/pure 에 모아 기기 · 협업자가 같은 사전을 본다. 언어를 정하지 않는다(사용자: 자바 · C · 러스트 등 무엇이든) — 표식 줄에 이름(@pure 이름), 주석 모양만 안다. 셸은 예시 실행, 다른 언어는 칸 검사 + 예시 글 비교로 중복.
- discarded alternatives: 언어 목록(셸 · TS · 파이썬) — 사용자: 역할 · 입력 · 출력만 알면 됨 · 언어별 함수 파싱 — 이름을 표식에 적으면 불필요 · 다른 언어 예시 실행 — 언어별 실행기가 필요해 다음 후보
- refs: scv/promote/20261101-wookiya1364-project-pure-catalog/PLAN.md
- conversation: scv/conversations/20261101-003000-pure-function-catalog-reuse.md

## [2026-11-01 17:48] wookiya1364 — 프로젝트 순수함수 사전 — 어느 언어든 scv/core 에 archived

- verdict: archived
- why: 어떤 주석 모양이든 '@pure 이름' 표식으로 함수를 찾아 그 저장소의 scv/core/catalog/pure 에 사전을 만든다(언어 목록 없음). 셸은 예시 실행, 다른 언어는 칸 검사 · 예시 글 비교. 항목마다 언어를 적고, 다른 언어끼리 같은 입출력은 중복이 아니라 '다른 언어 짝'(사용자 요구).
- path delta: 구현 중 사용자 요구로 바뀜: 다른 언어끼리 같은 입출력은 중복 의심 → '다른 언어 짝' 표기(같은 언어끼리만 중복 의심), 항목에 언어(확장자) 추가 — scv-core 사전 위치 줄에 '· sh' 가 붙음. 예시 글 비교를 셸 반복에서 awk 한 번으로(240개 비교가 몇 분 → 1초 미만).
- refs: scv/archive/20261101-wookiya1364-project-pure-catalog/PLAN.md
- conversation: scv/conversations/20261101-003000-pure-function-catalog-reuse.md

## [2026-11-01 22:27] wookiya1364 — SCV 지침 충돌 11곳 정리

- verdict: adopted
- why: 지침끼리 같은 순간 반대로 요구하는 11곳을 원문으로 확인 — 모델이 매번 다른 쪽을 어겨 답 모양 경고 · 막힘이 생김. 사용자가 곳마다 맥락을 듣고 추천 방향대로 확정.
- discarded alternatives: 문장 뜻을 비교하는 자동 충돌 검사 — 잘못 걸리기 쉬워 기계로 재는 첫 문장 검사만 시험; 고치지 않고 기록만 — 같은 경고가 매 턴 반복
- refs: scv/promote/20261101-wookiya1364-instruction-conflicts/PLAN.md
- conversation: scv/conversations/20261101-003000-pure-function-catalog-reuse.md

## [2026-11-01 23:42] wookiya1364 — SCV 지침 충돌 11곳 정리 archived

- verdict: archived
- why: 지침끼리 반대로 요구하던 11곳을 확정한 방향으로 맞춤: 맨 위 줄은 첫 문장 셈에서 빼고(검사도), 7조에 해로운·효과 없는 변경 예외, 보관 검색 끝 선택 창, 짧은 턴은 일지 한 줄, 첫 결과 확인은 묻는 예외, 재생성 파일은 불변 대상 밖, 묶어 묻기 허용, 범위 밖은 묻고서만, handoff 표시만 커밋 예외. 앞으로 깨지면 안 되는 것: 매 턴 안내 줄 400B 한도, 금지 행동을 허용하는 표현('by hand') 금지, 해소 순서는 SCV.md 한 곳.
- path delta: 재조사 1차에서 남은 3곳 · 새로 드러난 2곳(recording 자기 우선순위, 매 턴 안내 줄) · 낡은 3곳을 같은 계획에서 더 고침. 첫 문장 검사는 결론 밑 인용 · 표 줄에서 문단을 끝내도록 넓힘(재조사가 찾은 빈틈). 쉬운 말 절 14곳 대신 prompt-refine 한 곳에 예외를 둠(4조).
- refs: scv/archive/20261101-wookiya1364-instruction-conflicts/PLAN.md
- conversation: scv/conversations/20261101-003000-pure-function-catalog-reuse.md

## [2026-11-02 10:15] wookiya1364 — README 그림을 이미지로 — 취소

- verdict: not-needed
- why: 휴대폰 GitHub 앱이 머메이드를 그리지 않아 그림이 코드로 보이는 것은 그대로 두기로 사용자가 결정(2026-11-02). 이미지 변환 계획 · PR #396 · 래퍼 준비분을 모두 버렸다. README 그림은 머메이드로 유지 — 같은 제안을 다시 하지 않는다.
- discarded alternatives: SVG 이미지 + .mmd 원본(구현 · 회귀 79/79 까지 했으나 사용자가 취소)
- refs: https://github.com/wookiya1364/scv-core/pull/396

## [2026-11-02 10:19] wookiya1364 — 글쓰기 8가지 — 읽는 사람이 덜 헤매게, 선택 창은 그대로

- verdict: adopted
- why: 글쓰기 글 4편에서 추린 8가지(값 있는 통과 기준 · 좁게 묻기 · 3단 요약 · 휴대폰 길이 검사 · 굵게 머리 · 번호와 담당 · 개요 먼저 · 내용 있는 제목)를 규칙 · 검사로. 개요 확인이 다 쓴 뒤 확인을 대신해 선택 창 수 불변.
- discarded alternatives: 8개 중 일부만(①④⑦) — 사용자가 전부 선택; 계획서 고정 제목 바꾸기 — 도구가 읽는 표식이라 제목 옆 한 줄 요지로 대신
- refs: scv/promote/20261102-wookiya1364-writing-guidance/PLAN.md
- conversation: scv/conversations/20261101-003000-pure-function-catalog-reuse.md

## [2026-11-02 11:04] wookiya1364 — 글쓰기 8가지 — 읽는 사람이 덜 헤매게, 선택 창은 그대로 archived

- verdict: archived
- why: 글 규칙은 contracts/writing.md 한 곳, 길이 숫자는 lib/writing.sh 한 곳(영 60 · 600자, 한일 40 · 300자). 통과 기준 값 경고는 막지 않는 경고. promote 개요 확인이 곧 폴더 승인이라 묻는 지점 수 그대로. 네 저장소 README(코어 · 두 래퍼 · 모드)가 새 검사를 통과해야 한다 — 래퍼 README 는 동기화 PR 에 함께 실어야 그 CI 가 통과.
- path delta: '쉬운 말' 절은 지문으로 잠겨 있어 14곳 가리킴을 되돌리고 work Step 8 · report 에서 가리킴; awk 쓰는 판정 3개는 @deterministic; README 손질을 세 저장소 병렬로 맡김; 회귀가 scv-mods README 문단 하나를 잡아 그 저장소도 고침
- refs: scv/archive/20261102-wookiya1364-writing-guidance/PLAN.md
- conversation: scv/conversations/20261101-003000-pure-function-catalog-reuse.md

## [2026-11-02 13:17] wookiya1364 — 단계 보고 — 구현 중 단계가 바뀌면 대시보드에 저절로

- verdict: adopted
- why: 단계 보고 지시가 코어 · 래퍼 어디에도 없어 대시보드가 0/4 로 멈춰 보였다. 언제 알릴지는 코어(work · codegen · 매 턴 한 줄), 어떤 도구로는 래퍼 호스트 설정 SCV_STEP_TOOL.
- discarded alternatives: 코어가 대시보드 도구 이름을 직접 — 호스트 중립 검사 예외가 필요; 대시보드가 알아서 추정 — 지금처럼 틀릴 수 있음
- refs: scv/promote/20261102-wookiya1364-step-report/PLAN.md
- conversation: scv/conversations/20261101-003000-pure-function-catalog-reuse.md

## [2026-11-02 13:49] wookiya1364 — 단계 보고 — 구현 중 단계가 바뀌면 대시보드에 저절로 archived

- verdict: archived
- why: 호스트 설정 SCV_STEP_TOOL 이 있고 promote 에 in_progress · testing 계획이 있을 때만 매 턴 한 줄(275B). 시점 규칙은 work · codegen 'Step progress'. 대시보드 단계 상세(사전 역할 · 새로 만듦/가져다 씀)는 모드가 고치고, 코어는 사전 항목 모양을 시험으로 고정.
- path delta: 모드 세션과 정한 대로 사전 형식 고정 시험 · purity.md 단락을 더함; 구현 중 계획 고르기는 이름순 마지막(비교 연산자 없이 — 순수성 검사)
- refs: scv/archive/20261102-wookiya1364-step-report/PLAN.md
- conversation: scv/conversations/20261101-003000-pure-function-catalog-reuse.md

## [2026-11-02 15:16] wookiya1364 — 폐기 표시를 한 곳으로 — 표시하면 보관 목록도 바로

- verdict: adopted
- why: work 9c 의 대체 선언 폐기 표시는 보관 목록을 안 새로 만들어 회귀가 폐기된 계획을 계속 돌릴 수 있다. 폐기 표시를 순수함수 + 스크립트 하나로 모아 work · regression 이 함께 부른다.
- discarded alternatives: work.md 9c 에 목록 새로 만들기 명령 한 줄만 추가 — 손으로 고치는 세 칸이 두 곳에 남아 다시 어긋날 수 있음
- refs: scv/promote/20261102-wookiya1364-obsolete-refresh-index/PLAN.md
- conversation: scv/conversations/20261101-003000-pure-function-catalog-reuse.md

## [2026-11-02 15:57] wookiya1364 — 폐기 표시를 한 곳으로 — 표시하면 보관 목록도 바로 archived

- verdict: archived
- why: 폐기 표시는 scripts/obsolete-mark.sh 하나 — 앞머리 세 칸만 바꾸고(이미 obsolete 면 그대로) 보관 목록을 바로 새로 만든다. work 9c · regression 이 함께 부른다. 대시보드 단계 보고(0.75.0)를 이 계획 구현으로 실제 확인했고, 대시보드 0.2.18 의 불릿 모양도 사용자가 확인.
- path delta: as planned
- refs: scv/archive/20261102-wookiya1364-obsolete-refresh-index/PLAN.md
- conversation: scv/conversations/20261101-003000-pure-function-catalog-reuse.md

## [2026-11-02 18:30] wookiya1364 — 답 모양 — 굵은 주제 + 두괄식 개조식 불릿, 다시 쓴 요청은 맨 위

- verdict: adopted
- why: 줄글 · 낯선 말 때문에 답을 빨리 이해하지 못함. 굵은 주제 → 첫 불릿 결과 → 개조식 풀이로 바꾸고, 검사가 목록 시작을 위반으로 잡던 것을 뒤집음.
- discarded alternatives: 평서문 '~다' — 개조식보다 길어짐; 존댓말 유지 — 사용자가 문어체 원함; 규칙만 바꾸기 — 긴 세션에서 줄글로 돌아갈 위험
- refs: scv/promote/20261102-wookiya1364-answer-bullets/PLAN.md
- conversation: scv/conversations/20261102-182255-writing-style-bullets.md

## [2026-11-02 19:35] wookiya1364 — 답 모양 — 굵은 주제 + 두괄식 개조식 불릿, 다시 쓴 요청은 맨 위 archived

- verdict: archived
- why: 답은 굵은 주제 → 첫 불릿 결과 → 개조식 풀이, 할 말이 많으면 불릿을 늘림. 다시 쓴 요청 인용 하나가 답 첫 줄이고 '이렇게 이해하고 일함' 줄은 없앰. 검사는 목록 시작을 허용하고 긴 줄글 · 존댓말 불릿 · 맨 위 아닌 인용을 잡음. 앞으로 깨지면 안 되는 것: 한 턴이 여러 메시지여도 마지막 메시지나 첫 메시지 맨 위면 통과.
- path delta: 종료 훅에 마지막 메시지와 턴 전체 사이 구분 줄을 추가 — 계획은 첫 줄만 보려 했으나 메시지 경계가 사라져 여러 메시지 턴이 막혔음. 사용자 보충으로 '불릿 수 상한 없음' 한 줄 추가.
- refs: scv/archive/20261102-wookiya1364-answer-bullets/PLAN.md
- conversation: scv/conversations/20261102-182255-writing-style-bullets.md

## [2026-11-02 22:00] wookiya1364 — 지시 다이어트 — 이력은 결정 기록으로, 충돌 3 정리, 검사 3 추가

- verdict: adopted
- why: 지시가 계속 커짐(도움말 30,775 → 33,022, 규약 238K → 315K). 이력 메모 · 거듭 문장을 걷어 내고 충돌 3 · 검사 3을 한 계획에서. 0.76.0 과 동작 · 뜻은 같게(사용자 조건).
- discarded alternatives: 다이어트 먼저 따로 — 사용자가 한 계획을 고름; 6가지 먼저 — 크기가 더 늘어남
- refs: scv/promote/20261102-wookiya1364-instruction-diet/PLAN.md
- conversation: scv/conversations/20261102-182255-writing-style-bullets.md

## [2026-11-02 23:27] wookiya1364 — 지시 다이어트 — 매 턴 글 14.8KB → 10.1KB archived

- verdict: archived
- why: 매 턴 글을 줄임: 원칙 전문은 세션 첫 등록 · 규약 다시 읽기 때만, 쉬운 말 절은 가리키기, 첫 행동 · 실체 보여 주기 안내와 답 모양 절 압축. 충돌 3 정리, 답 언어 · 코어 여유 검사 추가, 맥 훅 속도 상한만 2.0s. 앞으로 지킬 것: 코어 help 합계는 상한-100B 안쪽.
- path delta: 계획의 '이력 걷어 내기'는 측정해 보니 4.6KB 뿐이라(처음 추정 20KB 는 과대) 매 턴 글 줄이기로 바꿈; 목표 9KB 는 안내를 약하게 해 10.5KB 로 고침(사용자 결정).
- refs: scv/archive/20261102-wookiya1364-instruction-diet/PLAN.md
- conversation: scv/conversations/20261102-182255-writing-style-bullets.md

## [2026-11-03 08:59] wookiya1364 — 지시 충돌 12곳 정리 — 0.77.0 전체 재검사

- verdict: adopted
- why: 0.77.0 전체 재검사로 충돌 12곳 확인(처음 3 + 코어 9) — 기준 문서(writing · choices) 쪽으로 정리, 사용자가 '전부 추천' · '코어 9곳 지금' 선택
- discarded alternatives: [no-plan] 예외로 출처 검사 통과 — 지금까지 릴리스 · 결정 기록에만 쓴 예외라 버림; 비슷한 충돌 15개까지 한 번에 — 변경이 커져 버림
- refs: scv/promote/20261103-wookiya1364-instruction-conflicts-077/PLAN.md
- conversation: scv/conversations/20261102-182255-writing-style-bullets.md

## [2026-11-03 10:09] wookiya1364 — 지시 충돌 12곳 정리 — 0.77.0 전체 재검사 archived

- verdict: archived
- why: 충돌 12곳을 기준 문서(writing · choices) 쪽으로 정리 — '예시 하나' 요구 제거 · 마무리 상자엔 요약만 · 묻지 않아도 되는 다음 단계 2곳. 앞으로 깨지면 안 됨: 매 턴 선택 창 줄 400B 이하와 시험 고정 구절, 코어 시험에 호스트 도구 이름 금지(회귀 1차 34건 실패 원인).
- path delta: 계획보다 구현이 먼저였음(출처 검사 때문에 뒤에 계획을 씀); 회귀에서 옛 계획 1건이 '예시 하나'를 고정해 supersedes 로 대체하고 시험 6개를 T9 로 계승 — 계획에 없던 단계
- refs: scv/archive/20261103-wookiya1364-instruction-conflicts-077/PLAN.md
- conversation: scv/conversations/20261102-182255-writing-style-bullets.md

## [2026-11-03 12:15] wookiya1364 — 남은 문제 6개 정리

- verdict: adopted
- why: 릴리스 전 오늘 찾은 남은 문제를 모두 고친 뒤 한 번에 릴리스(사용자 결정). ① 프로젝트 밖 등록 거절 ② 막은 뒤 고친 부분만 ③ 줄별 언어 검사 ④ 가이드 경로 지금 설치본 ⑤ codex 모델 정책 설정 파일 ⑥ 비슷한 충돌 9곳
- discarded alternatives: 실제로 겪은 5개만 고치고 ⑥은 다음으로 — 사용자가 전부를 고름; ③을 턴 전체 비율로 판정 — 긴 한국어 답 사이 영어 한두 줄이 묻혀 버림
- refs: scv/promote/20261103-wookiya1364-remaining-fixes-078/PLAN.md
- conversation: scv/conversations/20261102-182255-writing-style-bullets.md

## [2026-11-03 12:21] wookiya1364 — 남은 문제 6개 정리 archived

- verdict: archived
- why: ① 등록은 scv/ 없는 곳에서 거절 ② 막을 때 고친 부분만 안내 ③ 언어 검사는 줄마다, 중간 보고 포함 ④ 가이드 경로는 지금 설치본 기준 ⑥ 충돌 9곳 정리(3곳은 충돌 아님 — 회귀 질문 · 팁 안내 · 코드 블록 출력). 깨지면 안 됨: 시험이 쓰는 SCV_JOURNAL_DIR 등록은 그대로.
- path delta: ③ 을 턴 전체 비율로 먼저 만들었다가 긴 한국어 답에 영어 줄이 묻혀 줄별 판정으로 바꿈; ⑥ 은 배경 에이전트가 문서만 고침
- refs: scv/archive/20261103-wookiya1364-remaining-fixes-078/PLAN.md
- conversation: scv/conversations/20261102-182255-writing-style-bullets.md

## [2026-11-03 22:53] wookiya1364 — 설정 언어 강제 — 최종 답 막기 · 턴 중간 교정 · 매 턴 언어 줄

- verdict: adopted
- why: slay 세션이 SCV_LANG=korean 인데 중간 보고를 영어로 씀(영어 최대 35줄). 언어 검사가 다음 턴 경고뿐이라 강제하지 못함 — 사용자가 강제를 결정
- discarded alternatives: 매 턴 줄만 추가: 다음 턴 교정이 약해 남음 / 중간 보고도 막기: 이미 화면에 나간 글은 막을 수 없고 답이 두 번 나감
- refs: scv/promote/20261103-wookiya1364-lang-enforce-079/PLAN.md
- conversation: scv/conversations/20261102-182255-writing-style-bullets.md

## [2026-11-04 07:16] wookiya1364 — 설정 언어 강제 — 최종 답 막기 · 턴 중간 교정 · 매 턴 언어 줄 archived

- verdict: archived
- why: SCV_LANG=korean 이면 매 턴 언어 줄, 도구 뒤 새 글 교정, 최종 답 한 턴 한 번 막기. 검사 기준 15자 · 링크 제외. 사용자가 다른 언어를 요청하면 강제 안 함(7조). T7 장난감 재현: 영어 4→2줄, 최종 답 영어→한국어 — 실사용(slay) 확인은 남음
- path delta: 계획에 없던 두 가지: T7 에서 짧은 영어 줄이 빠져 기준을 40→15자로(사용자 선택), 충돌 점검에서 사용자 언어 요청 예외 추가(7조 충돌)
- refs: scv/archive/20261103-wookiya1364-lang-enforce-079/PLAN.md
- conversation: scv/conversations/20261102-182255-writing-style-bullets.md

## [2026-11-04 10:14] wookiya1364 — 첫 도구를 help 로 고정

- verdict: adopted
- why: slay 세션이 열 턴 넘게 help 를 건너뜀 — 강제되는 등록이 강제되지 않는 help 를 밀어냄. 사용자: 다시 부르게 하지 말고 애초에 못 건너뛰게
- discarded alternatives: help 안에 등록 합치기: 바꿀 곳이 많고 등록만 부르는 길을 모두 막아야 함 / 0.39.0 식 종료 시 되돌림: 답을 통째로 다시 써 비쌈
- refs: scv/promote/20261104-wookiya1364-help-first-gate-080/PLAN.md
- conversation: scv/conversations/20261102-182255-writing-style-bullets.md

## [2026-11-04 12:49] wookiya1364 — 첫 도구를 help 로 고정 archived

- verdict: archived
- why: 가드 gate-any(Rule H): 사람 턴에서 help(또는 SCV 액션) 전 모든 도구 거절, 도구 없는 턴은 종료 훅 한 번, 매 턴 지시 'help → 등록'. 기존 시험 4개의 가짜 턴을 help 부른 턴으로 바꿈. 짧은 장난감 세션은 원래 4/4 help 를 불러 차이 없음 — 건너뜀은 긴 세션에서만, 강제 건너뛰기 지시로 막힘 확인
- path delta: 계획에 없던 것: 다른 세션 메시지 턴은 종료 훅 help 검사 제외, 기존 시험 4개 고침, 래퍼 등록 수 시험 3→4
- refs: scv/archive/20261104-wookiya1364-help-first-gate-080/PLAN.md
- conversation: scv/conversations/20261102-182255-writing-style-bullets.md

## [2026-11-04 12:50] wookiya1364 — 모든 함수에 순수 · 부수효과 선언

- verdict: adopted
- why: slay 에서 내부용 함수 역할 주석이 빠짐 — 목록 검사가 표식 달린 함수만 봐서 못 잡음. 사용자: 절대 있어서는 안 된다
- discarded alternatives: 목록 검사만 강화: 작업을 다 한 뒤에야 걸려 다시 고쳐야 함
- refs: scv/promote/20261104-wookiya1364-pure-declare-081/PLAN.md
- conversation: scv/conversations/20261102-182255-writing-style-bullets.md

## [2026-11-04 14:08] wookiya1364 — 모든 함수에 순수 · 부수효과 선언 archived

- verdict: archived
- why: 모든 이름 있는 함수에 @pure(역할 · 종류 · 예) 또는 @effect(이유) — 가드 Rule D 가 선언 없는 새 함수 쓰기를 거절(하위 에이전트 포함), 목록 검사 기준선(코어 340). slay 실측 90개
- path delta: 계획에 없던 것: 하위 에이전트도 막도록 바꿈('절대'), 선언 없는 이름 고르기는 기존 scv_rc_allowed_out 재사용
- refs: scv/archive/20261104-wookiya1364-pure-declare-081/PLAN.md
- conversation: scv/conversations/20261102-182255-writing-style-bullets.md

## [2026-11-04 16:43] wookiya1364 — 큰 시험 파일 나누기(릴리스 없이)

- verdict: adopted
- why: Linear CI 글 중 우리에게 효과 있는 유일한 항목. 맥 CI 가장 느린 조각 약 300초를 끄는 큰 파일을 나눔 — 원래 이름은 묶음으로 남겨 지난 계획 22개의 명령을 지킴
- discarded alternatives: 모델 프롬프트 시험 나누기: 뒤 조각이 앞 조각 값을 써서 9곳 모두 실패 · 0.81.0 에 포함: 회귀를 다시 돌려 1시간 넘게 늦어짐
- refs: scv/promote/20261104-wookiya1364-split-big-tests/PLAN.md
- conversation: scv/conversations/20261102-182255-writing-style-bullets.md

## [2026-11-04 17:27] wookiya1364 — 큰 시험 파일 나누기 archived

- verdict: archived
- why: 선택지 시험 3조각 · 실체 보여 주기 시험 2조각, 원래 이름은 묶음(# scv-test: aggregate), run-focused · 회귀가 묶음을 건너뜀. 시간 기록표 조각별로
- path delta: 모델 프롬프트 시험은 나눌 수 없어 보류(앞 조각 값 의존)
- refs: scv/archive/20261104-wookiya1364-split-big-tests/PLAN.md
- conversation: scv/conversations/20261102-182255-writing-style-bullets.md

## [2026-11-05 15:47] wookiya1364 — 끝 보고 세 줄 + 근거 목록 — 비판적 사고 첫 판

- verdict: adopted
- why: 에이전트가 끝난 것처럼 포장하는 것을 사람이 알아채게: 도구 쓴 모든 턴의 끝 보고에 확인한 것 · 확인 못 한 것 · 대신 정한 것, 기계가 만든 근거 목록과 대조, 바꾼 시험의 실패 먼저 판정. 실제 기록 시험판에서 실패 못 본 턴 4/9 · 1/2 확인. 실험으로 넣고 성공 · 중단 기준을 미리 정함.
- discarded alternatives: 세 줄만(근거 목록 없이) — 모델이 '확인한 것'을 지어내도 못 거름 / 근거 목록만 먼저 — 대신 정한 것 · 확인 못 한 것이 빠짐 / 안내만(막지 않음) — 이번 세션 언어 안내가 10번 넘게 무시됨 / 일한 턴만 — 사용자가 모든 도구 턴을 고름, 짧은 턴은 한 줄로 절충 / 사람의 예상 한 줄 · 확인 문제 · 반박 검토 — 다음 판
- refs: scv/promote/20261105-wookiya1364-finish-report-evidence/PLAN.md
- conversation: scv/conversations/20261105-145838-critical-thinking-checks.md

## [2026-11-05 16:30] wookiya1364 — 끝 보고 세 줄 + 근거 목록 — 비판적 사고 첫 판 archived

- verdict: archived
- why: 도구를 쓴 턴의 끝 보고에 확인한 것 · 확인 못 한 것 · 대신 정한 것을 싣고, 종료 훅이 도구 기록으로 만든 근거 목록과 대조해 한 턴에 한 번 막음. 바꾼 시험의 실패 먼저는 파일 단위로 판정. 실제 기록에서 이 세션 10턴 중 4턴이 시험 실패를 못 봄. 지킬 것: 다른 검사의 시험은 SCV_FINISH_REPORT=off 로 격리, 매 턴 글 예산(10800B) 안, bash 3.2 에서 괄호 식 [:...] 금지. 실험 판정은 릴리스 뒤 긴 세션 3개.
- path delta: 도구 종류를 호스트 프로필 대신 입력 모양으로 가림(래퍼 바꿈 불필요) · 실패 먼저를 턴 단위가 아닌 파일 단위로(교정 문구가 파일을 짚으므로, slay 턴 5에서 시험판보다 정확) · 묶어 막기 시험은 언어 검사로 · 다른 모양 원본은 조용히 꺼짐 · 병렬 시험이 드러낸 bash 3.2 쌍점 · 매 턴 예산 초과 · 다른 시험 격리를 고침
- refs: scv/archive/20261105-wookiya1364-finish-report-evidence/PLAN.md
- conversation: scv/conversations/20261105-145838-critical-thinking-checks.md

## [2026-11-07 23:27] wookiya1364 — 가이드 발췌본 + 종료 검사 다음 턴 안내

- verdict: adopted
- why: 실제 기록: 가이드 다시 읽기의 70%가 공통 원문, 종료 막힘 186턴 중 78턴이 같은 답 반복을 낳음. 발췌본을 읽게 하고 막는 대신 다음 턴 안내로 넘김.
- discarded alternatives: 오탐만 고치고 턴당 한 번만 막기 — 진짜 어긋남에서는 여전히 한 번 반복이 보여서 버림; Concise 출력 스타일 — 답 길이만 줄고 SCV 형식과 부딪혀 버림
- refs: scv/promote/20261107-wookiya1364-stop-notice-guide-excerpt/PLAN.md
- conversation: scv/conversations/20261107-224242-concise-output-style.md

## [2026-11-07 23:30] wookiya1364 — 보관: 가이드 발췌본 + 종료 검사 다음 턴 안내

- verdict: archived
- why: TESTS 세 시험 통과(test-stop-notice 6 · test-model-prompting 45 · test-finish-report 실패 0), PR #464 에 포함
- path delta: 계획대로 — 구현이 먼저 끝나고 계획을 기록함
- refs: scv/archive/20261107-wookiya1364-stop-notice-guide-excerpt/PLAN.md

## [2026-11-08 10:02] wookiya1364 — 다시 쓴 요청에 한국어판 STE 목록 적용 + 규칙 충돌 문구 2건

- verdict: adopted
- why: 다시 쓰기 규칙에 방향만 있고 목록이 없었음. 목록 3판으로 실제 요청 20개를 가린 채 비교한 결과, 다시 쓴 요청은 15승 3패, 길이는 157자/269자, 그 글을 받은 답은 10승 8패였음. 규칙 점검에서 SCV와 앱 규칙이 부딪힌 2곳의 문구도 실제 동작에 맞춤.
- discarded alternatives: 목록 2판 — 질문이 명령으로 바뀌고 한 가지로 읽힘이 4.10에서 3.75로 떨어져 버림; 영어 STE로 다시 쓰기 — 사용자가 확인하는 글이 영어가 되어 버림; 매 턴 규칙 늘리기 — 짧은 프롬프트 실험에서 규칙을 더해 나아진 근거가 없어 버림(최소 규칙 12승, SCV 규칙 7승)
- refs: scv/archive/20261108-wookiya1364-rewrite-ste-list/PLAN.md
- conversation: scv/conversations/20261108-080440-read-karpathy-subtitle.md

## [2026-11-08 10:02] wookiya1364 — 보관: 다시 쓴 요청에 한국어판 STE 목록 적용 + 규칙 충돌 문구 2건

- verdict: archived
- why: test-rewrite-ste 6/6 통과, 관련 시험 15개 통과(model-prompting · instruction-conflicts · template-digest · help-budget 외)
- path delta: 계획에서 하나 바뀜 — 목록을 등록 출력이 아니라 가이드 안내 끝에 실음. 등록은 다시 쓴 뒤에 돌아서, 그 턴의 첫 다시 쓰기에 목록이 늦게 닿기 때문임
- refs: scv/archive/20261108-wookiya1364-rewrite-ste-list/PLAN.md

## [2026-11-08 13:26] wookiya1364 — 발표 자료 그림 자리 제안 (답 그림 규칙은 버림)

- verdict: adopted
- why: 발표 자료의 "그림이 하나도 없음" 경고는 어디에 그릴지를 짚지 못했음. 단계 3개 이상이거나 문단 화살표 3개 이상인 구역을 최대 3곳 제안하게 함. 사용자가 고른 자리에만, 그 구역 내용만으로 흐름도를 넣음
- discarded alternatives: 답에 그림을 넣는 매 턴 규칙 — 실제 요청 20개를 가린 채 비교했더니 그림이 든 답 7개가 2승 4패 1무였고, 직선 순서를 다시 그린 그림이 "본문 반복"으로 감점돼 버림; 표 · 코드 속 화살표까지 세기 — 이미 정리된 파이프라인 표를 잘못 잡아 버림
- refs: core/tests/test-deck-picture-spots.sh, CHANGELOG 0.85.0
- conversation: scv/conversations/20261108-080440-read-karpathy-subtitle.md

## [2026-11-09 10:54] wookiya1364 — 계획 밖 요구 — 기존 계획에 넣거나, 보류 후 돌아오기

- verdict: adopted
- why: 같은 목표면 기존 계획에 넣고, 다른 목표면 A 보류 → 새 계획 B(return_to) → B 보관 직후 A 복귀. 계획 파일 하나로 멈춤·이유·복귀가 보여 모바일에서도 알 수 있음.
- discarded alternatives: 항상 기존 계획에 넣기 — 다른 목표까지 섞여 계획이 비대해짐; 새 계획만 만들기(연결 없음) — 원래 계획에 멈춘 이유가 남지 않음; 대시보드 표시 제외 — 사용자가 포함을 택함
- refs: scv/promote/20261109-wookiya1364-plan-pause-and-return/PLAN.md
- conversation: scv/conversations/20261109-104617-fold-offplan-into-plan.md

## [2026-11-09 11:28] wookiya1364 — 계획 밖 요구 — 기존 계획에 넣거나, 보류 후 돌아오기 archived

- verdict: archived
- why: plan-link.sh(append · pause · resume · check-before/after)와 상태 값 paused 를 넣었다. 판단은 모델, 기록 · 충돌 대조는 스크립트. 앞뒤 충돌이 있으면 아무것도 바꾸지 않고 종료 코드 3 — 이 '묻기 전엔 안 바꿈'은 앞으로 깨지면 안 된다. 이력은 사용자 요청으로 두괄식 · 개조식 · 사건마다 줄바꿈.
- path delta: 이력 문구를 처음 실행 결과를 본 사용자 요청으로 '날짜 · 종류 · …' 한 줄에서 굵은 머리줄 + 하위 항목으로 바꿈. 패널 문구는 '끝나면 ○○으로 돌아감' 대신 '끝나면 돌아갈 계획: ○○'(받침에 따른 조사 오류 피함). 글쓰기 시험의 work 묻는 지점 기대값 10 → 11(충돌 때만 묻는 지점 추가).
- refs: scv/archive/20261109-wookiya1364-plan-pause-and-return/PLAN.md
- conversation: scv/conversations/20261109-104617-fold-offplan-into-plan.md

## [2026-11-09 14:01] wookiya1364 — 고친 턴은 계획 기록이 있어야 끝남 · 선택 답은 계획에 바로 · 대시보드에 이력

- verdict: adopted
- why: 실측: 파일 목록 검사 4개는 slay 계획 밖 11턴 중 0턴(셸 쓰기 1102 대 도구 102). 턴 끝 사진 차이 + 성공한 plan-link 영수증 + 요청 번호 줄은 slay 11/11 · 강의 41/41 · 공고 6/6, 턴당 0.2초 안쪽. 선택 답 17개 중 즉시 반영 5개 → 훅이 바로 기록.
- discarded alternatives: 파일 목록 4검사(계획 열 때 · 계획 밖 파일 · 고치기 전 실패 · 보관 대조) — slay 0/11; 낱말 겹침으로 엉터리 기록 막기 — 진짜 기록 2/5 잘못 막음; 알리기만 하며 재기 — 사용자가 실측으로 대신 결정
- refs: scv/promote/20261109-wookiya1364-turn-plan-check/PLAN.md
- conversation: scv/conversations/20261109-132446-block-work-without-plan.md

## [2026-11-09 14:55] wookiya1364 — 고친 턴은 계획 기록이 있어야 끝남 · 선택 답은 계획에 바로 · 대시보드에 이력 archived

- verdict: archived
- why: 파일을 바꾼 턴은 성공한 plan-link 기록(요청 번호 · 원문 붙음)이 있어야 끝나고, 대시보드가 켜져 있으면 단계 보고 도구 호출도 있어야 끝난다. append · progress 는 Non-Goals 와 겹치면 멈추고, 보류시킨 계획이 끝났는데 안 돌아오면 막는다. 선택 답은 훅이 변경 이력에 바로 적고, 대시보드는 진행 줄로 단계를 채운다. 실측: slay 11/11 · 강의 41/41 · 공고 6/6, 턴당 0.2초 안쪽. 앞으로 깨지면 안 되는 것: 사용자 원문은 가리개를 거친 뒤에만 저장, 호스트 이름은 core 에 두지 않음(SCV_GUARD_EXEMPT · 호스트 프로필로).
- path delta: 영수증을 도구 뒤가 아니라 도구 앞에서 남김(실패하면 계획 줄이 안 생겨 어차피 막힘 — codex 에 도구 뒤 훅이 없어도 같게, 래퍼 코드 변경 없음). 호스트 설정 폴더 제외는 core 에 이름을 박지 않고 SCV_GUARD_EXEMPT 로. 선택 답 시간 기준 1초→2초(부하 때 1.03초). 사용자 검증 요구로 9~12단계를 plan-link append 로 덧붙임(대시보드 보고 강제 · 진행 줄 상태 · Non-Goals 겹침 · 되돌아오기) — append 동작 보존 조건은 사용자 결정으로 예외. 구현 중 대시보드 보고를 0번 해 1단계에 멈춰 보였던 일이 이 덧붙임의 계기.
- refs: scv/archive/20261109-wookiya1364-turn-plan-check/PLAN.md
- conversation: scv/conversations/20261109-132446-block-work-without-plan.md

## [2026-11-09 21:31] wookiya1364 — 턴 끝 계획 검사는 이 세션이 고친 파일만 셈

- verdict: adopted
- why: 읽기 경로 · 셸 폴더 이동까지 '건드림'으로 쳐서 다른 세션이 같은 폴더에서 고친 파일로 막혔다(slay stage-sim.mts 로 2번, 2026-11-09 실측). 편집 도구는 적힌 파일, 셸은 명령 앞뒤 비교로 이 세션이 쓴 파일만 센다.
- discarded alternatives: 읽기만 빼기 — 한 줄 고친 폴더에서 남의 변경이 여전히 섞임 · 폴더 전체 세기 유지 — 같은 폴더 동시 세션에서 계속 잘못 막힘 · 도구 뒤 훅으로 셸 비교 — 래퍼 변경이 필요하고 codex 에 없음
- refs: scv/promote/20261109-wookiya1364-turn-check-own-files/PLAN.md

## [2026-11-09 21:56] wookiya1364 — 턴 끝 계획 검사는 이 세션이 고친 파일만 셈 archived

- verdict: archived
- why: 턴 끝 검사는 이제 바뀐 파일 중 이 세션이 쓴 파일(쓰기 도구에 적힌 파일 + 셸 명령 앞뒤 차이)만 센다. 읽기 도구는 세지 않는다. 셸 앞 사진에는 이미 찍은 저장소(작업 공간)도 넣어야 경로가 안 보이는 셸 쓰기를 놓치지 않는다는 것을 구현 중 알았다.
- path delta: 셸 앞 사진을 이 프로젝트 · cd 대상만이 아니라 이미 찍은 저장소 전부로 넓힘 — 기존 시험 T9(경로 안 보이는 작업 공간 쓰기)가 그것을 요구함
- refs: scv/archive/20261109-wookiya1364-turn-check-own-files/PLAN.md

## [2026-11-10 01:02] wookiya1364 — 진행 기록이 진행 중 단계를 '끝'으로 남기지 않게

- verdict: adopted
- why: slay 8단계가 측정 시작인데 완료로 보임 — 기본 상태 · 안내문이 늘 끝, 단계 끼우기 뒤 진행 줄 번호 안 밀림. 기본 doing + 번호 밀기로 core 안에서 끝냄
- discarded alternatives: 기본값만 고치기 — 번호 밀림이 다시 생김; --state 필수 — 옛 호출이 깨짐; 패널이 단계 글로 맞추기 — 패널 릴리스까지 커짐
- refs: scv/promote/20261110-wookiya1364-progress-state-renumber/PLAN.md

## [2026-11-10 01:14] wookiya1364 — 진행 기록이 진행 중 단계를 '끝'으로 남기지 않게 archived

- verdict: archived
- why: progress 기본 상태를 doing 으로, 막힘 안내문은 끝났을 때만 --state done, append 로 단계를 끼우면 변경 이력 진행 줄 번호도 민다(scv_plan_shift_progress). 앞으로 깨지면 안 될 것: --state done 은 그대로 '끝', 진행 줄이 아닌 이력 줄은 번호를 바꾸지 않음
- path delta: 계획대로. 덧붙임: work 규약의 progress 안내 한 줄도 같은 뜻으로 고침
- refs: scv/archive/20261110-wookiya1364-progress-state-renumber/PLAN.md

## [2026-11-10 21:56] wookiya1364 — 다시 쓰기는 가이드만 — 항목 표 · 낱말 규칙을 없애고 가이드 셋을 넣는다

- verdict: adopted
- why: 실제 요청 60개로 잰 결과 항목 표가 있든 없든 계획이 사용자 뜻과 맞는 정도가 같았음(0.79 대 0.79 · 0.85 대 0.83 · 0.86 대 0.86). 결과가 같으므로 'input 에는 가이드만, SCV 는 output 만 강제' 원칙과 매 턴의 수고로 골랐음.
- discarded alternatives: 항목 표 유지(결과가 같은데 SCV 가 고른 표에 기댐) · 공통 항목 8개만 남김(리눅스 세션의 결정 — 표 전체를 없애는 쪽으로 바꿈) · 시작 전 확인 절차로 옮기기(측정에서 필요했던 질문을 더 못 올림) · 공통 가이드 전문 읽히기(발췌보다 나은 점 없음) · 원문 그대로 + 앞 대화 사실(2차에서 따로 재지 않음) · 다시 쓰기 없애기(측정으로 가릴 수 없음) · 새 방법 5~9(방법 1 · 2 를 넘지 못함)
- refs: scv/promote/20261110-wookiya1364-rewrite-by-guide-only/PLAN.md

## [2026-11-10 23:35] wookiya1364 — 다시 쓰기는 가이드만 — 항목 표 · 낱말 규칙을 없애고 가이드 셋을 넣는다 archived

- verdict: archived
- why: 요청 다시 쓰기에서 요구 항목 표와의 1:1 비교 · 낱말 규칙 · 원칙 표식을 뺐다. 등록은 scope 와 rewrite 두 줄, 원칙은 매 턴 훅이 싣는다. 앞으로 깨지면 안 되는 것: 장치는 가이드 색인만으로 켜진다(표 파일이 아니다) · 옛 모양 제출도 받는다 · 행이 없는 모델은 공통 가이드만 읽는다.
- path delta: 계획에 없던 것 하나: 등록 장치 전체가 요구 항목 표 파일의 존재로 켜지고 있어, 켜는 근거를 가이드 색인으로 바꿨다. 순서 하나: PR 의 보관 검사 때문에 래퍼 준비(9 · 10단계)를 코어 릴리스(8단계)보다 먼저 했다. 시험 T16 은 새 사본 셋만 보도록 좁혔다(기존 사본 7개는 원본이 그 뒤 바뀌었다).
- refs: scv/archive/20261110-wookiya1364-rewrite-by-guide-only/PLAN.md

## [2026-11-11 00:04] wookiya1364 — 잘못된 거절 셋 고치기 — 기록 폴더가 연결돼 있을 때와 낱말 하나 겹침

- verdict: adopted
- why: 2026-11-10 세션에서 실제로 겪은 잘못된 거절 셋(기록 파일만 바꾼 턴이 막힘 · 진행 메모가 낱말 하나 겹쳐 거절됨 · 연결된 원자료 폴더 옮기기 거절)을 한 계획에서 고침. 낱말 기준은 사용자가 '절반 이상 겹칠 때만'을 고름.
- discarded alternatives: 고침 셋을 계획 셋으로 나누기 — 릴리스가 늘어남 / 진행 메모는 검사 안 함 — 계획 밖 일을 메모로 적는 길이 열림 / 지금 그대로 — 거절이 5건 중 5건 틀렸음
- refs: scv/promote/20261111-wookiya1364-false-rejects-three/PLAN.md

## [2026-11-11 00:04] wookiya1364 — bash 3.2 에서 실패하는 시험 셋 고치기

- verdict: adopted
- why: 맥 기본 bash 에서 시험 셋이 develop 에서도 실패함. 맥 · 리눅스 둘 다에서 돌아야 한다는 규칙에 맞춤. 기대값은 건드리지 않고 문법만 고침.
- discarded alternatives: bash 버전이 낮으면 시험을 건너뛰기 — 맥에서 그 시험이 보는 것이 사라짐
- refs: scv/promote/20261111-wookiya1364-bash32-tests-three/PLAN.md

## [2026-11-11 00:04] wookiya1364 — 권장 effort 요청 — 모델의 권장 값과 다르면 한 번 묻는다

- verdict: adopted
- why: 모델마다 공식 문서가 권하는 effort 가 있고, 사용자는 input 쪽 기준을 공식 문서 하나로 두기로 함. 다르면 선택 창으로 한 번 묻고 바꾸는 것은 사용자. 지금 값을 모르면 묻지 않음.
- discarded alternatives: SCV 가 effort 를 직접 바꾸기 — 사용자의 설정임 / 매 턴 묻기 — 같은 조건에서 반복은 소음 / 코덱스 동시 적용 — 클로드 코드 먼저
- refs: scv/promote/20261111-wookiya1364-recommended-effort-ask/PLAN.md

## [2026-11-11 00:32] wookiya1364 — 잘못된 거절 셋 고치기 — 기록 폴더가 연결돼 있을 때와 낱말 하나 겹침

- verdict: archived
- why: 시험 통과로 보관. 연결된 기록 폴더 안 파일은 '일'로 세지 않고, 진행 메모는 '하지 않음' 항목 낱말의 절반 이상이 들어 있을 때만 거절되며, 원자료 폴더 뿌리의 연결은 따라간다. 고치기 전 코드에서 재현(턴 끝 검사가 '파일 2개'로 막음)을 확인한 뒤 고쳤다.
- path delta: 계획대로 + 둘 더함: 낱말을 글자로 나누려고 plan-link 가 UTF-8 지역 설정을 고름(빈 지역 설정에서 조사 떼기가 바이트를 잘라 결과가 흔들렸음) · 쓰지 않은 원자료 목록이 연결된 뿌리를 읽게 find -H. 시험 문구의 '거절 5건'은 세션 기록에서 확인되는 4건으로 고침.
- refs: scv/archive/20261111-wookiya1364-false-rejects-three/PLAN.md

## [2026-11-11 01:19] wookiya1364 — bash 3.2 에서 실패하는 시험 셋 고치기

- verdict: archived
- why: 시험 통과로 보관. 원인 셋: 그래프 스크립트가 빈 배열을 펼치다 죽음(스크립트 버그) · 시험의 mapfile(bash 4 전용) · 명령 치환 안에 적은 JSON 이 bash 3.2 에서 중괄호 펼치기로 깨짐. 기대값은 바꾸지 않았다.
- path delta: 계획대로. 원인 하나가 시험이 아니라 스크립트여서 그 스크립트를 고치고 버전 0.88.3 과 변경 기록을 더함.
- refs: scv/archive/20261111-wookiya1364-bash32-tests-three/PLAN.md

## [2026-11-11 01:59] wookiya1364 — 권장 effort 요청 — 모델의 권장 값과 다르면 한 번 묻는다

- verdict: archived
- why: 시험과 실제 세션 확인으로 보관. 세션의 effort 가 그 모델의 공식 가이드 권장 값과 다르면 매 턴 훅이 한 번 물으라는 줄을 싣고, 바꾸는 것은 사용자다. 지금 값은 세션 기록에서 읽는다.
- path delta: 셋이 달라짐: 지금 값을 환경 변수가 아니라 세션 기록에서 읽음(훅 환경에는 값이 없고 물려받은 값은 실제와 달랐음 — 그래서 세션 첫 턴에는 묻지 않음) · 물은 조건을 세션이 아니라 프로젝트에 기억함(새 세션마다 다시 묻지 않게) · 사람이 없는 실행에서는 묻지 않음. 한계: 낮은 effort 의 작은 모델은 줄이 실려도 안 물을 수 있음.
- refs: scv/archive/20261111-wookiya1364-recommended-effort-ask/PLAN.md

## [2026-11-11 03:28] wookiya1364 — 새 호스트 프로필 키는 읽는 쪽과 두 도구(검사 · 만들기)에 함께 넣는다

- verdict: lesson
- why: 0.89.0 에서 새 키를 읽는 쪽에만 넣어 래퍼 릴리스가 프로필 검사에서 막혔다. 0.87.0 에서도 같은 일이 있었다. 읽는 쪽이 아는 키를 두 도구도 아는지 보는 시험(test-effort-ask T17b)을 더해 다음에는 코어 PR 에서 잡힌다.
- refs: scv/archive/20261111-wookiya1364-recommended-effort-ask/PLAN.md

## [2026-11-11 07:55] wookiya1364 — 남은 일 다섯 마무리 — 저널 거절 · 안 물은 턴 · 맥 속도 시험 · 코덱스 확인과 권장 표

- verdict: adopted
- why: 0.89.1 릴리스 뒤 남은 다섯을 계획 하나로 순서대로 끝낸다. 기록 폴더를 연결한 날부터 2주째 저널이 안 쌓인 것이 확인돼 저널부터 고친다. 단계마다 커밋하고 PR · 릴리스는 하지 않는다.
- discarded alternatives: 안 물은 턴을 턴 끝에서 막기 — 막힘이 하나 늘고 턴이 한 번 더 돎 / 속도 시험 한도 늘리기 · 세 번 재기 — 진짜 느려짐을 놓치거나 다시 흔들림 / 코덱스 설치본을 두고 확인 — 실제 세션의 훅 동작을 못 봄 / 코어 셋과 코덱스 둘로 계획 나누기
- refs: scv/promote/20261111-wookiya1364-followups-five/PLAN.md
## [2026-11-11 09:50] wookiya1364 — 합성 설계 원칙을 SCV 계약에 넣기 — 원칙 · 언어별 표 · 체크리스트

- verdict: adopted
- why: SCV 는 순수함수와 파이프라인을 요구하지만 '어떻게 묶어야 빠르고 메모리를 덜 쓰는가'가 계약에 없었다(가이드의 핵심 낱말이 계약 문서에 0번). 사용자가 준 합성 설계 가이드의 원칙 · 언어별 표 · 체크리스트를 계약과 계획 절차에 넣는다. 단위 함수뿐 아니라 합성 함수도 대상. 재는 명령보다 먼저 한다 — 재는 기준이 이 문서에 기대기 때문.
- discarded alternatives: 재는 명령과 한 계획에 — 계획이 커지고 문서가 뒤로 밀림 / 재는 명령 뒤에 — 원칙이 늦게 들어감 / 체크리스트로 막기 — 답은 모델이 쓰므로 막을 근거가 약함, 경고까지만
- refs: scv/promote/20261111-wookiya1364-composition-principles/PLAN.md

## [2026-11-11 10:56] wookiya1364 — 재는 명령과 느려지면 막기 — 순수함수가 기본, 그다음 합성 함수

- verdict: adopted
- why: 성능 · 메모리를 재거나 막는 도구가 없었다. 명령 하나의 벽시계 · CPU · 메모리 · GPU · 외부 명령 수 · 입력 4배 배수를 재고, 판정 잣대는 언어가 아니라 실제로 쓴 것으로 고른다(실측: GPU 일이 10배 커져도 CPU 시간은 0.75 → 0.77초). 순수함수 하나하나가 기본이고 합성 함수는 그다음. 한도를 넘으면 실패, 맞는 변경은 선택 창에서 사용자가 정한다.
- discarded alternatives: 셸은 CPU 시간으로 판정 — GPU 일을 못 봄(사용자 지적, 실측으로 확인) / 합성 함수 중심 — 순수함수가 기본이라는 사용자 정정 / 엮는 방법을 전부 돌려 찾기 — 6단계 720번, 다음 계획에서 이론(규칙 변환 · 비율 규칙)으로 / 어제의 두 열쇠 승인 절차 — 선택 창 답 하나로 / CI 에서 재기
- refs: scv/promote/20261111-wookiya1364-pure-bench-and-gate/PLAN.md

## [2026-11-11 13:37] wookiya1364 — 합성 설계 원칙을 SCV 계약에 넣기 — 원칙 · 언어별 표 · 체크리스트 archived

- verdict: archived
- why: 순수함수를 엮는 법이 계약(composition.md)이 됐다: 원칙 열 개 · 언어별 수단 표 · 체크리스트 열 개. 모든 계획이 체크리스트에 근거를 붙여 답하고 보관 전에 쓴 코드로 다시 답한다. 기획서 검사가 표 없음 · 답 없음 · 근거 없음을 경고한다(막지 않음). 지켜야 할 것: '최대 성능을 보장한다'고 쓰지 않는다 · 체크리스트 표를 단계 표로 읽지 않는다 · 재는 수단은 아직 없다고 적는다. 배운 것: 체크리스트 표를 템플릿의 파이프라인 절 아래에 넣자 변경 지도가 그 표를 단계로 읽었다 — 기존 시험 하나가 잡았고, 독립 검증이 표 순서가 바뀌면 다시 깨지는 것을 찾았다.
- path delta: 3단계에서 '보관 전 단계'를 따로 만들었다가 검증 뒤 보관 단계의 첫 일로 옮김(다른 길들이 건너뛰어서). 4단계에 계획에 없던 고침 하나(변경 지도의 단계 표 읽기). 6단계 뒤에 독립 반박 검증 한 번과 그 고침 커밋이 더해짐
- refs: scv/archive/20261111-wookiya1364-composition-principles/PLAN.md

## [2026-11-11 18:50] wookiya1364 — 재는 명령과 느려지면 막기 — 순수함수가 기본, 그다음 합성 함수 archived

- verdict: archived
- why: 순수함수의 시간 · 메모리 · GPU · 다른 프로그램을 부른 횟수와 입력 4배 배수를 재는 명령이 생겼고, 고친 함수가 일을 시작하기 전의 코드보다 한도(시간 1.2배 · 부른 횟수 1번 · 메모리 1.2배와 1MB · 배수 8배)를 넘으면 턴 끝과 계획 끝에서 멈추고 실제 값으로 묻는다. 지켜야 할 것: GPU 를 쓴 명령을 CPU 시간으로 판정하지 않는다 · 잴 수 없으면 숫자 대신 '재지 못함' · 사전 함수를 고치지 않은 턴은 재는 명령을 띄우지 않는다 · 물음은 낱말이 아니라 실제 앞뒤 값으로. 배운 것: 같은 함수가 bash 3.2 와 5 에서 열 배 넘게 다르다, 한 번 잰 값은 붐비면 2배까지 는다, 한 함수가 전체 재기를 붙잡을 수 있다(60초에서 끊음), 내 변경 자체가 느려짐을 만들었고 기존 시험이 잡았다(선택 답 17개 2.7초).
- path delta: 5 · 6단계를 한 커밋으로 묶음. 계획에 없던 것: 하는 일 칸(사용자가 첫 표를 보고 정함), 한 번 재는 한도 60초, 받아들인 값과 견줄 때의 여유, 잰 명령의 종료 코드, 잰 셸을 결과에 적기. 기준 목록은 앞뒤 견주기에는 쓰지 않고 전체 재기에만 씀(앞 코드가 있으면 목록이 필요 없어서)
- refs: scv/archive/20261111-wookiya1364-pure-bench-and-gate/PLAN.md

## [2026-11-11 22:22] wookiya1364 — 느린 순수함수 고치기 — 입력이 커지면 크게 느려지는 17개

- verdict: adopted
- why: 재는 명령으로 363개를 재니 4배 입력에 8배 넘게 느려지는 함수가 16개였다(뒤쪽 충돌 검사는 23초, 앞쪽은 60초 넘김). 시험으로 하나를 고치니 23초가 0.13초가 됐고 답은 같았다. 사용자가 '16개 모두'를 골랐다.
- discarded alternatives: 충돌 검사 둘만 고치기 — 나머지 14개가 목록에 남는다. 그림 문서 만들기 — 새 부품이 없어 표로 충분하다. 한도를 올려 통과시키기 — 느린 것을 숨긴다.
- refs: scv/promote/20261111-wookiya1364-slow-pure-functions/PLAN.md

## [2026-11-12 00:16] wookiya1364 — 느린 순수함수 고치기 — 입력이 커지면 크게 느려지는 17개 archived

- verdict: archived
- why: 17개를 고쳤고 답은 옛 본문과 같다(견줄 판과 맞대는 시험). 입력 4배에 8배를 넘는 함수가 옛 셸 15 → 4개, 새 셸 11 → 4개. 옛 셸은 긴 글에서 무늬에 맞는 글자를 모두 지우는 일이 제곱보다 느리다 — 토막으로 자르거나 머리만 본다. 옛 셸은 함수 안의 값 채운 배열이 부를 때마다 메모리를 흘린다 — 계획 끝 검사가 잡았다. 뒤쪽 충돌 검사의 11.5배는 사용자가 받아들였다.
- path delta: 계획에 없던 재는 명령 시험 하나를 고쳤다(본보기 함수가 빨라져서). 기계 글 빼기는 옛 셸에서 그대로라 한 줄만 남겼다. 토막 크기를 셸 큰 버전에 따라 달리했다. 옛 셸 쪽 계획 끝 검사는 20분을 넘겨 멈추고 함수별 다시 재기로 대신했다.
- refs: scv/archive/20261111-wookiya1364-slow-pure-functions/PLAN.md

## [2026-11-12 00:35] wookiya1364 — 검사의 빈틈 셋 고치기 — 보관한 턴 · 끊긴 값 · 긴 마지막 확인

- verdict: adopted
- why: 느린 함수 고치기에서 본 것: 보관한 턴이 두 번 막힘, 빨라진 함수가 '새로 한도를 넘음'으로 멈춤(고치기 전 값이 60초에 끊김), 마지막 확인이 새 셸 488초 · 옛 셸 20분 넘김. 계획 다도 같은 검사를 다시 겪으므로 먼저 고친다. 사용자가 '빈틈 먼저' · '통과로 봄' · '뚜렷하면 일찍 멈춤'을 골랐다.
- discarded alternatives: 계획 다 먼저 — 같은 긴 확인을 또 겪는다. 끊긴 값에서 지금처럼 멈추고 묻기 — 빨라진 함수마다 묻게 된다. 항상 여섯 번 재고 전체 시간 한도만 두기 — 못 재는 함수가 생긴다.
- refs: scv/promote/20261112-wookiya1364-bench-gate-gaps/PLAN.md

## [2026-11-12 01:34] wookiya1364 — 검사의 빈틈 셋 고치기 — 보관한 턴 · 끊긴 값 · 긴 마지막 확인 archived

- verdict: archived
- why: 턴 끝 검사가 이번 턴에 보관한 계획의 기록도 읽는다. 재는 검사는 한도 시간에 끊긴 값을 too-slow 로 남겨 앞만 끊기면 통과, 뒤만 끊기면 한도 넘음으로 가리고 표에는 끊김이라고 적는다. 꼼꼼한 검사는 두 쌍 연속으로 2배 넘게 빠르면 멈추고 4배는 뒤를 먼저 잰다. 같은 마지막 확인이 새 셸 488 → 259초, 옛 셸 20분 넘김 → 360초가 됐다. 한도 숫자는 그대로다.
- path delta: 2 · 3단계를 한 커밋으로 묶었다(같은 함수를 고친다). 증거를 남기는 시험 실행기는 따로 돌리지 않았다 — 같은 시험을 두 셸에서 직접 돌렸고 전체 시험에도 들어 있다.
- refs: scv/archive/20261112-wookiya1364-bench-gate-gaps/PLAN.md

## [2026-11-12 06:50] wookiya1364 — 엮음 고르기 명령 — 단계마다 한 번만 재서 더 빠른 순서를 계산한다

- verdict: adopted
- why: 엮는 순서와 방식만으로 0.96초가 0.016초가 됐다(2026-11-11). 전부 돌려 보면 단계 6개에 720번이라, 단계마다 한 번만 재서 비율 규칙으로 순서를 계산하고 고른 것 하나만 확인한다. 2026-11-12 에 다시 돌려 0.27 → 0.06초, 답 같음, 실행 5번. 사용자가 '명령만 먼저'를 골랐다.
- discarded alternatives: 전부 돌려 보기 — 단계 수에 따라 급히 는다. 명령을 계획 · 작업 규약에 잇기 — 범위가 두 배, 명령이 쓸 만한지 본 뒤에. SCV 자신의 코드에 적용 — 엮은 함수 30개가 줄을 흘려보내는 단계 목록 모양이 아니다.
- refs: scv/promote/20261112-wookiya1364-pipe-arrange/PLAN.md

## [2026-11-12 07:53] wookiya1364 — 엮음 고르기 명령 — 단계마다 한 번만 재서 더 빠른 순서를 계산한다 archived

- verdict: archived
- why: pipe-arrange.sh 가 단계 목록과 예시 입력을 받아, 단계마다 한 번만 재고 비율 규칙으로 순서를 계산해 처음 짜임과 고른 짜임을 표로 낸다. 고른 순서는 실제로 돌려 답이 같을 때만 내놓는다. 40만 줄 · 단계 셋에서 실행 5번, 잰 시간 0.25 → 0.12초, 답 같음 — 12가지를 전부 돌려 얻은 순서와 같았다. 명령은 표만 내고 코드를 바꾸지 않는다. SCV 의 계획 · 마무리 단계와는 아직 잇지 않았다.
- path delta: 표에 기다린 시간 칸을 더했다(사용자가 첫 결과를 보고 고름). 새 함수 넷을 재는 명령이 잡아 한 번 더 고쳤다(단계가 많을 때 14 ~ 63배 → 3.9 ~ 7.2배). 계약 글 시험 하나를 바뀐 사실에 맞췄다. 사용자가 앞으로는 관련 시험만 돌리고 전체 시험은 올리기 전에 한 번 돌리기로 정했다.
- refs: scv/archive/20261112-wookiya1364-pipe-arrange/PLAN.md

## [2026-11-12 08:38] wookiya1364 — 남은 일 다섯 마무리 — 저널 거절 · 안 물은 턴 · 맥 속도 시험 · 코덱스 확인과 권장 표 archived

- verdict: archived
- why: 저널 폴더가 연결이어도 저널이 쌓이게 고쳤고, 권장 effort 요청은 모델이 실제로 물은 턴만 물었다고 적으며, 속도 시험 둘은 벽시계 대신 CPU 시간으로 잰다. 코덱스가 필요한 단계 둘은 하지 않았다 — 계정이 없어 코덱스에서 세션을 돌릴 수 없다. 코덱스에서의 실제 동작(안내가 실리는지 · effort 를 읽을 수 있는지)은 확인되지 않은 채로 남는다.
- path delta: 4 · 5단계(코덱스 실제 세션 · 코덱스 권장 표)를 뺐다 — 사용자가 2026-11-12 선택 창에서 정함. 6단계의 전체 시험은 이 가지만으로 돌리지 않고 가지 여섯을 합친 뒤 한 번 돌렸다.
- refs: scv/archive/20261111-wookiya1364-followups-five/PLAN.md

## [2026-11-12 10:47] wookiya1364 — 릴리스 검증 나눠 돌리기

- verdict: adopted
- why: 릴리스 검증이 시험을 하나씩 돌려 32분 33초 걸린다. PR 검사와 같은 실행기로 여섯 조각에 나누고(시험 합 1,269초 ÷ 6 = 212초), 재는 시험에 혼자 돈다 표시를 붙이고, 시간표에 빠진 시험 13개를 넣는다. 끝나면 릴리스와 래퍼 둘까지 잇는다(사용자 선택).
- discarded alternatives: 여덟 조각 + 가장 긴 시험 쪼개기 — 약 50초 더 줄지만 지난번 큰 시험 쪼개기는 효과가 없었다(맥 345 → 355초). 한 러너 안에서 겹쳐 돌리기 — 시간 재는 시험이 흔들린다(코덱스 로봇에서 두 번 실패). 표시만 담은 0.92.1 을 먼저 내기 — 릴리스 한 바퀴가 더 든다.
- refs: scv/promote/20261112-wookiya1364-release-verify-shards/PLAN.md

## [2026-11-12 11:23] wookiya1364 — 릴리스 검증 나눠 돌리기 archived

- verdict: archived
- why: 릴리스 검증을 여섯 조각으로 나누고 릴리스가 조각을 기다리게 했다. 재는 시험 셋에 혼자 돈다 표시, 조각 시간표에 빠진 시험 13개를 채웠다. 구현하며 알게 된 것: 기획서 시험은 PR 조각에서는 도구가 없어 건너뛰고 릴리스 검증에서만 돈다 — 릴리스 조각에 같은 도구를 둬야 도는 시험이 줄지 않는다. 앞으로 시간을 재는 새 시험은 표시가 있어야 한다(시험이 잡는다).
- path delta: 계획에 없던 둘을 더했다: 조각마다 기획서 도구(pnpm · node 26), 그리고 이 설정을 고치는 PR 에서 조각만 미리 돌려 보는 길. 5단계는 '전체 시험'으로 줄이고 PR · 릴리스 · 래퍼는 보관 뒤 일로 옮겼다 — PR 검사가 보관된 계획을 요구한다.
- refs: scv/archive/20261112-wookiya1364-release-verify-shards/PLAN.md

## [2026-11-12 13:43] wookiya1364 — 작은 고침 묶음 — 가장 긴 시험 나누기 · 보관한 턴 · 첨부 경로 · 흔들리는 시험

- verdict: adopted
- why: 0.92.1 의 가장 긴 조각이 252초로 목표 4분을 넘겼다. 가장 긴 시험(203 ~ 256초)을 네 파일로 나누고 시간표를 실제 릴리스의 시간으로 다시 적는다 — 조각 합 1,284초 ÷ 6 = 214초라 여섯으로도 4분 안에 든다. 같은 날 실제로 걸린 셋도 함께 고친다(사용자 선택).
- discarded alternatives: 릴리스 조각을 여덟으로 — 사용자가 여섯 그대로를 골랐다(큰 것을 나누는 게 이득). 다른 긴 시험도 나누기 — 100초 안팎이라 여섯 조각에서는 줄지 않는다. 경계 함수 하나 — 사용자가 고르지 않았다.
- refs: scv/promote/20261112-wookiya1364-small-fixes-bundle/PLAN.md

## [2026-11-12 14:54] wookiya1364 — 작은 고침 묶음 archived

- verdict: archived
- why: 가장 긴 시험을 네 파일로 나누고 시간표를 실제 릴리스의 시간으로 다시 적었다. 기록했는데도 막히던 턴의 까닭은 '보관한 계획을 못 읽음'이 아니라 '영수증이 안 남음'이었다 — 도구 앞 훅이 명령 글의 첫 줄 꼴만 알아봐서다. 기록 명령이 스스로 영수증을 더하게 했다. 첨부 경로는 요청 글을 저장하기 전에 지운다. 앞으로: 벽시계 한도를 보는 시험과 재는 시험은 혼자 돈다 표시, 새 시험은 시간표 둘에 줄이 있어야 한다(시험이 잡는다).
- path delta: 3단계의 고친 곳이 계획과 다르다 — 계획은 보관한 계획을 읽는 쪽(plan_texts)을 볼 생각이었으나 재현해 보니 영수증이 까닭이라 기록 명령(plan-link.sh)을 고쳤다. 4단계의 새 함수는 처음 짠 것이 재는 검사의 한도를 넘어(입력 4배에 10.4배) 한 번 나눠 보는 방식으로 다시 짰다. 5단계에서 턴 끝 검사 시험에 혼자 돈다 표시를 더했다(계획은 까닭 확인까지만).
- refs: scv/archive/20261112-wookiya1364-small-fixes-bundle/PLAN.md

## [2026-11-12 16:03] wookiya1364 — 릴리스 검증 조각 수 6 → 8

- verdict: adopted
- why: 여섯 조각으로 네 번 재니 가장 긴 조각이 252 · 281 · 276 · 262초로 네 번 모두 4분을 넘었다. 시간표는 맞았고(조각마다 210 ~ 211초) 러너 속도가 −27% ~ +24% 흔들렸다. 평균이 약 227초라 여유가 없다. 여덟이면 평균 약 174초다. 사용자가 선택 창에서 여덟을 골랐다.
- discarded alternatives: 여섯 그대로 두고 4분 목표를 접기 — 사용자가 고르지 않았다. PR 검사의 조각 수도 늘리기 — PR 쪽은 맥 조각(동시에 5개까지)이 더 길어 효과가 없다.
- refs: scv/archive/20261112-wookiya1364-small-fixes-bundle/PLAN.md

## [2026-11-12 17:04] wookiya1364 — 코덱스 쪽에서만 걸리는 선택 답 속도 한도 고치기

- verdict: adopted
- why: 코덱스 검사에서만 T12 가 2초 한도에 걸쳐 코덱스 릴리스가 멈췄다. 먼저 그 환경에서 재서 환경이 느린지 이 명령만 느린지 가른 뒤, 환경이 느린 것이면 '같은 실행 기준의 배수' 조건을 더한다(2초 한도는 남김). 릴리스는 네 계획 뒤 한 번.
- discarded alternatives: 재지 않고 2초 한도만 늘리기 — 진짜 느려짐을 놓친다 / 계획마다 릴리스 — 래퍼 맞추기를 세 번 하게 된다 / 그림 문서 붙이기 — 사용자가 넷 다 없이를 골랐다
- refs: scv/promote/20261112-wookiya1364-codex-choice-speed-limit/PLAN.md
- conversation: scv/conversations/20261112-165612-next-four-plans-after-0922.md

## [2026-11-12 18:08] wookiya1364 — 코덱스 쪽에서만 걸리는 선택 답 속도 한도 고치기 archived

- verdict: archived
- why: 코덱스 검사에서만 T12 가 2초에 걸친 원인은 한도가 아니라 시험이 남긴 배경 프로그램(프롬프트 훅이 띄우는 dreams.sh --auto)이었다. 러너 한 대에서 모든 시험을 돌리면 그것이 뒤 시험과 CPU 를 나눠 써 2배 넘게 느려졌다(0.8초 → 2.1초). 실행기가 시험을 제 프로세스 묶음으로 띄우고 끝나면 남은 것을 끝낸다 — 검사 환경에서 묶음 안 T12 986ms, 100개 통과. 앞으로 깨면 안 되는 것: 실행기가 돌려주는 시험의 종료 코드 · 결과 줄은 뒷정리와 무관하게 그대로.
- path delta: 계획은 '환경이 느리면 배수 조건을 더한다'였으나, 재 보니 느린 까닭이 고칠 수 있는 한 가지(남은 배경 프로그램)여서 한도는 그대로 두고 실행기에 뒷정리를 넣었다. 배수 조건은 원인을 가리기만 한다고 보고 사용자가 선택 창에서 뒷정리를 골랐다.
- refs: scv/archive/20261112-wookiya1364-codex-choice-speed-limit/PLAN.md
- conversation: scv/conversations/20261112-165612-next-four-plans-after-0922.md

## [2026-11-12 18:13] wookiya1364 — 대시보드에 "사용자 차례" 상태와 색

- verdict: adopted
- why: 턴이 끝나 사용자의 말을 기다릴 때도 단계가 노랑 '진행 중'으로 남아 일하는 중인지 알 수 없었다. 대시보드가 이미 턴의 시작 · 끝과 도는 보조 작업을 알므로 대시보드만 고친다: 턴 끝 + 하는 중 단계 + 빨강 멈춤 없음 + 배경 작업 없음이면 새 상태 · 새 색. 색은 실제 화면을 보인 뒤 확정.
- discarded alternatives: 코어 훅이 '턴 끝' 표시를 남기게 하기 — 대시보드가 이미 받고 있어 필요 없다 / 배경 작업을 기다리는 턴도 사용자 차례로 보이기 — 일하는 중인데 사용자를 부르게 된다 / 코어 릴리스와 함께 내기 — 사용자가 바로 내기를 골랐다
- refs: scv/promote/20261112-wookiya1364-dashboard-your-turn/PLAN.md
- conversation: scv/conversations/20261112-165612-next-four-plans-after-0922.md

## [2026-11-12 18:24] wookiya1364 — 대시보드에 "사용자 차례" 상태와 색 archived

- verdict: archived
- why: 대시보드 0.2.24: 이 세션의 턴이 끝났고 빨강 멈춤이 없고 남아 도는 일이 없으면 하는 중인 단계를 보라(#a371f7) '사용자 차례'로 보인다. 배경 명령 · 보조 작업 · 스스로 맞춘 깨우기가 있으면 노랑을 유지하고 글만 바꾼다. 새 상태는 화면에서만 생기고 계획 글 · 단계 신호에는 실리지 않는다 — 앞으로도 저장하지 않는다. 색은 사용자가 그림을 보고 골랐다(파랑은 '일하는 중' 글과 겹침).
- path delta: 막 연 세션도 사용자 차례로 보이려던 것을 뺐다 — 그 세션은 턴의 끝을 본 적이 없어 다른 세션이 일하는 계획과 가릴 수 없고, 기존 시험 118개의 모습도 그대로 남는다. 거울 세션은 따로 고치려 했으나 이미 보내던 live 값에 표시 둘을 실어 고칠 곳이 없었다.
- refs: scv/archive/20261112-wookiya1364-dashboard-your-turn/PLAN.md
- conversation: scv/conversations/20261112-165612-next-four-plans-after-0922.md

## [2026-11-12 18:29] wookiya1364 — 턴 도중에 온 말은 같은 턴으로 이어 가기

- verdict: adopted
- why: 턴 끝 검사가 사람의 말마다 턴 상태를 새로 시작해, 일하는 도중에 온 말 뒤에는 앞의 기록이 세어지지 않고 보관한 계획도 읽히지 않았다. 턴 끝이 통과를 낼 때와 세션을 새로 열거나 다시 열 때 '끝' 표시를 남기고, 끝나지 않은 턴에 온 말은 번호 · 영수증 · 사진 · 기준선을 그대로 두고 이어 간다. 사용자가 멈춘 턴 뒤의 말도 이어 간다(사용자 선택).
- discarded alternatives: 멈춘 턴 뒤의 말을 새 턴으로 보기 — 멈추기 전에 고친 파일이 기록 없이 넘어간다 / 도구를 쓸 때마다 끝 표시를 지우기 — 자동 알림 턴의 도구 사용이 끝난 턴을 되살려 지난 기록이 다음 턴에 세어진다 / 시간으로 가르기(몇 시간 지나면 새 턴) — 어림값이 필요하다
- refs: scv/promote/20261112-wookiya1364-turn-continues-mid-message/PLAN.md
- conversation: scv/conversations/20261112-165612-next-four-plans-after-0922.md

## [2026-11-12 18:54] wookiya1364 — 턴 도중에 온 말은 같은 턴으로 이어 가기 archived

- verdict: archived
- why: 턴 끝 검사에 '턴이 끝났다' 표시가 생겼다: 턴 끝이 통과를 낼 때와 세션을 새로 열거나 다시 열 때. 표시가 없는데 사람의 말이 오면 그 턴을 이어 간다(번호 · 영수증 · 사진 · 기준선 · 막힌 횟수 그대로). 도중에 온 말 뒤의 기록 재요구와 보관 뒤의 릴리스 예외가 없어진다. 앞으로 깨면 안 되는 것: 끝난 턴의 기록은 다음 턴 것으로 세지 않는다(T38), 압축은 턴을 끝내지 않는다(T41).
- path delta: as planned — 다만 세션 시작 훅은 끝내는 종류(새로 열기 · 다시 열기)일 때만 프로그램을 띄우도록 값싼 앞 검사를 뒀다(훅 속도).
- refs: scv/archive/20261112-wookiya1364-turn-continues-mid-message/PLAN.md
- conversation: scv/conversations/20261112-165612-next-four-plans-after-0922.md

## [2026-11-12 18:56] wookiya1364 — 맥 검사의 시간 한도 둘

- verdict: adopted
- why: 코어 PR 검사의 맥 조각은 가장 긴 것이 455~577초(한도 600초), 클로드 래퍼의 맥 검사는 380초로 한 번 끊겼다(한도 360초). 코어는 맥 조각 5 → 7 과 한도 10 → 15분(사용자 선택: 둘 다), 래퍼는 맥 갈래 한도 6 → 10분(사용자 선택). 합치는 데 필요한 검사 이름은 조각을 모으는 검사라 그대로다.
- discarded alternatives: 코어: 조각만 늘리기(추천했던 것) — 사용자가 한도도 함께 올리기를 골랐다 / 래퍼: 시험을 실행기로 돌려 빠르게 — 재 봐야 알고 코어 릴리스 뒤에야 가능해 사용자가 한도만 골랐다
- refs: scv/promote/20261112-wookiya1364-mac-ci-time-limits/PLAN.md
- conversation: scv/conversations/20261112-165612-next-four-plans-after-0922.md

## [2026-11-12 19:15] wookiya1364 — 맥 검사의 시간 한도 둘 archived

- verdict: archived
- why: 코어 PR 검사의 맥 조각을 7개 · 한도 15분으로, 클로드 쪽 저장소의 맥 갈래 한도를 10분으로(리눅스 6분 그대로) 바꿨다. 조각 수는 이름 · 목록 · 명령 세 곳에 적히므로 어긋나면 잡는 확인을 뒀고, 맥 시간표의 균형은 설정에서 읽은 조각 수로 본다. 합치는 데 필요한 검사 이름은 그대로다.
- path delta: as planned — 코어 PR 의 맥 조각 시간은 보관 뒤에 읽어 적는다(보관해야 PR 이 계획 근거를 갖는다).
- refs: scv/archive/20261112-wookiya1364-mac-ci-time-limits/PLAN.md
- conversation: scv/conversations/20261112-165612-next-four-plans-after-0922.md

## [2026-11-12 22:02] wookiya1364 — 재지 못한 함수만 다시 재기

- verdict: adopted
- why: 재는 명령 시험 S13 의 '재지 못함'은 맥 러너가 잠깐 바쁠 때 프로그램을 띄우는 함수의 벽시계가 CPU 의 1.5배를 넘어서 났다(시험 뒤의 러너 3대에서 48줄 가운데 0 · 2 · 11줄, 갓 띄운 러너 0줄). 그 순간은 짧으므로 재지 못한 함수만 최대 두 번 더 잰다. 규칙과 한도는 그대로.
- discarded alternatives: 시험에서만 다시 재기 — 사용자 컴퓨터에서 같은 일이 남는다 / 붐빔 재기에 프로그램 띄우기를 포함하기 — 다른 함수의 판정이 달라질 수 있어 따로 재 봐야 한다 / 고치지 않고 실패하면 다시 돌리기 — PR 이 그때마다 멈춘다
- refs: scv/promote/20261112-wookiya1364-pure-bench-remeasure/PLAN.md
- conversation: scv/conversations/20261112-214709-pure-bench-s13-flake.md

## [2026-11-12 22:44] wookiya1364 — 재지 못한 함수만 다시 재기 archived

- verdict: archived
- why: 재는 명령이 '재지 못함'이 나온 함수만 같은 되풀이 수로 두 번까지 다시 잰다. 원인은 값으로 갈랐다: 맥 러너가 잠깐 바쁠 때 프로그램을 띄우는 함수의 벽시계가 CPU 의 1.5배를 넘는다(고치기 전 세 대 144줄 가운데 13줄). 고친 뒤 아홉 대 432줄에서 처음에 못 잰 3번이 모두 한 번 다시 재서 값이 나왔다. 앞으로 깨면 안 되는 것: 규칙(0.5초 · 1.5배)은 그대로이고 계속 못 재면 '재지 못함'으로 남는다, 잰 줄은 열한 칸 그대로다.
- path delta: as planned — 시험의 '처음에 잰 함수는 더 재지 않는다' 장면만 진짜 시간 도구 대신 가짜 도구의 좋은 값으로 바꿨다(진짜 도구는 붐비는 컴퓨터에서 결과가 달라진다).
- refs: scv/archive/20261112-wookiya1364-pure-bench-remeasure/PLAN.md
- conversation: scv/conversations/20261112-214709-pure-bench-s13-flake.md

## [2026-11-13 00:12] wookiya1364 — 마무리 보고 — 계획마다 문제에서 배운 것까지 남기고, 계획 없는 변경은 없앤다

- verdict: adopted
- why: 계획 폴더에 마무리 보고 파일(일곱 묶음 14칸)을 두고, 계획 때 앞 칸 · 끝난 뒤 나머지를 채우며, 빈 칸이면 보관을 막고 끝 답에서 한 번 보여 준다. 함께 계획 없이 가는 빠른 길을 없앤다 — 문서는 허용하고 턴 끝 검사는 막아 둘이 어긋나 있었다. 사용자 선택 2026-11-13.
- discarded alternatives: 주신 25칸 그대로(겹치는 칸 넷을 합친 14칸을 고름) · 계획 문서 끝의 한 절(따로 파일을 고름) · 모든 계획이 모든 칸(새 기능 계획은 가운데 넷을 건너뜀) · 고치는 계획에만 보고 · 계획 둘로 나누기(한 계획에 함께를 고름) · 릴리스와 동기화 예외도 없애기(둘만 예외로 둠)
- refs: scv/promote/20261113-wookiya1364-wrapup-report-plan-required/PLAN.md
- conversation: scv/conversations/20261112-235826-plan-wrapup-report.md

## [2026-11-13 00:49] wookiya1364 — 마무리 보고 — 계획마다 문제에서 배운 것까지 남기고, 계획 없는 변경은 없앤다 archived

- verdict: archived
- why: 계획 폴더에 마무리 보고 파일(일곱 묶음 16칸)이 생겼다. 명령이 틀을 쓰고, 보관 명령이 옮기기 전에 빈 칸 · 모자란 칸 · 이유 없는 건너뜀을 막으며, 보관 뒤 보고를 한 번 낸다. 계획 없이 가는 빠른 길은 문서 · 설정 · 훅 문구에서 지웠고 선언 명령은 없어졌다고만 말한다. 지켜야 할 것: 보고 파일이 없는 옛 계획은 막지 않는다 · 예외는 릴리스와 동기화뿐 · 검사는 칸 이름의 말이 아니라 묶음 번호와 줄 모양을 본다. 배운 것: 틀을 명령 한 곳에 두고 문서의 예와 시험으로 견주니, 칸 수를 14로 잘못 센 것을 시험이 잡았다(실제 16).
- path delta: 함수 다섯 → 아홉: 가리킴 판정을 효과층에 두지 않으려고 하나, 틀을 문서 두 곳에 베끼지 않고 명령이 쓰게 하려고 셋을 더했다. 틀 버전 숫자는 추출 뒤로 올린 적이 없어 요약값만 갱신했고, 변경 기록은 지금까지처럼 릴리스 때 적는다. 선언 명령 이름은 틀 문서에서도 뺐다(시험 T14 그대로).
- refs: scv/archive/20261113-wookiya1364-wrapup-report-plan-required/PLAN.md
- conversation: scv/conversations/20261112-235826-plan-wrapup-report.md

## [2026-11-13 08:41] wookiya1364 — 마무리 보고 뒷정리 셋 — 넘겨받은 계획 · 검색 · 조사 떼기 글자 깨짐

- verdict: adopted
- why: 0.93.0 뒤 남은 셋을 계획 하나로 묶어 0.93.1 로 릴리스한다. 조사 떼기는 다시 재 보니 셸이 아니라 언어 설정 문제였다(C 설정에서 bash 3.2 · 5.3 둘 다 깨짐).
- discarded alternatives: 계획 셋으로 따로 — 마무리 보고 · 병합 · 시험 대기를 세 번 한다 / 덱에도 마무리 보고 붙이기 — 덱은 계획 세울 때 만드는 문서라 때가 다르고 일이 2배쯤 커진다 / 그림 문서 만들기 — 스크립트 한두 곳의 작은 고침이라 단계 표로 충분하다
- refs: scv/promote/20261113-wookiya1364-wrapup-followups-three/PLAN.md
- conversation: scv/conversations/20261113-083227-remaining-work-list.md

## [2026-11-13 09:36] wookiya1364 — 마무리 보고 뒷정리 셋 — 넘겨받은 계획 · 검색 · 조사 떼기 글자 깨짐 archived

- verdict: archived
- why: 넘겨받은 계획도 마무리 보고를 채워야 보관된다. 검색은 마무리 보고의 값만 훑는다 — 틀을 아는 곳은 마무리 보고의 함수 하나로 둔다. 조사 떼기는 지역 설정을 타지 않는다: 함수 안에서만 UTF-8 설정을 고르고 조사 글자를 그대로 뗀다. 고장은 셸이 아니라 지역 설정이었고, 부르는 명령이 이미 설정을 고르고 있어 실제 영향은 처음 말한 것보다 작았다.
- path delta: 검색은 '걸린 줄에서 틀 줄 빼기' 대신 '값만 꺼내 훑기'로 갔다 — 안내 글의 이어지는 줄은 줄 하나만 보고는 값의 이어지는 줄과 가릴 수 없었다. 겹침 검사 시험의 예는 '환불 버튼'에서 '결제 버튼 ↔ 버튼을 고친다'로 바꿨다 — 앞의 예는 고치기 전에도 절반이 겹쳐 실패하지 않았다. 보관 전 전체 회귀는 돌리지 않고 전체 시험 한 번으로 갈음했다(사용자가 2026-11-12 에 정한 방식).
- refs: scv/archive/20261113-wookiya1364-wrapup-followups-three/PLAN.md
- conversation: scv/conversations/20261113-083227-remaining-work-list.md

## [2026-11-13 11:26] wookiya1364 — 단계 보고가 턴 끝 검사에 안 잡히던 것 · 재는 검사가 옆 파일에 기대는 함수를 빼던 것

- verdict: adopted
- why: 단계 보고는 도구 앞 훅의 표시 대신 대화 기록에 적힌 이번 턴의 도구 호출로도 인정한다 — 대시보드의 도구에는 훅이 닿지 않는 것을 실제 세션에서 확인했다. 재는 검사는 앞 코드를 잴 파일이 있는 폴더째 꺼낸다. 0.93.2 로 릴리스한다.
- discarded alternatives: 대시보드가 보고받을 때 표시를 남기기 — 다른 저장소도 릴리스해야 하고 대시보드가 코어의 파일 자리를 알아야 한다 / 막지 않고 안내만 — 지키게 하는 힘이 사라진다 / 코어 전체를 꺼내기 — 0.22초 · 12MB, 사용자 프로젝트에서는 저장소 전체가 될 수 있다(폴더째는 0.08초)
- refs: scv/promote/20261113-wookiya1364-step-report-and-bench-before/PLAN.md
- conversation: scv/conversations/20261113-112445-step-report-bench-before.md

## [2026-11-13 12:15] wookiya1364 — 단계 보고가 턴 끝 검사에 안 잡히던 것 · 재는 검사가 옆 파일에 기대는 함수를 빼던 것 archived

- verdict: archived
- why: 단계 보고는 도구 앞 훅의 표시가 없어도 대화 기록에 적힌 이번 턴의 호출로 인정한다 — 호스트가 직접 처리하는 도구에는 훅이 닿지 않는다. 대화 기록은 막을 참일 때만, 끝 8 ~ 9MB 만 읽는다. 재는 검사는 고치기 전 코드를 잴 파일이 있는 폴더의 파일들과 함께 꺼낸다. 호스트가 해 주는 일에만 기대는 검사에는 호스트와 무관한 둘째 근거를 둔다.
- path delta: 앞 코드를 꺼내는 두 곳 가운데 견주는 곳 하나만 고쳤다 — 달라진 함수를 고르는 곳은 본문 글만 견줘서 옆 파일이 필요 없었다. 대화 기록은 통째로가 아니라 끝만 읽는다 — 맥에서 30MB 를 통째로 훑으면 0.35초가 들었다. 폴더는 하위 폴더 없이 그 폴더의 파일만 꺼낸다. 보관 전 전체 회귀는 전체 시험 한 번으로 갈음했다.
- refs: scv/archive/20261113-wookiya1364-step-report-and-bench-before/PLAN.md
- conversation: scv/conversations/20261113-112445-step-report-bench-before.md

## [2026-11-13 16:03] wookiya1364 — 코덱스 래퍼의 CI 시간 줄이기 — 시험을 여러 러너에 나눠 함께 돌린다

- verdict: adopted
- why: 코덱스 PR 검사의 코어 시험 전부를 여덟 조각으로, 원자성 시험을 세 부분으로 나눠 함께 돌리고, 동기화 봇은 가벼운 검증만 한다. 목표: PR 검사 5분 안 · 릴리스 흐름 12분 안 · 코어 → 코덱스 30분 안(사용자 승인).
- discarded alternatives: 봇의 시험 전부를 조각으로 남기기 — 같은 시험을 두 번 돌고 봇 설정이 복잡해진다(사용자 선택: 가벼운 검증만) / 원자성 시험을 맥에서 빼기 — 맥에서만 나는 고장을 놓친다 / 작은 고침 둘을 먼저 하기 — 그 릴리스가 긴 CI 를 한 번 더 거친다(사용자 선택: CI 먼저)
- refs: scv/promote/20261113-wookiya1364-codex-ci-parallel/PLAN.md
- conversation: scv/conversations/20261113-154850-whats-left-how-scv-works.md

## [2026-11-13 16:47] wookiya1364 — 코덱스 래퍼의 CI 시간 줄이기 — 시험을 여러 러너에 나눠 함께 돌린다 archived

- verdict: archived
- why: 코덱스 PR 검사는 코어 시험 여덟 조각 · 원자성 시험 세 부분(운영체제마다)으로 함께 돈다 — 741 ~ 923초 → 227초, 릴리스 흐름 1,541 ~ 1,593초 → 673초. 동기화 봇은 파일 검증만 한다. 조각 수와 부분 구성은 코덱스의 test-ci-shards.sh 가 지킨다 — 한 곳만 바꾸면 실패한다.
- path delta: as planned — 조각 수는 처음 잡은 여덟 그대로였고(가장 긴 조각 205초), 원자성 시험은 다섯 묶음을 76 · 119 · 104초의 세 부분으로 묶었다. 코어 → 코덱스 전체 시간(목표 30분)은 이번에 잴 수 없어 다음 코어 릴리스로 넘겼다.
- refs: scv/archive/20261113-wookiya1364-codex-ci-parallel/PLAN.md
- conversation: scv/conversations/20261113-154850-whats-left-how-scv-works.md

## [2026-11-13 17:03] wookiya1364 — 복원 요약이 끝난 대화를 싣던 것 · PR 도구가 묶음 계획 가지를 늘 main 에서 만들던 것

- verdict: adopted
- why: 복원 요약은 구현 중인 계획에 이어진 대화를 먼저 싣고, 없으면 3일 안에 손댄 진행 중 대화를 싣는다. 3일 넘게 손대지 않은 대화는 경로만 알린다. PR 도구는 묶음 계획 가지의 출발점을 PR 대상과 같은 순서로 정하고, 없으면 커밋 앞에서 멈춘다. 0.93.3 으로 릴리스한다.
- discarded alternatives: 기준을 7일로 — 지금의 5일 전 대화가 계속 전문으로 실린다 / 날짜를 보지 않기 — 계획이 없을 때 옛 대화가 계속 실린다 / 끝난 대화의 표시를 스스로 바꾸기 — 대화 파일은 건드리지 않기로 했다
- refs: scv/promote/20261113-wookiya1364-resume-pick-and-epic-base/PLAN.md
- conversation: scv/conversations/20261113-154850-whats-left-how-scv-works.md

## [2026-11-13 17:38] wookiya1364 — 복원 요약이 끝난 대화를 싣던 것 · PR 도구가 묶음 계획 가지를 늘 main 에서 만들던 것 archived

- verdict: archived
- why: 복원 요약은 구현 중인 계획에 이어진 대화를 먼저 싣고, 없으면 3일 안에 손댄 active 를 싣는다. 3일 넘은 active 는 경로만 알린다 — 표시 하나가 아니라 '지금 쓰이고 있다'는 근거로 고른다. PR 도구는 묶음 계획 가지의 출발점을 대상 가지와 같은 함수로 정하고, 가지와 출발점이 둘 다 없으면 커밋 앞에서 멈춘다.
- path delta: 기존 시험 자료 다섯 곳의 2020 ~ 2022년 날짜를 지금 기준으로 바꿨다 — 새 규칙에서 '오래된 대화'가 되어 시험이 깨졌고, 검사하는 내용은 그대로 두었다. 재는 검사가 나머지 대화 고르기의 1.22배를 잡아 줄마다 하던 숫자 확인을 정규식에서 무늬로 바꿨다. 보관 전 전체 회귀는 전체 시험 한 번으로 갈음했다.
- refs: scv/archive/20261113-wookiya1364-resume-pick-and-epic-base/PLAN.md
- conversation: scv/conversations/20261113-154850-whats-left-how-scv-works.md

## [2026-11-15 20:36] wookiya1364 — 답 모양 바꾸기 — 결론은 불릿 없는 한두 문장, 이어지는 생각은 문단 불릿

- verdict: adopted
- why: 불릿마다 한 가지씩만 쓰는 지금 모양은 이어진 이유의 이음말을 뺀다. 이 모델의 공식 가이드도 이어지는 생각은 문단으로 쓰라고 한다. 결론은 불릿 없는 한두 문장(개조식), 이어지는 생각은 문단 불릿('~함'), 길이는 숫자 대신 이유로 적고 6문장 넘는 불릿만 경고.
- discarded alternatives: 결론을 첫 불릿에 두기(잠긴 절을 안 건드림 — 결론과 풀이가 구분되지 않아 버림) · 문단 불릿 끝말 '~다' 와 '~습니다'(사용자가 '~함'을 고름) · 모든 불릿을 문단으로(따로인 항목까지 늘어남) · 숫자 상한을 문구에(글이 끊김) · 검사 없이 이유만(긴 문단을 잡을 장치가 없음) · 계획서와 PR 본문까지 적용(계획이 커짐) · 옛 모양으로 되돌리는 설정(규칙과 검사가 두 모양을 알아야 함) · 그림 문서
- refs: scv/promote/20261115-wookiya1364-answer-lead-paragraph-bullets/PLAN.md
- conversation: scv/conversations/20261114-232014-output-rules-limit-check.md

## [2026-11-15 21:17] wookiya1364 — 답 모양 바꾸기 — 결론은 불릿 없는 한두 문장, 이어지는 생각은 문단 불릿 archived

- verdict: archived
- why: 답 모양 규칙을 바꿨다: 굵은 주제 → 불릿 없는 결론 한두 문장 → 이어지는 생각은 문단 불릿, 따로인 항목은 짧은 불릿. 같은 말을 싣는 열 곳을 함께 고치고 옛 문구 0곳을 보는 문구 검사로 묶었다. 배운 것: 매 턴 글 한도가 코덱스 사본 기준 22바이트만 남았다 — 다음에 매 턴 글을 늘리는 변경은 한도를 넘는다. 이제 깨면 안 되는 것: 불릿 문장 기준 숫자는 함수 한 곳에만, 14개 규약의 글 모양 절은 같은 글자.
- path delta: 이어 쓴 줄을 붙이는 함수를 따로 두지 않고 검사 함수의 한 번짜리 고리 안에 넣었다(따로 훑으면 줄마다 두 번 읽는다). 안내 문구는 처음 쓴 것(1,050바이트)이 코덱스 사본의 매 턴 한도를 넘어 뜻을 두고 981바이트로 줄였다. 14개 규약의 문구는 '1–2 lines'로 썼다가 기존 문구 검사에 맞춰 '1–2 sentences'로 고쳤다.
- refs: scv/archive/20261115-wookiya1364-answer-lead-paragraph-bullets/PLAN.md
- conversation: scv/conversations/20261114-232014-output-rules-limit-check.md

## [2026-11-16 10:11] wookiya1364 — /scv:update — gh 없이 최신 버전 확인, 앱 · 터미널 어디서든 직접 올리기

- verdict: adopted
- why: 최신 버전은 git 으로 읽고(필수 도구라 새로 깔 것이 없고 gh 와 같은 값을 1초에 읽음), 올리기는 claude plugin 명령줄로 직접 한다 — 슬래시 명령 안내는 클로드 앱에서 듣지 않고, /scv:mods 가 이미 같은 방식이라 틀과 시험을 그대로 쓴다. 새 버전이 있으면 묻지 않고 올린다(사용자 선택).
- discarded alternatives: gh 가 없을 때만 git 으로 읽기(길이 둘이라 컴퓨터마다 결과가 갈릴 수 있음) · 올리기 전에 한 번 묻기(사용자가 '바로 올림'을 고름) · 설정 폴더를 옮긴 뒤의 마켓 경로 문제를 찾아 알리기(사용자가 고르지 않음, 사례 한 건) · 그림 문서 만들기(작은 변경이라 사용자가 고르지 않음)
- refs: scv/promote/20261116-wookiya1364-update-without-gh-and-in-app/PLAN.md
- conversation: scv/conversations/20261116-100157-update-without-gh-and-in-app.md

## [2026-11-16 10:20] wookiya1364 — /scv:update 가 모드까지 함께 올림 · 모드도 깔린 범위마다

- verdict: adopted
- why: 업데이트를 두 번 하는 번거로움을 없앤다(사용자 요청). 모드 엔진이 이미 명령줄 방식이라 본체 뒤에 이어 부르기만 하면 앱 · 터미널 둘 다에서 된다. 같은 모드가 두 범위에 깔리면 한쪽만 오르는 틈(엔진이 범위를 넘기지 않음)도 같이 고쳐야 '한 번에 다 올라간다'가 참이 된다.
- discarded alternatives: 모드 엔진은 그대로 두고 이어 부르기만 하기(두 범위에 깐 사람은 한쪽이 옛 버전으로 남음 — 사용자가 고르지 않음) · 모드 올리기를 범위 밖으로 두기(같은 날 처음 세운 안 — 사용자 요청으로 뒤집음)
- refs: scv/promote/20261116-wookiya1364-update-without-gh-and-in-app/PLAN.md
- conversation: scv/conversations/20261116-100157-update-without-gh-and-in-app.md

## [2026-11-16 11:05] wookiya1364 — /scv:update — gh 없이 최신 버전 확인, 앱 · 터미널 어디서든 직접 올리기 archived

- verdict: archived
- why: /scv:update 가 최신 버전을 git 태그로 읽고(gh 불필요), claude plugin 명령줄로 본체를 범위마다 직접 올린 뒤 모드까지 이어서 올린다. 모드 엔진은 두 범위 이상에 깔린 모드를 범위마다 올린다. 설치 목록 읽기(plugin_lines)는 두 엔진이 함께 쓰고, 다른 프로젝트의 project 범위 설치본은 뺀다 — 실제 목록에 남의 프로젝트 것도 나오는 것을 확인했기 때문에 이 거르기를 지우면 안 된다. 진단 다섯 줄의 이름과 순서는 그대로다. 릴리스 · 커밋 · PR 은 하지 않았다(사용자 선택: 보관만).
- path delta: README 에서 슬래시 명령 두 줄을 완전히 지우지 못하고 터미널용 참고 한 줄로 남겼다 — 코어의 README 검사가 그 두 문구를 요구해서(사용자 결정). 버전 고르기는 awk 의 숫자 견주기 대신 sed · sort · tail 로 했다 — 순수성 검사가 꺾쇠 글자를 막고, 더 단순하다. 기존 검사 두 줄(모드 시험 · 코어 계약 시험)을 새 동작에 맞게 바꿨고, 새 시험 파일을 등록하는 목록 두 곳(project-core.sh · CI 설정)이 범위 밖에서 함께 바뀌었다. 전체 시험은 래퍼 CI 가 돌리는 검사 묶음으로 대신했다 — tests 폴더 전체를 그 자리에서 돌리는 것은 맞지 않는 방법이었다. 독립 검토는 사용자의 중단으로 취소되어 받지 못했다.
- refs: scv/archive/20261116-wookiya1364-update-without-gh-and-in-app/PLAN.md
- conversation: scv/conversations/20261116-100157-update-without-gh-and-in-app.md

## [2026-11-16 11:13] wookiya1364 — 대시보드 — 지금 하는 일이 늘 보이게 (지금 하는 일 · 뒤에서 도는 일 · 최근 끝난 일)

- verdict: adopted
- why: 뒤의 일이 도는 중에 대시보드가 '사용자 차례'라고 표시해 사용자가 거듭 물어야 했다(두 세션, 2026-11-16). 원인은 턴 시작이 '뒤의 일 있음' 표시를 지우는 것. 뒤의 일을 일마다 목록으로 기억하고 출력의 마지막 줄을 읽어, 대시보드에 지금 하는 일 · 뒤에서 도는 일 · 최근 끝난 일이 늘 보이게 한다. 앱의 할 일 목록 도구도 읽는다.
- discarded alternatives: 오래 걸리는 일을 터미널 탭에 띄우는 규칙만 두기(휴대폰에서는 안 보이고 규칙을 잊으면 다시 안 보임 — 사용자가 바란 것은 대시보드) · '사용자 차례' 오류만 먼저 고치기(무엇이 얼마나 됐는지는 여전히 안 보임) · 터미널 탭을 자동으로 띄우기(사용자가 그 뜻이 아니라고 함) · 명령 출력 전체 보이기(마지막 진행 줄 하나로 충분하고 비밀 값이 섞일 위험이 큼)
- refs: scv/promote/20261116-wookiya1364-dashboard-now-view/PLAN.md
- conversation: scv/conversations/20261116-110951-dashboard-now-view.md

## [2026-11-16 12:37] wookiya1364 — 대시보드 거울 — 보는 쪽이 스스로 다시 묻지 않게

- verdict: adopted
- why: 작업 세션의 대화에 쌓이는 '메시지 받음' 줄은 앱이 그려서 숨길 수 없고, 보는 세션이 10분마다 다시 묻는 글이 그 줄을 만든다. 스스로 다시 묻기를 없애고 사람이 누르는 '다시 요청' 버튼으로 바꾸면 줄은 거울을 켤 때의 한 번으로 준다.
- discarded alternatives: 거울 끄기(줄은 0 이지만 다른 기기에서 칸을 못 봄) · 간격만 1시간으로 늘리기(줄이 계속 남음) · 앱의 줄 숨기기(대시보드가 할 수 없음)
- refs: scv/promote/20261116-wookiya1364-mirror-no-reask/PLAN.md
- conversation: scv/conversations/20261116-123500-mirror-no-reask.md

## [2026-11-16 13:03] wookiya1364 — 대시보드 거울 — 보는 쪽이 스스로 다시 묻지 않게 archived

- verdict: archived
- why: 보는 세션은 이제 스스로 다시 묻지 않는다 — 남은 자동 묻기는 상태를 못 받은 동안 주소가 달라졌을 때의 한 번뿐이고, 그 밖에는 사람이 거울 줄의 '다시 요청' 버튼을 누른다. 다른 세션으로 가는 글은 가로채도 받는 쪽 대화에 줄이 생기므로, 앞으로도 세션 사이 글은 '보낸 횟수 = 사용자가 보는 줄 수'로 세어야 한다. scv-dashboard 0.2.27 로 릴리스.
- path delta: as planned — 계획에 없던 것은 릴리스까지 한 것(사용자가 고른 보기에 들어 있었음)
- refs: scv/archive/20261116-wookiya1364-mirror-no-reask/PLAN.md
- conversation: scv/conversations/20261116-123500-mirror-no-reask.md

## [2026-11-16 15:23] wookiya1364 — 대시보드 — 지금 하는 일이 늘 보이게 archived

- verdict: archived
- why: 뒤의 일을 일의 목록으로 기억해, 뒤의 일이 도는 중에 사용자가 말을 걸어도 '사용자 차례'로 바뀌지 않고, 지금 하는 일 · 뒤에서 도는 일 · 최근 끝난 일이 계획이 있든 없든 보인다. 실제 화면은 사용자가 직접 보고 '보이긴 해 — 이대로 가 보자'고 답해 보관했다.
- path delta: 계획과 다른 점 — 실제 화면 확인을 정해 둔 순서(30초 세기 명령 · 화면 두 장)로 하지 못했다(구현한 세션이 옛 대시보드로 돌아서). 프로젝트 밖 파일 읽기 · 끝 알림이 닿는 길은 실제 앱이 아니라 설명서로만 확인했다. 계획에 없던 것은 배포까지 한 것(사용자가 고름).
- refs: scv/archive/20261116-wookiya1364-dashboard-now-view/PLAN.md
- conversation: scv/conversations/20261116-110951-dashboard-now-view.md

## [2026-11-16 19:22] wookiya1364 — 대시보드 — 함께 하는 단계는 모두 진행 중으로 (여러 단계 동시 진행 표시)

- verdict: adopted
- why: 한 세션이 여러 단계를 동시에 하며 둘째 단계의 시작을 알리자 대시보드가 '지금 단계에만'이라며 거절했다. 알린 단계는 어느 자리든, 몇 개든 진행 중으로 받고 그린다. 알린 진행이 있는 동안에는 '끝나지 않은 첫 단계는 진행 중'이라는 짐작을 하지 않는다.
- discarded alternatives: 계획 문서의 parallel_groups 에 적힌 단계만 함께 받기 — 계획에 미리 적지 않은 병렬(일하다 나눈 것)을 또 막게 됨. 자리 검사를 없애고 손으로 남은 표시까지 모두 열기 — 뒤 단계에 남은 옛 표시가 진행 중으로 보이게 됨. SCV 코어 규약 글 고치기 — 세션은 스스로 여러 단계를 알리려 했고 막은 것은 대시보드였음.
- refs: scv/promote/20261116-wookiya1364-dashboard-parallel-steps/PLAN.md
- conversation: scv/conversations/20261116-185311-dashboard-parallel-steps.md

## [2026-11-16 19:37] wookiya1364 — 대시보드 — 함께 하는 단계는 모두 진행 중으로 archived

- verdict: archived
- why: 단계 알림의 시작 · 막힘을 끝나지 않은 단계면 어디든 받고, 알린 단계를 모두 진행 중으로 그린다(scv-dashboard 0.2.28). 알린 진행이 있는 동안에는 표시 없는 첫 단계를 진행 중으로 짐작하지 않는다. 지킬 것: 차례로 하는 계획의 화면은 그대로, 손으로 남은 표시는 뒤 단계를 열지 않는다, 이미 끝난 단계에는 시작 · 막힘을 받지 않는다. 실제 앱 화면은 보지 못했다 — 보인 것은 시험 도구가 그린 화면 글.
- path delta: 계획에 없던 규칙 하나를 더함 — 알린 진행이 있으면 첫 단계 짐작을 끔(한 단계가 끝난 뒤 아무도 시작하지 않은 단계가 진행 중으로 보이는 것을 막으려고, 시험을 쓰다 정함). 릴리스는 계획 밖이었고 사용자가 화면 결과를 본 뒤 선택 창에서 고름.
- refs: scv/archive/20261116-wookiya1364-dashboard-parallel-steps/PLAN.md
- conversation: scv/conversations/archive/20261116-185311-dashboard-parallel-steps.md

## [2026-11-17 19:08] wookiya1364 — 글 대신 검사 — 매 턴 글 덜기 · 정정을 검사로 제안 · 임시방편 주석 알림 · 대시보드 검증 결과물

- verdict: adopted
- why: Lauren Tan 발표의 요지(고칠 일은 글 대신 검사로, 주석 약속은 강제력 없음, 사람은 검증 결과물을 봄)를 SCV 의 빈 곳 네 군데에 넣음. 사용자가 네 가지 전부를 큰 계획 하나로 고름.
- discarded alternatives: 묶음(epic) 안 계획 4개 — 추천했으나 사용자가 큰 계획 하나를 고름 / 주석 전면 금지 — 순수 함수 사전이 표식 주석을 원본으로 읽어 맞지 않음 / 형식 검증 · 출시 자동 퍼즈 — 발표자도 실험 중이라 범위 밖
- refs: scv/promote/20261117-wookiya1364-checks-not-comments/PLAN.md
- conversation: scv/conversations/20261117-185753-checks-not-comments-from-talk.md

## [2026-11-17 19:25] wookiya1364 — 글 대신 검사 — 계획 고침: 대시보드 단계 증거 · 순수 함수 재사용 검사

- verdict: adopted
- why: 사용자 지적: 대시보드 '지금 하는 일'은 쓸모없고 '끝'에 증거가 안 남아 사람이 대충 넘어감, 순수 함수 사전 재사용은 희망 사항일 뿐. 증거 없는 끝은 도구가 거절, 진행 중은 로그 끝 줄 · 주소 버튼, 표식 없는 새 함수와 사전과 같은 일을 하는 새 함수는 계획 끝 검사가 막음.
- discarded alternatives: 증거 없어도 받고 빨갛게 표시 — 사람이 또 놓침 / 로그 끝 줄만 — 웹 화면으로만 진행을 내는 작업을 못 봄 / 새 함수 목록 경고만 — 지금과 같은 희망 사항
- refs: scv/promote/20261117-wookiya1364-checks-not-comments/PLAN.md
- conversation: scv/conversations/20261117-185753-checks-not-comments-from-talk.md

## [2026-11-17 20:46] wookiya1364 — 글 대신 검사 — 매 턴 글 덜기 · 정정을 검사로 제안 · 임시방편 주석 알림 · 대시보드 단계 증거 · 순수 함수 중복 검사 자동화 archived

- verdict: archived
- why: 에이전트를 고칠 일은 글이 아니라 검사로 남긴다(Lauren Tan 발표). 매 턴 글의 설명은 거절 문구로 옮겨 472 B 를 비움, 정정 턴 뒤 검사 제안, 새 임시방편 주석 알림, 대시보드는 증거 없는 끝을 거절하고 노드 상세에 증거 · 실제 진행을 보임, 계획 끝 검사가 사전 중복 검사를 자동으로 돌리고 TS/JS · 파이썬 · 러스트를 실제로 돌려 비교. 앞으로 깨면 안 되는 것: 예시 글 안의 표식은 \x40 으로, 중복 검사는 문서가 아니라 계획 끝 검사가 부른다.
- path delta: 1단계는 대조 표 함수 3개 대신 '뺀 줄마다 검사가 여전히 막는가' 시험으로 대조 — 표를 코드로 두면 지킬 것이 하나 더 늘어서. 5단계는 표식 강제를 뺐음(가드 규칙 D 가 이미 함 — 앞 턴 판단 정정)하고 러스트를 더함(사용자 요청). 대시보드는 '지금 하는 일' 줄만 빼고 '뒤에서 도는 일'은 남김 — 진행률을 보이는 쓸모 있는 부분이라.
- refs: scv/archive/20261117-wookiya1364-checks-not-comments/PLAN.md
- conversation: scv/conversations/20261117-185753-checks-not-comments-from-talk.md

## [2026-11-19 13:28] wookiya1364 — 턴 끝 확인이 멈추지 않게 — 쓴 파일 목록 중복 · 느린 비교 · 끝나지 않는 턴

- verdict: adopted
- why: 긴 세션에서 턴 끝 확인이 수 분 걸려 종료 훅이 매번 취소되고 인용 검사가 돌지 않았다(복사본 측정). 비교를 한 번 훑기로, 목록 중복 막기, 시간 예산 + 끝 표시로 악순환을 끊는다.
- discarded alternatives: 훅 제한 시간 늘리기 — 근본 원인(목록 누적)을 그대로 두고 매 턴 기다림만 늘어 버림; 그 프로젝트 상태만 지우기 — 다시 쌓이므로 버림
- refs: scv/promote/20261119-wookiya1364-turn-check-fast-end/PLAN.md
- conversation: scv/conversations/20261119-125432-rewrite-gap-other-session.md

## [2026-11-19 15:28] wookiya1364 — 턴 끝 확인이 멈추지 않게 — 쓴 파일 목록 중복 · 느린 비교 · 끝나지 않는 턴 archived

- verdict: archived
- why: 비교 함수 여섯 개를 큰 입력에서 awk 한 번 훑기로(작은 입력은 옛 셸 방식 — 재는 검사가 작은 입력 6–9배 느려짐을 잡아 나눔), 쓴 파일 목록 중복 막기, 종료 훅 맨 처음 멈춤 시작 표시, 30초 시간 예산. 긴 세션 복사본 180초+ → 2.4–4.5초. 앞으로 지킬 것: 줄 수가 커질 수 있는 목록 비교는 줄마다 전체 훑기 금지, 끝 판정이 죽어도 다음 시작이 알아보는 표시.
- path delta: 1단계 측정에서 쓰기 전 확인의 느린 곳도 같은 원인(사진 비교 제곱)임을 찾아 6단계를 2–3단계에 합침. 복사본 재측정에서 계획 줄 두 함수(38초)가 새로 드러나 대상에 더함. 재는 검사 대응으로 작은 입력 갈래 추가. 시간 · 크기 상한은 사용자 결정으로 넣지 않음. 보관은 사용자 지시대로 세 릴리스 성공 뒤
- refs: scv/archive/20261119-wookiya1364-turn-check-fast-end/PLAN.md
- conversation: scv/conversations/20261119-125432-rewrite-gap-other-session.md

## [2026-11-20 14:14] wookiya1364 — 질의에 맞는 effort 추천 · 캐시 미스를 피하는 새 세션 제안

- verdict: adopted
- why: 공식 effort 문서가 질의 난이도에 맞춘 effort 를 권하면서 대화 중 요청 전체 값 변경은 캐시를 깬다고 함. 종류가 바뀔 때만 추천하고 큰 일은 새 세션으로 나눠 캐시를 지킴. 먼저 effort 변경이 캐시를 깨는지 잼.
- discarded alternatives: 매 질의마다 추천 — 묻는 횟수와 캐시 미스가 늘어 버림; SCV 가 effort 를 직접 바꾸기 — 세션 설정은 사용자 것
- refs: scv/promote/20261120-wookiya1364-effort-by-task/PLAN.md
- conversation: scv/conversations/20261119-125432-rewrite-gap-other-session.md

## [2026-11-20 14:24] wookiya1364 — 가벼운 에이전트 루프 — 장부 호출을 훅으로 · 처음과 끝만 묻기 모드

- verdict: adopted
- why: SCV 의 두 가치(같은 결과에 토큰 아끼기 · 사람은 처음 요구와 마지막 검증만)를 기록으로 재니 장부 호출 턴당 4.5–7.8, 중간 질문 턴당 약 1. 장부를 훅으로, 막힘은 바로 고칠 것만, 처음과 끝만 묻는 모드를 설정으로.
- discarded alternatives: 기본값을 바로 ends 로 — 기존 사용자 규칙과 부딪혀 모드로만; 중간 질문만 먼저 — 사용자가 한 계획을 고름
- refs: scv/promote/20261120-wookiya1364-lean-loop/PLAN.md
- conversation: scv/conversations/20261119-125432-rewrite-gap-other-session.md

## [2026-11-20 16:22] wookiya1364 — 가벼운 에이전트 루프 보관 (0.97.0)

- verdict: archived
- why: 가벼운 루프 · 처음과 끝만 묻기 · action:ask-mode 구현, 헤드리스 비교에서 장부 호출 10–12 → 0 · 읽은 입력 약 1/7 · 시험 결과 같음. 맥 · 리눅스 · 코덱스 사본 시험 통과.
- path delta: 계획 6단계에 사용자 요청으로 ask-mode 명령 단계를 더해 7단계. 비교 중 안전장치 표시(help 가 남기던 영수증) 누락을 찾아 훅이 남기게 고침. effort band standard → standard, 승격 없음.
- refs: scv/archive/20261120-wookiya1364-lean-loop/PLAN.md
- conversation: scv/conversations/20261119-125432-rewrite-gap-other-session.md

## [2026-11-22 12:44] wookiya1364 — 코드 주석을 없애고 순수 함수 사전에만

- verdict: adopted
- why: 코드 안 주석이 오해를 부름(사용자, 2026-11-22). 사전을 원본으로 뒤집고 코드 주석은 모두 사전으로 옮겨 지우며 새 주석을 막음. 이미 있는 프로젝트도 자동으로 옮김. SCV 를 쓰는 프로젝트 코드에만, 설정으로 켬.
- discarded alternatives: 지난 계획(checks-not-comments)의 '주석 전면 금지 · 일괄 삭제는 범위 밖' — 사용자가 이번에 바꿈; 도구 표시 줄만 허용 목록으로 남기기 — 사용자가 지우고 사전에 적기를 고름; 순수 함수 아닌 설명 주석은 그냥 삭제 — 사전에 최신으로 옮기기를 고름
- refs: scv/promote/20261122-wookiya1364-comments-to-catalog/PLAN.md
- conversation: scv/conversations/20261119-125432-rewrite-gap-other-session.md

## [2026-11-22 15:26] wookiya1364 — 코드 주석을 없애고 순수 함수 사전에만 보관 (0.98.0)

- verdict: archived
- why: 사전이 원본 모드(기본 on — 키가 없으면 켬, 적힌 off 그대로) · 주석 읽기 도구 · 옮기기 · 주석 거절 · /scv:catalog-source. 실사용 사본 주석 13,780 → 0, 빌드 · cargo 그대로. 스크립트 첫 줄 #! 는 지우면 직접 실행이 깨져 남김. SCV 자기 저장소는 off.
- path delta: 계획 8단계에 사용자 요청으로 9단계(명령) · 10단계(기본 on)를 더함. #! 는 실측(ENOEXEC · 리눅스 sh 오류)으로 사용자 결정에 따라 남김. 주석 읽기는 셸 대신 파이썬(문자열 · 정규식 구분 때문).
- refs: scv/archive/20261122-wookiya1364-comments-to-catalog/PLAN.md
- conversation: scv/conversations/20261119-125432-rewrite-gap-other-session.md

## [2026-11-22 17:59] wookiya1364 — 주석 옮기기 안전 — 셸 따옴표 바로 읽기 · 깨지는 파일 제외 · 실패하면 원래대로 archived

- verdict: archived
- why: 0.98.0 옮기기가 셸 파일 문법을 깨뜨리고(겹친 따옴표), 예시 글 속 표식으로 사전 항목 4개를 잃고, 사전 쓰기 실패 때 지운 코드를 남겼다. 셸 읽기를 재귀로, 지운 뒤 문법 검사로 깨지는 파일 제외, 쓰기 전 복사본과 실패 시 복원, 손실 검사를 항목 단위로 바꿨다. 앞으로 옮기기 전 항목이 하나라도 빠지면 코드를 건드리지 않는다.
- path delta: 5단계(표식 읽기 · 항목 단위 손실 검사)를 덧붙임 — 사본 검증에서 개수 비교가 4개 손실을 숨긴 것을 발견
- refs: scv/archive/20261122-wookiya1364-comments-strip-safety/PLAN.md
- conversation: scv/conversations/20261119-125432-rewrite-gap-other-session.md

## [2026-11-22 20:29] wookiya1364 — 답 · 중간 보고를 설정 언어로 archived

- verdict: archived
- why: 다른 프로젝트 긴 세션에서 중간 보고 약 37%가 영어였고 쓴 뒤 교정 경고 99번도 막지 못했다. 한 줄 규칙 턴에도 설정 언어(SCV_LANG) 줄, 도구 결과 뒤 짧은 알림(마지막 글이 설정 언어면 생략), 판정을 ko · ja · zh 글자로 넓혔다. english 설정은 그대로. 판정 함수는 줄마다 불리므로 하위 셸을 넣지 않는다.
- path delta: as planned (english 판정은 계획 중 빼기로 정함 — 기존 약속 유지)
- refs: scv/archive/20261122-wookiya1364-lang-follow-setting/PLAN.md
- conversation: scv/conversations/20261119-125432-rewrite-gap-other-session.md

## [2026-11-22 21:47] wookiya1364 — 도구 뒤 언어 알림 중복 고침 archived

- verdict: archived
- why: 일부 모델 · 호스트는 도구 사이 중간 보고를 기록에 생각(thinking) 항목으로 남기는데 도구 뒤 훅은 글 항목만 읽어, 한국어 중간 보고 뒤에도 알림이 붙었다. 마지막 글 또는 마지막 묶음(글 · 생각) 중 하나라도 설정 언어면 싣지 않는다. 묶음만으로 판정하면 안 보이는 영어 생각 때문에 알림이 늘었다. 교정은 글 항목만.
- path delta: 묶음만 보는 판정을 버리고 옛 판정과 합침 — 재생에서 알림이 19%→38%로 늘어서
- refs: scv/archive/20261122-wookiya1364-lang-remind-progress-notes/PLAN.md
- conversation: scv/conversations/20261119-125432-rewrite-gap-other-session.md

## [2026-11-24 01:20] wookiya1364 — 기어 돌리기 — 프로젝트 scv 안의 작은 단위(sh · 스킬 글)와 합성기어 실행기

- verdict: adopted
- why: 반복 작업의 토큰은 스킬 글을 옮긴다고 줄지 않는다 — 정해진 흐름을 sh 로 내리고 판단 단계의 글만 모델이 읽게 한다. 기어는 프로젝트 scv 안에만 두고, 순서 파일을 실행기가 읽어 흐름을 보장한다.
- discarded alternatives: 호스트 스킬 폴더(.claude)에 스킬로 두기 — 매 세션 목록에 실리고 흐름이 보장되지 않는다 / sh 끼리만 잇고 순서는 스킬 글이 정하기 — 모델이 순서를 바꿀 수 있다 / 프로젝트 것 + 내 컴퓨터 공용 폴더 — 처음 범위가 커진다 / 기어는 계산과 프로젝트 파일 쓰기만 — 사용자가 '무엇이든 허용, 위험한 것은 실행 전 확인'을 골랐다 / 새 명령 없이 스크립트만 — 사용자가 /scv:gear 명령도 같이 만들기로 골랐다
- refs: scv/promote/20261124-wookiya1364-gears-run/PLAN.md
- conversation: scv/conversations/20261124-010812-gears-reusable-units.md

## [2026-11-24 01:20] wookiya1364 — 반복 알아채기 — 비슷한 요청 2번째에 기어로 만들까요, 맞는 기어가 있으면 한 줄 알림

- verdict: adopted
- why: 기어가 있어도 모델이 모르면 안 쓰인다. 요청을 한 줄씩 쌓고 매 턴 스크립트가 낱말 겹침으로 거른 뒤 겹칠 때만 모델에게 보여 준다 — 평소 토큰 0, 같은 일인지는 모델이 판단한다.
- discarded alternatives: 모델이 매 턴 사전과 지난 요청을 읽고 판단 — 토큰 절약과 거꾸로 간다 / 한 세션 안에서만 모델이 눈치껏 — 세션이 바뀌면 못 잡는다 / 세션 시작 때 기어 목록 전체를 싣기 — 기어가 늘수록 글이 는다 / 이름으로 부를 때만 — 있는 줄 잊으면 안 쓰인다 / 한 계획으로 묶기 — 측정이 필요한 이 부분이 실행기까지 붙잡는다
- refs: scv/promote/20261124-wookiya1364-gears-detect/PLAN.md
- conversation: scv/conversations/20261124-010812-gears-reusable-units.md

## [2026-11-24 01:33] wookiya1364 — 선택 기록 — 그 턴이 다룬 계획에만 적고, 글은 글자 경계에서 자르기

- verdict: adopted
- why: 선택 답이 관계없는 진행 중 계획에 적히고 글자가 깨졌다(2026-11-24, 12건). 턴이 실제로 고친 계획에만 적고, 없으면 들고 있다가 턴 끝에 턴 기록으로 내려놓는다. 글자 수는 언어 설정에 기대지 않고 바이트를 보고 센다.
- discarded alternatives: 질문 글이나 등록한 범위에 계획 이름이 있을 때만 적기 — 이름을 안 쓴 질문이 빠진다 / 계획에는 적지 않고 일지에만 — 계획 문서와 대시보드에서 결정 이력이 사라진다 / 셸의 언어 설정을 UTF-8 로 바꿔 세기 — 쓸 수 있는 설정이 환경마다 다르고 다른 코드의 속도 · 동작에 번진다
- refs: scv/promote/20261124-wookiya1364-choice-record-right-plan/PLAN.md
- conversation: scv/conversations/20261124-010812-gears-reusable-units.md

## [2026-11-24 06:46] wookiya1364 — 선택 기록 — 그 턴이 다룬 계획에만 적고, 글은 글자 경계에서 자르기 archived

- verdict: archived
- why: 선택 답은 이제 이번 턴이 다룬 계획(시작 때 없었거나 · 글 길이가 달라졌거나 · 더 새것)에만 적힌다. 다룬 계획이 없으면 들고 있다가 턴 끝에 적거나 턴 기록에 남긴다. 글은 바이트를 보고 글자 경계에서 자른다 — 언어 설정이 없어도 같은 글. 깨지면 안 되는 것: 다루지 않은 계획의 문서는 선택 답으로 바뀌지 않는다(T53), 답은 사라지지 않는다(T56 · T57). 배운 것: 이 맥의 iconv 는 멀쩡한 파일에도 실패를 낸다 — UTF-8 검사는 엄격한 읽기로.
- path delta: 다룬 계획을 파일 시각만으로 가리려던 길을, 턴 시작 때 적어 둔 글 길이와 함께 보는 길로 바꿈 — 옛 셸(bash 3.2)이 시각을 초 단위로만 견준다. 보관된 계획 문서에는 적지 않게 좁힘. 훅이 세션을 넘기지 않아 세션별 턴 상태를 못 찾는 것을 구현 중에 발견해 함께 고침.
- refs: scv/archive/20261124-wookiya1364-choice-record-right-plan/PLAN.md
- conversation: scv/conversations/20261124-010812-gears-reusable-units.md

## [2026-11-24 08:26] wookiya1364 — 기어 돌리기 — 프로젝트 scv 안의 기어(스킬)와 톱니(아주 작은 sh), 그리고 실행기 archived

- verdict: archived
- why: 되풀이되는 작업의 정해진 흐름을 톱니(scv/gears/teeth 의 작은 sh — 순수 톱니는 예시로 검사)가 돌고, 기어(GEAR.md 맨 위 flow 줄로 톱니를 잇는 스킬)는 판단 단계 @ 의 글만 맡는다. 실행기는 @ 에서만 그 글과 앞 결과를 넘긴다. 깨지면 안 되는 것: 밖으로 나가는 톱니는 선택 창의 정확한 '실행' 답이 그 단계에 적힌 뒤에만 돈다, 아는 표시가 아니면 돌리지 않는다, 호스트 스킬 폴더와 매 턴 훅을 건드리지 않는다. 배운 것: '아니면 그냥 돌린다'로 짠 판정은 잘못 적힌 값에서 열린다 — 내 시험이 다 통과한 뒤에도 따로 한 검토가 확인 없이 도는 길 넷을 찾았다.
- path delta: 합성을 따로 둔 순서 파일(chain.tsv)과 기어별 머리말로 짰다가, 실제로 돌린 것을 본 사용자의 요구로 기어 = 스킬(flow 줄) · 톱니 = teeth 폴더의 작은 sh 로 다시 짰다. 톱니의 설명은 sh 주석이 아니라 톱니 사전에 둔다 — 코드 주석 금지 규칙이 scv 안의 sh 에도 걸린다. 실행 상태는 임시 폴더가 아니라 기록 폴더의 숨김 자리 — 훅과 같은 자리를 봐야 확인 답이 닿는다. 검토 뒤 확인 표에 단계 번호, 실행 전 검사 통합, 순수 톱니 검사를 더했다.
- refs: scv/archive/20261124-wookiya1364-gears-run/PLAN.md
- conversation: scv/conversations/20261124-010812-gears-reusable-units.md

## [2026-11-24 10:54] wookiya1364 — 기어의 입력 · 출력을 종류 이름 + 예시로 보이고, 이름 붙은 인자로 같은 기어를 다르게 쓰기

- verdict: adopted
- why: 기어 파일에 값의 종류 이름(in · out)과 실제 입력 예 → 출력 예(예)를 함께 적는다 — 종류 이름만 적으면 '항상 이 값이 나온다'로 읽힌다는 사용자 지적. 입력은 표준 입력 + 이름 붙은 인자(사전의 기본값 → 기어 파일 → 실행 때 준 값)로 바꿔 쓴다 — 조절 값이 톱니 안에 박혀 있으면 값만 다른 요청마다 톱니를 새로 써야 해서 다시 쓰는 이점이 사라진다.
- discarded alternatives: 목록 · 실행 화면에만 자동 표시(파일만 열면 여전히 안 보임) / 흐름 줄 안에 값 이름 적기(줄이 길어지고 톱니 사전과 두 번 적음) / 예시 줄만 두기(이음매를 검사할 이름이 기어 파일에 없음) / 실행 때마다 받은 값 · 낸 값 보여 주기(이번에는 고르지 않음) / 표준 입력만 쓰기(조절 값이 다르면 톱니를 따로 써야 함) / 인자를 다음 계획으로 미루기
- refs: scv/promote/20261124-wookiya1364-gears-io-args/PLAN.md
- conversation: scv/conversations/20261124-010812-gears-reusable-units.md

## [2026-11-24 11:07] wookiya1364 — 글 대신 그림으로 보여 주기 — 기어 입력 · 출력 계획에 둘째 부분으로 얹음

- verdict: adopted
- why: 같은 계획 요약을 흐름도 · 차트로 보여 주자 사용자가 글보다 훨씬 빨리 이해된다고 했다. 흐름 · 구조 · 수치 비교를 설명할 때만 그림을 먼저 쓰고(짧은 답은 글 그대로 — 매 턴이 느려지지 않게), 그림 도구가 없는 곳에서는 화살표 한 줄과 표로 대신한다. 규칙만 적으면 긴 세션에서 흐려진 적이 있어 직전 답 검사에 알림을 더하되, 실제 세션 기록으로 틀린 알림을 잰 뒤에 켠다.
- discarded alternatives: 모든 답에서 그림을 먼저 고려(간단한 답도 느려지고 토큰이 더 듦) / 계획 · 설계를 정리할 때만(평소 설명은 계속 글) / 그림 코드 블록 mermaid(터미널에서는 코드 그대로 보임) / 도구가 있을 때만(터미널 · codex 는 달라지는 것이 없음) / 규칙만 싣기(지켜지는지 알 길이 없음) / 따로 계획으로 나누기(사용자가 같이 진행하기로 정함)
- refs: scv/promote/20261124-wookiya1364-gears-io-args/PLAN.md
- conversation: scv/conversations/20261124-010812-gears-reusable-units.md

## [2026-11-24 13:10] wookiya1364 — 기어의 입력 · 출력을 종류 이름 + 예시로 보이고, 이름 붙은 인자로 같은 기어를 다르게 쓰기 + 글 대신 그림으로 보여 주기 archived

- verdict: archived
- why: 기어 글 맨 위에 값의 종류 이름(in · out)과 실제 예시(예)를 적고 검사가 맞춰 본다. 인자는 사전의 기본값 → 기어 글 → 실행 때 준 값 순으로 정하고, 선언하지 않은 이름은 돌리기 전에 거부한다(전에는 말없이 무시). 글 대신 그림은 답 모양 규칙 10조와 다음 턴 알림 한 줄로 넣었고, 실제 세션 808턴에서 11번 뜨고 3번이 틀린 알림이라 사용자가 기본값을 켜기로 정했다. 지킬 것: 인자로 밖으로 나가는 확인을 건너뛸 수 없다, 답 모양 검사를 끈 프로젝트에서는 답 글을 읽지 않는다.
- path delta: 글쓰기 규칙은 5번이 아니라 10조로 넣음(1–9조가 이미 있었다). 그림 판정은 답 모양 검사에 한 종류로 더하지 않고 따로 뒀다 — 그 검사는 어긋나면 규약을 다시 싣는데 알림은 한 줄이면 된다. 계획에 없던 것: 기어 시험이 29초 → 101초로 늘어 인자가 없으면 인자 계산을 건너뛰게 함(73초), 그림 알림이 답 모양 검사 스위치를 따르게 함(기존 시험이 잡음). 순수 톱니의 실행 환경은 바꾸지 않기로 정함.
- refs: scv/archive/20261124-wookiya1364-gears-io-args/PLAN.md
- conversation: scv/conversations/20261124-010812-gears-reusable-units.md

## [2026-11-24 20:22] wookiya1364 — 대시보드에 기어 · 묻기 방식, 글로 묻기는 선택 창으로

- verdict: adopted
- why: 창 위쪽에 컨텍스트 · 사용량 · 묻기 방식 · 기어 · 단계를 항상 보이고 나머지는 접는다. 글로 묻기 검사만 알림 방식에서도 턴을 막는다 — 실제 세션 137턴 중 9턴이 글로 물으며 끝났고, 검사는 9턴 모두 알아봤지만 0.83.0 부터 알림만 남겼다. 값이 필요한 기어는 선택 창으로 값을 안내한다.
- discarded alternatives: 나머지 칸 지우기 — 시험 결과 · 막힌 작업 표시까지 사라져서 접기로 함 / 지금 칸 그대로 두고 더하기만 — 창이 길어짐 / 기어를 창에서만 바로 실행 — 오래 도는 기어와 확인 절차를 창에 새로 만들어야 함 / 글로 묻기를 알림만으로 두고 안내 글만 고치기 — 9턴이 안내가 있는 상태에서 나옴 / 처음 · 끝에만 묻기 프로젝트에서는 추천대로 넘기기 — 중간 결정인지 모델이 갈라야 함
- refs: scv/promote/20261124-wookiya1364-dashboard-gears-ask-block/PLAN.md
- conversation: scv/conversations/20261124-200447-dashboard-gears-ask-mode.md

## [2026-11-24 21:28] wookiya1364 — 대시보드에 기어 · 묻기 방식, 글로 묻기는 선택 창으로 archived

- verdict: archived
- why: 결정을 선택 창이 아니라 앱의 요약 상자에 넣는 호출을 가드가 거절한다(규칙 S) — 실제 세션의 요약 도구 호출 121번 중 질문이 실린 34번. 기어 사전의 기어 줄 셋째 칸은 흐름의 가장 센 표시이고, 창은 그 값이 pure 일 때만 바로 돌린다. 값이 빠진 기어는 gear.sh ask 를 읽고 선택 도구로 안내한다. 턴 끝 검사는 0.101.0 그대로 두어야 한다 — 거기서 잡으면 선택 창이 10~40초 늦게 뜬다.
- path delta: 계획은 턴 끝 검사를 다시 막게 하는 길이었으나, 선택 창이 늦게 뜬다는 사용자 확인으로 걷어 내고 요약 도구 호출 앞(가드)에서 잡는 길로 바꿈. 묻기 방식은 고르기 요소 대신 버튼 하나(휴대폰 화면에는 고르기 · 글 입력 요소가 없음), 창의 바로 실행은 기본 인자만 씀.
- refs: scv/archive/20261124-wookiya1364-dashboard-gears-ask-block/PLAN.md
- conversation: scv/conversations/20261124-200447-dashboard-gears-ask-mode.md

## [2026-11-24 21:55] wookiya1364 — 대시보드 — 치면 맞는 기어가 뜨고, 기어 칸은 역할 먼저 한 줄씩

- verdict: adopted
- why: 기어를 목록에서 고르게 하면 이름을 아는 사람만 쓴다. 하려는 말을 입력창에 치는 동안 낱말이 둘 이상 겹치는 기어를 입력창 위에 쉬운 말로 띄우고, 그대로 보내면 그 기어로 한다. 미리 알고 바로 부르는 길도 남긴다 — 역할 문장 먼저의 한 줄씩 목록.
- discarded alternatives: 기어마다 여섯 줄 펼쳐 놓기(0.3.0) — 여러 개면 창이 지나치게 길다 / 한 줄씩이지만 이름 · 값 이름 먼저 — 무엇인지 모른다 / 창에 찾기 칸 두기 — 따로 찾으러 가야 한다 / 창에는 한 줄 요약만 두고 대화에서만 맞추기 — 미리 알고 부를 길이 없다
- refs: scv/promote/20261124-wookiya1364-dashboard-gear-match/PLAN.md
- conversation: scv/conversations/20261124-200447-dashboard-gears-ask-mode.md

## [2026-11-24 22:23] wookiya1364 — 대시보드 — 치면 맞는 기어가 뜨고, 기어 칸은 역할 먼저 한 줄씩 archived

- verdict: archived
- why: 기어는 목록에서 고르게 하지 않는다: 입력창에 치는 글과 기어의 낱말이 둘 이상 겹치면 입력창 위에 그 기어가 하는 일을 전부 보이고, [사용함]은 바로 보내고, 그대로 보내도 한 줄이 붙고, [사용안함]은 붙이지 않는다. 기어 칸은 역할 문장 먼저의 한 줄씩. 항목이 여러 개일 때의 화면을 먼저 그려 봐야 한다는 것을 배웠다.
- path delta: 계획에 없던 5단계가 붙음 — 실제 앱 화면을 본 사용자 지적으로 버튼을 둘로 나누고 설명 자르기를 없앰. 타자 알림은 prompt.change 가 아니라 prompt.edit 로 온다는 것을 구현 중에 알아 둘 다 들음.
- refs: scv/archive/20261124-wookiya1364-dashboard-gear-match/PLAN.md
- conversation: scv/conversations/20261124-200447-dashboard-gears-ask-mode.md

## [2026-11-24 22:39] wookiya1364 — 기어는 모델 없이 바로 돌고, 대화 턴은 가볍게 — 어긋나는 지시 정리

- verdict: adopted
- why: 기어의 목적은 토큰을 아끼며 같은 일을 같은 방법으로 하는 것인데, 지금은 사용함 · 쓰기가 채팅 한 줄이라 한 턴을 통째로 쓴다(잰 값: 기어 줄이 붙은 요청 한 턴 3.6분 · 호출 10번). 창이 표시 pure · effect 인 기어를 직접 돌리고(값은 버튼 · 입력 칸), 대화로 가는 기어 턴은 도움말 · 등록 · 긴 끝 보고를 요구하지 않으며, 서로 어긋나는 지시는 표로 뽑아 정리한다.
- discarded alternatives: 창 직접 실행만 넓히기 — 창이 못 돌리는 기어와 휴대폰 화면은 여전히 무거운 턴을 씀 / 지금은 그대로 두기 — 기어를 써도 토큰이 줄지 않음 / 이 세션에서 바로 구현 — 호출마다 83만 토큰을 다시 읽어 새 세션에서 하기로 함
- refs: scv/promote/20261124-wookiya1364-gear-direct-light-turn/PLAN.md
- conversation: scv/conversations/20261124-200447-dashboard-gears-ask-mode.md

## [2026-11-25 00:41] wookiya1364 — 기어는 모델 없이 바로 돌고, 대화 턴은 가볍게 — 어긋나는 지시 정리 (보관)

- verdict: archived
- why: 기어 요청 한 턴이 모델 호출 8 → 2번, 쓴 토큰 2,814 → 379, 72초 → 20초(작은 새 프로젝트, 새 세션 한 번씩). 창은 기어를 모델 없이 직접 돌림(대시보드 0.4.0). 어긋나는 지시 열 곳을 표로 뽑아 고침. 대화가 길어지면 기록으로 바꿔 끼움(대시보드 0.3.3)
- path delta: 계획은 값 안내를 모델이 읽게 했으나, 재 보니 그 읽기가 호출 한 번이라 훅이 미리 읽어 싣게 바꿈. 오래 도는 실행은 뒤 실행 대신 흘려 읽는 실행으로. 자동 가볍게는 모드가 정리를 직접 부르면 자기 처리기를 건너뛰어, 정리 명령을 돌리는 길로 바꿈. 그림 규칙 다듬기를 11단계로 더함. 어긋나는 지시 표의 사용자 확인은 자는 동안이라 추천대로 정하고 표에 적음. 릴리스는 사용자가 밤에 시킴
- refs: scv/archive/20261124-wookiya1364-gear-direct-light-turn/PLAN.md
- conversation: scv/conversations/20261124-200447-dashboard-gears-ask-mode.md

## [2026-11-25 08:01] wookiya1364 — 매 턴 규칙 글은 한 번만 · 숫자 길이 상한 없애기 archived

- verdict: archived
- why: 답 검사의 문장 수 · 불릿 길이 상한을 없애고, 매 턴 규칙 글 다섯 덩어리를 '이 맥락에 한 번 + 경고가 남은 턴에 다시'로 바꿈(0.96.0 · 0.97.1). 릴리스 뒤 실제 세션(다른 프로젝트 35개 · 사람 턴 1,530개)으로 재니 한 줄 턴은 0% → 40%, 규칙 글 덩어리는 2.5 → 1.9 KB 로 줄었지만 턴 전체 글은 줄지 않음(평균 6.3 → 6.1 KB) — 원칙 글이 한 줄 턴에도 거의 매번 전부 실리고, 경고 턴이 32% 라서임. 계획 때 어림한 54–63% 감소는 나오지 않았음. 끄는 설정 SCV_RULES_ONCE=off 는 이전 동작 그대로여야 함.
- path delta: 계획 6단계에서 8단계로 늘어남: 0.96.0 실제 세션에서 전문 턴이 두 번 생기는 결함(7단계)과 지문이 비어 매 턴 전문이던 결함(8단계 — 판정 근거를 맥락 표시로)을 발견해 더함. 6단계 측정은 맨 끝에 함
- refs: scv/archive/20261120-wookiya1364-rules-once-no-caps/PLAN.md

## [2026-11-25 08:01] wookiya1364 — 질의에 맞는 effort 추천 · 새 세션 제안 계획 삭제

- verdict: not-needed
- why: 사용자 결정(2026-11-25): 시작하지 않은 계획을 지움. 6단계 모두 손대지 않았고 코드 변경은 없음. 계획 글은 git 이력(2026-11-20 커밋)에 남아 있음.
- path delta: as planned

## [2026-11-25 08:08] wookiya1364 — 원칙 글도 맥락에 한 번만 — 판정을 지문 비교에서 맥락 표시로

- verdict: adopted
- why: 실제 세션 측정에서 원칙 글 전문이 한 줄 턴 108개 중 105개에 실려 턴 전체 글이 줄지 않았다. 원칙 글의 판정을 규칙 글과 같은 맥락 표시로 옮기고, 원칙 경고가 남은 턴과 초기화 뒤 첫 턴에만 전문을 다시 싣는다. 사용자 결정 2026-11-25(선택 창: 고치기).
- discarded alternatives: 그대로 두기 — 매 턴 글이 평균 6 KB 쯤으로 남음. 다른 경고가 남은 턴에도 원칙 전문 싣기 — 경고 턴이 32% 라 줄어드는 폭이 작아짐.
- refs: scv/promote/20261125-wookiya1364-principle-once-context/PLAN.md
- conversation: scv/conversations/20261124-200447-dashboard-gears-ask-mode.md

## [2026-11-25 09:10] wookiya1364 — 원칙 글도 맥락에 한 번만 — 판정을 지문 비교에서 맥락 표시로 archived

- verdict: archived
- why: 원칙 글 전문을 '이 맥락에 실었다는 표시'로 판정하게 바꿈 — 첫 턴, 대화 초기화 뒤 첫 턴, 원칙 경고가 남은 턴에만 전문. 실제 세션 기록 재계산(276턴)에서 원칙 전문이 실린 턴 259 → 19, 턴 글 평균 6.2 → 4.3 KB. 재계산 값이라 릴리스 뒤 실제 세션으로 다시 재야 함. SCV_RULES_ONCE=off 는 이전의 지문 비교 그대로여야 하고, 출력을 버리는 호출(기어 턴)은 표시를 쓰지 않아야 함.
- path delta: 계획에 없던 것 하나: 기어 턴은 훅이 등록 안내의 출력을 버리는데 그때 원칙 표시가 남으면 그 맥락에서 전문이 끝내 실리지 않아, 건너뛰는 인자(--no-principle)와 시험(test-gear-turn T7)을 더함. 새 순수 함수의 종류는 사전 한도(400줄) 때문에 판정/gate 로 둠
- refs: scv/archive/20261125-wookiya1364-principle-once-context/PLAN.md
- conversation: scv/conversations/20261124-200447-dashboard-gears-ask-mode.md

## [2026-11-25 10:55] wookiya1364 — dreams 걷어내기 — 기능 · 안내 글 · 대시보드 칸 · 보고서 파일

- verdict: adopted
- why: 사용자 판단(2026-11-25): dreams 는 실익이 없다. 본체의 액션 · 훅 구간 · 규약 · 설정 · 시험과 대시보드의 드림 칸을 지우고, 이 프로젝트의 보고서 파일도 목록을 보인 뒤 지운다. 릴리스는 넣지 않는다.
- discarded alternatives: 기능은 지우고 보고서 파일은 두기 — 사용자가 파일까지 삭제를 고름. 릴리스까지 하기 — 사용자가 릴리스는 빼기로 함. 래퍼에서 지금 지우기 — 래퍼는 릴리스된 본체를 싣기 때문에 본체 릴리스 때 함께.
- refs: scv/promote/20261125-wookiya1364-remove-dreams/PLAN.md
- conversation: scv/conversations/20261124-200447-dashboard-gears-ask-mode.md

## [2026-11-25 11:16] wookiya1364 — 단계 증거를 눈에 보이게 · 뒤에서 도는 일은 뒤에서

- verdict: adopted
- why: 사용자 지시(2026-11-25): 사람은 코드를 보지 않고 처음과 끝만 본다 — 단계 증거는 영상 · 이미지 · 차트만, 소스코드는 증거에서 없앤다. 화면이 없는 단계는 순수 함수 목록을 끝난 뒤에도 남긴다. 오래 도는 일은 뒤에서 돌리고 대시보드에 진행 중(백그라운드)로 구분한다. SCV 규칙에 넣어 꼭 지키게 한다.
- discarded alternatives: 끝 단계에만 증거를 꼭 넣기 — 사용자가 단계마다를 고름. 뒤에서 일하기를 이 프로젝트의 메모로만 지키기 — 사용자가 SCV 규칙에 넣으라고 함.
- refs: scv/promote/20261125-wookiya1364-visible-evidence-background/PLAN.md
- conversation: scv/conversations/20261124-200447-dashboard-gears-ask-mode.md

## [2026-11-25 15:00] wookiya1364 — dreams 걷어내기 archived

- verdict: archived
- why: 본체에서 dreams 의 스크립트 · 규약 · 설정 · 훅 구간 · 시험을 지웠고 액션은 22개가 됐다. 대시보드의 드림 칸과 이 프로젝트의 보고서 파일도 지웠다. 관련 시험과 저장소 수준 시험 통과.
- path delta: 계획에 없던 것: 다른 두 가지와 합친 뒤 빠른 검사에서 액션 수 23을 박아 둔 네 자리(저장소 수준 액션 시험 · 내보내기 검증 · README 표식 목록 · 규약 글 모양 절의 수)가 드러나 22로 고쳤다. 두 래퍼의 명령 · 스킬은 릴리스 맞춤에서 지운다.
- refs: scv/archive/20261125-wookiya1364-remove-dreams/PLAN.md
- conversation: scv/conversations/20261124-200447-dashboard-gears-ask-mode.md

## [2026-11-25 15:00] wookiya1364 — 반복 알아채기(기어 알림) archived

- verdict: archived
- why: 매 턴 훅이 사람 요청을 기록 폴더에 쌓고 지난 요청 · 기어 사전과 맞춰, 겹칠 때만 알림 한 줄을 싣는다. 새 시험 12개 통과. 실제 세션에서 이미 있는 기어와 겹치는 알림이 뜨는 것은 보았다.
- path delta: 9단계(같은 요청을 두 번 해 선택 창이 뜨는 것을 사용자에게 보이기)는 하지 못했다 — 사용자가 병합 · 릴리스를 지시해(2026-11-25) 그 확인 없이 마감했다. 그 밖은 계획대로.
- refs: scv/archive/20261124-wookiya1364-gears-detect/PLAN.md
- conversation: scv/conversations/20261124-200447-dashboard-gears-ask-mode.md

## [2026-11-25 15:00] wookiya1364 — 단계 증거를 눈에 보이게 · 뒤에서 도는 일은 뒤에서 archived

- verdict: archived
- why: 대시보드가 그림 · 영상 · 페이지만 증거로 받고, 본체에 막대 그림 명령과 가드 규칙 W(앞에서 오래 기다리는 호출 거절)를 더했고, 일 규약의 단계 보고 절을 고쳤다. 모드 시험 209 · 본체 관련 시험 통과.
- path delta: 계획에 덧붙인 것: 증거 그림 크게 보기, 단계 흐름 줄을 문장만으로(함수 목록은 누른 단계의 상세로 옮김 — 처음에 자리를 잘못 읽었다), 컨텍스트 요약 기준 막대, 폴더 · 브랜치 줄과 브랜치 바꾸기. 가드 계약 글의 규칙 W 절은 합친 뒤에 채웠다. 7단계(실제 창의 세 장면 사진)는 하지 못했다 — 사용자가 실제 창을 본 뒤 병합을 지시했다.
- refs: scv/archive/20261125-wookiya1364-visible-evidence-background/PLAN.md
- conversation: scv/conversations/20261124-200447-dashboard-gears-ask-mode.md

## [2026-11-25 15:47] wookiya1364 — 낱말 사전 — 피할 말과 그 계열의 말을 바꿔 말하기 (명령 words)

- verdict: adopted
- why: 사용자 요청(2026-11-25): 답에 특정 용어가 나오면 정한 말로 바꿔 듣고 싶다 — '잰', '재 봤을 때' 같은 꼴까지. 사전은 프로젝트의 scv/ 안에 두고(결정 1), 대화 첫머리의 안내와 답 뒤의 검사를 함께 쓴다(결정 2). 검사는 다음 턴에 한 줄만 남긴다.
- discarded alternatives: 사용자 한 사람의 사전을 기기에 두기 — 기어처럼 프로젝트와 함께 커밋되는 쪽을 고름. 피할 말이 나온 답을 그 자리에서 다시 쓰게 하기 — 사용자가 기다리는 늦은 고침이라 버림. 안내만 또는 검사만 — 둘을 함께 쓰는 쪽을 고름.
- refs: scv/promote/20261125-wookiya1364-words/PLAN.md

## [2026-11-25 15:47] wookiya1364 — 거울 창에서도 누른다 · 낱말 카드

- verdict: adopted
- why: 사용자 요청(2026-11-25): 거울에서 묻기 모드 · 자동 요약 · 기어 실행 · 브랜치를 누르고, 낱말 사전을 창에서 기어처럼 늘 보고 고치고 싶다. 누른 것은 일하는 세션에 보내 그 세션이 한다 — 누를 때마다 '메시지 받음' 줄이 하나 생기는 것은 앱이 그리는 것이라 그대로 둔다.
- discarded alternatives: 거울이 설정 · 기어 · 브랜치를 직접 바꾸기 — 실행하는 길이 둘이 되어 버림.
- refs: scv/promote/20261125-wookiya1364-mirror-controls/PLAN.md

## [2026-11-25 15:59] wookiya1364 — 비우기로 줄인다 — 대화가 길어지면 요약 대신 비우고 기록의 끝부분으로 새로 시작

- verdict: adopted
- why: 사용자가 정함(2026-11-25). 공식 문서가 여러 컨텍스트에 걸친 긴 일에 상태를 파일에 두고 새 컨텍스트로 시작하는 것을 권하고, 모델이 쓰는 요약은 이 세션에서 86~148초가 걸렸다. 화면 없는 실행 1회로 비운 뒤 훅의 글이 실리고 뒤에서 돌던 일의 알림이 오는 것을 확인했다.
- discarded alternatives: 기록으로 바꿔 끼우기를 엔진 요약까지 넓히기 — 제가 추천했으나 사용자가 고르지 않음(가이드의 글자에는 비우기가 더 가까움). 지금 그대로 — 엔진이 쓴 요약이 가끔 남음.
- refs: scv/promote/20261125-wookiya1364-clear-lighten/PLAN.md

## [2026-11-25 22:50] wookiya1364 — 낱말 사전 — 피할 말과 그 계열의 말을 바꿔 말하기 (명령 words) archived

- verdict: archived
- why: 프로젝트의 낱말 사전(scv/words)과 명령 words 를 더했다. 대화 첫머리에 안내가 한 번 실리고, 답에 피할 말이 나오면 다음 턴에 한 줄로 알린다. 액션은 23개가 됐다. 새 시험 18개와 관련 시험 통과, 실제 세션에서 안내와 다음 턴 알림이 도는 것을 봤다.
- path delta: 계획에 덧붙인 것: 11단계 — 계획 끝 측정 검사에서 꼴 목록 다듬기가 한도를 넘어 고쳤다(입력 4배에 9.0배 → 3.6배). 시험 T14 가 분 경계에서 가끔 떨어져 시험만 고쳤다. 남긴 것: 사전 항목을 인용한 답도 검사에 걸린다, 굵은 글씨 표시 바로 뒤의 말은 잡지 못한다.
- refs: scv/archive/20261125-wookiya1364-words/PLAN.md
- conversation: scv/conversations/20261125-214000-clear-real-app-fixes.md

## [2026-11-25 22:50] wookiya1364 — 거울 창에서도 누른다 · 낱말 카드 archived

- verdict: archived
- why: 거울 창에서 묻기 방식 · 자동 요약 · 기어 실행 · 브랜치를 누르면 일하는 세션에 보내 그 세션이 하고, 창에 낱말 사전 칸을 더했다(대시보드). 모드 시험 통과.
- path delta: 2 ~ 4단계의 실제 창 사진은 남기지 못했다 — 사용자가 실제 앱 확인을 릴리스 뒤로 미루고 대시보드를 함께 릴리스하기로 골랐다(2026-11-25). 낱말 사전에 같은 피할 말이 두 줄이면 본체는 앞 줄, 대시보드는 뒤 줄을 쓴다(고치지 않음).
- refs: scv/archive/20261125-wookiya1364-mirror-controls/PLAN.md
- conversation: scv/conversations/20261125-214000-clear-real-app-fixes.md

## [2026-11-25 22:50] wookiya1364 — 비우기로 줄인다 — 요약 대신 비우고 기록의 끝부분으로 새로 시작 archived

- verdict: archived
- why: 대화가 기준을 넘으면 창이 턴 끝에 비우고, 새 대화는 기록의 끝부분과 뒤에서 도는 일 목록으로 시작한다. 실제 앱에서 자동 비우기와 기록 넘김이 도는 것을 봤다(2026-11-25 21:41 · 22:08).
- path delta: 계획에 덧붙인 것: 6 · 7단계(비운 뒤 훅이 제한 시간을 넘기던 것 — 색인 거르기를 한 번 훑기로, 요약 묶음 생략, 최근 기록 싣기), 8단계(목록에 하위 작업을 싣고 끝난 일은 뺌), 9단계(비운 직후 마지막 대화를 대화창에 보임). 9단계는 알림 글로 넣었다가 데스크톱 앱이 그리지 않아 대시보드가 자기 명령의 출력 줄에 그리는 것으로 바꿨다. 하지 못한 것: 9단계를 대시보드 자체의 자동 비우기에서 보는 것, 턴 끝 탭 목록 읽기가 화면에 보이는지 — 사용자가 확인 없이 릴리스하기로 골랐다.
- refs: scv/archive/20261125-wookiya1364-clear-lighten/PLAN.md
- conversation: scv/conversations/20261125-214000-clear-real-app-fixes.md

## [2026-11-26 13:11] wookiya1364 — 원격 화면에도 비우기 전 직전 대화가 보인다

- verdict: adopted
- why: 자동으로 비운 뒤 직전 대화가 호스트에만 보이고 원격에는 한 줄 안내만 보였다. 저장되는 글에 직전 대화마다 앞 150자 + 끝 150자를 넣는다 — 사용자가 선택 창에서 고름(2026-11-26).
- discarded alternatives: 전부 저장 — Claude 가 긴 답 3개를 다시 읽어 비운 효과가 깎임 / 앞 300자만 — 끝의 다음 할 일과 확인 범위가 잘림 / 끝 300자만 — 맨 앞의 결론 줄이 잘림 / 그대로 두기 — 원격에서 직전 대화를 못 봄
- refs: scv/promote/20261126-wookiya1364-remote-last-talk/PLAN.md
- conversation: scv/conversations/20261125-214000-clear-real-app-fixes.md

## [2026-11-26 13:18] wookiya1364 — 원격 화면에도 비우기 전 직전 대화가 보인다 archived

- verdict: archived
- why: 자동으로 비운 뒤 대화에 저장되는 출력 줄이 한 줄 안내 대신 줄인 직전 대화(대화마다 앞 150자 + 끝 150자)를 담는다. 모드가 화면에만 그리는 글은 호스트 앱 밖에서는 보이지 않으므로, 다른 화면에도 보여야 하는 것은 저장 글에 넣는다. 호스트 화면의 전체 글과 다른 명령의 출력 줄은 바뀌지 않아야 한다.
- path delta: as planned — 다만 새 기억 자리 이름을 타입 목록에 넣는 한 줄이 더 들었다
- refs: scv/archive/20261126-wookiya1364-remote-last-talk/PLAN.md
- conversation: scv/conversations/20261125-214000-clear-real-app-fixes.md

## [2026-11-26 13:43] wookiya1364 — 자동 비우기 기준을 프로젝트 설정에 저장하고 칸의 글을 세 줄로 줄인다

- verdict: adopted
- why: 기준(%)과 끄기/켜기를 프로젝트의 scv_settings.json 에 저장하고 화면을 새로 읽을 때마다 거기서 읽는다(값 없으면 켜짐 · 50%). 지금은 컴퓨터 전체에 한 칸뿐이라 비운 뒤 50% 로 돌아온다고 사용자가 알림. 저장 자리와 글 모양은 사용자가 선택 창에서 고름.
- discarded alternatives: 기준(%)만 저장 — 끄기/켜기가 컴퓨터 한 칸에 남아 다른 세션이 바꾸면 같이 바뀜(사용자가 '둘 다 저장'을 고름) / 설명 한 줄 남기기 — 한 줄 더 길어짐(사용자가 '짧게 세 줄'을 고름) / 컴퓨터 보관 칸을 프로젝트별 칸으로 나누기 — 사용자가 설정 파일을 제안했고, 파일은 매번 다시 읽혀 원인과 무관하게 남음
- refs: scv/promote/20261126-wookiya1364-clear-mark-saved/PLAN.md
- conversation: scv/conversations/20261125-214000-clear-real-app-fixes.md

## [2026-11-26 13:55] wookiya1364 — 자동 비우기 기준을 프로젝트 설정에 저장하고 칸의 글을 세 줄로 줄인다 archived

- verdict: archived
- why: 대시보드의 자동 비우기 기준(%)과 끄기/켜기는 이제 프로젝트의 scv_settings.json 두 키(SCV_CLEAR_PERCENT · SCV_CLEAR_AUTO)가 기준이다 — 화면을 새로 읽을 때마다 거기서 읽고, 누르면 SCV 의 설정 쓰기 명령으로 차례로 쓴다. 설정 파일이 있는 프로젝트는 컴퓨터 보관 칸의 값을 더는 읽지 않는다(값 없으면 켜짐 · 50%). 50% 로 돌아오던 직접 원인은 확인하지 못했다 — 파일은 매번 다시 읽히므로 원인과 무관하게 남는다.
- path delta: 쓰기가 실패했을 때 컴퓨터 보관 칸에 쓰기로 계획했으나, 파일이 있는 프로젝트는 파일이 기준이라 그 값은 읽히지 않는다 — 알리기만 하고 다시 읽으면 파일의 값으로 돌아가게 바꿈. 시험은 scv-mods 저장소에서 직접 돌림(묶음 실행 도구는 이 저장소 기준이라 쓰지 않음).
- refs: scv/archive/20261126-wookiya1364-clear-mark-saved/PLAN.md
- conversation: scv/conversations/20261125-214000-clear-real-app-fixes.md

## [2026-11-26 14:43] wookiya1364 — 맞는 기어가 있어도 반복을 알린다

- verdict: adopted
- why: 실제 프로젝트에서 되풀이한 일(서버 배포 4번)은 낱말이 겹치는 기어 알림에 가려 새 기어 질문이 한 번도 나오지 않았고, 반복 알림 5번은 모두 진행을 묻는 말에 나가 모델이 말없이 넘어갔다(세션 기록과 요청 54개로 확인). 기어가 맞아도 지난 요청을 함께 보고 한 줄에 알리며, 일이 아닌 반복은 만들지 않음으로 적고, 묻지 않았으면 이유를 한 줄로 알리게 한다.
- discarded alternatives: 최소 길이를 18 → 24바이트로 올리기 — 진행 묻는 짧은 글은 빠지지만 짧은 일 요청(배포해 · 릴리스해 줘)의 반복도 같이 놓친다 / 진행을 묻는 낱말 목록으로 거르기 — 언어마다 목록이 필요하고 깨지기 쉽다 / 기어가 맞으면 지금처럼 반복을 보지 않기 — 비슷하지만 다른 기어가 새 기어 질문을 영영 가린다
- refs: scv/promote/20261126-wookiya1364-gear-notice-unmask/PLAN.md
- conversation: scv/conversations/20261125-214000-clear-real-app-fixes.md

## [2026-11-26 14:53] wookiya1364 — 맞는 기어가 있어도 반복을 알린다 archived

- verdict: archived
- why: 기어 알림은 이제 기어와 지난 요청을 늘 함께 보고, 둘 다 있으면 한 줄에 잇는다(기어 먼저). 반복 꼬리는 세 갈래다 — 같은 일이면 묻고, 일을 시키는 글이 아니면 묻지 않고 적어 두고, 묻지 않았으면 이유를 답 끝에 한 줄로 알린다. 기어만 맞는 턴의 글과 겹치지 않는 턴의 출력은 전과 같아야 한다. 앞 계획의 측정에는 기어 사전이 있는 프로젝트가 없어 '낱말이 겹치는 다른 기어가 반복을 가린다'가 드러나지 않았다.
- path delta: as planned
- refs: scv/archive/20261126-wookiya1364-gear-notice-unmask/PLAN.md
- conversation: scv/conversations/20261125-214000-clear-real-app-fixes.md

## [2026-11-27 10:44] wookiya1364 — SCV 창의 언어 설정 — 고른 언어로 창의 글 전부가 바뀐다

- verdict: adopted
- why: 창의 언어 칸이 프로젝트의 SCV 언어(SCV_LANG) 하나를 바꾼다 — 설정이 하나라 창의 글과 Claude 의 답이 함께 바뀐다. 지금 있는 한국어 글은 고치지 않고, 그린 글을 번역표로 바꾸는 단계 하나를 끝에 붙인다(지난 시험 265개를 고치지 않음).
- discarded alternatives: 창 전용 언어 설정을 따로 둠 — 설정이 둘이 되어 헷갈림(사용자 선택) / 브랜치 바로 아래 자리 — 매번 보는 컨텍스트 · 사용 한도 줄이 밀림(사용자 선택) / 기타 언어는 영어로만 보임 · 번역 파일을 직접 넣음 — '전부 그 언어로'를 못 채움(사용자 선택) / 글이 있는 자리마다 번역 함수를 부름 — 390줄과 시험 1,462줄을 고쳐야 하고 계산 함수가 숨은 언어 값을 읽게 됨
- refs: scv/promote/20261127-wookiya1364-dashboard-language-setting/PLAN.md
- conversation: scv/conversations/20261127-103800-dashboard-language-setting.md

## [2026-11-27 13:52] wookiya1364 — 비운 직후 할 일 목록이 다시 뜬다 — 대시보드가 짧은 글을 보내 Claude 가 목록 도구를 다시 부른다

- verdict: adopted
- why: 앱은 Claude 가 턴 안에서 목록 도구를 부를 때만 목록을 그린다(실험: 턴 밖 호출 2번은 성공했지만 화면에 안 그려짐, 턴 안 호출은 그려짐). 그래서 비운 직후 대시보드가 짧은 글로 턴을 시작해 Claude 가 목록을 다시 띄운다. 글은 SCV 의 자동 글 길로 보내 약 5초를 목표로 한다(포장의 태그 한 줄).
- discarded alternatives: 직전 대화 줄 안에 글로 된 목록 묶음 — 사용자가 버림(실시간으로 바뀌는 것이 안 보임). 턴 밖에서 대시보드가 목록 도구를 직접 부르기 — 화면에 그려지지 않음. SCV 본체에 이 글만의 지름길 — 1초쯤 더 줄지만 본체 릴리스 순서를 다 거쳐야 해서, 실제 시간을 측정한 뒤로 미룸.
- refs: scv/promote/20261127-wookiya1364-clear-repin-task-list/PLAN.md
- conversation: scv/conversations/20261127-111317-last-talk-now-doing.md

## [2026-11-27 20:54] wookiya1364 — SCV 창이 움직이고, 내 차례를 카드로 알리고, 두 일을 동시에 보인다 — 한 계획 17단계

- verdict: adopted
- why: 사용자가 움직임 · 내 차례 카드 · 두 일을 동시에(SCV 본체의 가르기와 합치기 + 창의 나란한 모습)를 한 계획으로 정함. 화면에 그릴 값을 내는 기능이 먼저 있어야 해서 본체 기능을 같은 계획에 넣음. 실제 앱에서 확인되지 않은 것 셋을 맨 앞 시험으로 두고, 안 되는 것이 나오면 그 묶음 앞에서 멈춤
- discarded alternatives: 작은 계획 둘로 나누기(움직임 → 내 차례 카드) — 권했으나 사용자가 한 계획을 고름 / 두 일을 동시에 를 따로 계획하기 — 권했으나 사용자가 이 계획에 넣기로 함 / 두 일을 동시에 의 화면만 먼저 만들기 — 진짜 값이 없어 견본 값으로 채우게 됨 / 에이전트의 대화 내용을 창에 흘려 보여 주기 — 지금 하는 일 한 줄로 대신함
- refs: scv/promote/20261127-wookiya1364-dashboard-motion-cards-two-jobs/PLAN.md
- conversation: scv/conversations/20261127-203122-animated-dashboard.md

## [2026-11-28 10:10] wookiya1364 — SCV 창이 움직이고, 내 차례를 카드로 알리고, 두 일을 동시에 보인다 archived

- verdict: archived
- why: SCV 창(대시보드 0.8.0)이 움직임으로 상태를 알리고(번지는 점 = 일하는 중, 내려가는 빛 = 단계 끝, 멈춤 = 내 차례), 열린 질문을 맨 위의 카드로 띄워 단추로 답하게 하고, 본체(0.106.0)가 목표가 다르고 고칠 파일이 겹치지 않는 두 일을 갈라 동시에 하게 한다(plan-link.sh split · join — 가를 때 적어 둔 확인 결과와 합친 뒤의 결과를 비교). 배운 것: 승낙받은 견본이 명세다(글만 보는 시험은 모습이 달라도 통과한다), 고치기 전에 계획의 지킬 것을 다시 읽는다, 셸에서 글을 줄마다 다시 지을 때는 덧붙이기로 붙인다. 깨지면 안 되는 것: 움직임을 끈 그림은 예전과 글자까지 같다, 멈추고 돌아오기(pause · resume · check-before · check-after)의 출력과 종료 코드, 같은 파일을 고치는 두 일은 가르지 않는다
- path delta: 17단계로 세웠으나 25단계로 끝남: 실제 창을 본 사용자가 두 일 화면이 승낙한 견본과 다르다고 해 18 ~ 21단계(견본대로 다시 그림 · 카드 정리 · 실제 창 확인)를, 선과 꼭짓점 · 이름표 · 두 칸의 단계 누르기를 알려 22 ~ 24단계를 더했고, 계획 끝의 속도 검사에 걸린 합침 기록 함수를 25단계에서 고쳤다. 움직임은 SMIL 이 아니라 CSS 로 그렸다(1단계의 실제 창 시험에서 SMIL 의 빛이 그려지지 않음)
- refs: scv/archive/20261127-wookiya1364-dashboard-motion-cards-two-jobs/PLAN.md
- conversation: scv/conversations/20261127-203122-animated-dashboard.md

## [2026-11-28 14:43] wookiya1364 — 멈춤도 그림으로 — 하던 계획을 멈추고 새 계획을 먼저 할 때 SCV 창에 두 계획의 관계가 보인다

- verdict: adopted
- why: 멈춤은 글 한 줄뿐이라 새 계획이 따로 만들어지고 끝난 것처럼 보였다(사용자가 다른 프로젝트에서 겪음). 멈춘 단계에 먼저 하는 계획을 상자로 붙이고 나온 곳 · 돌아갈 곳을 보이며, 그 줄은 누르면 그 계획으로 옮겨 가는 버튼으로 한다.
- discarded alternatives: 지금대로 둠(글 한 줄) — 사용자가 고르지 않음 / 멈춤 대신 가르기를 먼저 하게 규칙을 바꿈 — 새 일의 결과를 기다려야 하는 경우는 여전히 멈춤이라 그림이 안 나옴 / 본체가 보류 줄에 시각을 적게 고침 — 본체를 안 바꾸기로 해 날짜로 보임
- refs: scv/promote/20261128-wookiya1364-pause-relation-view/PLAN.md
- conversation: scv/conversations/20261127-203122-animated-dashboard.md

## [2026-11-29 20:41] wookiya1364 — 요구사항과 검증만 사람이 — 한 번 묻고 끝까지 가서, 정리된 채로 검증을 받는다

- verdict: adopted
- why: 다른 세션의 기록에서 작은 요청이 229분 걸린 까닭의 대부분이 모델이 보탠 큰 측정이었고(규칙이 더한 시간 약 6분), 3일에 질문 56번, '처음 · 끝만 묻기'를 읽는 코드는 두 곳뿐, 안 쓰는 코드 검사는 없었음. 사용자가 선택 창에서 검증 직전까지 · 작은 길 · 이번 계획이 만든 것만 지움 · 모든 프로젝트 기본을 고름
- discarded alternatives: 밖으로 나가는 일까지 묻지 않고 하기(되돌리기 어려운 일을 확인 없이 하게 됨) · 기록은 그대로 두고 일만 작게(작은 요청의 계획 만들기가 줄지 않음) · 고친 파일 안의 예전 죽은 코드까지 지우기 · 저장소 전체 지우기(계획과 상관없는 파일이 바뀜) · 이 컴퓨터만 먼저 켜기
- refs: scv/promote/20261129-wookiya1364-one-shot-loop/PLAN.md
- conversation: scv/conversations/20261127-203122-animated-dashboard.md

## [2026-11-30 00:25] wookiya1364 — 요구사항과 검증만 사람이 archived

- verdict: archived
- why: 사람이 하는 일이 요구사항 정하기 · 계획 확인 · 끝 검증 셋이 됐다(본체 0.107.0). 묻기 방식의 기본이 '처음 · 끝만'이고 일하는 중의 질문은 한 번 거절된다. 작은 일은 계획 파일 없이 한 줄 기록으로 끝나고(파일 3개 · 40줄 한도), 질문만 하는 턴은 바로 답한다. 계획을 끝낼 때 이번 일이 안 쓰게 만든 코드 · 없는 함수를 부르는 시험 · 코드와 다른 함수 사전이 남으면 보관이 거절된다. 배운 것: 요구사항 확인과 계획 확인은 다른 것이다, 기본값을 바꿀 때 저장된 예전 기본값은 새 값 이름으로 가른다, 도구 호출 목록만 보고 결과를 말하지 않고 남은 파일을 읽는다
- path delta: 13단계 그대로 끝났으나 5단계의 내용이 바뀜 — 처음에는 "요구사항을 확인받았으면 계획은 다시 보여 주지 않는다"로 썼다가, 사용자가 계획을 먼저 보여 달라고 바로잡아 "계획은 항상 먼저 보여 주고 확인받는다"로 고침. 전후 비교(13단계)에서 작은 길의 명령이 도움말 규약과 구현 규약에 없는 것을 찾아 적었고, 안 쓰는 코드 검사가 한 번에 CPU 375초를 쓰는 것을 찾아 한 번 훑는 방식으로 고쳤고(8초), 턴 끝 재는 검사가 잡은 정정 안내 함수의 하위 셸 호출을 고쳤다. 등록의 두 줄은 거절이 아니라 알림으로 둠(가벼운 루프와 예전 제출이 깨지지 않게)
- refs: scv/archive/20261129-wookiya1364-one-shot-loop/PLAN.md
- conversation: scv/conversations/20261127-203122-animated-dashboard.md

## [2026-11-30 10:06] wookiya1364 — SCV 창이 실제 하는 일을 보인다 — 확인 필요 표시 · 지금 하는 계획 띠 · 붙은 일 구분

- verdict: adopted
- why: 창은 받은 신호를 그대로 보여서 끝 신호가 빠지면 끝난 단계가 진행 중 · 막힘으로 남는다(다른 프로젝트에서 네 줄 가운데 세 줄이 실제와 달랐다). 창이 소식이 끊긴 단계를 확인 필요로 보이고 Claude 가 바로잡게 하며, 지금 하는 계획을 맨 위 띠로 보인다.
- discarded alternatives: 창이 끝난 것으로 보이는 단계를 스스로 완료로 바꾸기 — 추측으로 끝을 적게 되어 버림 / 창 모드만 고치고 본체 규칙은 두기 — 끝난 계획에 새 요청이 계속 붙는 원인이 남아 버림 / 계획 고르는 상자 안의 글자를 빛나게 하기 — 상자는 앱이 그려 할 수 없음
- refs: scv/promote/20261130-wookiya1364-pane-shows-real-work/PLAN.md
- conversation: scv/conversations/20261127-203122-animated-dashboard.md

## [2026-11-30 10:51] wookiya1364 — SCV 창이 실제 하는 일을 보인다 archived

- verdict: archived
- why: SCV 창이 소식이 끊긴 단계를 확인 필요로 보이고 Claude 에게 한 줄로 알린다. 진행 중 줄에 마지막 신호의 시각과 메모가, 맨 위에 지금 하는 계획의 띠와 가기 버튼이 보이고, 계획 상자는 지금 하는 계획부터 상태 순으로 우리말로 보인다. 원래 계획과 끝에 붙은 단계 사이에 줄이 그어지고, 본체는 마지막 단계가 끝난 계획에 단계 붙이기를 거절한다(0.108.0). 모드 시험 362개 가운데 실패 0개.
- path delta: 11단계 그대로 끝남. 줄 아래 글에서 지난 시간은 빼고 띠에만 둠(시안대로) · 가르는 줄에 짧은 점선을 더함(상자의 한쪽 테두리를 그릴 수 없어 글자로 그림) · 끝 신호에 증거가 필요해 끝난 일을 시작 신호의 메모로 적는 버릇이 원인의 하나임을 찾았으나 증거 규칙은 그대로 둠 · 실제 앱의 창 확인은 사용자의 끝 선택에 따라 뒤로 남김
- refs: scv/archive/20261130-wookiya1364-pane-shows-real-work/PLAN.md
- conversation: scv/conversations/20261127-203122-animated-dashboard.md

## [2026-11-30 13:52] wookiya1364 — 도움말은 모델별 재작성만 — 대화 기록은 프로그램이 쓰고 첫 설치는 scv:install

- verdict: adopted
- why: 30턴 측정에서 비용은 대화 갈래가 아니라 본문 다시 읽기(7.1 KB) · 기록 손으로 쓰기(5.2 KB) · 호출 5번에서 나왔다. 기록을 턴 끝 프로그램이 쓰면 '도움말 먼저' 규칙의 이유가 없어져 도움말을 재작성만 남길 수 있다.
- discarded alternatives: 모델이 계속 기록(절약 35%뿐이고 건너뛰면 기록이 끊겨 규칙을 못 없앰) · 대화 기록 없앰(비운 뒤 이어받기가 지난 대화를 잃음) · 지난 작업 찾기 명령 scv:find(599턴에서 찾기 방식 1번, 보관 폴더를 직접 본 턴 119번 — 필요 없음) · 첫 코드 쓰기에서 계획 없으면 막기(작은 수정까지 막아 번거로움 — 안내 한 줄로 부족할 때의 다음 수단)
- refs: scv/promote/20261130-wookiya1364-help-rewrite-only/PLAN.md
- conversation: scv/conversations/20261127-203122-animated-dashboard.md

## [2026-11-30 14:01] wookiya1364 — SCV 창의 기어 칸 — 실행 흐름을 움직임으로 · 기어 지우기 · 멈춘 실행 알림 바로잡기 · 접기

- verdict: adopted
- why: 기어가 도는 동안 어느 톱니가 도는지 보여야 사람이 바로 이해한다(사용자). '확인 기다림'이 남는 원인은 거절 · 잊은 실행의 폴더가 지워지지 않는 것 — 거절하면 끝내고 24시간 뒤 치우고 같은 기어의 새 실행이 옛 멈춤을 버린다. 도움말 계획과 한 묶음(20261130-lighter-turns-and-gear-pane)으로 함께 간다.
- discarded alternatives: 도움말 계획과 한 파일로 합치기(둘 다 끝나야 내보낼 수 있음 — 사용자가 한 묶음 · 두 계획을 고름) · 자동으로 치우지 않고 버리기 버튼만(오래된 알림이 저절로 사라지지 않음) · 기본을 접힌 모습으로(지금 보이던 목록이 숨음) · 톱니 지우기(다른 기어가 쓰는지 가리기가 더 어렵고 요청에 없음)
- refs: scv/promote/20261130-wookiya1364-gear-pane-flow-delete-fold/PLAN.md
- conversation: scv/conversations/20261127-203122-animated-dashboard.md

## [2026-11-30 15:32] wookiya1364 — SCV 창의 기어 칸 — 실행 흐름을 움직임으로 · 기어 지우기 · 멈춘 실행 알림 바로잡기 · 접기 archived

- verdict: archived
- why: 멈춘 기어 실행에 끝을 더했다: 거절하면 끝냄 · 하루 뒤 치움 · 같은 기어의 새 실행이 옛 멈춤을 버림 · 돌리던 프로세스가 없으면 바로 치움. 본체가 지금 도는 단계를 적어 창이 톱니 한 줄과 움직임으로 흐름을 그린다. 창에서 기어를 지우고 칸을 접는다. 지켜야 할 것: 버리기 · 치우기는 실행을 돌리지 않는 쪽으로만 움직이고, 밖으로 나가는 톱니는 '실행' 답 없이는 돌지 않는다. 실제 앱의 창에서는 보지 않고 보관했다(사용자가 그림으로 충분하다고 고름).
- path delta: 묶음 표시(epic)를 꼬리표로 바꿈 — 그 표시가 있으면 PR 이 develop 이 아닌 새 묶음 가지로 간다. 지난 움직임의 틱이 창에 없어 0.5초 시계를 새로 둠. 계획에 없던 것: 죽은 실행을 프로세스 번호로 가려 치움(창이 멈춘 실행의 폴더가 하루 동안 기어 지우기를 막는 것을 구현 중 발견). 계획의 거울 창 문장은 지금 동작을 잘못 읽은 것이라 바로잡음. 병렬 묶음은 쓰지 않음(창 쪽 변경이 한 파일에 몰림).
- refs: scv/archive/20261130-wookiya1364-gear-pane-flow-delete-fold/PLAN.md
- conversation: scv/conversations/20261127-203122-animated-dashboard.md

## [2026-11-30 23:18] wookiya1364 — 도움말은 모델별 재작성만 — 대화 기록은 프로그램이 쓰고 첫 설치는 scv:install archived

- verdict: archived
- why: 턴마다의 준비를 재작성 등록 하나로 줄였다: 대화 기록은 턴 끝 훅이 쓰고, 도움말은 재작성만 하고, 첫 설치는 새 명령 install 이 한다. 같은 요청 6개(새 대화의 첫 턴)에서 준비 호출 중앙값 9 → 4, 가이드를 뺀 분량 55.4 → 4.2 KB, 되돌려진 등록 8 → 0. 실제 세션에서 가이드를 이미 읽은 턴은 준비 1번이고, 턴 블록 24개가 모델의 기록 명령 없이 적혀 비운 뒤에도 같은 파일에 이어졌다.
- path delta: 10단계의 전후 비교가 문제 둘을 드러내 단계 둘을 더했다: 가이드를 읽기 전에 요청을 다시 쓰는 것(11단계 — 턴 시작 글에 가이드 안내) · 첫 등록이 되돌려지는 것(12단계 — 안내의 보기 글). 12단계의 글로 등록 블록이 857 → 1,013바이트가 되어 분량 한도를 880 → 1,020으로 올렸다. 끝 조건의 하루 쓰기는 하지 않고, 사용자가 한 세션(약 한 시간 반)의 확인을 보고 끝난 것으로 보기로 했다. 준비 호출 2번 이하라는 목표는 가이드를 이미 읽은 턴에서만 닿는다.
- refs: scv/archive/20261130-wookiya1364-help-rewrite-only/PLAN.md
- conversation: scv/conversations/20261130-173417-feat-help-rewrite-only.md

## [2026-12-01 08:15] wookiya1364 — 가이드 읽음은 읽은 증거로 정한다 — 읽지 않은 표시 · 등록을 거절하고 가려진 안내를 고친다

- verdict: adopted
- why: 읽음의 근거를 표시 명령에서 읽은 증거(가이드 파일을 든 호출의 결과 글이 파일 크기의 90% 이상)로 바꾼다. 실제 세션에서 모델이 가이드 출력을 버리고 표시만 해 세 턴을 가이드 없이 일했다.
- discarded alternatives: 표시 명령 앞에 파일 읽기 도구 호출이 있는지만 보기 — 셸로 읽는 호출 25번을 못 받는다 / 등록 결과의 마지막 줄만 바꾸기 — 읽지 않고 등록하는 턴이 그대로 통과한다 / 그대로 두기 — 요약 뒤 대화가 내내 가이드 없이 돈다
- refs: scv/promote/20261201-wookiya1364-guide-read-proof/PLAN.md
- conversation: scv/conversations/20261130-173417-feat-help-rewrite-only.md

## [2026-12-01 08:49] wookiya1364 — 가이드 읽음은 읽은 증거로 정한다 — 읽지 않은 표시 · 등록을 거절하고 가려진 안내를 고친다 archived

- verdict: archived
- why: 가이드 읽음의 근거를 표시 명령에서 읽은 증거(가이드 파일을 든 호출의 결과 글이 파일 크기의 90% 이상, 요약 경계 뒤)로 바꿨다. 읽지 않은 표시 · 등록은 거절하고 마지막 한 줄에 읽을 파일을 적는다. 배운 것: 읽었다는 말은 근거가 못 된다 — 호스트가 적는 결과 글의 크기를 본다. 앞으로 깨지면 안 되는 것: 대화 기록을 못 읽는 호스트는 거절 없이 옛 방식, 읽은 턴의 호출 수와 출력은 그대로.
- path delta: 시험을 먼저 쓰지 않고 실제 기록 두 개로 판정을 먼저 확인한 뒤 시험을 썼다(새 시험이 고치기 전 코드에서 12개 실패함은 뒤에 따로 확인). 계획에 없던 것 둘: 읽음 표시가 세션 자리를 고르게 함(대화 기록을 찾으려면 필요했다), 거절 글에 '같은 호출에서 이미 읽었으면 다시 읽지 말라'를 더함. 결과 줄이 늦게 적히는지는 한 번 확인했고 0.5초 뒤 다시 보기는 남겼다.
- refs: scv/archive/20261201-wookiya1364-guide-read-proof/PLAN.md
- conversation: scv/conversations/20261130-173417-feat-help-rewrite-only.md

## [2026-12-01 11:17] wookiya1364 — 비운 뒤에도 방금 대화를 기억하고 하던 일을 이어 간다

- verdict: adopted
- why: 비운 뒤 실을 기록은 턴 끝 훅이 방금까지 적던 것부터 고르고, 마지막 턴을 맨 위에 두고 전체를 앱이 자르는 길이 아래로 싣는다. 비운 직후 SCV 창의 글은 목록을 다시 띄운 뒤 끝나지 않은 단계를 묻지 않고 이어 하게 한다 — 릴리스도 남은 단계면 한다(사용자 결정 2026-12-01, 모든 프로젝트).
- discarded alternatives: 기억만 고치고 비운 뒤에는 지금처럼 멈춤 — 사용자가 '왜 멈추려고하냐'로 거절. 되돌릴 수 없는 일은 비운 뒤 다시 묻기 — 같은 까닭으로 거절. 기록 전체를 싣기 — 앱이 약 1만 자에서 자르고 방금 비운 컨텍스트가 다시 참. 모델에게 파일을 읽으라고 시키기 — 읽지 않고 넘어간 실제 사례가 있어 글이 바로 닿는 쪽을 고름.
- refs: scv/promote/20261201-wookiya1364-after-clear-continue-remember/PLAN.md
- conversation: scv/conversations/20261130-173417-feat-help-rewrite-only.md

## [2026-12-01 11:46] wookiya1364 — 비운 뒤에도 방금 대화를 기억하고 하던 일을 이어 간다 archived

- verdict: archived
- why: 세션을 시작할 때 싣는 글은 방금까지 적던 기록을 먼저 고르고, 마지막 턴을 맨 위에 두고, 전체를 9,000자 아래로 싣는다(앱은 10,000자에서 자른다 — 실제 실행으로 잰 값). 비운 직후 SCV 창의 글은 끝나지 않은 단계가 있으면 묻지 않고 이어 하게 하고 없으면 다음 할 일을 알리게 한다. 실제 비우기 한 번에서 실린 글 8,736자 · 마지막 턴 맨 위 · 방금 기록을 확인했다. 앞으로 깨지면 안 되는 것: 세션 시작 글 전체가 한도를 넘지 않는다, 턴마다 싣는 글은 늘지 않는다.
- path delta: 실제 비우기 확인(9단계)은 고친 파일을 설치본에 덧씌워서 했고, 그때 SCV 창은 옛 글을 보냈다(앱이 mod 를 다시 읽기 전) — 새 글은 mod 시험으로만 확인하고 릴리스 뒤 첫 비우기에서 본다. 마무리 검사에서 틀 지문 값을 다시 계산했다(계획에 없던 한 줄). 그림 문서는 만들지 않았다.
- refs: scv/archive/20261201-wookiya1364-after-clear-continue-remember/PLAN.md
- conversation: scv/conversations/20261130-173417-feat-help-rewrite-only.md

## [2026-12-01 14:05] wookiya1364 — 비운 뒤에도 직전 대화의 그림이 다시 보인다

- verdict: adopted
- why: 대시보드가 직전 대화를 글로만 적어 두어 비운 뒤 그림이 사라진다. 그림을 그릴 때 내용을 적어 두었다가 비운 직후 가장 새 2개를 대화창에 다시 그린다 — 사용자가 2026-12-01 에 방법(대화창에 다시 그림)과 개수(가장 새 2개)를 골랐다.
- discarded alternatives: 파일로 저장해 직전 대화 줄에 링크를 붙이기 — 기다림 0초지만 대화창에 바로 보이지 않아 고르지 않음 / 가장 새 하나만 다시 그리고 나머지는 링크 — 같은 이유 / 직전 대화 3개의 그림 전부 — 그림 6개면 약 2~4분 기다려서 고르지 않음
- refs: scv/promote/20261201-wookiya1364-clear-reshow-visuals/PLAN.md
- conversation: scv/conversations/20261130-173417-feat-help-rewrite-only.md

## [2026-12-01 15:21] wookiya1364 — SCV 창에 버전 줄 · 업데이트 버튼 · 갱신 버튼을 둔다

- verdict: adopted
- why: 업데이트와 갱신을 매번 치지 않게 창의 버튼으로 옮긴다. 버전 줄은 scv · panel 둘 다 보이고, 업데이트는 끝나면 갱신으로 이어 간다. 엔진이 모드의 /reload-plugins 를 막아서(실험으로 측정) 갱신은 직접 시도 후 거절되면 입력 칸에 채워 넣고 Enter 를 알린다.
- discarded alternatives: 갱신 버튼을 빼는 길 — 사용자가 꼭 있어야 한다고 함 / 직접 될 때만 두는 길 — 막히면 버튼이 사라져 Enter 한 번의 이득도 잃음 / 엔진이 막은 것을 키 입력 흉내로 돌아가는 길 — 일부러 둔 장치라 쓰지 않음 / 스피너 옆 단계 표시 · 테마 소리 — 사용자가 고르지 않음
- refs: scv/promote/20261201-wookiya1364-pane-version-update-reload/PLAN.md
- conversation: scv/conversations/20261130-173417-feat-help-rewrite-only.md

## [2026-12-01 16:11] wookiya1364 — SCV 창에 서브에이전트를 눈에 띄게 보인다 — 에이전트 칸과 시작 · 끝 알림

- verdict: adopted
- why: 서브에이전트가 시작돼도 창에 흐린 글 한 줄뿐이라 무엇이 도는지 알기 어렵다. 단계 흐름 위의 에이전트 칸(일 이름 · 종류 · 모델 · 어느 단계 · 도구 · 시간)과 시작 · 끝 알림으로 보인다. 어느 단계의 일인지는 엔진이 알려 주지 않아 시작될 때 진행 중이던 단계로 적는다(추정).
- discarded alternatives: 예시 B(단계 흐름의 각 단계 아래에 에이전트를 가지로 붙임) — 어느 단계의 일인지가 추정이라 흐름 자체에 붙이면 틀렸을 때 더 헷갈린다. 사용자가 A+C 를 골랐다 / 에이전트를 멈추는 버튼 — 요청에 없다
- refs: scv/promote/20261201-wookiya1364-pane-subagent-card-toasts/PLAN.md
- conversation: scv/conversations/20261130-173417-feat-help-rewrite-only.md

## [2026-12-01 22:46] wookiya1364 — 기어 하나만 확인 없이 끝까지 돈다 — 기어 글의 confirm: none 한 줄

- verdict: adopted
- why: 배포 기어가 네 단계 모두 밖으로 나가는 단계라 부를 때마다 네 번 확인을 받았다(사용자: 매번 확인받는 것이 지겹다). 기어 글 맨 위에 confirm: none 한 줄이 있으면 직접 부른 그 기어만 밖으로 나가는 단계에서 멈추지 않는다. 건너뛴 단계마다 알림 한 줄, 목록 · 사전 · 검사 · 창에 '확인 없이' 표시. 판단 단계의 멈춤과 위험한 명령 검사는 그대로.
- discarded alternatives: 처음 한 번 허락받고 내용이 바뀌면 다시 묻기 — 추천했으나 사용자가 고르지 않음(줄만 적으면 꺼지는 쪽을 고름) / 표시를 effect 로 낮추기 — 위험한 명령 검사가 막고, 명령을 바꿔 써서 피하는 것은 검사를 돌아가는 일 / 모든 기어의 확인을 끄는 설정 — 2026-11-29 에 밖으로 나가는 일까지 묻지 않고 하기를 버린 결정과 부딪침
- refs: scv/promote/20261201-wookiya1364-gear-confirm-none-switch/PLAN.md
- conversation: scv/conversations/20261130-173417-feat-help-rewrite-only.md

## [2026-12-01 23:06] wookiya1364 — 기어 하나만 확인 없이 끝까지 돈다 — 기어 글의 confirm: none 한 줄 archived

- verdict: archived
- why: 기어 글 맨 위에 confirm: none 이 있으면 직접 부른 그 기어만 밖으로 표시 톱니 앞에서 멈추지 않는다(판정은 순수 함수 scv_gear_confirm_switch · scv_gear_step_mode). 건너뛴 단계마다 GEAR_NO_CONFIRM 한 줄, 목록 · 사전 · 검사 · 창에 표시. 지킬 것: 값은 none 만, 줄이 없는 기어의 동작과 사전 줄은 그대로, 판단 단계의 멈춤과 위험한 명령 검사는 그대로, 안쪽 기어의 줄은 번지지 않는다. 다른 세션이 전한 요청이라 이 세션의 사용자에게 방식을 먼저 물었고, 사용자는 허락 절차 없는 쪽을 골랐다.
- path delta: 창은 기어 글이 아니라 사전의 줄 끝 칸(confirm=none)을 읽는다 — 창이 이미 사전을 읽고 있어 파일 읽기가 하나 줄어든다. 새 판 내기와 요청한 세션에 알림은 단계에서 빼 보관 뒤로 옮겼다(코드 PR 에는 보관된 계획이 있어야 한다).
- refs: scv/archive/20261201-wookiya1364-gear-confirm-none-switch/PLAN.md
- conversation: scv/conversations/20261130-173417-feat-help-rewrite-only.md

## [2026-12-02 11:10] wookiya1364 — 대화를 비운 뒤에도 편집 허가가 이어진다 — 앞 세션의 허가 기록을 이어받는다

- verdict: adopted
- why: 허가 기록이 세션 번호에 묶여 비운 뒤 첫 편집이 거절됐다(실제 세션 2번). 호스트가 대화 기록 머리에 적는 앞 세션 번호로 앞 세션의 허가를 이어받는다 — 새 훅 연결이 필요 없고 앞 세션이 정확히 가려진다.
- discarded alternatives: 같은 프로젝트의 가장 새 허가를 쓰기 — 다른 세션의 허가가 열어 줄 수 있어 버림 / 세션 끝 훅을 새로 연결해 넘겨주기 — 래퍼 둘의 훅 연결을 바꿔야 해서 버림
- refs: scv/promote/20261202-wookiya1364-clear-keeps-edit-permit/PLAN.md
- conversation: scv/conversations/20261130-173417-feat-help-rewrite-only.md

## [2026-12-02 11:11] wookiya1364 — 대화를 비운 뒤에도 편집 허가가 이어진다 — 앞 세션의 허가 기록을 이어받는다 archived

- verdict: archived
- why: 세 단계를 끝냈다. 새 시험 7개(고치기 전 실패 4개 → 통과 7개)와 편집 검사를 쓰는 시험 27개가 통과했다. 실제 앱에서 비운 뒤의 편집은 아직 보지 않았다.
- refs: scv/archive/20261202-wookiya1364-clear-keeps-edit-permit/PLAN.md

## [2026-12-06 14:19] wookiya1364 — PR 을 만들기 전에 저장소가 정한 검사가 스스로 돈다 — 본체는 바깥층 시험

- verdict: adopted
- why: 바깥층 시험이 PR 을 올린 뒤에야 실패한 일이 여섯 번 되풀이됐다. 기억에 맡기지 않고 PR 도구와 release-ci 기어가 같은 검사 스크립트를 부르게 한다. 설정에 명령을 적은 저장소에서만 돈다.
- discarded alternatives: tests/run.sh 가 있으면 어디서나 돌기 — 같은 이름의 파일을 가진 다른 프로젝트에서 뜻밖에 돈다 / tests/run.sh 를 차례로 그대로 부르기 — 이 맥에서 177~193초(겹쳐서 54초) / test-turn-cost.sh 를 그대로 두기 — 낡은 jq 가 있는 이 맥에서 모든 PR 이 막힌다
- refs: scv/promote/20261206-wookiya1364-pr-precheck-outer-tests/PLAN.md

## [2026-12-06 14:49] wookiya1364 — PR 을 만들기 전에 저장소가 정한 검사가 스스로 돈다 — 본체는 바깥층 시험 archived

- verdict: archived
- why: PR 도구와 릴리스 전 빠른 검사가 같은 검사 스크립트를 부른다. 설정 SCV_PR_PRECHECK 에 명령을 적은 저장소에서만 돌고, 실패하면 실패한 시험 이름과 실패 줄을 보이고 PR 을 만들지 않는다. 같은 내용으로 통과한 검사는 다시 돌지 않는다. 앞으로 깨지면 안 되는 것: 설정이 없는 저장소에서는 아무 글도 내지 않고 지나간다. 템플릿 파일을 바꾸면 템플릿 지문을 다시 뜬다(기어가 실제로 잡았다).
- path delta: 명령의 빈칸을 다듬는 단계를 따로 만들지 않았다 — 같은 일을 하는 함수가 이미 있어 중복 검사에 걸리므로 판단 함수가 빈칸뿐인 명령을 빈 것으로 본다. 계획에 없던 것 둘: 통과 기록 자리를 내는 도우미, 템플릿 지문 다시 뜨기. 나머지는 계획대로.
- refs: scv/archive/20261206-wookiya1364-pr-precheck-outer-tests/PLAN.md

## [2026-12-17 21:48] wookiya1364 — 지휘 칸은 실제로 일어난 일을 보여 준다 — 계획 없이 맡긴 에이전트도 허가를 받는다

- verdict: adopted
- why: 끝난 일이 끝내지 못함으로 남고 이어 시킨 말과 뒤의 명령이 보이지 않았다. 지휘 기록이 한 번 맡기고 한 번 끝나는 일만 적어서다. 이어 시킨 말과 매번의 끝을 적고, 계획의 끝남을 함께 본다. 계획 없이 맡긴 에이전트의 푸시 · 삭제도 허가를 받게 한다
- discarded alternatives: 끝내지 못함 카드를 시간으로만 내리기 — 정말 남은 일도 사라진다. 끝난 임시 일을 모두 남기기 — 새 계획을 만들지 않은 작은 일까지 쌓인다. 임시 일의 명령은 지금처럼 막지 않기 — 짐작이 정확해질수록 허가 없이 지나가는 세션이 는다
- refs: scv/promote/20261217-wookiya1364-lead-pane-shows-what-happened/PLAN.md
- conversation: scv/conversations/20261130-173417-feat-help-rewrite-only.md

## [2026-12-17 22:04] wookiya1364 — 자기 임시 폴더의 삭제는 허가 없이 — 지휘 칸의 고침은 릴리스를 기다리지 않는다

- verdict: adopted
- why: 계획 없이 맡긴 에이전트가 자기 임시 폴더를 치울 때까지 묻는 것은 사람의 시간만 쓴다. 지울 곳을 실제 자리로 풀어 모두 임시 폴더 안의 자기 것일 때만 지나가고, 변수 · 별표 · 링크 · 윗 폴더로 밖을 가리키거나 풀 수 없으면 허가를 받는다. 푸시와 다른 곳의 삭제는 그대로 허가를 받는다. 구현은 릴리스에 올라간 커밋에서 새 가지로 바로 시작한다
- discarded alternatives: 임시 폴더의 삭제도 허가를 받기 — 앞의 계획대로면 치울 때마다 멈춘다. 글자가 임시 폴더로 시작하면 모두 지나가기 — 윗 폴더와 링크로 밖을 지울 수 있다. 릴리스가 끝난 뒤 시작하기 — 가지를 나누면 섞이지 않아 기다릴 까닭이 없다
- refs: scv/promote/20261217-wookiya1364-lead-pane-shows-what-happened/PLAN.md
- conversation: scv/conversations/20261130-173417-feat-help-rewrite-only.md

## [2026-12-17 22:46] wookiya1364 — 대시보드는 치면 그려지고, 못 그리면 이유를 말하고, 바뀐 것이 없으면 쉰다

- verdict: adopted
- why: 빈 창의 원인을 확정하지 못해, 어느 쪽이 원인이어도 듣는 세 가지를 함께 고친다 — 명령을 치면 새로 그리기, 못 그렸으면 이유 보이기, 바뀌지 않은 계획은 다시 읽지 않기. 사용자가 세 가지 다 고치기를 골랐다.
- discarded alternatives: 새로 그리기만 고치기 — 원인 추정이 틀리면 아무것도 나아지지 않는다 / 새로 고침 간격을 늘리기 — 바뀐 계획이 늦게 보인다
- refs: scv/promote/20261217-wookiya1364-pane-draws-and-rests/PLAN.md
- conversation: scv/conversations/20261130-173417-feat-help-rewrite-only.md

## [2026-12-18 08:50] wookiya1364 — 읽은 가이드는 읽음으로 세고, 시험은 헛되이 실패하지 않는다 archived

- verdict: archived
- why: 읽었다는 증거를 파일 이름과 크기가 아니라 받은 글로 센다 — 실제 기록의 잘못된 거절 101번이 0번이 됐고 정당한 거절 110번은 그대로다. 파이프 끝의 grep -q 는 본체의 시험 115줄과 제품 39줄에서 없앴고, 다시 들어오면 test-pipe-grep 이 실패한다. 0.129.0 으로 나왔다(2026-12-18). 릴리스가 네 번 멈추며 배운 것: 시간을 재는 새 시험은 정해진 시계로 재고, 같은 모양을 없앨 때는 래퍼의 자체 파일도 범위에 넣고, 맥에서 통과한 것은 리눅스의 증거가 아니다
- path delta: 일곱 단계는 계획대로 갔다. 계획에 없던 일 넷을 더했다 — 맥 기본 셸에서만 실패하던 시험 2개(사용자가 고름), 재는 검사의 흔들림 확인, 한도에 가깝던 시간 시험 4개의 다시 재기, Codex 래퍼 자체 시험 2개. 뒤의 셋은 릴리스가 그 자리에서 멈춰서 고쳤다
- refs: scv/archive/20261217-wookiya1364-guide-read-and-pipe-checks/PLAN.md
- conversation: scv/conversations/20261130-173417-feat-help-rewrite-only.md

## [2026-12-18 10:17] wookiya1364 — 지휘 칸은 실제로 일어난 일을 보여 준다 — 계획 없이 맡긴 에이전트도 허가를 받는다 archived

- verdict: archived
- why: 지휘 기록이 한 번 맡기고 한 번 끝난다는 전제를 버렸다 — 이어 시킨 말과 매번의 끝을 새 줄로 덧붙이고, 창은 계획이 끝났는지를 함께 본다. 그날의 기록으로 그린 그림에서 끝내지 못함 카드 1 → 0, 이어 시킨 말 0 → 4, 뒤에서 도는 명령 0 → 1. 계획 없이 맡긴 에이전트의 푸시 · PR · 릴리스 · 삭제도 허가를 받고, 자기 임시 폴더의 삭제만 그냥 지나간다. 본체 0.130.0 · scv-dashboard 0.39.0 으로 나왔다(2026-12-18). 실제 앱의 지휘 칸은 사람이 아직 보지 않았다 — 그 확인은 열려 있다. 지휘 기록의 줄은 덧붙이기만 한다는 약속은 계속 지킨다.
- path delta: 여덟 단계는 계획대로 갔다. 계획에 없던 일 셋을 더했다 — 결과를 말하고 끝난 에이전트에게도 나오던 '끝 보고 없이 두 번 끝났다' 안내(9단계로 더함), 속도 검사가 잡아낸 새 함수 하나(줄이 늘면 시간이 지나치게 늘던 것), 그리고 0.129.0 의 릴리스를 멈춘 두 가지를 같은 릴리스에 넣은 것(자동 합치기가 GitHub 서버의 잠깐 오류에 다시 시도, 두 래퍼 자체 파일의 끊긴 파이프 42곳).
- refs: scv/archive/20261217-wookiya1364-lead-pane-shows-what-happened/PLAN.md
- conversation: scv/conversations/20261130-173417-feat-help-rewrite-only.md

## [2026-12-18 10:17] wookiya1364 — 대시보드는 치면 그려지고, 못 그리면 이유를 말하고, 바뀐 것이 없으면 쉰다 archived

- verdict: archived
- why: 대시보드가 '자리를 잡았다'와 '그려졌다'를 가르게 했다 — 명령을 치거나 화면이 붙으면 새로 그리고 본 대로 답하며, 실패하면 창에 이유와 다시 그리기 단추가 보인다. 바뀌지 않은 계획은 읽지도 풀지도 쓰지도 않는다: 엔진을 붙잡은 시간이 보이고 일하는 중 31.4% → 10.4%, 보이고 쉬는 중 10.5% → 3.9%. scv-dashboard 0.39.0 으로 나왔고 릴리스 실행의 전체 시험 758개가 통과했다(2026-12-18). 그때 창이 비었던 원인은 확정하지 못했고, 실제 앱의 창은 사람이 아직 보지 않았다 — 그 확인은 열려 있다.
- path delta: 여섯 단계는 계획대로 갔다. 맥이 바쁠 때 먼저 잰 값이 덜 줄어(0.34 ~ 0.70배) 큰 값을 여러 번 꺼내는 곳을 더 고치고 다시 쟀다. 릴리스는 따로 내지 않고 지휘 칸의 고침과 한 판(0.39.0)으로 묶었다 — 사용자가 고름.
- refs: scv/archive/20261217-wookiya1364-pane-draws-and-rests/PLAN.md
- conversation: scv/conversations/20261130-173417-feat-help-rewrite-only.md

## [2026-12-18 15:01] wookiya1364 — 에이전트가 화면 조작을 하고, 지휘 세션은 사람에게 묻는 일만 한다

- verdict: adopted
- why: 기록상 에이전트 화면 조작 73회 중 71회 정상, 막힌 2회는 SCV 훅. 거절을 풀고 허가 목록 먼저 · 요청은 없을 때 한 번으로 바꾼다.
- discarded alternatives: 전용 세션에 맡기기 유지 — 사람이 권한 요청을 거듭 봄; 항상 허용 설정 변경 — 사람이 허가 카드에서 고를 일; 클립보드 저장·되돌리기 — 범위 밖
- refs: scv/promote/20261218-wookiya1364-agent-screen-control-clipboard/PLAN.md

## [2026-12-18 15:23] wookiya1364 — 에이전트가 화면 조작을 하고, 지휘 세션은 사람에게 묻는 일만 한다 archived

- verdict: archived
- why: 에이전트의 화면 조작 거절을 풀었다(gate-tool 은 아무것도 안 함, 열쇠 SCV_LEAD_SCREEN_TOOLS 는 그대로). 맡기는 글은 허가 목록 먼저 · 없을 때만 요청 한 번. 지휘 세션의 화면 호출은 일로 센다. 새 clipboard.sh 가 글 · 이미지 · 영상을 한 번에 올린다. 에이전트가 지휘 세션의 앱 허가를 본다는 것을 실제로 확인했다.
- path delta: CHANGELOG 는 릴리스 커밋에서 씀. TESTS.md 실행 명령을 두 시험 파일을 직접 부르게 고침(run-focused 는 파일 인자를 받지 않음). 글의 줄바꿈을 항목 단계에서 표기로 바꿈(scv_clip_esc).
- refs: scv/archive/20261218-wookiya1364-agent-screen-control-clipboard/PLAN.md
