#!/usr/bin/env bash
# test-mac-gap.sh — tools/mac-gap.sh: 맥 자리를 못 받은 조각만 구별하고, 이 맥의 통과 기록이 있어야 Contracts 가 통과한다.
#   G1. 진짜 실패 · 사람이 취소한 것은 막고, 자리를 못 받은 취소만 못 돈 조각으로 센다
#   G2. 기록(shards=6,7)이 못 돈 조각을 모두 덮어야 통과
#   G3. verdict: 조각이 다 통과 · 못 돈 조각 + 기록 있음 · 못 돈 조각 + 기록 없음 · 진짜 실패 (가짜 gh)
#   G5. 이름 없는 상태가 섞인 검사 목록 · 같은 조각을 두 번 돌리지 않는다
#   G6. Contracts 만 다시 돌면 취소된 조각이 새 번호로 복사되고 주석이 사라진다 — 앞 시도의 원래 조각에서 주석을 찾고, 새로 돈 결과는 그대로 막는다
#   G7. 다시 돌려도 Contracts 가 같은 까닭으로 실패하면 몇 번 안에 까닭을 찍고 멈춘다
#   G8. 판정이 '자리를 못 받음'(abandoned)도 알아듣고, 막을 때는 까닭 한 줄을 적는다 (PR 657 의 실제 기록)
#   G9. GitHub 의 자동 재실행은 맡은 맥의 신호가 살아 있으면 기다리고, 끊기면 다시 줄 세운다
#   G10. 신호는 도구가 도는 동안에만 나가고, 끊기면 함께 멈춘다
#   G11. 자리를 못 받은 조각만 이 맥에서 돈다 — 통과한 것 · GitHub 이 돌리는 것 · 첫 시도의 줄에 선 것은 돌리지 않는다
#   G4. 워크플로의 Contracts (macos-latest) 가 이 도구를 부르고 필수 검사 이름은 그대로
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$HERE/.."
TOOL="$ROOT/tools/mac-gap.sh"
PASS=0; FAIL=0
ok()   { echo "  ✓ $1"; PASS=$((PASS+1)); }
fail() { echo "  ✖ FAIL: $1"; FAIL=$((FAIL+1)); }
WORK="$(mktemp -d "${TMPDIR:-/tmp}/scv-mac-gap.XXXXXX")"; trap 'rm -rf "$WORK"' EXIT
T=$'\t'

echo "G1. 분류"
o="$(printf 'Shard (macos 1/7)\tsuccess\t0\nShard (macos 2/7)\tsuccess\t0\n' | bash "$TOOL" classify)"
[[ "$o" == OK ]] && ok "모두 통과 → OK" || fail "G1a: $o"
o="$(printf 'Shard (macos 1/7)\tsuccess\t0\nShard (macos 7/7)\tcancelled\t1\n' | bash "$TOOL" classify)"
[[ "$o" == "GAP 7" ]] && ok "자리를 못 받은 취소 하나 → GAP 7" || fail "G1b: $o"
o="$(printf 'Shard (macos 6/7)\tcancelled\t1\nShard (macos 7/7)\tcancelled\t1\n' | bash "$TOOL" classify)"
[[ "$o" == "GAP 6 7" ]] && ok "둘 → GAP 6 7" || fail "G1c: $o"
o="$(printf 'Shard (macos 7/7)\tcancelled\t0\n' | bash "$TOOL" classify)"
[[ "$o" == "REAL Shard (macos 7/7)" ]] && ok "주석 없는 취소(사람이 취소 · 시간 초과)는 막는다" || fail "G1d: $o"
o="$(printf 'Shard (macos 3/7)\tfailure\t0\nShard (macos 7/7)\tcancelled\t1\n' | bash "$TOOL" classify)"
[[ "$o" == "REAL Shard (macos 3/7)" ]] && ok "실패가 하나라도 있으면 못 돈 조각이 있어도 막는다" || fail "G1e: $o"
o="$(printf 'Shard (macos 3/7)\ttimed_out\t0\n' | bash "$TOOL" classify)"
[[ "$o" == "REAL Shard (macos 3/7)" ]] && ok "시간 초과는 막는다" || fail "G1f: $o"

echo "G2. 기록이 덮는가"
[[ "$(bash "$TOOL" covers "7" "shards=7")" == yes ]] && ok "7 ⊂ shards=7" || fail "G2a"
[[ "$(bash "$TOOL" covers "6 7" "shards=7")" == no ]] && ok "6 7 ⊄ shards=7" || fail "G2b"
[[ "$(bash "$TOOL" covers "6 7" "shards=5,6,7")" == yes ]] && ok "6 7 ⊂ shards=5,6,7" || fail "G2c"
[[ "$(bash "$TOOL" covers "" "shards=7")" == no ]] && ok "빈 목록은 통과로 세지 않는다" || fail "G2d"
[[ "$(bash "$TOOL" covers "1" "shards=17")" == no ]] && ok "1 은 17 에 들어 있지 않다" || fail "G2e"
[[ "$(bash "$TOOL" covers "2 3" "shards=2,3 · 이 맥 2 · GitHub 3")" == yes ]] && ok "뒤에 붙은 설명(이 맥 · GitHub)이 있어도 shards= 만 읽는다" || fail "G2f"

echo "G3. verdict (가짜 gh)"
mkdir -p "$WORK/bin"
cat > "$WORK/bin/gh" <<'EOF'
#!/usr/bin/env bash
# 가짜 gh: FAKE_JOBS (jobs JSON 파일) · FAKE_ANN (주석 개수) · FAKE_STATUS ('state<TAB>description')
case "$*" in
  *"/jobs?"*) cat "$FAKE_JOBS" ;;
  *"/annotations"*) echo "${FAKE_ANN:-0}" ;;
  *"/statuses"*) printf '%s\n' "${FAKE_STATUS:-}" ;;
  *) exit 1 ;;
