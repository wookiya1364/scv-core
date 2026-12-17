#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

[[ ! -e "$ROOT/core-manifest.json" && ! -e "$ROOT/SHA256SUMS" ]] || {
  echo "source checkout contains export-only integrity metadata" >&2
  exit 1
}

PROFILE="$TMP/quoted.env"
cat > "$PROFILE" <<'EOF'
SCV_HOST_PROFILE_API=1
SCV_HOST_ID=fixture-host
SCV_HOST_LABEL='Fixture Agent'
SCV_ACTION_TEMPLATE='$scv:{action}'
SCV_ARGUMENT_STYLE=template-string
SCV_STATE_INDEX=SCV.md
SCV_LEGACY_STATE_INDEXES='CLAUDE.md|CODEX.md'
SCV_ROOT_ENV=FIXTURE_PLUGIN_ROOT
SCV_GRAPH_SKILL_PATHS='$HOME/.fixture/graph/SKILL.md'
SCV_UPDATE_OWNER=adapter
SCV_MODEL_POLICY_OWNER=adapter
SCV_PROMPTING_GUIDES=../../../prompting
SCV_AUTO_PROMPT_TAGS='machine-event other-event'
SCV_CHOICE_TOOL=PickTool
SCV_CHOICE_OFF_WHEN=FIXTURE_ATTENDED=0
SCV_SESSION_ENV=FIXTURE_SESSION_ID
SCV_AUTO_PROMPT_PREFIX=Another fixture session sent a message:
SCV_AUTO_PROMPT_SUFFIX=This came from another fixture session
EOF

"$ROOT/tools/validate-host-profile.sh" --profile "$PROFILE" >/dev/null
"$ROOT/tools/vendor-core.sh" \
  --source "$ROOT" \
  --target "$TMP/vendor/scv-core" \
  --profile "$PROFILE" >/dev/null

VENDOR="$TMP/vendor/scv-core"
"$VENDOR/tools/verify-core.sh" --root "$VENDOR" >/dev/null
grep -qF '$scv:help' "$VENDOR/core/protocols/help.md"
grep -qF '$ARGUMENTS' "$VENDOR/core/protocols/help.md"
grep -qF 'SCV_ACTION_TEMPLATE=$scv:{action}' "$VENDOR/core/host-profile.env"
# 0.59.0: 선택 키 SCV_PROMPTING_GUIDES 가 구체화에서 살아남는다 (빠지면 모델별 프롬프팅이 배포본에서 영영 꺼진다)
grep -qxF 'SCV_PROMPTING_GUIDES=../../../prompting' "$VENDOR/core/host-profile.env"
# 0.63.0: 선택 키 SCV_AUTO_PROMPT_TAGS 도 살아남고(빠지면 배포본에서 자동 알림이 다시 사람 턴이 된다), 태그 이름만 받는다
grep -qxF 'SCV_AUTO_PROMPT_TAGS=machine-event other-event' "$VENDOR/core/host-profile.env"
for bad in '<machine-event>' "'machine-event  other-event'" 'Machine-event'; do
  sed "s|^SCV_AUTO_PROMPT_TAGS=.*|SCV_AUTO_PROMPT_TAGS=$bad|" "$PROFILE" > "$TMP/bad-tags.env"
  if "$ROOT/tools/validate-host-profile.sh" --profile "$TMP/bad-tags.env" >/dev/null 2>&1; then
    echo "validator accepted SCV_AUTO_PROMPT_TAGS=$bad" >&2
    exit 1
  fi
done
# 0.64.0: 선택 키 SCV_CHOICE_TOOL 도 살아남고(빠지면 배포본에서 결정이 다시 글 속 표로 나간다), 도구 이름 하나만 받는다
grep -qxF 'SCV_CHOICE_TOOL=PickTool' "$VENDOR/core/host-profile.env"
for bad in 'Pick Tool' '1pick' 'pick;rm' '$(x)'; do
  sed "s|^SCV_CHOICE_TOOL=.*|SCV_CHOICE_TOOL=$bad|" "$PROFILE" > "$TMP/bad-choice.env"
  if "$ROOT/tools/validate-host-profile.sh" --profile "$TMP/bad-choice.env" >/dev/null 2>&1; then
    echo "validator accepted SCV_CHOICE_TOOL=$bad" >&2
    exit 1
  fi
