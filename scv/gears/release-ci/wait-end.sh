#!/usr/bin/env bash
# wait-end.sh <실행 폴더> [한도(분)=360] — 릴리스의 가장 새 실행이 끝 줄(CHAIN-END)을 쓸 때까지 기다렸다가 일지의 끝을 보인다.
# 앞 실행의 끝 줄은 세지 않는다.
set -uo pipefail
R="$(cd "${1:?실행 폴더}" && pwd)" || exit 2; LOG="$R/chain.log"; MAX="${2:-360}"; n=0
ended() { awk '/── 시작/{s=NR} /CHAIN-END/{e=NR} END{exit !(s>0 && e>s)}' "$LOG" 2>/dev/null; }
until ended; do
  sleep 20; n=$((n + 1))
  if (( n > MAX * 3 )); then echo "기다림 한도 ${MAX}분을 넘음"; break; fi
done
tail -14 "$LOG"