esac
EOF
chmod +x "$WORK/bin/gh"
jobs_json() { # jobs_json <file> <name:conclusion:runner_id:steps>...
  local f="$1"; shift; local first=1 spec n c r s
  printf '{"jobs":[' > "$f"
  for spec in "$@"; do
    IFS=: read -r n c r s <<<"$spec"
    [[ $first -eq 1 ]] || printf ',' >> "$f"; first=0
    printf '{"id":%s,"name":"Shard (macos %s/7)","conclusion":"%s","runner_id":%s,"steps":[%s]}' "$RANDOM" "$n" "$c" "$r" "$([[ "$s" == 0 ]] && echo '' || echo '{"name":"x"}')" >> "$f"
  done
  printf ']}' >> "$f"
}
verdict() { # verdict <jobs file> <ann> <status>
  PATH="$WORK/bin:$PATH" FAKE_JOBS="$1" FAKE_ANN="$2" FAKE_STATUS="$3" REPO=o/r RUN_ID=1 ATTEMPT=1 HEAD_SHA=abcdef0123 bash "$TOOL" verdict 2>&1
}
jobs_json "$WORK/a.json" 1:success:5:3 7:success:6:3
verdict "$WORK/a.json" 0 "" >/dev/null && ok "G3a 맥 조각이 다 통과하면 통과" || fail "G3a"
jobs_json "$WORK/b.json" 1:success:5:3 7:cancelled:0:0
out="$(verdict "$WORK/b.json" 1 "")"; rc=$?
[[ $rc -ne 0 && "$out" == *"기록(mac-gap/local)이 아직 없다"* ]] && ok "G3b 못 돈 조각 + 이 맥 기록 없음 → 막고 이유를 말한다" || fail "G3b rc=$rc $out"
out="$(verdict "$WORK/b.json" 1 "success${T}shards=7 · mac 에서 통과")"; rc=$?
[[ $rc -eq 0 && "$out" == *"맥 조각 7 은"* ]] && ok "G3c 못 돈 조각 + 이 맥 통과 기록 → 통과하고 눈에 띄게 적는다" || fail "G3c rc=$rc $out"
out="$(verdict "$WORK/b.json" 1 "success${T}shards=6")"; rc=$?
[[ $rc -ne 0 ]] && ok "G3d 다른 조각의 기록은 덮지 못한다" || fail "G3d"
out="$(verdict "$WORK/b.json" 1 "failure${T}shards=7")"; rc=$?
[[ $rc -ne 0 ]] && ok "G3e 실패 기록은 통과가 아니다" || fail "G3e"
jobs_json "$WORK/c.json" 1:failure:5:3 7:cancelled:0:0
out="$(verdict "$WORK/c.json" 1 "success${T}shards=7")"; rc=$?
[[ $rc -ne 0 && "$out" == *REAL* ]] && ok "G3f 진짜 실패가 있으면 기록이 있어도 막는다" || fail "G3f rc=$rc $out"
jobs_json "$WORK/d.json" 7:cancelled:0:0
out="$(verdict "$WORK/d.json" 0 "success${T}shards=7")"; rc=$?
[[ $rc -ne 0 && "$out" == *REAL* ]] && ok "G3g 주석 없는 취소(사람이 취소)는 기록이 있어도 막는다" || fail "G3g rc=$rc $out"
jobs_json "$WORK/e.json" 7:cancelled:99:4
out="$(verdict "$WORK/e.json" 1 "success${T}shards=7")"; rc=$?
[[ $rc -ne 0 && "$out" == *REAL* ]] && ok "G3h 러너가 배정된 적 있는 취소(돌다 시간 초과)는 막는다" || fail "G3h rc=$rc $out"

echo "G5. 이름 없는 상태(StatusContext, mac-gap/local)가 섞인 검사 목록"
CK='{"__typename":"CheckRun","status":"COMPLETED"'
SC='{"__typename":"StatusContext","context":"mac-gap/local","state":"SUCCESS"}'
shard() { printf '%s,"name":"Shard (macos %s/7)","conclusion":"%s","detailsUrl":"https://github.com/o/r/actions/runs/9/job/%s"}' "$CK" "$1" "$2" "$1"; }
contracts() { printf '%s,"name":"Contracts (macos-latest)","conclusion":"%s","detailsUrl":"https://github.com/o/r/actions/runs/9/job/77"}' "$CK" "$1"; }
roll() { # roll <mergeState> <항목>... → 한 판 JSON
  local ms="$1"; shift; local IFS=,
  printf '{"state":"OPEN","mergeStateStatus":"%s","statusCheckRollup":[%s]}' "$ms" "$*"
}
cp1="$(roll BLOCKED "$(shard 1 SUCCESS)" "$(shard 3 FAILURE)" "$(shard 6 CANCELLED)" "$SC" "$(contracts FAILURE)")"
e="$WORK/rollup.err"
o="$(bash "$TOOL" rollup real <<<"$cp1" 2>"$e")"
[[ "$o" == "Shard (macos 3/7)" && ! -s "$e" ]] && ok "G5a 상태가 섞여도 진짜 실패가 보인다 · jq 오류 없음" || fail "G5a [$o] $(cat "$e")"
o="$(bash "$TOOL" rollup macrows <<<"$cp1" 2>"$e")"
[[ "$(tail -1 <<<"$o")" == "Shard (macos 6/7)${T}COMPLETED${T}CANCELLED${T}https://github.com/o/r/actions/runs/9/job/6" && "$(wc -l <<<"$o" | tr -d ' ')" == 3 && ! -s "$e" ]] && ok "G5b 맥 조각마다 상태와 결론이 보인다(필수 판정 · 이름 없는 상태는 빼고) · jq 오류 없음" || fail "G5b [$o] $(cat "$e")"
o="$(bash "$TOOL" rollup pending <<<"$cp1" 2>"$e")"; [[ "$o" == 0 && ! -s "$e" ]] && ok "G5c 안 끝난 검사 0" || fail "G5c [$o] $(cat "$e")"
o="$(bash "$TOOL" rollup contracts <<<"$cp1" 2>"$e")"; [[ "$o" == FAILURE && ! -s "$e" ]] && ok "G5d 필수 맥 판정 결론" || fail "G5d [$o]"

