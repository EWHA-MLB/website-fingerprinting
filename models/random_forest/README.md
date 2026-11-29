# Random Forest

노트북에 저장된 출력은 기존 실행 기록입니다. 새 실행의 입력과 출력 경로는 아래의 실행 안내를 따릅니다.

| 노트북 | 실험 내용 | 보고서 |
|---|---|---|
| [MLB_RF.ipynb](MLB_RF.ipynb) | 최초 필수 실험: Closed-world, Open-world 이진·다중, 튜닝·기본 RF 비교·특징 중요도·그룹 제거 | [최초 실험](../../docs/reports/MLB_RF.md) |
| [MLB_RF_Experiment1.ipynb](MLB_RF_Experiment1.ipynb) | 전체 110개 및 g1~g6 단독 학습, 세 분류 과제 | [실험 1·2](../../docs/reports/MLB_RF_Experiment1_2.md) |
| [MLB_RF_Experiment2.ipynb](MLB_RF_Experiment2.ipynb) | Closed-world의 g6 50/100지점 비교, train 내부 CV만 수행 | [실험 1·2](../../docs/reports/MLB_RF_Experiment1_2.md) |
| [MLB_RF_Experiment3_4_5.ipynb](MLB_RF_Experiment3_4_5.ipynb) | RF 설정 검증, 선택 RF 최종 test 평가, OOF 임계값 선택·고정 test 평가 | [실험 3·4·5](../../docs/reports/MLB_RF_Experiment3_4_5.md) |
| [MLB_RF_ExtraCredit.ipynb](MLB_RF_ExtraCredit.ipynb) | 분할 트래픽에서 일반·split·혼합 학습 비교 | [실행 안내와 결과](../../extra_credit/README.md#rf) |

## 입력과 실행 순서

- CPU에서 노트북을 위부터 실행합니다. 최초 실험과 실험 1·2·3·4·5는 저장소의 `features/기본 실험/`과 `splits/split_seed42.csv`를 읽습니다.
- 최초 실험과 실험 1은 `features_mon_trim0.csv`, `features_unmon10k_trim0.csv`를 사용합니다. 실험 2는 monitored 특징과 `cumul100_mon_trim0.csv`를 사용합니다.
- 최초 실험에서 `RUN_RAW_DIRECTION=True`를 선택하면 원본 monitored·unmonitored pkl을 `data/`에 추가해야 합니다. 기본 설정에서는 이 분석을 생략합니다.
- 재실행 결과는 각각 `results/random_forest_50points_required/`, `results/rf_experiment1_group_only/`, `results/rf_experiment2_cumul_resolution/`에 저장합니다.
- Extra Credit은 저장소의 특징 CSV와 공통 분할 파일로 실행합니다. [실행 안내](../../extra_credit/README.md#rf)를 참고하세요.
- 공통 기준은 trim0·110개 특징(g6 50지점), seed 42, train 내부 층화 5-fold입니다. 추가 실험 2에서만 100지점 표현도 비교합니다.
- RF에는 표준화·log 변환·상수 특징 제거를 적용하지 않습니다.
- 입력 데이터는 저장소의 [데이터팀 파일](../../features/)과 [데이터 안내](../../data/README.md)를 참고하세요.

## 앙상블용 RF 확률 파일

실험 3·4·5 노트북은 `results/random_forest/`에 `rf_oof_{과제}.npz`와 `rf_test_proba_{과제}.npz`를 저장합니다. 다시 실행하면 같은 이름의 파일이 갱신됩니다. 실행별 결과와 캐시는 `results/rf_experiments3_4_5_110features/runs/<RUN_ID>/`에 보관합니다.

기존 Drive 결과는 `MyDrive/MLB-Project/results/rf_experiments3_4_5_110features/runs/<RUN_ID>/`에서 같은 실행의 파일 6개를 아래 이름으로 복사하면 재학습 없이 사용할 수 있습니다.

| 기존 과제 폴더 | `oof_probabilities.npz`의 새 이름 | `test_probabilities.npz`의 새 이름 |
| --- | --- | --- |
| `closed_world/` | `rf_oof_closed.npz` | `rf_test_proba_closed.npz` |
| `open_multi/` | `rf_oof_multi.npz` | `rf_test_proba_multi.npz` |
| `open_binary/` | `rf_oof_binary.npz` | `rf_test_proba_binary.npz` |

## 설정과 평가 구분

- 최초 실험의 선택 RF 및 실험 1·2 고정 기준: 트리 100개, 깊이 20, 분기 특징 sqrt, 최소 리프 표본 1.
- 실험 3에서 선택한 설정: Closed-world는 트리 500개·깊이 20, Open-world 다중·이진은 트리 100개·깊이 None. 나머지는 sqrt·리프 1입니다.
- 실험 4는 CV로 선택한 RF를 train 전체로 학습한 뒤 test로 평가합니다.
- 실험 5는 OOF에서 임계값을 선택한 뒤 test에 고정 적용합니다. test 결과로 재선택하지 않습니다.
- 실험 2에는 test 평가가 없습니다.
- 실험 3·4·5 노트북은 fold를 자체 생성합니다. 공유 split과 입력 특징 CSV로 재현해 비교한 배정은 공유 CV와 세 과제 모두 일치했습니다. 노트북 1~5는 공유 파일 0~4와 한 칸 차이입니다. 실제 입력·행 순서가 달라지면 배정을 재확인하세요.
- Open-world 결과는 초반 패킷 방향 등 수집 방식 차이의 영향을 고려해 해석합니다.

## 결과

- [과제별 결과 CSV](../../results/random_forest/)
- [최초 실험 보고서](../../docs/reports/MLB_RF.md)
- [추가 실험 1·2 보고서](../../docs/reports/MLB_RF_Experiment1_2.md)
- [추가 실험 3·4·5 보고서](../../docs/reports/MLB_RF_Experiment3_4_5.md)
