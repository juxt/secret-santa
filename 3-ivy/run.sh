#!/usr/bin/env bash
# Ivy: every office, every year, no bound. The price: you may only say
# things in a shape the machine can always settle.
cd "$(dirname "$0")" && source ../bin/env.sh

echo "1. The hat draw. Prove the office's promises for every size and every year."
echo; echo "\$ ivy_check santa.ivy"
ivy_check santa.ivy 2>&1 | grep -E 'PASS|FAIL|^OK|error' | sed -E 's/^ +/  /' | awk '!seen[$0]++'

echo; echo "2. Add the promise every Secret Santa needs: if you've drawn, you hold a name."
echo; echo "\$ ivy_check promise.ivy"
grep '^invariant' promise.ivy | sed 's/^/  /'
ivy_check promise.ivy 2>&1 | sed -n '/error/,$p' | sed 's/^/  /'