LAST="run-focused: pass=3 fail=0 jobs=4 shard=6/7 wall=60s"   # 통과한 조각의 끝 줄 — 이 줄이 없으면 끝 코드가 0 이어도 통과로 세지 않는다
# mg_merge 를 불러 써서 돌린다: 가짜 gh · 가짜 sleep · 가짜 mg_run (조각을 정말 돌리지 않고 부른 횟수만 센다)
#   미리 넣어 둘 수 있는 것: $dir/fresh.json (조각 하나를 돌리기 바로 앞에 다시 읽는 검사 목록) · job<번호>.json · attempt1.json · status.json (커밋에 남은 상태)
merge_case() { # merge_case <dir> <판1> [<판2> ...] → 판은 차례로 돌려주고 마지막 판은 되풀이. 상태는 $dir/ 에 남는다
  local d="$1"; shift; mkdir -p "$d/repo"; local i=0 p
  for p in "$@"; do i=$((i+1)); printf '%s' "$p" > "$d/poll$i.json"; done
  echo "$i" > "$d/last"; : > "$d/runs.log"; : > "$d/statuses.log"; echo 0 > "$d/poll"; rm -f "$d/merged"
  ( cd "$d/repo" && git init -q . && git -c user.email=a@b -c user.name=t commit -q --allow-empty -m x
    sha="$(git rev-parse HEAD)"
    # shellcheck disable=SC1090
    . "$TOOL"
    sleep() { :; }
    mg_run() { echo "$1" >> "$d/runs.log"; echo "$LAST"; return 0; }
    cur() { cat "$d/poll$(cat "$d/poll").json"; }
    gh() {
      local a prev="" fields="" expr="" k="$1 $2"
      for a in "$@"; do [[ "$prev" == --json ]] && fields="$a"; [[ "$prev" == --jq ]] && expr="$a"; prev="$a"; done
      case "$k" in
        "pr view")
          case "$fields" in
            headRefOid) echo "$sha" ;;
            state) [[ -f "$d/merged" ]] && echo MERGED || echo OPEN ;;
            *mergeStateStatus*) n=$(( $(cat "$d/poll") + 1 )); [[ $n -gt $(cat "$d/last") ]] && n="$(cat "$d/last")"; echo "$n" > "$d/poll"; cur ;;
            *) if [[ -f "$d/fresh.json" ]]; then cat "$d/fresh.json"; else cur; fi | jq -r "${expr:-.}" ;;
          esac ;;
        "pr merge") echo "$*" >> "$d/merges.log"; touch "$d/merged"; echo merged ;;
        "api repos/o/r/check-runs/"*|"api "*) case "$*" in *annotations*) echo 1 ;; *"context=mac-gap/local"*) echo "$*" >> "$d/statuses.log" ;;
          *"/actions/jobs/"*) cat "$d/job${2##*/}.json" ;; *"/attempts/1/jobs"*) cat "$d/attempt1.json" ;; *"/status?"*) [[ ! -f "$d/status.json" ]] || cat "$d/status.json" ;; esac ;;
        *) : ;;
      esac
    }
    GITHUB_REPOSITORY=o/r MAC_GAP_DIR="$d/logs" mg_merge 5
  ) > "$d/out.txt" 2> "$d/err.txt"
}
# 진짜 실패(조각 3)가 있으면 이름 없는 상태가 섞여도 합치지 않고 이유를 말한다
merge_case "$WORK/m1" "$cp1"; rc=$?
[[ $rc -ne 0 && ! -f "$WORK/m1/merged" && "$(cat "$WORK/m1/out.txt")" == *"실패한 검사가 있어 합치지 않는다: Shard (macos 3/7)"* && ! -s "$WORK/m1/err.txt" ]] \
  && ok "G5e 진짜 실패 + 상태 섞임 → 합치지 않고 실패 이름을 말한다 · 오류 줄 없음" || fail "G5e rc=$rc $(cat "$WORK/m1/out.txt") $(cat "$WORK/m1/err.txt")"
# 못 받은 조각 6: 이 맥이 돌려 기록 → Contracts 가 다시 돌 때까지 몇 번 더 살펴도 같은 조각을 또 돌리지 않는다 → 합친다
g1="$(roll BLOCKED "$(shard 1 SUCCESS)" "$(shard 6 CANCELLED)" "$(contracts FAILURE)")"
g2="$(roll BLOCKED "$(shard 1 SUCCESS)" "$(shard 6 CANCELLED)" "$SC" "$(contracts FAILURE)")"
g4="$(roll CLEAN "$(shard 1 SUCCESS)" "$(shard 6 CANCELLED)" "$SC" "$(contracts SUCCESS)")"
merge_case "$WORK/m2" "$g1" "$g2" "$g2" "$g4"; rc=$?
[[ $rc -eq 0 && -f "$WORK/m2/merged" ]] && ok "G5f 상태가 섞인 못 받은 조각 → 이 맥 확인 후 합친다" || fail "G5f rc=$rc $(cat "$WORK/m2/out.txt")"
[[ "$(cat "$WORK/m2/merges.log")" == *"--match-head-commit $(git -C "$WORK/m2/repo" rev-parse HEAD)"* ]] && ok "G5j 합칠 때 이 맥이 돌린 그 커밋을 함께 말한다 (그 사이 바뀌었으면 GitHub 이 거절한다)" || fail "G5j $(cat "$WORK/m2/merges.log")"
[[ ! -s "$WORK/m2/err.txt" ]] && ok "G5g 폴링 내내 jq 오류가 없다" || fail "G5g $(head -3 "$WORK/m2/err.txt")"
[[ "$(wc -l < "$WORK/m2/runs.log" | tr -d ' ')" == 1 ]] && ok "G5h 같은 커밋에서 이 맥이 통과시킨 조각은 다시 돌리지 않는다 (1번)" || fail "G5h 돈 횟수 $(wc -l < "$WORK/m2/runs.log" | tr -d ' ')"
[[ "$(wc -l < "$WORK/m2/statuses.log" | tr -d ' ')" == 1 ]] && ok "G5i 확인 기록은 한 번만 남긴다" || fail "G5i"

echo "G6. 앞 시도의 주석 (같은 실행, 조각 7)"
mkdir -p "$WORK/bin6"
cat > "$WORK/bin6/gh" <<'EOF'
#!/usr/bin/env bash
# 가짜 gh: FAKE_DIR/<시도>.json = 그 시도의 작업들 · FAKE_DIR/ann = 주석이 달린 작업 번호들 · 조각 7 의 이 맥 기록은 늘 있다
case "$*" in
  *"/attempts/"*"/jobs"*) a="${2#*/attempts/}"; cat "$FAKE_DIR/${a%%/*}.json" 2>/dev/null || exit 1 ;;
  *"/annotations"*) j="${2#*/check-runs/}"; grep -cx "${j%%/*}" "$FAKE_DIR/ann" || true ;;
  *"/statuses"*) printf 'success\tshards=7\n' ;;
  *) exit 1 ;;
