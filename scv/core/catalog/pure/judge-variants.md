# 판정/variants — 입력을 보고 예/아니오나 판정 이름 하나를 낸다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 2개.

### scv_variants_effective
- 역할: 이 계획을 몇 시안으로 만들지 정한다 — 계획 머리의 variants(1 이상의 숫자, 뒤의 주석은 무시, 10 으로 자름)가 있으면 그 값, 아니면 설정이 켜져 있을 때 설정의 시안 수, 아니면 1(한 시안)
- 위치: scripts/lib/fan-out.sh · @pure · sh
- 예: `"" off → "1"`
- 예: `"" "on 3" → "3"`
- 예: `4 off → "4"`
- 예: `1 "on 3" → "1"`
- 예: `2 "on 5" → "2"`
- 예: `셋 "on 3" → "3"`
- 예: `99 off → "10"`
- 예: `0 "on 3" → "3"`
- 예: `"3 # 시안 셋" off → "3"`

### scv_variants_setting
- 역할: 설정 두 값(SCV_VARIANTS · SCV_VARIANT_COUNT)에서 스위치와 시안 수를 읽는다 — 켜짐이면 "on N", 그 밖(없음 · off · 틀린 글자)은 "off". 시안 수가 숫자가 아니거나 2보다 작으면 3, 10보다 크면 10
- 위치: scripts/lib/fan-out.sh · @pure · sh
- 예: `on "" → "on 3"`
- 예: `on 5 → "on 5"`
- 예: `off 5 → "off"`
- 예: `"" "" → "off"`
- 예: `on abc → "on 3"`
- 예: `on 0 → "on 3"`
- 예: `on 1 → "on 3"`
- 예: `on 99 → "on 10"`
- 예: `' "ON" ' ' "4" ' → "on 4"`
