#!/usr/bin/env bash
# test-mac-wrapper.sh — 래퍼 저장소의 맥 검사를 이 맥에서 돌리는 길 (tools/mac-steps.py · tools/mac-wrapper.sh)
#   W1. 워크플로 파일에서 뽑은 묶음과 단계가 GitHub 이 실제로 돌린 것과 같다
#   W2. 모르는 모양이면 끝 코드 3 이고 아무것도 내지 않는다
#   W3. 자리를 못 받은 맥 검사를 이 맥에서 돌려 통과하면, 그 커밋으로 한 번 합친다 (진짜 git 저장소 · 진짜 워크플로 파일 · 가짜 GitHub)
#   W4. 그 밖의 경우에는 합치지 않는다
#   W5. GitHub 이 맡고 있는 동안에는 이 맥에서 돌리지 않는다
#   W6. 한 번에 4묶음까지 · 함께 돌다 실패한 것만 혼자 한 번 더
#   W7. 이 맥에 아무것도 깔지 않는다 · 끊으면 돌던 것도 함께 끝난다
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
TOOL="$ROOT/tools/mac-gap.sh"; WRAP="$ROOT/tools/mac-wrapper.sh"; STEPS="$ROOT/tools/mac-steps.py"
FIX="$HERE/fixtures/mac-checks"
PASS=0; FAIL=0
ok()   { echo "  ✓ $1"; PASS=$((PASS+1)); }
fail() { echo "  ✖ FAIL: $1"; FAIL=$((FAIL+1)); }
WORK="$(mktemp -d "${TMPDIR:-/tmp}/scv-mac-wrapper.XXXXXX")"; trap 'rm -rf "$WORK"' EXIT
T=$'\t'

echo "W1. 워크플로 파일에 적힌 그대로"
# wrapper-steps.tsv = GitHub 이 실제로 돌린 맥 작업의 '작업 이름<TAB>단계 이름' (러너가 스스로 붙이는 단계와 checkout 은 뺌)
for f in claude-core-contract codex-plugin-ci; do python3 "$STEPS" "$FIX/$f.yml" > "$WORK/$f.json" || fail "W1 $f 를 뽑지 못함"; done
o="$(jq -r '.[] | .job as $j | .steps[] | "\($j)\t\(.name)"' "$WORK/claude-core-contract.json" "$WORK/codex-plugin-ci.json")"
[[ "$o" == "$(cat "$FIX/wrapper-steps.tsv")" ]] && ok "W1a 작업 이름 · 단계 이름 · 차례가 GitHub 이 돌린 것과 같다" || fail "W1a $(diff <(echo "$o") "$FIX/wrapper-steps.tsv")"
[[ "$(jq length "$WORK/claude-core-contract.json") $(jq length "$WORK/codex-plugin-ci.json")" == "1 4" ]] && ok "W1b Claude용 1묶음 · Codex용 4묶음" || fail "W1b"
[[ "$(jq -r '[.[].depth] | join(" ")' "$WORK/claude-core-contract.json" "$WORK/codex-plugin-ci.json" | tr '\n' ' ')" == "0 1 1 1 1 " ]] && ok "W1c 받는 커밋 깊이도 파일대로다" || fail "W1c"
[[ "$(jq -r '.[2].steps[1].run' "$WORK/codex-plugin-ci.json")" == "bash plugins/scv/tests/test-vendor-core-atomicity.sh --part 2/3" ]] && ok "W1d 조각 번호가 명령에 들어간다" || fail "W1d $(jq -r '.[2].steps[1].run' "$WORK/codex-plugin-ci.json")"
# 여러 줄 명령은 줄 수와 글자가 파일과 같다
want="$(sed -n '/name: Cross-platform smoke/,/^$/p' "$FIX/claude-core-contract.yml" | sed -n 's/^          //p')"
[[ -n "$want" && "$(jq -r '.[0].steps[] | select(.name == "Cross-platform smoke").run' "$WORK/claude-core-contract.json")" == "$want" ]] && ok "W1e 여러 줄 명령이 글자까지 같다 ($(wc -l <<<"$want" | tr -d ' ')줄)" || fail "W1e"

