# 조립/settings — 조각을 받아 정해진 모양의 글을 만든다 — 줄 · 표 · 메시지

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_settings_retired_line
- 역할: 없어진 설정 이름들을 알림 한 줄로 만든다(이름이 없으면 빈 값)
- 위치: scripts/lib/settings.sh · @pure · sh
- 예: `"SCV_FORCE_HELP SCV_HELP_ECHO" → "[SCV 설정] 쓰이지 않는 설정이 설정 파일에 남아 있다: SCV_FORCE_HELP · SCV_HELP_ECHO — 값은 읽지 않는다(지워도 된다). 이 알림은 한 번만 나온다."`
- 예: `"" → ""`