esac
EOF
chmod +x "$WORK/bin6/gh"
att() { # att <폴더> <시도> <번호> <결론> <러너|null> <단계 수> <끝난 시각>
  mkdir -p "$1"; touch "$1/ann"
  printf '{"jobs":[{"id":1,"name":"Shard (macos 1/7)","conclusion":"success","runner_id":5,"steps":[{"name":"x"}],"completed_at":"T0"},{"id":%s,"name":"Shard (macos 7/7)","conclusion":"%s","runner_id":%s,"steps":[%s],"completed_at":"%s"}]}' \
    "$3" "$4" "$5" "$([[ "$6" == 0 ]] || echo '{"name":"x"}')" "$7" > "$1/$2.json"
}
v6() { PATH="$WORK/bin6:$PATH" FAKE_DIR="$1" REPO=o/r RUN_ID=9 ATTEMPT="$2" HEAD_SHA=abcdef0123 bash "$TOOL" verdict 2>&1; }
blocked6() { local o rc; o="$(v6 "$2" "$3")"; rc=$?; [[ $rc -ne 0 && "$o" == *REAL* ]] && ok "$1" || fail "$1 — rc=$rc $o"; }
d="$WORK/a1"; att "$d" 1 71 cancelled 0 0 T1; echo 71 > "$d/ann"; att "$d" 2 72 cancelled null 0 T1; att "$d" 3 73 cancelled null 0 T1
o="$(v6 "$d" 2)"; rc=$?; [[ $rc -eq 0 && "$o" == *"GAP 7"* ]] && ok "G6a 복사된 조각(주석 없음)은 앞 시도의 원래 주석으로 못 돈 조각이다" || fail "G6a rc=$rc $o"
o="$(v6 "$d" 3)"; rc=$?; [[ $rc -eq 0 && "$o" == *"GAP 7"* ]] && ok "G6b 두 번 복사돼도 원래 시도까지 찾아간다" || fail "G6b rc=$rc $o"
d="$WORK/a2"; att "$d" 1 71 cancelled 0 0 T1; echo 71 > "$d/ann"; att "$d" 2 72 cancelled 0 0 T2
blocked6 "G6c 다시 돌린 조각을 기다리는 중에 사람이 취소함 → 앞 시도에 주석이 있어도 막는다" "$d" 2
att "$d" 3 73 cancelled null 0 T2; blocked6 "G6d 사람이 취소한 조각의 복사본도 막는다" "$d" 3
d="$WORK/a3"; att "$d" 1 71 cancelled 0 0 T1; echo 71 > "$d/ann"; att "$d" 2 72 failure 8 3 T2
blocked6 "G6e 다시 돌린 조각의 진짜 실패는 막는다" "$d" 2
att "$d" 3 73 failure null 0 T2; blocked6 "G6f 진짜 실패의 복사본도 막는다" "$d" 3
d="$WORK/a4"; att "$d" 1 71 cancelled 0 0 T1; echo 71 > "$d/ann"; att "$d" 2 72 cancelled 8 3 T2
blocked6 "G6g 다시 돌다가 시간이 넘어 취소된 조각은 막는다" "$d" 2
att "$d" 3 73 cancelled null 0 T2; blocked6 "G6h 시간이 넘은 조각의 복사본(러너 표시가 사라짐)도 막는다" "$d" 3
d="$WORK/a5"; att "$d" 2 72 cancelled null 0 T1
blocked6 "G6i 앞 시도를 읽지 못하면 막는다" "$d" 2

echo "G7. 같은 까닭의 되풀이를 멈춘다"
# loop_case <폴더> <까닭: same|other> <몇 번 다시 돌리면 통과(0 = 끝내 안 됨)> [refuse] — 다시 돌릴 때마다 Contracts 가 새 번호로 실패한다.
# 조각 6 은 복사본이라 제 번호(6)에는 주석이 없고 1번째 시도의 원래 조각(600)에만 있다
loop_case() {
  local d="$1" reason_kind="$2" good="$3" refuse="${4:-}"; mkdir -p "$d/repo"; : > "$d/reruns"; : > "$d/polls"
  ( cd "$d/repo" && git init -q . && git -c user.email=a@b -c user.name=t commit -q --allow-empty -m x
    sha="$(git rev-parse HEAD)"
    # shellcheck disable=SC1090
    . "$TOOL"
    sleep() { :; }
    mg_run() { echo "$LAST"; }
    gh() {
      local n; n="$(wc -l < "$d/reruns" | tr -d ' ')"
      case "$*" in
        *headRefOid*) echo "$sha" ;;
        "pr view"*mergeStateStatus*)
          echo x >> "$d/polls"; if [[ "$(wc -l < "$d/polls")" -gt 200 ]]; then echo '{"state":"MERGED"}'; touch "$d/endless"; return 0; fi
          if [[ "$good" != 0 && "$n" -ge "$good" ]]; then roll CLEAN "$(shard 1 SUCCESS)" "$(shard 6 CANCELLED)" "$(contracts SUCCESS)"
          else roll BLOCKED "$(shard 1 SUCCESS)" "$(shard 6 CANCELLED)" "$(contracts FAILURE | sed "s|/job/77|/job/$((100 + n))|")"; fi ;;
        "pr view"*statusCheckRollup*) roll BLOCKED "$(shard 6 CANCELLED)" ;;
        "pr merge"*) touch "$d/merged" ;;
        "run rerun"*) [[ -z "$refuse" ]] || return 1; echo x >> "$d/reruns" ;;
        *"/check-runs/600/annotations"*) echo 1 ;;
        *annotations*) echo 0 ;;
        *"/actions/jobs/6") echo '{"id":6,"run_id":9,"run_attempt":2,"name":"Shard (macos 6/7)","conclusion":"cancelled","runner_id":null,"steps":[],"completed_at":"T1"}' ;;
        *"/attempts/1/jobs"*) echo '{"jobs":[{"id":600,"name":"Shard (macos 6/7)","conclusion":"cancelled","runner_id":0,"steps":[],"completed_at":"T1"}]}' ;;
        *"/logs"*) if [[ "$reason_kind" == same ]]; then printf '2026-12-22T00:00:0%s.1Z ##[error]맥 조각이 막힘\n2026-12-22T00:00:01.1Z ##[error]Process completed with exit code 1.\n' "$n"
          else printf '2026-12-22T00:00:00.1Z ##[error]까닭 %s\n' "$n"; fi ;;
        *) : ;;
      esac
    }
    GITHUB_REPOSITORY=o/r MAC_GAP_DIR="$d/logs" mg_merge 5
  ) > "$d/out.txt" 2> "$d/err.txt"
}
n7() { wc -l < "$WORK/$1/reruns" | tr -d ' '; }
loop_case "$WORK/l1" same 0; rc=$?; o="$(cat "$WORK/l1/out.txt")"
[[ $rc -eq 1 && "$(n7 l1)" == 2 && "$o" == *"같은 까닭으로 3번"*"맥 조각이 막힘"* ]] && ok "G7a 같은 까닭이면 두 번만 다시 돌리고, 까닭을 찍고 멈춘다" || fail "G7a rc=$rc 다시 돌림 $(n7 l1) $o"
loop_case "$WORK/l2" other 0; rc=$?
[[ $rc -eq 1 && ! -f "$WORK/l2/endless" && "$(n7 l2)" -ge 1 && "$(n7 l2)" -le 5 ]] && ok "G7b 까닭이 매번 달라도 끝없이 돌리지 않는다" || fail "G7b rc=$rc 다시 돌림 $(n7 l2)"
loop_case "$WORK/l3" same 1; rc=$?
[[ $rc -eq 0 && -f "$WORK/l3/merged" && "$(n7 l3)" == 1 ]] && ok "G7c 복사본만 남은 실행도 이 맥에서 돌리고, 한 번 다시 돌려 통과하면 합친다" || fail "G7c rc=$rc $(cat "$WORK/l3/out.txt")"
loop_case "$WORK/l4" same 0 refuse; rc=$?
[[ $rc -eq 1 && ! -f "$WORK/l4/endless" && "$(cat "$WORK/l4/out.txt")" == *"다시 돌리기를"* ]] && ok "G7d 다시 돌리기가 계속 거절되면 까닭을 찍고 멈춘다" || fail "G7d rc=$rc $(cat "$WORK/l4/out.txt")"