echo "W2. 모르는 모양"
# 맥 작업 하나짜리 파일. 바꿀 줄은 sed 로 준다
plain() { printf '%s\n' 'name: CI' 'on:' '  pull_request:' 'jobs:' '  mac:' '    name: Mac (${{ matrix.os }})' '    runs-on: ${{ matrix.os }}' '    strategy:' '      matrix:' '        os: [ubuntu-latest, macos-latest]' \
  '    steps:' '      - uses: actions/checkout@v5' '      - name: One' '        run: bash one.sh' '      - name: Linux only' "        if: runner.os == 'Linux'" '        env:' '          A: b' '        run: bash two.sh'; }
[[ "$(plain | python3 "$STEPS" - | jq -c .)" == '[{"job":"Mac (macos-latest)","depth":1,"shell":"","steps":[{"name":"One","run":"bash one.sh"}]}]' ]] && ok "W2a 아는 모양 — 리눅스에서만 도는 단계는 빠진다" || fail "W2a $(plain | python3 "$STEPS" -)"
[[ "$(plain | sed 's/^    strategy:/    defaults:\'$'\n''      run:\'$'\n''        shell: bash\'$'\n''    strategy:/' | python3 "$STEPS" - | jq -r '.[0].shell')" == bash ]] && ok "W2b 작업의 shell: bash 는 안다" || fail "W2b"
odd() { # odd <이름> <sed 식> → 끝 코드 3 · 표준 출력 없음 · 까닭 한 줄
  local o rc; o="$(plain | sed "$2" | python3 "$STEPS" - 2>"$WORK/why")"; rc=$?
  if [[ $rc -eq 3 && -z "$o" && "$(wc -l < "$WORK/why" | tr -d ' ')" == 1 ]]; then ok "W2 $1 → 3 ($(sed 's/^mac-steps: 모르는 모양 — //' "$WORK/why"))"; else fail "W2 $1 rc=$rc [$o] $(cat "$WORK/why")"; fi
}
N=$'\\\n'
odd "맥 단계의 env"           "s/^        run: bash one.sh/        env:${N}          K: v${N}        run: bash one.sh/"
odd "맥 단계의 다른 액션"     "s/^      - name: One/      - uses: actions\/setup-node@v4${N}      - name: One/"
odd "단계의 shell"            "s/^        run: bash one.sh/        shell: zsh {0}${N}        run: bash one.sh/"
odd "모르는 식"               's/bash one.sh/bash one.sh ${{ secrets.KEY }}/'
odd "brew 밖의 설치"          's/bash one.sh/npm install -g tool/'
odd "matrix 의 include"       "s/^        os: .*/&${N}        include:${N}          - os: macos-13/"
odd "여러 줄로 적은 matrix"   "s/^        os: .*/        os:${N}          - macos-latest/"
odd "다른 맥 러너"            's/macos-latest/macos-14/'
odd "작업의 env"              "s/^    strategy:/    env:${N}      K: v${N}    strategy:/"
odd "맨 위의 env"             "s/^jobs:/env:${N}  K: v${N}jobs:/"
odd "맥 작업이 없음"          's/, macos-latest//'
odd "읽지 못한 줄"            's/^    steps:/    <<: *base/'

