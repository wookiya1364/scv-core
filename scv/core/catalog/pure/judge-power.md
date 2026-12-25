# 판정/power — 입력을 보고 예/아니오나 판정 이름 하나를 낸다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_power_mode
- 역할: 훅이 이번에 할 일을 정한다. 때는 prompt 새 말 · open 비우거나 다시 엶 · compact 압축 · turn 턴 안의 나머지, 다음은 지금 값(on|off) · 이 세션의 꺼짐 표시 · 켜진 채로 SCV 의 글을 받은 적이 있는지. 답은 run 평소대로 · hush 앞의 안내를 거두는 한 줄만 · quiet 쉰다 · loose 돌되 붙잡지 않는다 · back 다시 켠 뒤 첫 말
- 위치: scripts/lib/power.sh · @pure · sh
- 예: `prompt on "" yes → "run"`
- 예: `prompt off "" yes → "hush"`
- 예: `prompt off "" "" → "quiet"`
- 예: `prompt off yes yes → "quiet"`
- 예: `prompt on yes yes → "back"`
- 예: `compact off yes yes → "hush"`
- 예: `compact off yes "" → "quiet"`
- 예: `compact off "" yes → "loose"`
- 예: `open off "" yes → "quiet"`
- 예: `open on yes yes → "run"`
- 예: `turn off "" yes → "loose"`
- 예: `turn off "" "" → "quiet"`
- 예: `turn on yes yes → "quiet"`
