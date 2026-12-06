# Logistic Regression

`StandardScaler` + `LogisticRegression` 실험입니다. 공통 특징 110개(trim0)와 공통 분할을 씁니다.

## Notebooks

| 노트북 | 내용 | 실행 시간 (Colab CPU) |
| :--- | :--- | :--- |
| [`MLB_LR.ipynb`](MLB_LR.ipynb) | 필수 실험 ①②③, 추가 비교, 추가 실험 1·2, 실험 5, 앙상블용 확률 | 수 시간 |
| [`MLB_LR_ExtraCredit.ipynb`](MLB_LR_ExtraCredit.ipynb) | Extra credit: 학습 데이터 A·B·C × 빈 split 포함·제외 | 약 1시간 |

<details>
<summary><b>MLB_LR.ipynb 세부 구성 (펼치기)</b></summary>
<br>

| 구분 | 내용 |
| :--- | :--- |
| 필수 실험 | Closed-world, Open-world 이진·다중 |
| 추가 비교 | 클래스 가중치, 초반 제거(trim0·10·20), 초반 패킷 방향 분석, 계수 해석, 오류 분석, 그룹 제거 |
| 추가 실험 1 | 특징 그룹 단독 학습 |
| 추가 실험 2 | 누적 흐름 50 vs 100지점 |
| 실험 5 | Open-world 이진 임계값 |
| 실험 6 준비 | 공통 fold로 OOF·test 확률 저장 → [`ensemble/`](../../ensemble/) |

</details>

## How to Run

1. 저장소 루트에서 `pip install -r requirements.txt`
2. `MLB_LR.ipynb`를 위에서 아래로 모두 실행
3. `MLB_LR_ExtraCredit.ipynb`를 위에서 아래로 모두 실행

- 경로는 첫 셀이 자동으로 잡습니다. 특징·분할 파일은 저장소에 있습니다.
- 초반 패킷 방향 분석만 원본 pkl이 필요합니다. `data/`에 없으면 그 셀은 건너뜁니다.
- `SKIP_IF_EXISTS = True`면 저장된 결과는 다시 계산하지 않습니다.

## Settings

| 항목 | 설정 |
| :--- | :--- |
| 특징 | 110개 (g1~g6), trim0 |
| 분할 | [`splits/split_seed42.csv`](../../splits/split_seed42.csv) (80 : 20) |
| 모델 | `StandardScaler` + `LogisticRegression` (Pipeline, 교차검증 학습 구간에서만 표준화) |
| C 선택 | 5-fold 교차검증, 후보 0.01 ~ 1000 |
| 평가 | 최종 평가 데이터는 C·임계값 선택에 쓰지 않음 |

## Results

### 필수 실험

| 과제 | best C | CV 정확도 | 최종 평가 정확도 | 비고 |
| :--- | :---: | :---: | :---: | :--- |
| Closed-world | 100 | 0.6626 ± 0.0065 | **0.6884** | 튜닝 전(C=1) 0.6413 |
| Open-world 이진 | 1000 | 0.7813 ± 0.0052 | **0.7745** | TPR 0.8905, TNR 0.5540, ROC-AUC 0.8118 |
| Open-world 다중 | 100 | 0.6321 ± 0.0041 | **0.6343** | monitored 사이트 정답 0.5571 |

### 실험 5. 이진 임계값

임계값은 OOF 확률에서만 정하고 test에 그대로 적용했습니다.

| 기준 | 임계값 | test TPR | test FPR |
| :--- | :---: | :---: | :---: |
| 기본 (p > 0.5) | 0.5 | 0.8908 | 0.4465 |
| FPR ≤ 0.01 | 0.9671 | 0.0755 | 0.0075 |
| FPR ≤ 0.05 | 0.8929 | 0.2826 | 0.0530 |
| FPR ≤ 0.10 | 0.8249 | 0.4555 | 0.1075 |
| FPR ≤ 0.20 | 0.7144 | 0.6676 | 0.2095 |

ROC-AUC: OOF 0.8194, test 0.8118

> 확률 계산은 세 모델의 행 순서를 맞추려고 다시 학습해서, 필수 실험과 수치가 조금 다릅니다 (Closed 0.6861, 다중 0.6338).

### Extra credit

Closed-world 방문 정확도입니다 (C=100 고정, 평가 3,800방문).

| 조건 | 학습 데이터 | 빈 split 포함 | 빈 split 제외 |
| :---: | :--- | :---: | :---: |
| A | 일반 | 0.0121 | 0.0139 |
| B | 분할 | 0.1655 | **0.1668** |
| C | 일반 + 분할 | 0.1397 | 0.1397 |

- 일반 트래픽으로만 학습(A)하면 무작위 수준(약 0.0105)입니다.
- C가 B보다 약 0.026 낮습니다. 일반 기록과 split은 패킷 수 규모가 달라, 선형 경계 하나로 두 분포를 함께 맞추기 어려운 것으로 봅니다.
- 빈 split 포함·제외 차이는 0.002 이내입니다.

## Files

[`results/logistic_regression/`](../../results/logistic_regression/)

| 파일 | 내용 |
| :--- | :--- |
| `lr_summary.csv` | 필수 실험·추가 비교 전체 요약 |
| `lr_ablation_closed.csv`, `lr_ablation_binary.csv` | 그룹 제거 |
| `lr_grouponly.csv` | 추가 실험 1. 그룹 단독 학습 |
| `lr_g6_resolution.csv` | 추가 실험 2. 누적 흐름 50 vs 100 |
| `lr_early_packet_direction.csv` | 위치별 송신 비율 (mon vs unmon, 앞 40개 패킷) |
| `lr_closed_site_acc.csv`, `lr_closed_confused_pairs.csv` | 오류 분석 |
| `lr_group_coef.csv` | 그룹별 평균 계수 크기 (참고용) |
| `lr_threshold_binary.csv` | 실험 5 |
| `extra_credit/ec_summary.csv` | Extra credit |

## Notes

- **수치 기준은 `lr_summary.csv`입니다.** `MLB_LR.ipynb`의 Open-world 이진 셀은 부분 재실행본이라 출력의 C 값(10)이 요약 파일(1000)과 다릅니다. C=10·100·1000의 CV 정확도가 거의 같아(0.7810 전후) 결론에는 영향이 없습니다.
- **계수 크기로 그룹 중요도를 판단하지 않습니다.** 계수는 C 선택에 민감해서, 그룹 기여도는 그룹 제거·단독 학습으로 판단합니다.
- **Open-world 결과는 수집 흔적의 영향을 받습니다.** 초반·후반 방향 그룹(g4) 3개만으로 이진 정확도 0.7268이 나옵니다 (기준선 0.6552). Closed-world는 영향이 없습니다.
- **trim10의 정확도 상승(0.7745 → 0.8817)은 성능 향상이 아닙니다.** 앞 10개를 지우면 첫 패킷 방향 특징이 수집 흔적을 그대로 담게 됩니다.

## Report

[`docs/reports/MLB_LR.md`](../../docs/reports/MLB_LR.md)
