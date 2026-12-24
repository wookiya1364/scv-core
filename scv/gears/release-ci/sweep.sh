#!/usr/bin/env bash
# sweep.sh <폴더> <기준> [낱말 목록] — 이 가지가 <기준> 위에 더한 모든 것(커밋 글 · 새 파일 이름 · 더한 줄)에서 공개되면 안 되는 것을 찾는다:
# 이 컴퓨터의 경로, 세션 번호, 메일 주소, 그리고 낱말 목록(한 줄에 하나 — 실행 폴더의 private-terms.txt)에 적힌 말. 읽기만 한다.
# 찾은 줄은 그 낱말을 가리고 보인다. 끝 코드 0 = 찾은 것 없음 · 1 = 찾음 · 2 = 볼 수 없음
set -uo pipefail
export LC_ALL="${LC_ALL:-en_US.UTF-8}" GIT_PAGER=cat
dir="${1:?폴더}"; base="${2:?기준}"; list="${3:-}"; hits=0; words=""
if [[ -n "$list" ]]; then [[ -f "$list" ]] || { echo "SWEEP-STOP 낱말 목록이 없음: $list"; exit 2; }; words="$(grep -v '^[[:space:]]*$' "$list")"; fi
cd "$dir" || exit 2
mb="$(git merge-base "$base" HEAD)" || exit 2
# 시험이 쓰는 지어낸 값은 먼저 빼고, 남은 것에서 찾는다. 이 파일도 공개되므로 규칙은 자기 글과 맞지 않게 적는다(50[1] · [c]laude)
made_up='11111111-2222-3333-4444-555555555555|aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee|00000000-0000-0000-0000-000000000000|/Users/(a|someone)/|/home/u/|[A-Za-z0-9._%+-]*noreply@anthropic\.com|[A-Za-z0-9._%+-]+@users\.noreply\.github\.com|[a-z]+@example\.(com|org)|git@github\.com'
rules='/Users/[A-Za-z]|/home/[a-z]+/|claude-50[1]|/private/tmp/[c]laude|session_[0-9A-Za-z]{8,}|[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}|[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.(com|net|org|io|kr|dev|ai)([^A-Za-z]|$)'
# 나가는 커밋을 모두 본다, 마지막 모습만이 아니라: 한 커밋에서 넣고 다음 커밋에서 뺀 말도 합치면 기록에 남아 공개된다
text="$( { git log --format='commit-message: %s%n%b' "$mb..HEAD"; git log --name-only --format= "$mb..HEAD" | sort -u | sed 's/^/file-name: /'
           git log -p -U0 --format= "$mb..HEAD" | grep -a '^+' | grep -av '^+++ '; } )"
found="$(printf '%s\n' "$text" | sed -E "s#($made_up)#<made-up>#g" | grep -anE "$rules")"
if [[ -n "$found" ]]; then hits=1; printf '%s\n' "$found" | cut -c1-220; fi
if [[ -n "$words" ]]; then
  # 낱말은 글자 그대로 찾는다. 찾았는지는 grep 의 끝 코드로만 정한다 — 가리는 일이 잘못돼도 "없음"이 되지 않는다
  t="$(printf '%s\n' "$text" | grep -anFi -f <(printf '%s\n' "$words"))"; rc=$?
  [[ $rc -le 1 ]] || { echo "SWEEP-STOP 낱말 목록으로 찾지 못함"; exit 2; }
  if [[ $rc -eq 0 ]]; then hits=1
    mask="$(printf '%s\n' "$words" | sed 's,[][\.*^$/|(){}+?],\\&,g' | paste -sd'|' -)"
    printf '%s\n' "$t" | sed -E "s/($mask)/▒▒▒/gI" | cut -c1-220 | sed 's/^/낱말: /'
  fi
fi
n="$(printf '%s\n' "$text" | wc -l | tr -d ' ')"
if [[ $hits -eq 0 ]]; then echo "SWEEP-OK $(basename "$dir") — ${n}줄에서 찾은 것 없음 (낱말 목록 $([[ -n "$words" ]] && echo 있음 || echo 없음))"; else echo "SWEEP-FOUND $(basename "$dir")"; fi
exit $hits
