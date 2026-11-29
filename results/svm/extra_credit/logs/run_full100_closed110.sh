#!/bin/bash
# 학습 방문 100%: Closed 110개 B·C (CPU one-vs-one 24 jobs). Closed 53개 100% 실행(tmux svm_full_closed)이 끝난 뒤 시작한다.
# B 포함은 이미 있는 B_full100 행이라 건너뛰고, B 제외와 C 포함·제외를 돌린다.
cd /home2/fedit-home/website-fingerprinting
L=results/svm/extra_credit/logs; NB=extra_credit/MLB_SVM_extra.ipynb
while tmux has-session -t =svm_full_closed 2>/dev/null; do sleep 60; done
( while true; do t=0; n=0
    for p in $(pgrep -u $(id -u) -f "ipykernel_launche[r]|popen_loky_posi[x]"); do
      k=$(awk '/^Pss:/{print $2}' /proc/$p/smaps_rollup 2>/dev/null); [ -n "$k" ] && t=$((t+k)) && n=$((n+1)); done
    echo "$(date '+%F %T'),$n,$(awk -v t=$t 'BEGIN{printf "%.2f", t/1048576}')" >> $L/mem_usage_full100_closed110.csv; sleep 60; done ) &
SAMPLER=$!
nice -n 19 env EC_OVO_JOBS=24 EC_CLOSED_FRAC=1 EC_FEATSETS=110 EC_CONDS=B,C EC_RUN_BINARY=0 EC_RUN_JOIN=0 .venv/bin/python extra_credit/run_notebook.py $NB $L/MLB_SVM_extra_closed110_full100.ipynb extra_credit > $L/closed_110_full100.log 2>&1 || echo "RUN FAILED" >> $L/closed_110_full100.log
echo FINISHED >> $L/closed_110_full100.log
kill $SAMPLER