done
# 0.64.0: 선택 키 SCV_CHOICE_OFF_WHEN 도 살아남고(빠지면 배포본의 헤드리스 실행이 없는 도구로 다시 묻게 막힌다),
# "환경 변수 이름=값" 하나만 받는다
grep -qxF 'SCV_CHOICE_OFF_WHEN=FIXTURE_ATTENDED=0' "$VENDOR/core/host-profile.env"
for bad in 'FIXTURE_ATTENDED' '1BAD=0' 'FIXTURE_ATTENDED=' 'A=0 B=1' 'A=$(x)' 'A=0;rm'; do
  sed "s|^SCV_CHOICE_OFF_WHEN=.*|SCV_CHOICE_OFF_WHEN=$bad|" "$PROFILE" > "$TMP/bad-off.env"
  if "$ROOT/tools/validate-host-profile.sh" --profile "$TMP/bad-off.env" >/dev/null 2>&1; then
    echo "validator accepted SCV_CHOICE_OFF_WHEN=$bad" >&2
    exit 1
  fi
done
# 0.65.0: 선택 키 셋 — 세션 id 환경 변수 이름, 자동 입력을 감싸는 머리 · 끝 안내문(평문 한 줄)이 살아남고, 모양이 다르면 거절한다
grep -qxF 'SCV_SESSION_ENV=FIXTURE_SESSION_ID' "$VENDOR/core/host-profile.env"
grep -qxF 'SCV_AUTO_PROMPT_PREFIX=Another fixture session sent a message:' "$VENDOR/core/host-profile.env"
grep -qxF 'SCV_AUTO_PROMPT_SUFFIX=This came from another fixture session' "$VENDOR/core/host-profile.env"
for bad in '1BAD' 'A B' 'A;rm' '$(x)'; do
  sed "s|^SCV_SESSION_ENV=.*|SCV_SESSION_ENV=$bad|" "$PROFILE" > "$TMP/bad-senv.env"
  if "$ROOT/tools/validate-host-profile.sh" --profile "$TMP/bad-senv.env" >/dev/null 2>&1; then
    echo "validator accepted SCV_SESSION_ENV=$bad" >&2
    exit 1
  fi
done
for bad in '<teammate-message>' ' leading space' 'trailing space ' "$(printf 'x%.0s' $(seq 1 201))"; do
  awk -v v="$bad" '/^SCV_AUTO_PROMPT_PREFIX=/ { print "SCV_AUTO_PROMPT_PREFIX=" v; next } { print }' "$PROFILE" > "$TMP/bad-pfx.env"
  if "$ROOT/tools/validate-host-profile.sh" --profile "$TMP/bad-pfx.env" >/dev/null 2>&1; then
    echo "validator accepted SCV_AUTO_PROMPT_PREFIX=$bad" >&2
    exit 1
  fi
done
grep -qF '"artifact_sha256": null' "$VENDOR/core.lock.json"

ARTIFACT_HASH='aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
"$ROOT/tools/vendor-core.sh" \
  --source "$ROOT" \
  --target "$TMP/vendor-with-artifact/scv-core" \
  --profile "$PROFILE" \
  --artifact-sha256 "$ARTIFACT_HASH" >/dev/null
grep -qF "\"artifact_sha256\": \"$ARTIFACT_HASH\"" \
  "$TMP/vendor-with-artifact/scv-core/core.lock.json"

# A linked worktree has a .git file rather than a .git directory. Build a tiny
# committed source repo from the current export so this test does not depend on
# whether the developer's working branch has already been committed.
"$ROOT/tools/export-core.sh" --output "$TMP/source-repo" >/dev/null
ln -s "$TMP/source-repo" "$TMP/source-repo-alias"
"$TMP/source-repo/tools/verify-core.sh" \
  --root "$TMP/source-repo-alias" >/dev/null
