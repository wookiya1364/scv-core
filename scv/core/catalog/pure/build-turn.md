# 조립/turn — 조각을 받아 정해진 모양의 글을 만든다 — 줄 · 표 · 메시지

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_light_turn_line
- 역할: 가벼운 턴에 싣는 안내 한 줄을 만든다(언어에 따라)
- 위치: scripts/lib/light-turn.sh · @pure · sh
- 예: `korean → "[SCV 가벼운 턴] 질문 · 진행 확인으로 보인다 — 도움말 호출 · 요청 등록 · 대화 기록 없이 글로 바로 답하고 턴을 끝내라(선택 창으로 되묻지 않는다). 파일을 바꿔야 하는 일이면 그때 도움말 액션과 등록부터 하라."`
- 예: `english → "[SCV light turn] This reads as a question or a progress check — answer in text right away and end the turn, with no help call, no registration and no conversation record (do not answer with the choice tool). If it turns out to need a file change, call the help action and register first."`