echo "W3. 통과하면 그 커밋으로 한 번 합친다"
BIN="$WORK/bin"; mkdir -p "$BIN" "$WORK/prefix/bin"
cat > "$BIN/brew" <<EOF
#!/bin/bash
echo "\$*" >> "$WORK/brew.log"
case "\$1" in --prefix) echo "$WORK/prefix" ;; list) [[ "\$2" != no-such-tool ]] ;; esac
EOF
chmod +x "$BIN/brew"; export PATH="$BIN:$PATH"
# 가짜 GitHub 의 저장소: main 위에 커밋 하나짜리 PR 7. 워크플로는 리눅스 작업 하나와 맥 묶음 <묶음 수>개, 맥 묶음은 part.sh 를 돌린다
hub() { # hub <폴더> <묶음 수> <part.sh 의 글> [워크플로를 바꿀 sed 식]
  local d="$1" n="$2"; mkdir -p "$d/src/.github/workflows"
  { printf '%s\n' 'name: CI' 'on:' '  pull_request:' 'jobs:' '  gate:' '    runs-on: ubuntu-latest' '    steps:' '      - run: echo linux' \
      '  part:' "    name: Part (\${{ matrix.os }} \${{ matrix.part }}/$n)" '    needs: gate' '    runs-on: ${{ matrix.os }}' '    strategy:' '      fail-fast: false' '      matrix:' \
      '        os: [ubuntu-latest, macos-latest]' "        part: [$(seq -s, 1 "$n" | sed 's/,$//')]" '    steps:' '      - uses: actions/checkout@v5' \
      '      - name: Install modern Bash on macOS' "        if: runner.os == 'macOS'" '        run: |' '          brew list bash >/dev/null 2>&1 || brew install bash' '          echo "$(brew --prefix)/bin" >> "$GITHUB_PATH"' \
      '      - name: Part' '        run: bash part.sh ${{ matrix.part }}'; } | sed "${4:-}" > "$d/src/.github/workflows/ci.yml"
  { echo "D='$d'"; echo 'echo "$1" >> "$D/runs"; cat "$D/poll" >> "$D/run-polls"'; printf '%s\n' "$3"; } > "$d/part.sh"
  ( cd "$d/src" && git init -q -b main . && git config user.email a@b && git config user.name t && git add -A && git commit -qm base \
    && git checkout -qb work && cp ../part.sh . && git add -A && git commit -qm change && git rev-parse HEAD > ../sha && git checkout -q main ) || fail "hub"
  git clone -q --bare "$d/src" "$d/hub.git" && git -C "$d/hub.git" update-ref refs/pull/7/head "$(cat "$d/sha")"
}
ck() { printf '{"__typename":"CheckRun","name":"%s","status":"%s","conclusion":"%s","detailsUrl":"https://github.com/o/r/actions/runs/9/job/%s"}' "$1" "$2" "$3" "$4"; } # ck <이름> <상태> <결론> <작업 번호>
LINUX="$(ck gate COMPLETED SUCCESS 1)"
mac() { ck "Part (macos-latest $1/${3:-2})" "${2%%:*}" "${2#*:}" "10$1"; }   # mac <조각> <상태:결론> [묶음 수]
OFF=COMPLETED:CANCELLED; GOOD=COMPLETED:SUCCESS
poll() { # poll <커밋> <합칠 수 있는지> <항목..> → PR 의 한 판
  local sha="$1" ms="$2" IFS=,; shift 2
  printf '{"state":"%s","headRefOid":"%s","baseRefName":"main","mergeStateStatus":"%s","statusCheckRollup":[%s]}' "${STATE:-OPEN}" "$sha" "$ms" "$*"
}
# mg_wrapper 를 돌린다. 판은 차례로 돌려주고 마지막 판은 되풀이. 폴더에 미리 둘 수 있는 것: fork · behind(차례로 읽는 수) · job<번호>.json · attempt1.json · ann · refuse
go() { # go <폴더> <판..>
  local d="$1" i=0 p; shift; rm -rf "$d/logs"
  for p in "$@"; do i=$((i+1)); printf '%s' "$p" > "$d/poll$i.json"; done; echo "$i" > "$d/last"; echo 0 > "$d/poll"; : > "$d/runs"; : > "$d/merges"; : > "$d/statuses"
  [[ -f "$d/behind" ]] || echo 0 > "$d/behind"
  ( # shellcheck disable=SC1090
    . "$TOOL"; . "$WRAP"
    sleep() { /bin/sleep 0.02; }
    gh() {
      local n
      case "$1 $2" in
        "pr view") case "$*" in
            *isCrossRepository*) echo "{\"isCrossRepository\":$(cat "$d/fork" 2>/dev/null || echo false)}" ;;
            *"--jq .state"*) if [[ -f "$d/merged" ]]; then echo MERGED; else echo OPEN; fi ;;
            *) n=$(( $(cat "$d/poll") + 1 )); [[ $n -le $(cat "$d/last") ]] || n="$(cat "$d/last")"; echo "$n" > "$d/poll"; cat "$d/poll$n.json" ;;
          esac ;;
        "pr merge") echo "$(cat "$d/poll") $*" >> "$d/merges"; touch "$d/merged"; [[ ! -f "$d/refuse" ]] || { echo "거절"; return 1; } ;;
        "repo clone") git clone -q --bare "$d/hub.git" "$4" ;;
        *) case "$2" in
            */actions/runs/9) echo '{"path":".github/workflows/ci.yml"}' ;;
            */annotations) cat "$d/ann" 2>/dev/null || echo 1 ;;
            */actions/jobs/*) cat "$d/job${2##*/}.json" ;;
            */attempts/1/jobs*) cat "$d/attempt1.json" ;;
            */compare/*) echo "{\"behind_by\":$(head -1 "$d/behind")}"; [[ "$(wc -l < "$d/behind")" -le 1 ]] || { sed 1d "$d/behind" > "$d/b"; mv "$d/b" "$d/behind"; } ;;
            */statuses/*) echo "$*" >> "$d/statuses" ;;
            */status\?*) cat "$d/status.json" 2>/dev/null ;;
          esac ;;
      esac
    }
    MAC_GAP_DIR="$d/logs" mg_wrapper o/r 7 "${OPT:-}"
  ) > "$d/out" 2>&1
}
ran() { sort "$WORK/$1/runs" | tr '\n' ' ' | sed 's/ $//'; }
merges() { wc -l < "$WORK/$1/merges" | tr -d ' '; }

