# 고르기/install — 여럿 중 일부를 골라내거나 순서를 매긴다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_install_steps
- 역할: 첫 설치의 진단(수화 여부 · 지금 언어 · 설정 파일 · 없는 도구 · 고른 언어)을 차례대로 할 일 줄들로 바꾼다 — 할 일이 없으면 빈 값
- 위치: scripts/lib/install.sh · @pure · sh
- 예: `no "" no "" korean → $'hydrate\nsettings\nlang\tkorean'`
- 예: `no "" no "gh ffmpeg" "" → $'hydrate\nsettings\nlang-ask\ntools\tgh ffmpeg'`
- 예: `yes korean yes "" "" → ""`
- 예: `yes korean yes "" japanese → ""`
- 예: `yes "" yes "jq" english → $'lang\tenglish\ntools\tjq'`
- 예: `no english yes "" "" → "hydrate"`
- 예: `conflict "" yes "" korean → $'hydrate-blocked\nlang\tkorean'`
- 예: `"" "" "" "" "" → $'hydrate\nsettings\nlang-ask'`
