# ensemble

실험 6. LR·SVM·RF의 확률을 같은 가중치로 평균하는 soft voting 앙상블.

## 노트북

| 파일 | 내용 |
| --- | --- |
| `MLB_SVM_probability.ipynb` | SVM 확률 파일 생성. 실험 4 설정 그대로 `SVC(probability=True)`로 학습, 공통 fold로 OOF 확률 저장 |
| `MLB_Experiment6_Ensemble.ipynb` | RF 확률(npz) 변환, 모델 간 record_id·정답·클래스 정렬 검사, 조합별 평균, 이진 임계값 비교 |

- 입력: 각 모델의 `{모델}_oof_{과제}.csv`, `{모델}_test_proba_{과제}.csv` (`results/logistic_regression/`, `results/svm/`), RF 확률 npz
- 실행 순서: `models/logistic_regression/01_lr_main.ipynb` → `MLB_SVM_probability.ipynb` → `models/random_forest/MLB_RF_Experiment3_4_5.ipynb` → `MLB_Experiment6_Ensemble.ipynb`
- 출력: `results/ensemble/ensemble_{closed|multi|binary}.csv`, `ensemble_binary_threshold.csv`
- 확률 파일은 커서 저장소에 올리지 않는다.

## RF 확률 파일

RF 노트북은 저장소의 `results/rf_experiments3_4_5_110features/runs/<RUN_ID>/` 아래에 확률을 저장한다. 앙상블 노트북 0번 셀의 `RF_RUN_ID`를 RF 노트북 마지막에 출력된 값으로 맞춘다.

이전에 Drive에 저장한 결과가 있다면 기존 `runs/<RUN_ID>/`의 `closed_world/`, `open_multi/`, `open_binary/`에서 `oof_probabilities.npz`와 `test_probabilities.npz`를 실행 환경의 같은 상대 경로로 복사하면 재학습 없이 사용할 수 있다. PR #8에서 사용한 실행 ID는 `29c10470afbc6158f597ca2749dac781`이며, 앙상블의 기본값도 이 ID다.

앙상블은 선택한 실행의 확률을 `results/ensemble/rf_converted/<RF_RUN_ID>/`에 CSV로 변환한다. 입력 확인 표에서 RF 행의 세 과제가 모두 `O`인지 확인한다.

## 결과 (test 정확도)

| 구성 | Closed | 다중 | 이진 |
| --- | --- | --- | --- |
| LR | 0.6861 | 0.6338 | 0.7745 |
| SVM | 0.8503 | 0.8328 | 0.8983 |
| RF | 0.8600 | 0.8312 | 0.9031 |
| LR + SVM | 0.8005 | 0.7760 | 0.8903 |
| LR + RF | 0.8111 | 0.7705 | 0.8564 |
| **SVM + RF** | **0.8876** | **0.8564** | **0.9145** |
| LR + SVM + RF | 0.8513 | 0.8221 | 0.9012 |

SVM + RF가 세 과제 모두 OOF·test 1위다. LR이 들어간 조합은 모두 더 강한 단독 모델보다 낮다.

## 주의

- SVM 단독 값은 확률의 최댓값으로 예측한 값이라 실험 4(`predict`)와 소수 셋째 자리 정도 다르다. 앙상블 비교는 이 표 안에서 한다.
- RF는 공통 fold 대신 자체 fold로 OOF를 만들었다. 각 OOF 확률이 그 모델이 해당 기록을 학습하지 않은 상태의 값이라 평균 결합에는 문제없다.
- 가중치는 1:1 고정이며, test를 보고 조정하지 않았다.