d="$WORK/a"; hub "$d" 2 '
{ echo "head $(git rev-parse HEAD)"; echo "origin $(git remote get-url origin)"; echo "left $(git status --porcelain | wc -l | tr -d " ")"
  echo "secret ${OUTSIDE_SECRET:-none}"; echo "home $(ls -A "$HOME" | wc -l | tr -d " ")"; git push -q origin HEAD:refs/heads/leak 2>/dev/null; echo "push $?"; echo "first ${PATH%%:*}"; } > "$D/facts$1"'
sha="$(cat "$d/sha")"
export OUTSIDE_SECRET=x
go "$d" "$(poll "$sha" UNSTABLE "$LINUX" "$(mac 1 $OFF)" "$(mac 2 $OFF)")"; rc=$?
[[ $rc -eq 0 && "$(ran a)" == "1 2" && "$(merges a)" == 1 ]] && ok "W3a 자리를 못 받은 두 묶음을 돌리고 한 번 합친다" || fail "W3a rc=$rc 돈 것 [$(ran a)] 합침 $(merges a) · $(cat "$d/out")"
[[ "$(cat "$d/merges")" == *"--merge --match-head-commit $sha"* ]] && ok "W3b 합칠 때 돌린 그 커밋을 함께 말한다" || fail "W3b $(cat "$d/merges")"
grep -q "statuses/$sha .*context=mac-gap/local -f description=shards=1,2 " "$d/statuses" && ok "W3c 그 커밋에 통과 기록을 남긴다" || fail "W3c $(cat "$d/statuses")"
[[ "$(cat "$d/facts1")" == "head $sha"$'\n'"origin https://github.com/o/r.git"$'\n'"left 0"$'\n'"secret none"$'\n'"home 0"* ]] && ok "W3d 묶음마다 그 커밋의 깨끗한 복사본 · 빈 홈 폴더 · 바깥 값 없음" || fail "W3d $(cat "$d/facts1")"
grep -q '^push [1-9]' "$d/facts1" && ! git -C "$d/hub.git" rev-parse -q --verify refs/heads/leak >/dev/null && ok "W3e 돌리는 복사본에서는 푸시하지 못한다" || fail "W3e $(cat "$d/facts1")"
[[ ! -e "$d/logs/repo.git" && ! -e "$d/logs/u1" && -s "$d/logs/unit-1.log" ]] && ok "W3f 끝나면 복사본은 지우고 로그만 남는다" || fail "W3f $(ls "$d/logs")"
unset OUTSIDE_SECRET

