# 판정/measure — 입력을 보고 예/아니오나 판정 이름 하나를 낸다

> 생성물 — 원본은 각 함수 위 주석(역할 · 종류 · 예). 7개.

### pb_accept_covers
- 역할: 사용자가 받아들인 이유들과 지금의 이유들을 견줘, 지금 것이 모두 받아들인 범위 안이면 참 — 시간 · 배수는 받아들인 값의 2배까지, 메모리는 1.2배까지, 부른 횟수는 받아들인 수까지
- 위치: scripts/lib/pure-bench.sh · @pure · sh
- 예: `"time=1.35" "time=1.40" → ""`
- 예: `"time=1.35" "time=3.00" → "" [1]`
- 예: `"mem=1.9:37.0" "mem=1.9:50.0" → "" [1]`
- 예: `"time=1.35" "time=1.30 calls=1:2" → "" [1]`
- 예: `"calls=1:100 mem=1.9:37.0" "calls=1:100" → ""`

### pb_compare
- 역할: 한 함수의 앞뒤 잰 줄("함수<탭>상태<탭>잣대<탭>앞 값<탭>뒤 값<탭>부른 횟수 앞<탭>뒤<탭>메모리 앞<탭>뒤<탭>4배 배수 앞<탭>뒤")을 한도로 가려 "함수<탭>판정<탭>이유들"을 낸다 — 판정: pass | fail | new | skipped-different-answer | unmeasured | not-reached
- 위치: scripts/lib/pure-bench.sh · @pure · sh
- 예: `$'f\tok\tcpu\t3.000\t3.450\t0\t0\t2.4\t2.5\t-\t-' → $'f\tpass\t-'`
- 예: `$'f\tok\tcpu\t3.000\t3.750\t0\t0\t2.4\t2.5\t-\t-' → $'f\tfail\ttime=1.25'`
- 예: `$'f\tok\tcpu\t3.000\t3.000\t1\t2\t8.0\t10.0\t4.0\t9.1' → $'f\tfail\tcalls=1:2 mem=8.0:10.0 scale=4.0:9.1'`
- 예: `$'f\tok\tcpu\t3.000\t3.000\t0\t0\t1.2\t1.5\t9.0\t9.5' → $'f\tpass\t-'`
- 예: `$'f\tdifferent-answer\t-\t-\t-\t-\t-\t-\t-\t-\t-' → $'f\tskipped-different-answer\t-'`
- 예: `$'f\tok\tcpu\t3.000\t3.000\t0\t0\t2.4\t2.5\ttoo-slow\t9.1' → $'f\tpass\t-'`
- 예: `$'f\tok\tcpu\t3.000\t3.000\t0\t0\t2.4\t2.5\t4.0\ttoo-slow' → $'f\tfail\tscale=4.0:too-slow'`
- 예: `$'f\tok\tcpu\ttoo-slow\t3.000\t0\t0\t-\t2.5\ttoo-slow\ttoo-slow' → $'f\tpass\t-'`

### pb_confirm_pairs
- 역할: 한도를 넘은 이유들과 잰 쌍의 수를 보고, 한 번 더 재서 확인할 쌍의 수를 낸다 — 확인할 것이 없으면 0
- 위치: scripts/lib/pure-bench.sh · @pure · sh
- 예: `"time=1.35" 3 → "6"`
- 예: `"time=9.00 calls=1:2" 3 → "6"`
- 예: `"time=1.35" 6 → "12"`
- 예: `"time=1.35" 8 → "16"`
- 예: `"time=2.00" 6 → "0"`
- 예: `"time=1.35 calls=1:2" 6 → "0"`
- 예: `"mem=1.9:37.0" 3 → "0"`
- 예: `"" 6 → "0"`

### pb_pairs_enough
- 역할: 번갈아 잰 앞 값들과 뒤 값들에서, 마지막 두 쌍이 모두 "뒤가 앞의 절반 이하"이면 1 을 낸다 — 뚜렷이 빨라진 함수는 남은 쌍을 재지 않아도 된다
- 위치: scripts/lib/pure-bench.sh · @pure · sh
- 예: `"100.0 98.0" "10.0 12.0" → "1"`
- 예: `"100.0 98.0" "10.0 60.0" → "0"`
- 예: `"100.0" "10.0" → "0"`
- 예: `"30.0 100.0 98.0" "29.0 10.0 12.0" → "1"`
- 예: `"100.0 -" "10.0 12.0" → "0"`

### pb_pick_measure
- 역할: 잰 값(벽시계 · CPU 초 · GPU 메모리 증가 · GPU 사용률 오름)과 컴퓨터의 붐빔(100 = 한가함)을 보고 판정 잣대 이름을 낸다 — cpu | wall-gpu | unmeasured
- 위치: scripts/lib/pure-bench.sh · @pure · sh
- 예: `1.00 0.98 0.0 4 100 → "cpu"`
- 예: `8.40 0.80 1171.0 78 100 → "wall-gpu"`
- 예: `8.40 0.80 - - 100 → "unmeasured"`
- 예: `0.01 0.00 - - 100 → "unmeasured"`
- 예: `2.00 0.98 0.0 4 210 → "cpu"`

### pb_remeasure
- 역할: 방금 잰 잣대가 "재지 못함"이고 다시 잰 횟수가 한도에 못 미치면 한 번 더 재라고(1) 한다 — 그 밖에는 0
- 위치: scripts/lib/pure-bench.sh · @pure · sh
- 예: `unmeasured 0 2 → "1"`
- 예: `unmeasured 1 2 → "1"`
- 예: `unmeasured 2 2 → "0"`
- 예: `cpu 0 2 → "0"`
- 예: `wall-gpu 0 2 → "0"`
- 예: `unmeasured 0 0 → "0"`

### pb_scale_over
- 역할: 4배 배수 값이 한도(8배)를 넘거나 한도 시간에 끊긴 값(too-slow)이면 1 을 낸다 — 뒤 값이 이럴 때만 앞의 4배 값이 판정에 쓰인다
- 위치: scripts/lib/pure-bench.sh · @pure · sh
- 예: `9.1 → "1"`
- 예: `8.0 → "0"`
- 예: `too-slow → "1"`
- 예: `- → "0"`
