# Ensemble

실험 6. LR·SVM·RF의 확률을 같은 가중치로 평균하는 soft voting입니다.

## Notebooks

| 노트북 | 내용 |
| :--- | :--- |
| [`MLB_SVM_probability.ipynb`](MLB_SVM_probability.ipynb) | SVM 확률 파일 생성 (실험 4 설정, `probability=True`) |
| [`MLB_Experiment6_Ensemble.ipynb`](MLB_Experiment6_Ensemble.ipynb) | 확률 파일 정렬 검사, 조합별 평균, 이진 임계값 비교 |

## How to Run

아래 순서대로 실행합니다. 확률 파일은 용량이 커서 저장소에 없으므로 앞 단계를 먼저 실행해야 합니다.

1. [`models/logistic_regression/MLB_LR.ipynb`](../models/logistic_regression/MLB_LR.ipynb) → LR 확률
2. [`MLB_SVM_probability.ipynb`](MLB_SVM_probability.ipynb) → SVM 확률
3. [`models/random_forest/MLB_RF_Experiment3_4_5.ipynb`](../models/random_forest/MLB_RF_Experiment3_4_5.ipynb) → RF 확률
4. [`MLB_Experiment6_Ensemble.ipynb`](MLB_Experiment6_Ensemble.ipynb) → 앙상블

| 모델 | 확률 파일 |
| :--- | :--- |
| LR | `results/logistic_regression/lr_oof_{과제}.csv`, `lr_test_proba_{과제}.csv` |
| SVM | `results/svm/svm_oof_{과제}.csv`, `svm_test_proba_{과제}.csv` |
| RF | `results/random_forest/rf_oof_{과제}.npz`, `rf_test_proba_{과제}.npz` |

- 과제: `closed`, `multi`, `binary`
- 출력: [`results/ensemble/`](../results/ensemble/) (`ensemble_{과제}.csv`, `ensemble_binary_threshold.csv`)
- 기존 RF 실행 결과를 쓰려면 → [RF 확률 파일 준비](../models/random_forest/README.md#ensemble-probability-files)

## Results

최종 평가 데이터의 정확도입니다.

| 구성 | Closed | 다중 | 이진 |
| :--- | :---: | :---: | :---: |
| LR | 0.6861 | 0.6338 | 0.7745 |
| SVM | 0.8503 | 0.8328 | 0.8983 |
| RF | 0.8600 | 0.8312 | 0.9031 |
| LR + SVM | 0.8005 | 0.7760 | 0.8903 |
| LR + RF | 0.8111 | 0.7705 | 0.8564 |
| **SVM + RF** | **0.8876** | **0.8564** | **0.9145** |
| LR + SVM + RF | 0.8513 | 0.8221 | 0.9012 |

- SVM + RF가 세 과제 모두 OOF·test에서 가장 높습니다.
- LR이 들어간 조합은 모두 더 강한 단독 모델보다 낮습니다.

## Notes

- 가중치는 1:1로 고정했고, test 결과를 보고 조정하지 않았습니다.
- SVM 단독 값은 확률이 가장 큰 클래스로 예측한 값이라, 실험 4(`predict`)와 소수 셋째 자리 정도 다릅니다.
- RF는 공통 fold 대신 자체 fold로 OOF를 만들었습니다. OOF 확률은 해당 기록을 학습하지 않은 상태의 값이라 평균 결합에는 문제없습니다.