echo "W4. 그 밖에는 합치지 않는다"
no_merge() { # no_merge <이름> <폴더> <기대 끝 코드> <기대 돈 것> <까닭의 일부>
  local rc=$?
  if [[ $rc -eq $3 && "$(ran "$2")" == "$4" && "$(merges "$2")" == 0 && "$(cat "$WORK/$2/out")" == *"$5"* ]]; then ok "W4 $1 → 합치기 0번 · 끝 코드 $3"; else fail "W4 $1 rc=$rc 돈 것 [$(ran "$2")] 합침 $(merges "$2") · $(cat "$WORK/$2/out")"; fi
}
d="$WORK/b"; hub "$d" 1 'echo 까닭한줄; exit 7'; sha="$(cat "$d/sha")"
go "$d" "$(poll "$sha" UNSTABLE "$LINUX" "$(mac 1 $OFF 1)")"; no_merge "이 맥에서 실패(혼자 돈 것은 다시 돌리지 않는다)" b 1 "1" "까닭한줄"
d="$WORK/c"; hub "$d" 1 ':'; sha="$(cat "$d/sha")"
go "$d" "$(poll "$sha" UNSTABLE "$LINUX" "$(mac 1 $OFF 1)")" "$(poll fffffff UNSTABLE "$LINUX" "$(mac 1 $OFF 1)")"; no_merge "도는 동안 커밋이 바뀜" c 1 "1" "커밋이 바뀌었다"
echo 2 > "$d/behind"; go "$d" "$(poll "$sha" UNSTABLE "$LINUX" "$(mac 1 $OFF 1)")"; no_merge "기준 가지가 앞서 있음" c 1 "" "2개 앞서"
printf '0\n1\n' > "$d/behind"; go "$d" "$(poll "$sha" UNSTABLE "$LINUX" "$(mac 1 $OFF 1)")"; no_merge "도는 동안 기준 가지가 앞서 감" c 1 "1" "1개 앞서"
echo 0 > "$d/behind"
STATE=MERGED go "$d" "$(STATE=MERGED poll "$sha" UNKNOWN "$LINUX" "$(mac 1 $OFF 1)")"; no_merge "이미 합쳐짐" c 0 "" "이미 합쳐졌다"
go "$d" "$(STATE=CLOSED poll "$sha" UNKNOWN "$LINUX" "$(mac 1 $OFF 1)")"; no_merge "닫힌 PR" c 1 "" "CLOSED"
go "$d" "$(poll "$sha" UNSTABLE "$(ck gate COMPLETED FAILURE 1)" "$(mac 1 $OFF 1)")"; no_merge "리눅스 검사 실패" c 1 "" "실패한 검사가 있어"
go "$d" "$(poll "$sha" UNSTABLE "$LINUX" "$(mac 1 COMPLETED:FAILURE 1)")"; no_merge "맥 검사의 진짜 실패" c 1 "" "실패한 검사가 있어"
echo 0 > "$d/ann"; echo '{"id":101,"run_id":9,"run_attempt":1,"name":"Part (macos-latest 1/1)","conclusion":"cancelled","runner_id":5,"steps":[{"name":"x"}],"completed_at":"T1"}' > "$d/job101.json"
go "$d" "$(poll "$sha" UNSTABLE "$LINUX" "$(mac 1 $OFF 1)")"; no_merge "사람이 취소한 맥 검사" c 1 "" "자리를 못 받은 것이 아니다"
rm "$d/ann"; echo true > "$d/fork"; go "$d" "$(poll "$sha" UNSTABLE "$LINUX" "$(mac 1 $OFF 1)")"; no_merge "다른 저장소에서 온 PR" c 1 "" "이 맥에서 돌리지 않는다"
rm "$d/fork"; OPT=--no-merge; go "$d" "$(poll "$sha" UNSTABLE "$LINUX" "$(mac 1 $GOOD 1)")"; no_merge "돌리기만(--no-merge)" c 0 "1" "이 맥에서 통과"; OPT=""
[[ ! -s "$d/statuses" ]] && ok "W4 돌리기만 할 때는 GitHub 에 아무것도 남기지 않는다" || fail "W4 $(cat "$d/statuses")"
d="$WORK/e"; hub "$d" 1 ':' "s/^        run: bash part.sh.*/        env:${N}          K: v${N}&/"; go "$d" "$(poll "$(cat "$d/sha")" UNSTABLE "$LINUX" "$(mac 1 $OFF 1)")"; no_merge "모르는 모양의 워크플로" e 3 "" "모르는 모양"
# 합치기가 거절됐는데 그 사이 다른 쪽이 합쳐 놓았으면 된 것이다
d="$WORK/c"; : > "$d/refuse"; rm -f "$d/merged"; go "$d" "$(poll "$sha" UNSTABLE "$LINUX" "$(mac 1 $OFF 1)")"; rc=$?
[[ $rc -eq 0 && "$(merges c)" == 1 ]] && ok "W4 합치기가 거절돼도 이미 합쳐져 있으면 끝 코드 0" || fail "W4 거절 rc=$rc $(cat "$d/out")"