echo "G8. 0.136.0 릴리스의 실제 기록(PR 657) — core-ci.yml 의 맥 판정 단계를 잘라 그대로 돌린다"
WF="$ROOT/.github/workflows/core-ci.yml"
REC="$HERE/fixtures/mac-checks/pr657-jobs.tsv"
awk '/# >>> macos-verdict/ { f = 1 } /# <<< macos-verdict/ { f = 0 } f' "$WF" > "$WORK/verdict.sh"
[[ "$(wc -l < "$WORK/verdict.sh" | tr -d ' ')" -gt 10 ]] && ok "G8a 판정 단계를 잘라 냄" || fail "G8a 표식이 옮겨졌나? $(wc -l < "$WORK/verdict.sh")"
mkdir -p "$WORK/bin8"
cat > "$WORK/bin8/gh" <<'EOF'
#!/usr/bin/env bash
# 가짜 gh: 기록 파일(FAKE_REC)의 줄을 GitHub 가 주는 모양으로 답한다
case "$*" in
  *"/attempts/"*"/jobs"*) a="${2#*/attempts/}"; awk -F'\t' -v a="${a%%/*}" '$1 == a' "$FAKE_REC" | jq -R -s '{jobs: [split("\n")[] | select(. != "") | split("\t")
      | {id: (.[1] | tonumber), name: .[2], conclusion: .[3], runner_id: (if .[4] == "null" then null else (.[4] | tonumber) end), steps: [range(.[5] | tonumber) | {name: "x"}], completed_at: .[6]}]}' ;;
  *"/annotations"*) j="${2#*/check-runs/}"; awk -F'\t' -v j="${j%%/*}" '$2 == j { n = $8 } END { print n + 0 }' "$FAKE_REC" ;;
  *"/statuses"*) printf '%s\n' "${FAKE_STATUS:-}" ;;
  *) exit 1 ;;
esac
EOF
chmod +x "$WORK/bin8/gh"
v8() { # v8 <시도> <조각들의 결과 낱말> <커밋 상태> [기록 파일] [plan 결과] [macos yes|no] → GitHub 가 돌리는 그대로(bash -e)
  ( cd "$ROOT" && PATH="$WORK/bin8:$PATH" FAKE_REC="${4:-$REC}" FAKE_STATUS="$3" GH_TOKEN=x REPO=o/r RUN_ID=9 ATTEMPT="$1" HEAD_SHA=616353b0000 \
      PLAN_RESULT="${5:-success}" FULL=true MACOS="${6:-yes}" SHARDS="$2" GITHUB_STEP_SUMMARY='' bash -e "$WORK/verdict.sh" 2>&1 )
}
MINE="success${T}shards=2,3,4,5 · 이 맥 2 3 4 5 · GitHub 없음"
bad=""; for a in 1 2 3 4; do v8 "$a" abandoned "$MINE" >/dev/null || bad="$bad $a"; done
[[ -z "$bad" ]] && ok "G8b 네 시도 모두: 자리를 못 받음(abandoned) + 이 맥의 통과 기록 → 끝 코드 0" || fail "G8b 막힌 시도:$bad — $(v8 1 abandoned "$MINE")"
v8 5 cancelled "$MINE" >/dev/null && ok "G8c 다섯째 시도(판정만 다시 돌려 cancelled) → 끝 코드 0" || fail "G8c"
one() { # one <이름> <끝 코드> <출력> — 막았고, 까닭이 정확히 한 줄이다
  [[ "$2" -eq 1 && "$(grep -c '^::error::' <<<"$3")" == 1 ]] && ok "$1" || fail "$1 — rc=$2 까닭 $(grep -c '^::error::' <<<"$3")줄: $3"
}
o="$(v8 1 abandoned "")"; one "G8d 통과 기록이 없으면 1 과 까닭 한 줄" $? "$o"
o="$(v8 1 abandoned "success${T}shards=2,3,4")"; one "G8e 기록이 조각 하나를 못 덮으면 1 과 까닭 한 줄" $? "$o"
awk -F'\t' 'BEGIN { OFS = "\t" } $1 == 1 && $3 ~ /macos 6/ { $4 = "failure" } { print }' "$REC" > "$WORK/real.tsv"
o="$(v8 1 abandoned "$MINE" "$WORK/real.tsv")"; one "G8f 진짜 실패를 하나 섞으면 통과 기록이 있어도 1 과 까닭 한 줄" $? "$o"
o="$(v8 1 failure "$MINE")"; one "G8g 조각이 실패(failure)면 도구에 묻지 않고 1 과 까닭 한 줄" $? "$o"
o="$(v8 1 뜻밖의말 "$MINE")"; rc=$?; one "G8h 모르는 결과 낱말도 1 과 까닭 한 줄" "$rc" "$o"
[[ "$o" == *"뜻밖의말"* ]] && ok "G8i 까닭에 그 낱말이 보인다" || fail "G8i $o"
o="$(v8 1 abandoned "$MINE" "$REC" failure)"; one "G8j 계획 작업이 실패하면 1 과 까닭 한 줄" $? "$o"
v8 1 skipped "" "$REC" success no >/dev/null && ok "G8k 맥 조각을 돌리지 않는 PR 은 지금처럼 통과" || fail "G8k"

echo "G9. GitHub 의 자동 재실행은 맡은 맥의 신호가 살아 있으면 기다린다 — rerun-not-acquired.yml 의 단계를 잘라 PR 657 의 기록으로"
awk '/# >>> rerun-never-started/ { f = 1 } /# <<< rerun-never-started/ { f = 0 } f' "$ROOT/.github/workflows/rerun-not-acquired.yml" > "$WORK/rerun.sh"
START=1798070000   # 정해 둔 지금 시각(초). 가짜 sleep 만 앞으로 보낸다
mkdir -p "$WORK/bin9" "$WORK/empty"
cat > "$WORK/bin9/gh" <<'EOF'
#!/usr/bin/env bash
# 가짜 gh. $D/signal = '<낱말> <만든 때(START 에서 몇 초)|live>' · $D/pass_at = 통과 기록이 생기는 때 · $D/moved_at = 가지가 새 커밋으로 가는 때
expr=""; prev=""; for a in "$@"; do [ "$prev" = --jq ] && expr="$a"; prev="$a"; done
now=$(( $(cat "$D/clock") - START ))
case "$*" in
  *"/branches/"*) [ "$now" -ge "$(cat "$D/moved_at")" ] && echo newer || echo 616353b ;;
  *"/attempts/"*) "$BIN8/gh" "$@" | jq -r "$expr" ;;
  *"/annotations"*) "$BIN8/gh" "$@" ;;
  *"/commits/616353b/status?"*)
    read -r word at < "$D/signal"; [ "$at" = live ] && at=$((now - 120))
    echo x >> "$D/reads"
    jq -n -c --arg word "$word" --argjson at "$((START + at))" --argjson now "$now" --argjson pass "$(cat "$D/pass_at")" '
      {statuses: ((if $word == "none" then [] else [{context: "mac-gap/claim", state: "success", description: ($word + " · x"), created_at: ($at | todate)}] end)
        + (if $now >= $pass then [{context: "mac-gap/local", state: "success", description: "shards=2,3,4,5 · 이 맥 2 3 4 5 · GitHub 없음", created_at: ($at | todate)}] else [] end))}' | jq -c "$expr" ;;
  "run rerun 111 "*"--failed") echo "$now" >> "$D/reruns" ;;
  *) exit 1 ;;
