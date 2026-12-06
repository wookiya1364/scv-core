# 고르기/turn — 여럿 중 일부를 골라내거나 순서를 매긴다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 4개.

### scv_rec_file_pick
- 역할: 이 세션이 쓸 기록 파일을 정한다 — 짝이 있으면 그 파일, 이어받은 앞 세션의 파일, 비운 뒤 앞 세션을 모르면 가장 최근 파일(6시간 안), 없으면 새 이름
- 위치: scripts/lib/turn-record.sh · @pure · sh
- 예: `s1 $'s0\ta.md\t100\ns1\tb.md\t200' "" 300 20261130-170000 add-refund-button → $'b.md\t0'`
- 예: `s2 $'s1\tb.md\t200' "s1" 300 20261130-170000 x-y-z → $'b.md\t0'`
- 예: `s2 $'s1\tb.md\t200\ns2\t@clear\t250' "" 300 20261130-170000 x-y-z → $'b.md\t0'`
- 예: `s2 $'s1\tb.md\t200\ns2\t@clear\t250' "" 90000 20261130-170000 x-y-z → $'20261130-170000-x-y-z.md\t1'`
- 예: `s2 $'s1\tb.md\t200\ns2\t@clear\t250' "s9" 300 20261130-170000 x-y-z → $'20261130-170000-x-y-z.md\t1'`
- 예: `s3 $'s1\tb.md\t200\ns2\t@clear\t250' "s2" 300 20261130-170000 x-y-z → $'b.md\t0'`
- 예: `s2 $'s1\tb.md\t200' "" 300 20261130-170000 add-refund-button → $'20261130-170000-add-refund-button.md\t1'`
- 예: `"" $'-\tb.md\t200' "" 300 20261130-170000 x-y-z → $'b.md\t0'`

### scv_rec_slug
- 역할: 다시 쓴 요청에서 기록 파일 이름에 쓸 낱말 3~5개를 고른다 — 영문 소문자 낱말만, 모자라면 둘째 글(가지 이름 등)과 고정 낱말로 채운다
- 위치: scripts/lib/turn-record.sh · @pure · sh
- 예: `"Add a refund button to the order screen" → "add-refund-button-order-screen"`
- 예: `"환불 버튼을 주문 화면에 추가해 달라" "feat/refund-button" → "feat-refund-button"`
- 예: `"환불 버튼을 주문 화면에 추가해 달라" → "talk-record-session"`
- 예: `"SCV 창의 PR 609 를 고친다" "main" → "scv-pr-main"`
- 예: `"Fix the fix of the Fix" "" → "fix-talk-record"`

### scv_tc_shell_cwd_at
- 역할: 셸 명령이 폴더를 옮긴 뒤(cd) 쓰는 파일이면 쓰는 자리에서의 폴더를 낸다 — 옮기지 않았으면 ".", 알 수 없으면 빈 글
- 위치: scripts/lib/turn-check.sh · @pure · sh
- 예: `'cd /tmp/w && echo 1 > out.json' 'out.json' '/p' → "/tmp/w"`
- 예: `'echo 1 > src/a.ts' 'src/a.ts' '/p' → "."`
- 예: `'cd build && echo 1 > gen.json' 'gen.json' '/p' → "./build"`
- 예: `'cd /tmp/w && cd sub && echo 1 > a.py' 'a.py' '/p' → "/tmp/w/sub"`
- 예: `'cd /tmp/w && echo 1 > /p/src/a.ts' 'src/a.ts' '/p' → ""`
- 예: `'cd "$D" && echo 1 > a.py' 'a.py' '/p' → ""`
- 예: `'(cd /tmp/w && echo 1 > a.py)' 'a.py' '/p' → ""`
- 예: `'cd /tmp/w && echo 1 > a.py && cd /q && ls' 'a.py' '/p' → "/tmp/w"`
- 예: `'cd /tmp/w && echo 1 > a.py && cd /q && cat a.py' 'a.py' '/p' → ""`
- 예: `'F=a.py; cd /tmp/w; echo 1 > "$F"' 'a.py' '/p' → ""`

### scv_tc_shell_plan_target
- 역할: 셸 명령이 쓰는 자리(내보내기 · tee 의 대상) 가운데 계획 글(PLAN.md) 경로 하나를 낸다 — 없으면 빈 글
- 위치: scripts/lib/turn-check.sh · @pure · sh
- 예: `"cat > scv/promote/p-a/PLAN.md <<'EOF'" → "scv/promote/p-a/PLAN.md"`
- 예: `'D=scv/promote/p-a; mkdir -p "$D" && cat > "$D/PLAN.md" <<EOF' → "scv/promote/p-a/PLAN.md"`
- 예: `"printf x | tee -a /p/scv/promote/p-a/PLAN.md" → "/p/scv/promote/p-a/PLAN.md"`
- 예: `"cat scv/promote/p-a/PLAN.md" → ""`
- 예: `"echo 'scv/promote/p-a/PLAN.md 를 고쳤음' > notes.txt" → ""`
- 예: `"cat > scv/promote/p-a/TESTS.md <<EOF" → ""`