echo "W5. GitHub 이 맡고 있는 동안에는 돌리지 않는다"
d="$WORK/f"; hub "$d" 2 ':'; sha="$(cat "$d/sha")"
for i in 1 2; do echo "{\"id\":10$i,\"run_id\":9,\"run_attempt\":1,\"name\":\"Part (macos-latest $i/2)\",\"status\":\"queued\",\"conclusion\":null,\"runner_id\":0,\"steps\":[]}" > "$d/job10$i.json"; done
q="$(poll "$sha" UNSTABLE "$LINUX" "$(mac 1 QUEUED:)" "$(mac 2 IN_PROGRESS:)")"
go "$d" "$q" "$q" "$q" "$(poll "$sha" CLEAN "$LINUX" "$(mac 1 $GOOD)" "$(mac 2 $GOOD)")"; rc=$?
[[ $rc -eq 0 && "$(ran f)" == "" && "$(merges f)" == 1 && "$(cut -d' ' -f1 "$d/merges")" == 4 ]] && ok "W5a 첫 시도의 줄에 섰거나 GitHub 이 돌리는 중이면 이 맥에서 0개 — 통과하면 합친다" || fail "W5a rc=$rc 돈 것 [$(ran f)] $(cat "$d/merges" "$d/out")"
rm -f "$d/merged"; go "$d" "$(poll "$sha" UNSTABLE "$(ck gate IN_PROGRESS '' 1)" "$(mac 1 $OFF)" "$(mac 2 $OFF)")" "$(poll "$sha" UNSTABLE "$LINUX" "$(mac 1 $OFF)" "$(mac 2 $OFF)")"; rc=$?
[[ $rc -eq 0 && "$(sort -u "$d/run-polls")" == 2 ]] && ok "W5b 맥이 아닌 검사가 끝난 뒤에 돌린다" || fail "W5b rc=$rc 판 [$(sort -u "$d/run-polls" | tr '\n' ' ')]"
rm -f "$d/merged"; go "$d" "$(poll "$sha" CLEAN "$LINUX")" "$(poll "$sha" CLEAN "$LINUX" "$(mac 1 $GOOD)")" "$(poll "$sha" CLEAN "$LINUX" "$(mac 1 $GOOD)" "$(mac 2 $GOOD)")"; rc=$?
[[ $rc -eq 0 && "$(cut -d' ' -f1 "$d/merges")" == 3 ]] && ok "W5c 워크플로 파일에 있는 맥 검사가 목록에 다 나타나기 전에는 합치지 않는다" || fail "W5c rc=$rc $(cat "$d/merges")"
# GitHub 이 다시 줄 세운 검사(앞 시도에서 자리를 못 받음)는 줄만 서 있으면 이 맥이 돌리고, 아직 줄에 있어도 합친다
rm -f "$d/merged"; for i in 1 2; do sed 's/"run_attempt":1/"run_attempt":2/' "$d/job10$i.json" > "$d/j" && mv "$d/j" "$d/job10$i.json"; done
echo '{"jobs":[{"id":901,"name":"Part (macos-latest 1/2)","conclusion":"cancelled","runner_id":0,"steps":[],"completed_at":"T1"},{"id":902,"name":"Part (macos-latest 2/2)","conclusion":"cancelled","runner_id":0,"steps":[],"completed_at":"T1"}]}' > "$d/attempt1.json"
go "$d" "$(poll "$sha" UNSTABLE "$LINUX" "$(mac 1 QUEUED:)" "$(mac 2 $GOOD)")"; rc=$?
[[ $rc -eq 0 && "$(ran f)" == 1 && "$(merges f)" == 1 ]] && ok "W5d 다시 줄만 서 있는 검사는 이 맥이 돌리고, GitHub 이 통과시킨 검사는 돌리지 않는다" || fail "W5d rc=$rc 돈 것 [$(ran f)] $(cat "$d/out")"
# 끊겼다 다시 돌면, 기록이 있는 묶음은 다시 돌리지 않는다
rm -f "$d/merged"; echo '{"statuses":[{"context":"mac-gap/local","state":"success","description":"shards=1 · x"}]}' > "$d/status.json"
go "$d" "$(poll "$sha" UNSTABLE "$LINUX" "$(mac 1 $OFF)" "$(mac 2 $OFF)")"; rc=$?
[[ $rc -eq 0 && "$(ran f)" == 2 && "$(cat "$d/statuses")" == *"shards=1,2 "* ]] && ok "W5e 다시 돌릴 때, 통과 기록이 있는 묶음은 돌리지 않는다" || fail "W5e rc=$rc 돈 것 [$(ran f)] $(cat "$d/statuses")"

