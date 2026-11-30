# 다듬기/install — 글자를 정리한다 — 공백 · 대소문자 · 이스케이프 · 자르기

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_install_lang
- 역할: 사용자가 고른 언어 글을 설정에 적을 값으로 다듬는다 — 앞뒤 빈칸을 떼고 영문은 소문자로, 세 언어의 다른 이름은 한 이름으로, 설정에 못 적을 글은 빈 값
- 위치: scripts/lib/install.sh · @pure · sh
- 예: `"Korean" → "korean"`
- 예: `" 한국어 (Korean) " → "korean"`
- 예: `"日本語" → "japanese"`
- 예: `"EN" → "english"`
- 예: `"Spanish" → "spanish"`
- 예: `"" → ""`
- 예: `$'a\nb' → ""`
- 예: `'x"y' → ""`
- 예: `"a=b" → ""`
- 예: `'<language>' → ""`
