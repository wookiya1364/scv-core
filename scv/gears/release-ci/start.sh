#!/usr/bin/env bash
# start.sh <실행 폴더> [단계] — 릴리스를 시작하거나, 멈춘 자리에서 이어 가고(같은 명령), 끝날 때까지 기다린다.
# 뒤에서 돌리면 이 명령이 끝나는 것이 곧 알림이다. 릴리스는 따로 떨어져 돌므로 이 명령을 멈춰도 계속 간다.
set -uo pipefail
KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
R="$(cd "${1:?실행 폴더}" && pwd)" || exit 2; shift
if [[ -f "$R/chain.pid" ]] && kill -0 "$(cat "$R/chain.pid")" 2>/dev/null; then echo "릴리스가 이미 돌고 있음 — 끝나기를 기다린다"
else nohup bash "$KIT/chain.sh" "$R" "$@" > "$R/chain.run" 2>&1 < /dev/null & sleep 3; fi
exec bash "$KIT/wait-end.sh" "$R"
