# 다듬기/gate — 글자를 정리한다 — 공백 · 대소문자 · 이스케이프 · 자르기

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 1개.

### scv_lead_drop_commit_text
- 역할: 셸 명령에서 git commit 에 여기 문서로 넘기는 커밋 글의 몸통만 뺀다 — 커밋 글은 실행되지 않는 글이라 지우기 · 푸시를 말해도 그 일이 아니다. 끝 낱말을 따옴표로 감싼 `git commit … -F - <<'EOF'` 가 줄 끝에 온 것만 빼고, 확실히 가를 수 없으면(다른 여기 문서가 섞임 · 줄을 넘는 따옴표 · 역빗금 · 주석 · 괄호 · 반복 · 별명 · 끝나지 않은 글, 커밋 뒤에 파이프 · 파일로 내보냄 · 글을 돌릴 수 있는 명령) 아무것도 빼지 않고 받은 그대로 낸다
- 위치: scripts/lib/lead.sh · @pure · sh
- 예: `$'git add a && git commit -F - <<\'EOF\'\nrm -rf src 를 막는다\nEOF\ngit status' → $'git add a && git commit -F -\ngit status'`
- 예: `$'bash <<\'EOF\'\nrm -rf src\nEOF' → $'bash <<\'EOF\'\nrm -rf src\nEOF'`
- 예: `$'git commit -F - <<EOF\nrm -rf src\nEOF' → $'git commit -F - <<EOF\nrm -rf src\nEOF'`
- 예: `$'git commit -F - <<\'EOF\'\nrm a\nEOF\ngit log -1 | sh' → $'git commit -F - <<\'EOF\'\nrm a\nEOF\ngit log -1 | sh'`
- 예: `"git status" → "git status"`