echo "W6. 한 번에 4묶음까지 · 함께 돌다 실패한 것만 혼자 한 번 더"
# 넷이 시작할 때까지 서로 기다린 뒤, 켜져 있는 묶음 수를 적는다. 다섯째가 시작할 수 있었다면 5 가 보인다
d="$WORK/g"; hub "$d" 6 'mkdir -p "$D/on" "$D/seen"; : > "$D/on/$1"; : > "$D/seen/$1"
until [[ "$(ls "$D/seen" | wc -l)" -ge 4 ]]; do /bin/sleep 0.02; done; /bin/sleep 0.3; ls "$D/on" | wc -l | tr -d " " >> "$D/together"; rm "$D/on/$1"'; sha="$(cat "$d/sha")"
rows=(); for i in 1 2 3 4 5 6; do rows+=("$(mac $i $OFF 6)"); done
go "$d" "$(poll "$sha" UNSTABLE "$LINUX" "${rows[@]}")"; rc=$?
[[ $rc -eq 0 && "$(ran g)" == "1 2 3 4 5 6" && "$(sort -n "$d/together" | tail -1)" == 4 ]] && ok "W6a 6묶음이 다 돌고, 함께 돈 것은 많아야 4개" || fail "W6a rc=$rc 함께 [$(tr '\n' ' ' < "$d/together")] $(cat "$d/out")"
d="$WORK/h"; hub "$d" 2 '[[ "$1" == 1 || -f "$D/once" ]] || { : > "$D/once"; exit 1; }'; sha="$(cat "$d/sha")"
go "$d" "$(poll "$sha" UNSTABLE "$LINUX" "$(mac 1 $OFF)" "$(mac 2 $OFF)")"; rc=$?
[[ $rc -eq 0 && "$(ran h)" == "1 2 2" && "$(merges h)" == 1 && "$(cat "$d/out")" == *"혼자 돌려 통과"* ]] && ok "W6b 함께 돌다 실패한 묶음만 혼자 한 번 더 돌고, 통과하면 합친다" || fail "W6b rc=$rc 돈 것 [$(ran h)] $(cat "$d/out")"
d="$WORK/i"; hub "$d" 2 '[[ "$1" == 1 ]]'; sha="$(cat "$d/sha")"
go "$d" "$(poll "$sha" UNSTABLE "$LINUX" "$(mac 1 $OFF)" "$(mac 2 $OFF)")"; no_merge "혼자 돌아도 실패" i 1 "1 2 2" "이 맥에서 실패함"
grep -q "statuses/$sha .*description=shards=1 " "$d/statuses" && ok "W6c 하나가 실패해도 통과한 묶음의 기록은 남는다" || fail "W6c $(cat "$d/statuses")"
echo '{"statuses":[{"context":"mac-gap/local","state":"success","description":"shards=1 · x"}]}' > "$d/status.json"
go "$d" "$(poll "$sha" UNSTABLE "$LINUX" "$(mac 1 $OFF)" "$(mac 2 $OFF)")"; no_merge "그 뒤 다시 켜면 실패한 묶음만 돈다" i 1 "2" "이 맥에서 실패함"; rm "$d/status.json"
go "$d" "$(poll "$sha" UNSTABLE "$LINUX" "$(mac 1 $OFF)" "$(mac 2 $OFF)")" "$(poll "$sha" UNSTABLE "$LINUX" "$(mac 1 $OFF)" "$(mac 2 $GOOD)")"; rc=$?
[[ $rc -eq 0 && "$(merges i)" == 1 && "$(cat "$d/out")" == *"GitHub 결과를 쓴다"* ]] && ok "W6d 이 맥에서 실패했어도 그 사이 GitHub 이 통과시켰으면 그 결과로 합친다" || fail "W6d rc=$rc 합침 $(merges i) $(cat "$d/out")"