esac
EOF
printf '#!/usr/bin/env bash\ncat "$D/clock"\n' > "$WORK/bin9/date"
printf '#!/usr/bin/env bash\necho $(( $(cat "$D/clock") + $1 )) > "$D/clock"\n' > "$WORK/bin9/sleep"
chmod +x "$WORK/bin9/"*
NEVER=999999
# hold_case <이름> <신호> <통과 기록이 생기는 때> [기록 파일] [작업 폴더] [가지가 바뀌는 때] → '<다시 줄 세운 때들>|<끝난 때>'. 때는 시작에서 몇 초
hold_case() {
  local d="$WORK/h$1"; mkdir -p "$d"; echo "$START" > "$d/clock"; echo "$2" > "$d/signal"; echo "$3" > "$d/pass_at"; echo "${6:-$NEVER}" > "$d/moved_at"; : > "$d/reruns"
  ( cd "${5:-$ROOT}" && PATH="$WORK/bin9:$PATH" BIN8="$WORK/bin8" D="$d" START="$START" FAKE_REC="${4:-$REC}" GH_TOKEN=x REPO=o/r RUN_ID=111 ATTEMPT=1 HEAD_SHA=616353b HEAD_BRANCH=b \
      bash -e "$WORK/rerun.sh" > "$d/out.txt" 2>&1 ) || echo "끝 코드 $?"
  echo "$(tr '\n' ' ' < "$d/reruns" | sed 's/ $//')|$(( $(cat "$d/clock") - START ))"
}
is() { [[ "$2" == "$3" ]] && ok "$1" || fail "$1 — 나온 값 [$2], 바란 값 [$3] · $(tail -2 "$WORK/h$4/out.txt" | tr '\n' ' ')"; }
is "G9a 신호가 2분 전이면 다시 줄 세우기 0번 — 12분 뒤 통과 기록이 나오자 끝난다" "$(hold_case 1 "held live" 720)" "|720" 1
is "G9b 신호가 11분 전이면 기다리지 않고 1번" "$(hold_case 2 "held -660" "$NEVER")" "0|0" 2
is "G9c 기다리는 동안 신호가 끊기면(마지막이 2분 전) 10분을 넘긴 때에 1번" "$(hold_case 3 "held -120" "$NEVER")" "540|540" 3
is "G9d 맡은 맥이 손을 놓았으면 바로 1번" "$(hold_case 4 "released -60" "$NEVER")" "0|0" 4
is "G9e 신호가 없으면(맡은 맥이 없음) 지금처럼 바로 1번" "$(hold_case 5 "none 0" "$NEVER")" "0|0" 5
is "G9f 통과 기록이 이미 있으면 0번, 기다리지도 않는다" "$(hold_case 6 "held -900" -1)" "|0" 6
is "G9g 신호가 계속 살아 있어도 60분이면 1번" "$(hold_case 7 "held live" "$NEVER")" "3600|3600" 7
awk -F'\t' 'BEGIN { OFS = "\t" } $1 == 1 && $2 != "" && $3 ~ /macos 3/ { $3 = "Shard (ubuntu 3/6)" } { print }' "$REC" > "$WORK/other.tsv"
is "G9h 맥 조각이 아닌 작업도 자리를 못 받았으면 기다리지 않고 1번" "$(hold_case 8 "held live" "$NEVER" "$WORK/other.tsv")" "0|0" 8
is "G9i 도구가 없으면(파일을 못 받음) 지금처럼 바로 1번" "$(hold_case 9 "held live" "$NEVER" "$REC" "$WORK/empty")" "0|0" 9
is "G9j 기다리는 동안 가지에 새 커밋이 오면 0번" "$(hold_case 10 "held -120" "$NEVER" "$REC" "$ROOT" 300)" "|540" 10

echo "G10. 신호는 도구가 도는 동안에만, 3분마다"
# beat_case <폴더> <pass|fail|cut> — 10분 걸리는 조각 하나를 돌린다. 시각은 $d/clock 이고 가짜 sleep 만 앞으로 보낸다. 조각은 10분이 되어야 끝난다
#   cut = 끝 코드 0 인데 시험 실행기의 끝 줄이 없는 조각. 기다릴 때는 /bin/sleep 을 부른다 — bash 3.2 는 뒤에서 도는 함수가
#   'command <프로그램>' 을 부르면 그 뒤 줄을 돌리지 않고 0 으로 끝난다 (2026-12-24 이 시험에서 드러남. 도구가 끝 줄까지 보는 까닭)
beat_case() {
  local d="$1" how="$2"; mkdir -p "$d/repo"; echo "$START" > "$d/clock"; : > "$d/claims"; echo 0 > "$d/poll"
  ( cd "$d/repo" && git init -q . && git -c user.email=a@b -c user.name=t commit -q --allow-empty -m x
    sha="$(git rev-parse HEAD)"
    # shellcheck disable=SC1090
    . "$TOOL"
    mg_now() { cat "$d/clock"; }
    sleep() {
      local c=$(( $(cat "$d/clock") + $1 )); echo "$c" > "$d/clock"
      [[ -n "$MG_CHILD" && $c -ge $((START + 600)) ]] || return 0
      : > "$d/ten"; while kill -0 "$MG_CHILD" 2>/dev/null; do /bin/sleep 0.05; done
    }
    mg_run() { until [[ -f "$d/ten" ]]; do /bin/sleep 0.05; done; if [[ "$how" == cut ]]; then echo "── 도는 중"; else echo "$LAST"; fi; [[ "$how" != fail ]]; }
    gh() {
      case "$*" in
        *headRefOid*) echo "$sha" ;;
        "pr view"*mergeStateStatus*) echo $(( $(cat "$d/poll") + 1 )) > "$d/poll"; if [[ "$(cat "$d/poll")" -lt 3 ]]; then echo "$g1"; else echo "$g4"; fi ;;
        "pr view"*statusCheckRollup*) echo "$g1" ;;
        *annotations*) echo 1 ;;
        *"context=mac-gap/claim"*) echo "$(( $(cat "$d/clock") - START )) $*" >> "$d/claims" ;;
        *) : ;;
      esac
    }
    GITHUB_REPOSITORY=o/r MAC_GAP_DIR="$d/logs" mg_merge 5
  ) > "$d/out.txt" 2> "$d/err.txt"
}
heard() { sed -n "s/^\([0-9]*\) .*description=$2 .*/\1/p" "$WORK/$1/claims" | tr '\n' ' ' | sed 's/ $//'; }   # heard <폴더> <held|released> → 신호를 남긴 때들
beat_case "$WORK/b1" pass; rc=$?
[[ $rc -eq 0 && "$(heard b1 held)" == "0 180 360 540" ]] && ok "G10a 10분 도는 동안 0 · 3 · 6 · 9분에 신호가 하나씩 남는다" || fail "G10a rc=$rc 신호 [$(heard b1 held)] $(cat "$WORK/b1/err.txt")"
[[ -z "$(heard b1 released)" ]] && ok "G10b 합쳤으면 놓음을 남기지 않는다" || fail "G10b $(heard b1 released)"
[[ "$(grep -c 'state=success' "$WORK/b1/claims")" == "$(wc -l < "$WORK/b1/claims" | tr -d ' ')" ]] && ok "G10c 신호의 상태 값은 success 다 (pending 이면 도구가 죽었을 때 합칠 수 없게 된다)" || fail "G10c $(cat "$WORK/b1/claims")"
beat_case "$WORK/b2" fail; rc=$?
[[ $rc -eq 1 && "$(heard b2 released)" == 600 && "$(tail -1 "$WORK/b2/claims")" == *"description=released"* ]] && ok "G10d 못 합치고 끝나면 마지막 신호가 놓음이다" || fail "G10d rc=$rc $(cat "$WORK/b2/claims")"
beat_case "$WORK/b5" cut; rc=$?
[[ $rc -eq 1 && "$(cat "$WORK/b5/out.txt")" == *"끝 줄이 없다"* && "$(cat "$WORK/b5/out.txt")" != *"이 맥에서 통과"* ]] \
  && ok "G10i 끝 코드가 0 이어도 시험 실행기의 끝 줄이 없으면 통과로 세지 않는다" || fail "G10i rc=$rc $(cat "$WORK/b5/out.txt")"
