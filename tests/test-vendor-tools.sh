#!/usr/bin/env bash
# test-vendor-tools.sh — 본체를 싣는 도구(목록 만들기 · 템플릿 지문 · 호스트의 말로 바꾸기 · 확인)는 파일마다 프로그램을 띄우지 않는다
#   V1. 만든 목록과 지문이 파일마다 하나씩 낸 것과 글자까지 같다 — 빈칸이 든 이름 · 링크 · 빈 파일까지
#   V2. sha256sum 만 있는 곳과 shasum 만 있는 곳에서, 지역 설정이 달라도 같은 것이 나온다
#   V3. 지문을 못 낸 파일이 하나라도 있으면 그 이름을 말하고 멈춘다 — 있던 목록과 지문은 그대로 둔다
#   V4. 파일이 늘어도 프로그램을 띄우는 횟수는 그대로다 (시간은 보지 않는다 — 바쁜 컴퓨터에서 헛되이 실패한다)
#   V5. 호스트의 말로 바꾸는 차례와 결과
#   V6. 확인 도구가 받는 것과 거절하는 것, 그리고 그 말
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PASS=0; FAIL=0
ok()   { echo "  ✓ $1"; PASS=$((PASS+1)); }
fail() { echo "  ✖ FAIL: $1"; FAIL=$((FAIL+1)); }
eq()   { if [[ "$2" == "$3" ]]; then ok "$1"; else fail "$1"; diff <(printf '%s\n' "$2") <(printf '%s\n' "$3") | head -6; fi; }
WORK="$(mktemp -d "${TMPDIR:-/tmp}/scv-vendor-tools.XXXXXX")"; trap 'rm -rf "$WORK"' EXIT
export SCV_TEST_STARTS="$WORK/starts"; : > "$SCV_TEST_STARTS"
mkdir -p "$WORK/tmp"

# ── 도구가 쓰는 명령만 든 PATH. 띄울 때마다 이름을 적고 진짜를 부른다. 지문 프로그램은 하나만 두거나 두지 않는다
#    rm 은 적기만 한다. 그래서 자리를 말하지 않은 mktemp 는 이 폴더 안에 만든다 — 맥의 mktemp 는 TMPDIR 을 보지 않아, 두면 사용자의 임시 폴더에 쌓인다
if command -v sha256sum >/dev/null 2>&1; then SHA="\"$(command -v sha256sum)\""; else SHA="\"$(command -v shasum)\" -a 256"; fi
stand_in() { printf '#!/bin/sh\necho "%s" >> "$SCV_TEST_STARTS"\n%s\n' "$2" "$3" > "$1/$2"; chmod +x "$1/$2"; } # <폴더> <이름> <할 일>
commands() { # commands <폴더> <sha256sum | shasum | none>
  local c
  mkdir -p "$1"
  for c in bash cat tr sed head tail find awk sort xargs wc cksum mv cp dirname basename readlink perl grep env; do
    stand_in "$1" "$c" "exec \"$(type -P "$c")\" \"\$@\""
  done
  stand_in "$1" mktemp "[ \$# -gt 0 ] || set -- '$WORK/tmp/tmp.XXXXXX'; exec \"$(type -P mktemp)\" \"\$@\""
  stand_in "$1" rm ":"
  case "$2" in
    sha256sum) stand_in "$1" sha256sum "exec $SHA \"\$@\"" ;;
    shasum)    stand_in "$1" shasum "shift 2; exec $SHA \"\$@\"" ;;   # 부르는 꼴은 늘 shasum -a 256 <파일…>
  esac
}
commands "$WORK/sum" sha256sum; commands "$WORK/sha" shasum; commands "$WORK/none" none