echo "W7. 이 맥에 깔지 않는다 · 끊으면 함께 끝난다"
d="$WORK/j"; hub "$d" 1 ':' 's/brew list bash >\/dev\/null 2>&1 || brew install bash/brew list no-such-tool || brew install no-such-tool/'; : > "$WORK/brew.log"
go "$d" "$(poll "$(cat "$d/sha")" UNSTABLE "$LINUX" "$(mac 1 $OFF 1)")"; no_merge "이 맥에 없는 도구" j 3 "" "없는 도구"
! grep -q '^install' "$WORK/brew.log" && ok "W7a 깔라는 명령은 진짜 brew 에 닿지 않는다" || fail "W7a $(cat "$WORK/brew.log")"
d="$WORK/k"; hub "$d" 1 'echo $$ > "$D/pid"; /bin/sleep 60'; sha="$(cat "$d/sha")"
go "$d" "$(poll "$sha" UNSTABLE "$LINUX" "$(mac 1 $OFF 1)")" & p=$!
until [[ -s "$d/pid" ]]; do /bin/sleep 0.05; done
pkill -TERM -P "$p" 2>/dev/null || kill -TERM "$p"; wait "$p"; rc=$?; /bin/sleep 0.3
! kill -0 "$(cat "$d/pid")" 2>/dev/null && [[ "$(merges k)" == 0 ]] && ok "W7b 도구를 끊으면 돌던 묶음도 끝나고 합치지 않는다" || fail "W7b rc=$rc 합침 $(merges k)"

echo "── ${PASS} passed, ${FAIL} failed"
[[ $FAIL -eq 0 ]]