if [[ -n "$(find "$TMP/source-repo" -type d \
  \( -name node_modules -o -name dist -o -name dist-deck -o -name coverage -o -name .vite -o -name .cache \) \
  -print -quit)" ]]; then
  echo "export leaked a development directory" >&2
  exit 1
fi
[[ -f "$TMP/source-repo/core/DeckUI/src/deck/decks/demo-prd/deck.json" ]]
[[ -f "$TMP/source-repo/core/DeckUI/src/deck/decks/refund/deck.json" ]]
[[ ! -e "$TMP/source-repo/core/DeckUI/src/deck/decks/ai-tm-center-deck/deck.json" ]]
[[ ! -e "$TMP/source-repo/core/DeckUI/src/deck/decks/fidelity-probe/deck.json" ]]
if [[ -n "$(find "$TMP/source-repo/core/DeckUI/src/deck/decks" \
  -mindepth 1 -type d -empty -print -quit)" ]]; then
  echo "export retained an empty generated Deck directory" >&2
  exit 1
fi
if [[ -n "$(find "$TMP/source-repo" ! -type f ! -type d -print -quit)" ]]; then
  echo "export contains a link or special file" >&2
  exit 1
fi
git -C "$TMP/source-repo" init -q -b main
git -C "$TMP/source-repo" config user.email fixture@example.invalid
git -C "$TMP/source-repo" config user.name fixture
git -C "$TMP/source-repo" add .
git -C "$TMP/source-repo" commit -qm "fixture"
git -C "$TMP/source-repo" worktree add --detach "$TMP/worktree" HEAD >/dev/null
trap 'git -C "$TMP/source-repo" worktree remove --force "$TMP/worktree" >/dev/null 2>&1 || true; rm -rf "$TMP"' EXIT
mkdir -p \
  "$TMP/worktree/core/DeckUI/node_modules/pkg" \
  "$TMP/worktree/core/DeckUI/dist" \
  "$TMP/worktree/core/DeckUI/dist-deck" \
  "$TMP/worktree/core/DeckUI/.vite" \
  "$TMP/worktree/core/DeckUI/coverage" \
  "$TMP/worktree/core/DeckUI/.cache"
printf 'fixture\n' > "$TMP/worktree/core/DeckUI/node_modules/pkg/index.js"
mkdir -p "$TMP/worktree/core/DeckUI/src/deck/decks/generated-fixture"
printf '{"generated":true}\n' \
  > "$TMP/worktree/core/DeckUI/src/deck/decks/generated-fixture/deck.json"
ln -s pkg "$TMP/worktree/core/DeckUI/node_modules/pkg-link"
"$ROOT/tools/vendor-core.sh" \
  --source "$TMP/worktree" \
  --target "$TMP/from-worktree/scv-core" \
  --profile "$PROFILE" >/dev/null
"$TMP/from-worktree/scv-core/tools/verify-core.sh" \
  --root "$TMP/from-worktree/scv-core" >/dev/null
if [[ -n "$(find "$TMP/from-worktree/scv-core" -type d \
  \( -name node_modules -o -name dist -o -name dist-deck -o -name coverage -o -name .vite -o -name .cache \) \
  -print -quit)" ]]; then
  echo "vendored payload leaked a development directory" >&2
  exit 1
fi
[[ ! -e "$TMP/from-worktree/scv-core/core/DeckUI/src/deck/decks/generated-fixture/deck.json" ]]
if [[ -n "$(find "$TMP/from-worktree/scv-core" ! -type f ! -type d -print -quit)" ]]; then
  echo "vendored payload contains a link or special file" >&2
  exit 1
fi
git -C "$TMP/source-repo" worktree remove --force "$TMP/worktree" >/dev/null

[[ ! -e "$ROOT/core-manifest.json" && ! -e "$ROOT/SHA256SUMS" ]] || {
  echo "export or vendoring dirtied the source checkout" >&2
  exit 1
}

echo "profile, export, vendoring, and worktree source: ok"
