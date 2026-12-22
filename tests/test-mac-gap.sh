#!/usr/bin/env bash
# test-mac-gap.sh — tools/mac-gap.sh: 맥 자리를 못 받은 조각만 구별하고, 이 맥의 통과 기록이 있어야 Contracts 가 통과한다.
#   G1. 진짜 실패 · 사람이 취소한 것은 막고, 자리를 못 받은 취소만 못 돈 조각으로 센다
#   G2. 기록(shards=6,7)이 못 돈 조각을 모두 덮어야 통과
#   G3. verdict: 조각이 다 통과 · 못 돈 조각 + 기록 있음 · 못 돈 조각 + 기록 없음 · 진짜 실패 (가짜 gh)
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
o="$(bash "$TOOL" rollup gaprows <<<"$cp1" 2>"$e")"
[[ "$o" == "Shard (macos 6/7)${T}https://github.com/o/r/actions/runs/9/job/6" && ! -s "$e" ]] && ok "G5b 자리를 못 받은 취소가 보인다 · jq 오류 없음" || fail "G5b [$o] $(cat "$e")"
o="$(bash "$TOOL" rollup pending <<<"$cp1" 2>"$e")"; [[ "$o" == 0 && ! -s "$e" ]] && ok "G5c 안 끝난 검사 0" || fail "G5c [$o] $(cat "$e")"
o="$(bash "$TOOL" rollup contracts <<<"$cp1" 2>"$e")"; [[ "$o" == FAILURE && ! -s "$e" ]] && ok "G5d 필수 맥 판정 결론" || fail "G5d [$o]"

# mg_merge 를 불러 써서 돌린다: 가짜 gh · 가짜 sleep · 가짜 mg_run (조각을 정말 돌리지 않고 부른 횟수만 센다)
merge_case() { # merge_case <dir> <판1> [<판2> ...] → 판은 차례로 돌려주고 마지막 판은 되풀이. 상태는 $dir/ 에 남는다
  local d="$1"; shift; mkdir -p "$d/repo"; local i=0 p
  for p in "$@"; do i=$((i+1)); printf '%s' "$p" > "$d/poll$i.json"; done
  echo "$i" > "$d/last"; : > "$d/runs.log"; : > "$d/statuses.log"; echo 0 > "$d/poll"; rm -f "$d/merged"
  ( cd "$d/repo" && git init -q . && git -c user.email=a@b -c user.name=t commit -q --allow-empty -m x
    sha="$(git rev-parse HEAD)"
    # shellcheck disable=SC1090
    . "$TOOL"
    sleep() { :; }
    mg_run() { echo "$1" >> "$d/runs.log"; echo "통과 줄"; return 0; }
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
            *) jq -r "$expr" < <(cur) ;;
          esac ;;
        "pr merge") touch "$d/merged"; echo merged ;;
        "api repos/o/r/check-runs/"*|"api "*) case "$*" in *annotations*) echo 1 ;; *statuses*) echo "$*" >> "$d/statuses.log" ;; esac ;;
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
[[ ! -s "$WORK/m2/err.txt" ]] && ok "G5g 폴링 내내 jq 오류가 없다" || fail "G5g $(head -3 "$WORK/m2/err.txt")"
[[ "$(wc -l < "$WORK/m2/runs.log" | tr -d ' ')" == 1 ]] && ok "G5h 같은 커밋에서 이 맥이 통과시킨 조각은 다시 돌리지 않는다 (1번)" || fail "G5h 돈 횟수 $(wc -l < "$WORK/m2/runs.log" | tr -d ' ')"
[[ "$(wc -l < "$WORK/m2/statuses.log" | tr -d ' ')" == 1 ]] && ok "G5i 확인 기록은 한 번만 남긴다" || fail "G5i"

echo "G4. 워크플로"
WF="$ROOT/.github/workflows/core-ci.yml"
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
