# 조립/power — 조각을 받아 정해진 모양의 글을 만든다 — 줄 · 표 · 메시지

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_power_line
- 역할: 스위치에 대해 모델에게 싣는 한 줄 — hush 끈 뒤 첫 말과 압축 뒤(앞의 안내를 거둔다) · back 다시 켠 뒤 첫 말 · call 꺼진 채로 부른 SCV 명령(셋째 값은 켜는 명령) · agent 에이전트가 끄려 할 때. 한국어 · 일본어 설정은 그 말로, 그 밖은 영어로 쓴다
- 위치: scripts/lib/power.sh · @pure · sh
- 예: `back korean → "[SCV] 이 프로젝트에서 SCV 를 다시 켰다 — 앞의 \"따르지 않는다\"는 거두고, 지금부터 아래 안내를 따른다."`
- 예: `back english → "[SCV] SCV is on again for this project — the earlier \"do not follow\" line no longer holds; follow the guidance below from now on."`
- 예: `other korean → ""`