# 끊는 두 경우: 조각이 도는 중에 도구를 끊는다. 이 가짜 시계는 읽을 때마다 1분씩 가므로, 신호를 남기는 것이 남아 있으면 줄이 금방 늘어난다
cut_case() { # cut_case <폴더> <신호 이름: TERM|KILL> → 끝 코드
  local d="$1" p c rc; mkdir -p "$d/repo"; echo "$START" > "$d/clock"; : > "$d/claims"
  ( cd "$d/repo" && git init -q . && git -c user.email=a@b -c user.name=t commit -q --allow-empty -m x
    sha="$(git rev-parse HEAD)"
    # shellcheck disable=SC1090
    . "$TOOL"
    mg_now() { local c=$(( $(cat "$d/clock") + 60 )); echo "$c" > "$d/clock"; echo "$c"; }
    sleep() { /bin/sleep 0.05; }
    mg_run() { echo x > "$d/started"; /bin/sleep 60; }
    gh() {
      case "$*" in
        *headRefOid*) echo "$sha" ;;
        "pr view"*statusCheckRollup*) echo "$g1" ;;
        *annotations*) echo 1 ;;
        *"context=mac-gap/claim"*) echo "0 $*" >> "$d/claims" ;;
        *) : ;;
      esac
    }
    GITHUB_REPOSITORY=o/r MAC_GAP_DIR="$d/logs" mg_merge 5
  ) > "$d/out.txt" 2>&1 &
  p=$!
  until [[ -s "$d/started" ]]; do /bin/sleep 0.05; done
  c="$(pgrep -P "$p" | head -1)"; echo "$c" > "$d/child"
  kill "-$2" "$p"; wait "$p" 2>/dev/null; rc=$?
  echo "$rc"
}
rc="$(cut_case "$WORK/b3" TERM)"
[[ "$rc" == 130 && "$(tail -1 "$WORK/b3/claims")" == *"description=released"* ]] && ok "G10e 도는 중에 끊으면 놓음을 남긴다" || fail "G10e rc=$rc $(tail -1 "$WORK/b3/claims")"
/bin/sleep 0.3
! kill -0 "$(cat "$WORK/b3/child")" 2>/dev/null && ok "G10f 끊으면 돌던 시험도 함께 끝난다" || fail "G10f 시험이 남아 돈다"
rc="$(cut_case "$WORK/b4" KILL)"; n="$(wc -l < "$WORK/b4/claims" | tr -d ' ')"; /bin/sleep 0.5
[[ "$n" -ge 1 && "$(wc -l < "$WORK/b4/claims" | tr -d ' ')" == "$n" ]] && ok "G10g 강제로 멈추면 새 신호가 0개다" || fail "G10g $n → $(wc -l < "$WORK/b4/claims")"
kill "$(cat "$WORK/b4/child")" 2>/dev/null
[[ "$(bash "$TOOL" covers "2" "held")" == no ]] && ok "G10h 신호는 통과 기록으로 읽히지 않는다" || fail "G10h"