# ── 본체를 닮은 작은 폴더
tree() {
  local d="$1"
  mkdir -p "$d/core/scripts/lib" "$d/core/template/hooks" "$d/core/DeckUI/src/deck/decks/mine" "$d/core/DeckUI/src/deck/decks/refund" "$d/core/node_modules/x" "$d/tools"
  cp "$ROOT/core/scripts/compute-template-digest.sh" "$d/core/scripts/"
  cp "$ROOT/core/scripts/lib/file-hashes.sh" "$ROOT/core/scripts/lib/template-digest.sh" "$d/core/scripts/lib/"
  printf '1.2.3\n' > "$d/VERSION"; printf '1\n' > "$d/CORE_API"; printf '2.0.0\n' > "$d/TEMPLATE_VERSION"
  printf 'source_repository: example/repo\n' > "$d/SOURCE_INFO"
  printf 'a b\n' > "$d/core/a b.md"; printf 'two' > "$d/core/a  b.md"; : > "$d/core/empty.md"; printf '*\n' > "$d/core/*star.md"
  printf '한글\n' > "$d/core/한 글.md"; printf 't\n' > "$d/core/total"; ln -s 'a b.md' "$d/core/link.md"
  printf '{}\n' > "$d/core/DeckUI/src/deck/decks/mine/deck.json"; printf '{}\n' > "$d/core/DeckUI/src/deck/decks/refund/deck.json"
  printf 'x\n' > "$d/core/node_modules/x/x.js"; printf 'tool\n' > "$d/tools/t.sh"
  template "$d/core/template"; ln -s 'guard one.sh' "$d/core/template/hooks/link.sh"
}
template() {
  mkdir -p "$1/hooks"
  printf 'hello\n' > "$1/a b.md"; printf 'no newline' > "$1/한 글.md"; : > "$1/empty"; printf 'echo\n' > "$1/hooks/guard one.sh"
}
# 목록에 들어갈 이름 — 차례까지 그대로. 만들어진 폴더(node_modules)와 만들어진 문서(mine)는 빠지고, 없는 SOURCE_COMMIT · SOURCE_DATE 도 빠진다
NAMES='CORE_API
SOURCE_INFO
TEMPLATE_VERSION
VERSION
core/*star.md
core/DeckUI/src/deck/decks/refund/deck.json
core/TEMPLATE_DIGEST
core/a  b.md
core/a b.md
core/empty.md
core/link.md
core/scripts/compute-template-digest.sh
core/scripts/lib/file-hashes.sh
core/scripts/lib/template-digest.sh
core/template/a b.md
core/template/empty
core/template/hooks/guard one.sh
core/template/hooks/link.sh
core/template/한 글.md
core/total
core/한 글.md
tools/t.sh'
one() { eval "$SHA" < "$1" | awk '{print $1}'; }                # 표준 입력으로 하나씩 — 이름이 섞일 자리가 없다
MANIFEST="$ROOT/tools/generate-manifest.sh"; DIGEST="$ROOT/core/scripts/compute-template-digest.sh"; APPLY="$ROOT/tools/materialize-profile.sh"

echo "V1. 하나씩 낸 것과 글자까지 같다"
tree "$WORK/t"; o="$(bash "$MANIFEST" --root "$WORK/t" 2>&1)" || fail "V1 목록을 만들지 못함: $o"
sums="" files=""
while IFS= read -r n; do
  h="$(one "$WORK/t/$n")"; s="$(wc -c < "$WORK/t/$n" | tr -d ' ')"
  sums="$sums$h  $n"$'\n'; files="$files${files:+,$'\n'}    {\"path\": \"$n\", \"sha256\": \"$h\", \"size\": $s}"
done <<< "$NAMES"
eq "V1a SHA256SUMS" "$sums" "$(cat "$WORK/t/SHA256SUMS")"$'\n'
# 이 시험에 적힌 지문 셋은 고치기 전 도구(0.136.0)가 같은 폴더에서 낸 값이다
D=d5e212cc829c469a187bd5b58b241b72fac4a27f3e60bee4163c5bcdb6915207
eq "V1b 템플릿 지문 — 링크는 가리키는 글로 본다" "$D" "$(cat "$WORK/t/core/TEMPLATE_DIGEST")"
eq "V1c core-manifest.json" '{
  "schema_version": 1,
  "name": "scv-core",
  "version": "1.2.3",
  "core_api": 1,
  "template_version": "2.0.0",
  "template_digest": "'"$D"'",
  "source_repository": "example/repo",
  "source_commit": "",
  "profile_id": "canonical",
  "files": [
'"$files"'
  ]
}' "$(cat "$WORK/t/core-manifest.json")"
mkdir -p "$WORK/void"; template "$WORK/dangling"; ln -s nowhere "$WORK/dangling/broken"; ln -s 'a b.md' "$WORK/dangling/two words"
eq "V1d 끊긴 링크 · 이름에 빈칸이 든 링크도 지문에 들어간다" c08331eca039bf449bb4fb84b9e4ce33036ed0ff2292b5e5a378716cba6736d9 "$(bash "$DIGEST" --template-dir "$WORK/dangling")"
eq "V1e 빈 폴더의 지문" e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855 "$(bash "$DIGEST" --template-dir "$WORK/void")"

echo "V2. 지문 프로그램이 하나만 있는 곳"
for p in sum sha; do
  # 지역 설정 C — 맥의 wc 는 여기서 이름의 한글을 ? 로 찍는다
  tree "$WORK/$p-t"; o="$(PATH="$WORK/$p" LC_ALL=C bash "$MANIFEST" --root "$WORK/$p-t" 2>&1)" || fail "V2 $p 목록을 만들지 못함: $o"
  diff -r "$WORK/t" "$WORK/$p-t" > "$WORK/d" 2>&1 && ok "V2 $([[ $p == sum ]] && echo sha256sum || echo "shasum") 만 있고 지역 설정이 C 여도 모든 파일이 같다" || fail "V2 $p 다름 — $(head -3 "$WORK/d")"
done
grep -qx sha256sum "$SCV_TEST_STARTS" && grep -qx shasum "$SCV_TEST_STARTS" && ok "V2 두 프로그램이 실제로 불렸다" || fail "V2 불린 것: $(sort -u "$SCV_TEST_STARTS" | tr '\n' ' ')"

echo "V3. 지문을 못 내면 멈춘다"
kept() { echo old > "$1/SHA256SUMS"; echo old > "$1/core-manifest.json"; echo old > "$1/core/TEMPLATE_DIGEST"; }
stops() { # stops <이름> <폴더> <PATH> <나와야 할 말>
  local o rc
  o="$(PATH="$3" bash "$MANIFEST" --root "$2" 2>&1)"; rc=$?
  [[ $rc -ne 0 && "$o" == *"$4"* ]] && ok "$1 — $4" || fail "$1 끝 코드 $rc · $o"
}
tree "$WORK/b"; ln -s nowhere "$WORK/b/core/broken link.md"; kept "$WORK/b"
stops "V3a 끊긴 링크" "$WORK/b" "$PATH" "no SHA-256 for: core/broken link.md"
eq "V3a 있던 목록은 그대로" "old old" "$(cat "$WORK/b/SHA256SUMS" "$WORK/b/core-manifest.json" | tr '\n' ' ' | sed 's/ $//')"
# 한 파일의 줄만 빠뜨리고 성공이라고 끝나는 지문 프로그램 — 고치기 전에는 틀린 지문이 끝 코드 0 으로 나갔다
commands "$WORK/skip" none; stand_in "$WORK/skip" sha256sum "$SHA \"\$@\" | grep -v \"\$SCV_TEST_SKIP\"; exit 0"
export SCV_TEST_SKIP='a  b'; tree "$WORK/s"; stops "V3b 한 파일이 빠진 목록" "$WORK/s" "$WORK/skip" "no SHA-256 for: core/a  b.md"
export SCV_TEST_SKIP='guard one'; kept "$WORK/s"; stops "V3c 한 파일이 빠진 템플릿 지문" "$WORK/s" "$WORK/skip" "no SHA-256 for: ./hooks/guard one.sh"
eq "V3c 있던 지문은 그대로" "old" "$(cat "$WORK/s/core/TEMPLATE_DIGEST")"
o="$(PATH="$WORK/skip" bash "$DIGEST" --template-dir "$WORK/dangling" 2>/dev/null)" && fail "V3d 지문이 나왔다: $o" || eq "V3d 지문 도구만 불러도 값 없이 실패한다" "" "$o"
# 파일 없이 불리면(링크의 지문이 그렇다) 아무것도 내지 않고 성공이라고 끝나는 지문 프로그램
commands "$WORK/mute" none; stand_in "$WORK/mute" sha256sum "[ \$# -gt 0 ] || exit 0; exec $SHA \"\$@\""
o="$(PATH="$WORK/mute" bash "$DIGEST" --template-dir "$WORK/dangling" 2>&1)" && fail "V3e 링크의 지문이 비었는데 나왔다: $o" \
  || { [[ "$o" == *"no SHA-256 for: ./broken"* || "$o" == *"no SHA-256 for: ./two words"* ]] && ok "V3e 링크의 지문이 비어도 그 링크를 말하고 멈춘다" || fail "V3e 멈췄지만 링크를 말하지 않음: $o"; }
stops "V3f 지문 프로그램이 없는 곳" "$WORK/s" "$WORK/none" "sha256sum or shasum is required"
# 한 파일의 지문에서 한 글자를 잘라 먹고 성공이라고 끝나는 지문 프로그램
commands "$WORK/cut" none; stand_in "$WORK/cut" sha256sum "$SHA \"\$@\" | sed 's/^.\\(.*a  b[.]md\\)\$/\\1/'"
stops "V3g 한 글자 짧은 지문" "$WORK/s" "$WORK/cut" "no SHA-256 for: core/a  b.md"

echo "V4. 파일이 늘어도 프로그램 수는 그대로"
starts() { : > "$SCV_TEST_STARTS"; PATH="$WORK/sum" bash "$@" > "$WORK/log" 2>&1 || { echo "실패 $* — $(tail -1 "$WORK/log")"; return; }; wc -l < "$SCV_TEST_STARTS" | tr -d ' '; }
PROFILE="$ROOT/tests/fixtures/codex.env"
tree "$WORK/few"; tree "$WORK/many"
for ((i = 0; i < 40; i++)); do printf 'action:work %s\n' "$i" > "$WORK/many/core/more $i.md"; printf '%s\n' "$i" > "$WORK/many/core/template/more $i"; done
a="$(starts "$DIGEST" --template-dir "$WORK/few/core/template")"; eq "V4a 템플릿 지문 — ${a}번" "$a" "$(starts "$DIGEST" --template-dir "$WORK/many/core/template")"
a="$(starts "$MANIFEST" --root "$WORK/few")"; eq "V4b 목록 — ${a}번" "$a" "$(starts "$MANIFEST" --root "$WORK/many")"
a="$(starts "$APPLY" --root "$WORK/few/core" --profile "$PROFILE")"; eq "V4c 호스트의 말로 바꾸기 — ${a}번" "$a" "$(starts "$APPLY" --root "$WORK/many/core" --profile "$PROFILE")"
eq "V4d 늘린 파일도 빠짐없이 바뀌었다" "40" "$(grep -lF '$scv:work ' "$WORK/many/core/"more*.md | wc -l | tr -d ' ')"

echo "V5. 바꾸는 차례와 결과"
words() { # words <폴더> — 바꿀 말이 든 문서 셋과 셸 파일
  mkdir -p "$1/protocols" "$1/template"
  printf '%s\n' 'action:help action:work action:workspace action:install action:install-deps action:set-models action:none' 'the host agent, SCV_CORE_ROOT, {{SCV_ARGS}}' '```!' > "$1/말.md"
  printf '%s' '{{SCV_HOST_ARGUMENT_CONTEXT}}' > "$1/끝 줄바꿈 없음.md"
  printf '%s\n' '```!' '  ```!  ' '```bash' 'text ```!' > "$1/protocols/p.md"
  printf '%s\n' '#!/usr/bin/env bash' 'echo "action:work"' > "$1/s.sh"; printf '%s\n' '#!/usr/bin/env node' '"action:work"' > "$1/s.mjs"
  printf '%s\n' 'action:work' > "$1/template/말.md"; printf '%s\n' 'action:work' > "$1/그림.png"
}
words "$WORK/c"; bash "$APPLY" --root "$WORK/c" --profile "$ROOT/tests/fixtures/claude-code.env" > /dev/null || fail "V5 claude-code"
eq "V5a 긴 이름이 앞의 짧은 이름에 먹히지 않는다" '/scv:help /scv:work /scv:workspace /scv:install /scv:install-deps /scv:set-models action:none
Claude Code, CLAUDE_PLUGIN_ROOT, "${SCV_ARGS[@]}"
```!' "$(cat "$WORK/c/말.md")"
eq "V5b 여러 줄짜리 말 · 끝 줄바꿈 없는 파일" '<scv-action-arguments>
$ARGUMENTS
</scv-action-arguments>
.inside the block.' "$(sed -n 1,3p "$WORK/c/끝 줄바꿈 없음.md"; printf .; tail -1 "$WORK/c/끝 줄바꿈 없음.md")"
eq "V5c 실행되는 코드 칸은 지시문에서만 보통 칸이 된다" '```bash
  ```bash
```bash
text ```!' "$(cat "$WORK/c/protocols/p.md")"
eq "V5d 템플릿과 글이 아닌 파일은 그대로" "action:work action:work" "$(cat "$WORK/c/template/말.md" "$WORK/c/그림.png" | tr '\n' ' ' | sed 's/ $//')"
# 바뀐 말 속에 뒤에서 바꿀 말이 들어 있으면 그것도 바뀐다 · 바뀐 말의 $1 \1 @ 는 글자 그대로다
sed -e 's/^SCV_HOST_LABEL=.*/SCV_HOST_LABEL=SCV_CORE_ROOT $1 \\1 @x\/y/' -e 's/^SCV_ROOT_ENV=.*/SCV_ROOT_ENV=OTHER_ROOT/' "$ROOT/tests/fixtures/codex.env" > "$WORK/odd.env"
words "$WORK/x"; bash "$APPLY" --root "$WORK/x" --profile "$WORK/odd.env" > /dev/null || fail "V5 codex"
eq "V5e 앞에서 바꾼 말도 뒤의 차례를 지난다" 'OTHER_ROOT $1 \1 @x/y, OTHER_ROOT, "${SCV_ARGS[@]}"' "$(sed -n 2p "$WORK/x/말.md")"
eq "V5f 셸 파일에는 머리말이 한 번 들어간다" '#!/usr/bin/env bash
scv='"'"'$scv'"'"'
echo "$scv:work"' "$(cat "$WORK/x/s.sh")"
eq "V5h 셸 파일이 아니면 #! 로 시작해도 머리말이 들어가지 않는다" '#!/usr/bin/env node
"$scv:work"' "$(cat "$WORK/x/s.mjs")"
# 딸린 패키지가 깔린 본체는 글 파일이 1만 개가 넘어, 이름을 인자로 넘기면 한도(맥 1MB)에 걸려 멈춘다 — 인자를 적게만 받는 perl 로 본다
words "$WORK/m"; for i in {1..30}; do echo 'action:work' > "$WORK/m/$i.md"; done
commands "$WORK/few" none; stand_in "$WORK/few" perl "[ \$# -lt 20 ] || { echo \"Argument list too long: \$#\" >&2; exit 126; }; exec \"$(type -P perl)\" \"\$@\""
o="$(PATH="$WORK/few" bash "$APPLY" --root "$WORK/m" --profile "$ROOT/tests/fixtures/codex.env" 2>&1)"; rc=$?
[[ $rc -eq 0 && "$(cat "$WORK"/m/[0-9]*.md | sort -u)" == '$scv:work' ]] && ok "V5i 파일 이름을 인자로 넘기지 않는다" || fail "V5i 끝 코드 $rc · $o"
mkdir -p "$WORK/bare"; o="$o$(bash "$APPLY" --root "$WORK/bare" --profile "$ROOT/tests/fixtures/codex.env" 2>&1 < /dev/null)" || fail "V5j 빈 폴더에서 멈춤: $o"
eq "V5j 파일이 많아도, 하나도 없어도 perl 의 경고가 나오지 않는다" "" "$(grep -i 'stdin' <<< "$o")"
eq "V5g 코드 칸을 스스로 실행하지 않는 호스트에서는 지시문도 그대로" "$(printf '%s\n' '```!' '  ```!  ' '```bash' 'text ```!')" "$(cat "$WORK/x/protocols/p.md")"

