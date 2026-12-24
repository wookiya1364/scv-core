# conf.sh — 릴리스 프로그램이 함께 쓰는 값. chain.sh · quick.sh · wrappers.sh · dash-part.sh 가 읽는다: . conf.sh <실행 폴더>
#
# 한 판에만 맞는 값은 여기 없다. 실행 폴더의 release.env 에 있다(견본: release.env.example).
# 실행 폴더는 저장소 밖에 둔다 — PR 글, 로그, 공개되면 안 되는 낱말 목록(private-terms.txt)이 함께 모이는 자리다.
#
# 여기서 정해지는 것: KIT(이 폴더) · W(이 본체 작업 폴더) · R(실행 폴더) · CW(Claude 래퍼) · MW(창 — 이번에 낼 때만)
RL=ko_KR.UTF-8; locale -a 2>/dev/null | grep -i '^ko_KR\.utf-\{0,1\}8$' >/dev/null || RL=C.UTF-8
# RELEASE_BIN = 시험이 가짜 명령(gh · claude)을 맨 앞에 두는 자리
export PATH="${RELEASE_BIN:+$RELEASE_BIN:}/opt/homebrew/bin:$PATH" LANG="$RL" LC_ALL="$RL" GIT_PAGER=cat PAGER=cat GH_PAGER=cat TZ=Asia/Seoul GIT_TERMINAL_PROMPT=0
unset CLAUDE_CODE_SESSION_ID CLAUDECODE CLAUDE_CODE_ENTRYPOINT SCV_CORE_ROOT

CORE=wookiya1364/scv-core; CLAUDE=wookiya1364/scv-claude-code; CODEX=wookiya1364/scv-codex; MODS=wookiya1364/scv-mods
PLUGIN=scv@scv-claude-code; DASH_PLUGIN=scv-dashboard@scv-claude-code

conf_stop() { echo "release-ci: $*" >&2; exit 2; }
KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
W="$(git -C "$KIT" rev-parse --show-toplevel 2>/dev/null)" || conf_stop "git 저장소 안에서만 돈다"
[[ -n "${1:-}" && -d "$1" ]] || conf_stop "실행 폴더가 없음: ${1:-(주지 않음)} — 저장소 밖에 만들고 release.env.example 을 release.env 로 복사해 채운다"
R="$(cd "$1" && pwd -P)"
case "$R/" in "$W"/*) conf_stop "실행 폴더는 저장소 밖이어야 함: $R" ;; esac
[[ -f "$R/release.env" ]] || conf_stop "release.env 가 없음: $R — 견본은 $KIT/release.env.example"

VER=""; PREV=""; BRANCH=""; CLAUDE_DIR=""; DASH=""; PREV_DASH=""; MODS_DIR=""; MODS_BRANCH=""
CORE_TESTS=""; COPY_TESTS=""; DASH_TESTS=""; CORE_PROOF=""; CLAUDE_PROOF=""; DASH_PROOF=""
# shellcheck source=/dev/null
. "$R/release.env"
for k in VER PREV BRANCH CLAUDE_DIR PREV_DASH; do [[ -n "${!k}" ]] || conf_stop "release.env 에 $k 가 비어 있음"; done
[[ -z "$DASH" || ( -n "$MODS_DIR" && -n "$MODS_BRANCH" ) ]] || conf_stop "창을 낼 때는 release.env 에 MODS_DIR · MODS_BRANCH 도 적는다"

conf_dir() { ( cd "$W" && cd "$1" 2>/dev/null && pwd -P ) || conf_stop "폴더가 없음: $1 (본체 작업 폴더에서 본 자리로 적는다)"; }
CW="$(conf_dir "$CLAUDE_DIR")" || exit 2
MW=""; [[ -z "$DASH" ]] || MW="$(conf_dir "$MODS_DIR")" || exit 2

CLAUDE_BRANCH="chore/core-v$VER"                       # 래퍼의 따라가기 실행이 쓰는 이름과 같다
CODEX_TAG="v$VER-codex.1"; PREV_CODEX_TAG="v$PREV-codex.1"
PIN="${DASH:-$PREV_DASH}"                              # 이 릴리스 뒤에 래퍼가 가리킬 창의 판
PIN_TAG="scv-dashboard--v$PIN"; PREV_PIN_TAG="scv-dashboard--v$PREV_DASH"