echo "G11. 같은 조각을 두 번 돌리지 않는다 — 이 맥에서 도는 것은 자리를 못 받은 조각뿐이다"
shard_s() { printf '{"__typename":"CheckRun","status":"%s","name":"Shard (macos %s/7)","conclusion":"","detailsUrl":"https://github.com/o/r/actions/runs/9/job/%s"}' "$2" "$1" "$1"; }   # 안 끝난 조각 <번호> <상태>
ran() { tr '\n' ' ' < "$WORK/$1/runs.log" | sed 's/ $//'; }
notes() { sed -n 's/^.*description=\(shards=[0-9,]*\) .*$/\1/p' "$WORK/$1/statuses.log" | tr '\n' ' ' | sed 's/ $//'; }
# 조각 2 는 앞서 통과한 기록이 있고, 3 은 새로 생긴 못 돈 조각, 4 는 GitHub 이 지금 돌리고, 5 는 다시 줄만 서 있고(앞 시도에서 자리를 못 받음), 6 은 첫 시도의 줄에 서 있다
d="$WORK/s1"; mkdir -p "$d"
echo '{"statuses":[{"context":"mac-gap/claim","state":"success","description":"held · x"},{"context":"mac-gap/local","state":"success","description":"shards=2 · 이 맥 2 · GitHub 없음"}]}' > "$d/status.json"
echo '{"id":5,"run_id":9,"run_attempt":2,"name":"Shard (macos 5/7)","status":"queued","conclusion":null,"runner_id":0,"steps":[]}' > "$d/job5.json"
echo '{"id":6,"run_id":9,"run_attempt":1,"name":"Shard (macos 6/7)","status":"queued","conclusion":null,"runner_id":0,"steps":[]}' > "$d/job6.json"
echo '{"jobs":[{"id":500,"name":"Shard (macos 5/7)","conclusion":"cancelled","runner_id":0,"steps":[],"completed_at":"T1"}]}' > "$d/attempt1.json"
now1="$(roll BLOCKED "$(shard 1 SUCCESS)" "$(shard 2 CANCELLED)" "$(shard 3 CANCELLED)" "$(shard_s 4 IN_PROGRESS)" "$(shard_s 5 QUEUED)" "$(shard_s 6 QUEUED)" "$(contracts FAILURE)")"
done1="$(roll BLOCKED "$(shard 1 SUCCESS)" "$(shard 2 CANCELLED)" "$(shard 3 CANCELLED)" "$(shard 4 SUCCESS)" "$(shard 5 CANCELLED)" "$(shard 6 SUCCESS)" "$(contracts FAILURE)")"
merge_case "$d" "$now1" "$now1" "$now1" "$done1" "$(roll CLEAN "$(shard 2 CANCELLED)" "$(shard 3 CANCELLED)" "$(shard 4 SUCCESS)" "$(shard 5 CANCELLED)" "$(shard 6 SUCCESS)" "$(contracts SUCCESS)")"; rc=$?
[[ $rc -eq 0 && "$(ran s1)" == "3 5" ]] && ok "G11a 새로 생긴 못 돈 조각(3)과 다시 줄만 서 있는 조각(5)만 이 맥에서 돈다" || fail "G11a rc=$rc 돈 조각 [$(ran s1)] $(cat "$d/out.txt" "$d/err.txt")"
[[ "$(ran s1)" != *2* && "$(ran s1)" != *4* && "$(ran s1)" != *6* ]] && ok "G11b 이미 통과한 조각 · GitHub 이 지금 돌리는 조각 · 첫 시도의 줄에 선 조각은 0번" || fail "G11b [$(ran s1)]"
[[ "$(notes s1)" == "shards=2,3 shards=2,3,5" ]] && ok "G11c 통과 기록은 조각마다 바로, 앞의 것과 합쳐져 남는다" || fail "G11c [$(notes s1)]"
# 기록을 한 번 남긴 뒤에 다른 조각이 자리를 못 받는다 (고치기 전에는 기록이 있으면 새 조각을 보지 않았다)
n1="$(roll BLOCKED "$(shard 3 CANCELLED)" "$(shard 7 SUCCESS)" "$(contracts FAILURE)")"; n2="$(roll BLOCKED "$(shard 3 CANCELLED)" "$(shard 7 CANCELLED)" "$(contracts FAILURE)")"
merge_case "$WORK/s2" "$n1" "$n2" "$n2" "$(roll CLEAN "$(shard 3 CANCELLED)" "$(shard 7 CANCELLED)" "$(contracts SUCCESS)")"; rc=$?
[[ $rc -eq 0 && "$(ran s2)" == "3 7" && "$(notes s2)" == "shards=3 shards=3,7" ]] && ok "G11d 기록을 남긴 뒤 새로 생긴 못 돈 조각도 돌린다" || fail "G11d rc=$rc 돈 조각 [$(ran s2)] 기록 [$(notes s2)]"
# 앞 조각이 도는 동안 GitHub 이 다음 조각을 돌리기 시작했다 · 통과시켰다 — 돌리기 바로 앞에서 다시 읽는다
d="$WORK/s3"; mkdir -p "$d"; roll BLOCKED "$(shard 3 CANCELLED)" "$(shard_s 4 IN_PROGRESS)" "$(shard 5 SUCCESS)" "$(contracts FAILURE)" > "$d/fresh.json"
m1="$(roll BLOCKED "$(shard 3 CANCELLED)" "$(shard 4 CANCELLED)" "$(shard 5 CANCELLED)" "$(contracts FAILURE)")"; m2="$(roll BLOCKED "$(shard 3 CANCELLED)" "$(shard 4 SUCCESS)" "$(shard 5 SUCCESS)" "$(contracts FAILURE)")"
merge_case "$d" "$m1" "$m2" "$(roll CLEAN "$(shard 3 CANCELLED)" "$(shard 4 SUCCESS)" "$(shard 5 SUCCESS)" "$(contracts SUCCESS)")"; rc=$?
[[ $rc -eq 0 && "$(ran s3)" == 3 && "$(notes s3)" == "shards=3 shards=3,5" ]] && ok "G11e 그 사이 GitHub 이 맡은 조각은 이 맥에서 돌리지 않는다" || fail "G11e rc=$rc 돈 조각 [$(ran s3)] 기록 [$(notes s3)] $(cat "$d/out.txt")"
# 사람이 취소한 조각(주석도 앞 시도도 없음)은 지금처럼 막는다
d="$WORK/s4"; mkdir -p "$d"; echo '{"id":6,"run_id":9,"run_attempt":1,"name":"Shard (macos 6/7)","conclusion":"cancelled","runner_id":8,"steps":[{"name":"x"}],"completed_at":"T1"}' > "$d/job6.json"
( . "$TOOL"; gh() { case "$*" in *annotations*) echo 0 ;; *"/actions/jobs/6") cat "$d/job6.json" ;; esac; }; mg_seats o/r "$d/known" <<<"$g1" ) > "$d/seats"; o="$(cat "$d/seats")"
[[ "$o" == "Shard (macos 1/7)${T}theirs"$'\n'"Shard (macos 6/7)${T}real" ]] && ok "G11f 사람이 취소했거나 시간이 넘은 조각은 이 맥에서 돌리지 않고 막는다" || fail "G11f [$o]"
grep -q -- '--jobs "$MG_JOBS" --retry-alone' "$TOOL" && grep -q '^MG_JOBS=4 ' "$TOOL" && ok "G11g 조각은 시험을 4개씩 돌리고, 함께 돌다 실패한 것만 혼자 한 번 더 돌린다" || fail "G11g"

echo "G4. 워크플로"
if [[ -f "$WF" ]]; then
  c=0
  grep -q 'name: Contracts (macos-latest)' "$WF" && c=$((c+1)) || echo "      (1) 필수 검사 이름이 바뀜"
  grep -q 'name: Contracts (ubuntu-latest)' "$WF" && c=$((c+1)) || echo "      (2) 필수 검사 이름이 바뀜"
  grep -q 'tools/mac-gap.sh verdict' "$WF" && c=$((c+1)) || echo "      (3) Contracts (macos-latest) 가 도구를 부르지 않음"
  [[ $c -eq 3 ]] && ok "G4 필수 검사 이름 그대로 · 판정은 도구가" || fail "G4 $c/3"
fi

echo
echo "── $PASS passed, $FAIL failed"
[[ $FAIL -eq 0 ]]
