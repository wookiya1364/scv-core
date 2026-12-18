# 꺼내기/gate — 글 · JSON · 표에서 값이나 필드를 뽑는다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_lead_rm_targets
- 역할: 셸 명령의 rm 이 지울 경로를 한 줄에 하나씩, 있는 폴더를 붙인 절대 경로로 낸다 — 어디인지 글만으로 확실하지 않으면 그 줄은 "?"(풀 수 없는 변수 · 명령 치환 · 중괄호 · 물결 · 윗 폴더 .. · 마지막 이름이 아닌 자리의 별표 · 같은 명령에서 만든 링크). 폴더를 옮긴 뒤의 지우기는 && 로 이어졌을 때만 옮긴 곳으로 보고, 아니면 옮기기 앞의 곳도 함께 낸다. rm 이 없으면 빈 글
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `'rm -rf /tmp/w/a "b.txt"' /r → $'/tmp/w/a\n/r/b.txt'`
- 예: `'S=/tmp/w; rm -rf "$S/a"' /r → "/tmp/w/a"`
- 예: `'cd /tmp/w && rm -rf a 2>/dev/null' /r → "/tmp/w/a"`
- 예: `'cd /tmp/w; rm -rf a' /r → $'/tmp/w/a\n/r/a'`
- 예: `'rm -rf /tmp/w/*' /r → "/tmp/w/*"`
- 예: `'rm -rf /tmp/w/../../r "$X/a" /tmp/*/a' /r → $'?\n?\n?'`
- 예: `'ln -s /r /tmp/w/l && rm -rf /tmp/w/l/a' /r → "?"`
- 예: `'echo "rm -rf /"' /r → ""`
