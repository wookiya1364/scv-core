# 조립/variants — 조각을 받아 정해진 모양의 글을 만든다 — 줄 · 표 · 메시지

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 2개.

### scv_variants_cost_line
- 역할: 시안 수에서 든 값을 알리는 한 줄을 만든다 — 한 시안의 몇 배가 드는지. 언어가 korean(또는 ko)이면 한국어, 그 밖은 영어. 시안 수가 2보다 작거나 숫자가 아니면 빈 값
- 위치: scripts/lib/fan-out.sh · @pure · sh
- 예: `3 korean → "시안 3개 · 토큰 약 3배"`
- 예: `10 ko → "시안 10개 · 토큰 약 10배"`
- 예: `2 english → "About 2 times the cost of one variant."`
- 예: `4 "" → "About 4 times the cost of one variant."`
- 예: `1 korean → ""`
- 예: `x korean → ""`

### scv_variants_cost_text
- 역할: 호스트가 시안 폴더에 남긴 든 값 한 줄(cost.txt: 처음 두 숫자 = 토큰 수 · 초)을 화면에 적을 글로 바꾼다 — 읽을 수 없으면(숫자가 둘이 아님) 빈 값, 지어내지 않는다
- 위치: scripts/lib/fan-out.sh · @pure · sh
- 예: `"270000 312" → "든 토큰 270,000 · 시간 5분 12초"`
- 예: `"tokens=910 seconds=45" → "든 토큰 910 · 시간 45초"`
- 예: `"270,000 토큰 · 3600초" → "든 토큰 270,000 · 시간 1시간 0분"`
- 예: `"5000" → ""`
- 예: `"많이 들었다" → ""`
- 예: `"" → ""`