echo "V6. 확인 도구"
"$ROOT/tools/export-core.sh" --output "$WORK/core" > "$WORK/log" 2>&1 || fail "V6 본체를 내보내지 못함: $(tail -1 "$WORK/log")"
VERIFY="$ROOT/tools/verify-core.sh"; X="$WORK/core"; GOOD="SCV Core verified: v$(cat "$ROOT/VERSION") (API 1, 23 actions)"
says() { eq "$1" "$2" "$(bash "$VERIFY" --root "$X" 2>&1 | tail -1)"; }  # says <이름> <마지막 줄>
says "V6a 깨끗한 본체" "$GOOD"
for d in node_modules dist dist-deck coverage .vite .cache; do
  mkdir "$X/tools/$d"; says "V6b 있으면 안 되는 폴더 $d" "development directory leaked into export: tools/$d"; rmdir "$X/tools/$d"
done
: > "$X/core/dist"; says "V6c 이름만 같은 파일은 받는다" "$GOOD"
decks="core/DeckUI/src/deck/decks"; mkdir -p "$X/$decks/mine/deep"; echo '{}' > "$X/$decks/mine/deep/deck.json"
says "V6d 한 칸 더 깊은 문서는 보지 않는다" "$GOOD"
mv "$X/$decks/mine/deep/deck.json" "$X/$decks/mine/deck.json"; says "V6d 만들어진 문서" "generated DeckUI deck leaked into export: $decks/mine/deck.json"
mv "$X/$decks/mine/deck.json" "$WORK/outside.json"
link() { ln -sfn "$2" "$X/core/docs/a link"; says "$1" "$3"; }
link "V6e 안을 가리키는 링크" ../actions.json "$GOOD"
link "V6e 절대 경로 링크" /etc/hosts "absolute symlink is forbidden: core/docs/a link"
link "V6e 폴더 링크" ../protocols "directory symlink is forbidden: core/docs/a link -> ../protocols"
link "V6e 끊긴 링크" nowhere "broken symlink: core/docs/a link"
link "V6e 밖으로 나가는 링크" ../../../outside.json "symlink escapes export root: core/docs/a link -> ../../../outside.json"
ln -sfn ../actions.json "$X/core/docs/a link"
echo x > "$X/core/scripts/update.sh"; says "V6f 어댑터의 것" "adapter-owned entrypoint leaked into core scripts"; mv "$X/core/scripts/update.sh" "$X/core/scripts/ok.sh"
cp "$X/core/protocols/help.md" "$X/core/protocols/one more.md"; says "V6g 지시문 하나 더" "expected 23 protocols, got 24"; mv "$X/core/protocols/one more.md" "$X/core/docs/"
printf '{\n  "artifact_sha256": "%064d",\n  "x": 1\n}\n' 7 > "$X/core.lock.json"; says "V6h 잠금 파일" "$GOOD"
printf '{\n  "artifact_sha256": null x,\n}\n' > "$X/core.lock.json"; says "V6h 잠금 파일의 값이 이상함" "invalid artifact_sha256 in core.lock.json"
printf '{\n  "artifact_sha256": null\n}\n' > "$X/core.lock.json"
cp "$X/core/actions.json" "$WORK/actions.json"
owner() { # owner <액션> — 그 액션의 주인만 바꾸고 목록을 다시 만든다
  awk -v id="\"id\": \"$1\"" 'index($0, id) { hit = 5 } hit > 0 { hit--; sub(/"owner": "adapter"/, "\"owner\": \"core\"") } { print }' "$WORK/actions.json" > "$X/core/actions.json"
  bash "$MANIFEST" --root "$X" > /dev/null; says "V6i $1 의 주인" "update and set-models must be owned by the adapter"
}
owner update; owner set-models
printf ' \n' >> "$X/VERSION"; bash "$VERIFY" --root "$X" > /dev/null 2>&1 && fail "V6j 내용이 바뀌었는데 받았다" || ok "V6j 내용이 목록과 다르면 받지 않는다"
echo 1.2 > "$X/VERSION"; says "V6j 판 번호" "invalid VERSION: 1.2"

echo "PASS: $PASS  FAIL: $FAIL"
[[ $FAIL -eq 0 ]]
