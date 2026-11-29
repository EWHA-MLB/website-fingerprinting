#!/bin/bash
# 1분마다 실험 프로세스(노트북 커널 + 워커)의 메모리 합계(PSS, GB)와 프로세스 수를 기록
while tmux has-session -t =svm_full_closed 2>/dev/null || tmux has-session -t =svm_full_binary 2>/dev/null; do
  t=0; n=0
  for p in $(pgrep -u $(id -u) -f "ipykernel_launche[r]|popen_loky_posi[x]"); do
    k=$(awk '/^Pss:/{print $2}' /proc/$p/smaps_rollup 2>/dev/null); [ -n "$k" ] && t=$((t+k)) && n=$((n+1))
  done
  echo "$(date '+%F %T'),$n,$(awk -v t=$t 'BEGIN{printf "%.2f", t/1048576}')"
  sleep 60
done
