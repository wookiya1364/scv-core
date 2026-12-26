# 변환/lead — 한 표기를 다른 표기로 바꾼다 — 경로 · 날짜 · 단위 · 인코딩

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 7개.

### scv_lead_bundle_name
- 역할: 쉼표로 이은 단계 번호들을 묶음 이름으로 줄인다 — 하나씩 이어진 번호면 "처음-끝", 아니면 받은 그대로
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `"4,5,6" → "4-6"`
- 예: `"4,5,7" → "4,5,7"`
- 예: `"8" → "8"`
- 예: `"" → ""`

### scv_lead_bundle_numbers
- 역할: 묶음 이름("4-6" · "4,5,7")을 단계 번호들로 편다 — 빈칸으로 이어 낸다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `"4-6" → "4 5 6"`
- 예: `"4,5,7" → "4 5 7"`
- 예: `"10" → "10"`
- 예: `"1-2,5" → "1 2 5"`
- 예: `"" → ""`

### scv_lead_change_kind
- 역할: 일하는 중에 온 말의 갈래 이름을 장부에 쓰는 영문 이름으로 맞춘다 — 추가(add) · 변경(change) · 삭제(delete). 모르는 이름이면 아무것도 내지 않는다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `"추가" → "add"`
- 예: `change → "change"`
- 예: `"삭제" → "delete"`
- 예: `rename → ""`

### scv_lead_grant_path
- 역할: 지울 허가로 적어도 되는 경로인지 보고, 프로젝트 안의 경로로 맞춰 낸다 — 별표 같은 무늬 · 변수 · 물결 · 윗 폴더(..)가 들었거나 프로젝트 밖이거나 프로젝트 전체면 아무것도 내지 않는다. 폴더는 끝에 / 를 붙여 적은 것만 폴더로 본다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `notes/c.txt /r → "notes/c.txt"`
- 예: `./notes/ /r → "notes/"`
- 예: `/r/notes/c.txt /r → "notes/c.txt"`
- 예: `'notes/*.txt' /r → ""`
- 예: `../x /r → ""`
- 예: `/etc/hosts /r → ""`
- 예: `./ /r → ""`

### scv_lead_kind
- 역할: 지휘 장부의 줄 종류 이름을 장부에 쓰는 영문 이름으로 맞춘다 — 한글 이름도 받고, 모르는 이름이면 아무것도 내지 않는다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `"띄움" → "launch"`
- 예: `"끝 보고" → "report"`
- 예: `forward → "forward"`
- 예: `"넘긴 일 끝" → "finish"`
- 예: `"에이전트 끝남" → "end"`
- 예: `"화면 조작 막음" → "block"`
- 예: `"새 계획" → "made"`
- 예: `"다시 맡김" → "resume"`
- 예: `"맞춰짐" → "matched"`
- 예: `whatever → ""`

### scv_lead_one_name
- 역할: 같은 범위(계획 · 단계 · 에이전트인지 전용 세션인지)를 두 이름으로 띄운 줄을 한 에이전트로 묶는다 — 먼저 적힌 이름이 남고, 뒤 이름의 띄움 줄은 빼고 그 이름의 다른 줄은 먼저 적힌 이름으로 바꾼다. 둘째 값으로 이름을 주면 줄 대신 그 이름이 가리키는 이름 하나만 낸다
- 위치: scripts/lib/lead.sh · @deterministic · sh
- 예: `$'launch\t1\ts1\tA\tP\t4\t-\t-\tauto\nlaunch\t2\ts1\tN\tP\t4\t-\t-\t엔진' → $'launch\t1\ts1\tA\tP\t4\t-\t-\tauto'`
- 예: `$'launch\t1\ts1\tA\tP\t4\t-\t-\tauto\nlaunch\t2\ts1\tN\tP\t4\t-\t-\t엔진\nforward\t3\ts1\tN\tP\t4\tadd\t-\t말' → $'launch\t1\ts1\tA\tP\t4\t-\t-\tauto\nforward\t3\ts1\tA\tP\t4\tadd\t-\t말'`
- 예: `$'launch\t1\ts1\tA\tP\t4\t-\t-\tauto\nlaunch\t2\ts1\tN\tP\t4\t-\t-\t엔진' N → "A"`
- 예: `$'launch\t1\ts1\tA\tP\t4\t-\t-\tauto\nlaunch\t2\ts1\tN\tP\t5\t-\t-\t엔진' N → "N"`
- 예: `$'launch\t1\ts1\tA\tP\t4\t-\t-\tauto\nend\t2\ts1\tA\tP\t4\t-\t-\tauto\nlaunch\t3\ts1\tB\tP\t4\t-\t-\tauto' → $'launch\t1\ts1\tA\tP\t4\t-\t-\tauto\nend\t2\ts1\tA\tP\t4\t-\t-\tauto\nlaunch\t3\ts1\tB\tP\t4\t-\t-\tauto'`
- 예: `$'launch\t1\ts1\tA\tP\t4\t-\t-\tauto\nlaunch\t2\ts1\tS\tP\t4\t-\t-\tsession' → $'launch\t1\ts1\tA\tP\t4\t-\t-\tauto\nlaunch\t2\ts1\tS\tP\t4\t-\t-\tsession'`
- 예: `"" → ""`

### scv_lead_sure_path
- 역할: 경로 앞의 변수를 값으로 바꾼다 — 그 이름이 명령에 한 번만 나오고(곧 그 대입), 대입이 조건 · 반복 · 괄호보다 앞에서 홀로 선 문장이며 값이 글자 그대로일 때만. 다른 값일 수 있으면 "?", 변수로 시작하지 않으면 그대로 낸다(지울 곳을 볼 때 쓴다 — 틀리게 풀면 밖을 지우게 된다)
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `'$S/a' 'S=/tmp/w; rm -rf "$S/a"' → "/tmp/w/a"`
- 예: `'$D' $'S=/tmp/w\nD="$S/a"\nrm -rf "$D"' → "/tmp/w/a"`
- 예: `'$S/a' 'S=/tmp/w; S=/r; rm -rf "$S/a"' → "?"`
- 예: `'$S/a' 'S=/tmp/w ls; rm -rf "$S/a"' → "?"`
- 예: `'$S/a' 'rm -rf "$S/a"' → "?"`
- 예: `'src/a' 'rm src/a' → "src/a"`
