# 다듬기/gate — 글자를 정리한다 — 공백 · 대소문자 · 이스케이프 · 자르기

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 4개.

### scv_lead_drop_commit_text
- 역할: 셸 명령에서 git commit 에 여기 문서로 넘기는 커밋 글의 몸통만 뺀다 — 커밋 글은 실행되지 않는 글이라 지우기 · 푸시를 말해도 그 일이 아니다. 끝 낱말을 따옴표로 감싼 `git commit … -F - <<'EOF'` 가 줄 끝에 온 것만 빼고, 확실히 가를 수 없으면(다른 여기 문서가 섞임 · 줄을 넘는 따옴표 · 역빗금 · 주석 · 괄호 · 반복 · 별명 · 끝나지 않은 글, 커밋 뒤에 파이프 · 파일로 내보냄 · 글을 돌릴 수 있는 명령) 아무것도 빼지 않고 받은 그대로 낸다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'git add a && git commit -F - <<\'EOF\'\nrm -rf src 를 막는다\nEOF\ngit status' → $'git add a && git commit -F -\ngit status'`
- 예: `$'bash <<\'EOF\'\nrm -rf src\nEOF' → $'bash <<\'EOF\'\nrm -rf src\nEOF'`
- 예: `$'git commit -F - <<EOF\nrm -rf src\nEOF' → $'git commit -F - <<EOF\nrm -rf src\nEOF'`
- 예: `$'git commit -F - <<\'EOF\'\nrm a\nEOF\ngit log -1 | sh' → $'git commit -F - <<\'EOF\'\nrm a\nEOF\ngit log -1 | sh'`
- 예: `"git status" → "git status"`

### scv_lead_inner
- 역할: 간단한 명령 하나(낱말 줄들)가 실제로 돌리는 명령을 낸다 — 모르는 프로그램은 다른 명령을 감싼 것으로 보고 그 뒤의 git · gh · rm 을 찾고, 셸에 글로 넘긴 명령(-c · eval · 여기 문서)은 그 글을 다시 읽는다. 글을 찍거나 찾기만 하는 프로그램과, rm 이 자기 명령인 프로그램만 목록으로 둔다 — 빠진 이름은 놓치지 않고 묻는 쪽이 된다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'w\ttimeout\nw\t60\nw\tgit\nw\tpush' → "git push"`
- 예: `$'w\tdo\nw\tzzwrap\nw\tgit\nw\tpush' → "git push"`
- 예: `$'w\techo\nw\tgit\nw\tpush' → "echo git push"`
- 예: `$'w\tdocker\nw\trm\nw\tweb' → "docker rm web"`
- 예: `$'w\txargs\nw\trm\nw\t-rf' → "rm -rf ?"`
- 예: `$'w\tbash\nw\t-c\nq\tgit push' → $'(\ngit push\n)\nbash -c ?'`

### scv_lead_segments
- 역할: 명령을 읽는 판정이 볼 토막을 모두 낸다 — 받은 글의 토막에, 감싼 것을 벗기면 달라지는 글이면 벗긴 글의 토막을 더한다. 받은 글을 늘 함께 보므로 지금 막는 것이 풀리지 않는다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `'git push' → "git push"`
- 예: `'rtk git push' → $'rtk git push\ngit push'`

### scv_lead_unwrap
- 역할: 셸 명령 글을 실제로 도는 명령들로 바꿔 쓴다 — 감싼 프로그램(timeout · rtk · 처음 보는 이름) · 셸에 글로 넘긴 명령 · 괄호와 명령 치환 · 여기 문서와 주석 뒤에 가려진 명령을 한 줄에 하나씩(&& 로 이어진 것은 한 줄에) 드러낸다. git · gh · rm 과 넘기는 명령의 이름이 하나도 없으면 받은 글 그대로다. 낱말 안의 빈칸과 셸의 특별한 글자는 ? 로 바꾼다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `'timeout 60 git push origin main' → "git push origin main"`
- 예: `'bash -c "cd a && rm -rf src"' → $'(\ncd a && rm -rf src\n)\nbash -c ?'`
- 예: `'cd /tmp/w && zzwrap rm -rf a' → "cd /tmp/w && rm -rf a"`
- 예: `'echo "git push" && git status' → 'echo git?push && git status'`
- 예: `'ls "a b"; echo ok' → 'ls "a b"; echo ok'`
- 예: `$'cat > a.md <<\'EOF\'\nit\'s\nEOF\ngit push' → $'cat\ngit push'`
