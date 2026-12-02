# 판정/release — 입력을 보고 예/아니오나 판정 이름 하나를 낸다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 2개.

### branch_flow_verdict
- 역할: PR 의 출발 가지가 대상 가지로 들어와도 되는지 정한다 — main 만 보호하고 작업 가지 여섯 종류만 받는다
- 위치: scripts/check-branch-flow.sh · @pure · sh
- 예: `main feat/x → "allow"`
- 예: `main chore/core-v1.2.3 → "allow"`
- 예: `main tmp/x → "deny feat/*, fix/*, docs/*, chore/*, refactor/*, test/*" [1]`
- 예: `main main → "deny feat/*, fix/*, docs/*, chore/*, refactor/*, test/*" [1]`
- 예: `epic/e1 tmp/x → "skip"`

### release_tag_plan
- 역할: 판 번호와 이미 있는 태그 목록으로 낼 태그를 정하거나 거절한다 — 이미 나간 번호 · 읽을 수 없는 번호는 내지 않는다
- 위치: scripts/release-tag-plan.sh · @pure · sh
- 예: `1.2.3 $'v1.2.1\nv1.2.2' → "tag v1.2.3"`
- 예: `1.2.3 '' → "tag v1.2.3"`
- 예: `1.2.3 $'v1.2.2\nv1.2.3' → "refuse already-released v1.2.3" [1]`
- 예: `'' v1.2.3 → "refuse version-unreadable" [1]`
- 예: `1.2 '' → "refuse version-unreadable" [1]`
- 예: `1.2.3-host.2 v1.2.3-host.1 → "tag v1.2.3-host.2"`
