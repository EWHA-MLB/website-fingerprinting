#!/bin/bash
# 학습 방문 100%: Closed 53개 B·C (CPU one-vs-one 24 jobs) 또는 이진 B·C (GPU). 인자: closed | binary
cd /home2/fedit-home/website-fingerprinting
L=results/svm/extra_credit/logs; NB=extra_credit/MLB_SVM_extra.ipynb
if [ "$1" = closed ]; then
  nice -n 19 env EC_OVO_JOBS=24 EC_CLOSED_FRAC=1 EC_FEATSETS=g1g6_53 EC_CONDS=B,C EC_RUN_BINARY=0 EC_RUN_JOIN=0 .venv/bin/python extra_credit/run_notebook.py $NB $L/MLB_SVM_extra_closed53_full100.ipynb extra_credit > $L/closed_53_full100.log 2>&1 || echo "RUN FAILED" >> $L/closed_53_full100.log
  echo FINISHED >> $L/closed_53_full100.log
else
  nice -n 19 env CUDA_VISIBLE_DEVICES=0 EC_GPU=1 EC_RUN_BINARY=1 EC_BINARY_FRAC=1 EC_FEATSETS=none EC_CONDS=B,C EC_RUN_JOIN=0 .venv/bin/python extra_credit/run_notebook.py $NB $L/MLB_SVM_extra_binary_full100.ipynb extra_credit > $L/binary_full100.log 2>&1 || echo "RUN FAILED" >> $L/binary_full100.log
  echo FINISHED >> $L/binary_full100.log
fi
