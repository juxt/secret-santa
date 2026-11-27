#!/usr/bin/env bash
# Limboole: propositional logic. Fully automatic, always answers, but it can
# only talk about one office at a time.
cd "$(dirname "$0")" && source ../bin/env.sh

show() { echo; echo "\$ limboole $*"; limboole "$@" | grep -v ' = 0$'; }

for n in 3 4; do python3 gen.py no-swaps $n > no-swaps-$n.bool; done
python3 gen.py draw 4 > draw-4.bool

echo "1. Is there a valid draw for four people? (-s asks: can this be true?)"
show -s draw-4.bool

echo; echo "2. Claim: in every valid draw, nobody swaps presents with anyone."
show no-swaps-3.bool
show no-swaps-4.bool

echo; echo "3. The cost of having no 'for every': one formula per office size."
printf "%8s %10s %12s %10s\n" people variables "formula (KB)" seconds
for n in 4 8 16 32 64 128; do
  python3 gen.py no-swaps $n > /tmp/limboole-$n.bool
  size=$(( $(wc -c < /tmp/limboole-$n.bool) / 1024 ))
  start=$(python3 -c 'import time;print(time.time())')
  limboole /tmp/limboole-$n.bool > /dev/null
  secs=$(python3 -c "import time;print(f'{time.time()-$start:.2f}')")
  printf "%8s %10s %12s %10s\n" $n $((n*n)) $size $secs
  rm /tmp/limboole-$n.bool
done
