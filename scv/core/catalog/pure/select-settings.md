# 고르기/settings — 여럿 중 일부를 골라내거나 순서를 매긴다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_settings_retired
- 역할: 설정 글에서 없어진 설정 이름을 고른다 — 최상위에 키로 적힌 것만, 정해진 차례로 빈칸으로 이어 낸다(없으면 빈 값)
- 위치: scripts/lib/settings.sh · @pure · sh
- 예: `'{"SCV_FORCE_HELP":"off","SCV_LANG":"korean"}' → "SCV_FORCE_HELP"`
- 예: `$'{\n  "_doc": {\n    "SCV_HELP_ECHO": "설명"\n  },\n  "SCV_HELP_ECHO": "on",\n  "SCV_HELP_LOAD_ONCE": "on"\n}' → "SCV_HELP_LOAD_ONCE SCV_HELP_ECHO"`
- 예: `$'{\n  "_doc": {\n    "SCV_HELP_ECHO": "설명"\n  },\n  "SCV_LANG": "korean"\n}' → ""`
- 예: `'{"SCV_LANG":"SCV_FORCE_HELP"}' → ""`
- 예: `"" → ""`
