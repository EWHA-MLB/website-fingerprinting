# Random Forest

Random Forest 실험입니다. 공통 특징 110개(trim0)와 공통 분할을 씁니다.

## Notebooks

| 노트북 | 내용 | 보고서 |
| :--- | :--- | :--- |
| [`MLB_RF.ipynb`](MLB_RF.ipynb) | 필수 실험 ①②③, 튜닝·기본 RF 비교, 특징 중요도, 그룹 제거 | [필수 실험](../../docs/reports/MLB_RF.md) |
| [`MLB_RF_Experiment1.ipynb`](MLB_RF_Experiment1.ipynb) | 추가 실험 1: 전체 110개와 g1~g6 단독 학습 | [실험 1·2](../../docs/reports/MLB_RF_Experiment1_2.md) |
| [`MLB_RF_Experiment2.ipynb`](MLB_RF_Experiment2.ipynb) | 추가 실험 2: 누적 흐름 50 vs 100지점 (Closed-world CV) | [실험 1·2](../../docs/reports/MLB_RF_Experiment1_2.md) |
| [`MLB_RF_Experiment3_4_5.ipynb`](MLB_RF_Experiment3_4_5.ipynb) | 추가 실험 3·4·5: 설정 검증, 최종 test 평가, 이진 임계값 | [실험 3·4·5](../../docs/reports/MLB_RF_Experiment3_4_5.md) |
| [`MLB_RF_ExtraCredit.ipynb`](MLB_RF_ExtraCredit.ipynb) | Extra credit: 일반·분할·혼합 학습 비교 | [실행 안내](../../extra_credit/README.md#rf) |

> 노트북의 출력은 제출 당시 실행 기록입니다.

## How to Run

위 표 순서대로, 각 노트북을 CPU에서 위에서 아래로 실행합니다.

| 노트북 | 입력 | 출력 |
| :--- | :--- | :--- |
| 필수 실험, 실험 1 | `features_mon_trim0.csv`, `features_unmon10k_trim0.csv` | `results/random_forest_50points_required/`, `results/rf_experiment1_group_only/` |
| 실험 2 | `features_mon_trim0.csv`, `cumul100_mon_trim0.csv` | `results/rf_experiment2_cumul_resolution/` |
| 실험 3·4·5 | `features_mon_trim0.csv`, `features_unmon10k_trim0.csv` | `results/rf_experiments3_4_5_110features/`, 앙상블용 확률 |

- 특징 파일 위치: [`features/기본 실험/`](../../features/기본%20실험/), 분할: [`splits/split_seed42.csv`](../../splits/split_seed42.csv)
- 필수 실험에서 `RUN_RAW_DIRECTION=True`로 바꾸면 원본 pkl이 `data/`에 있어야 합니다. 기본값은 생략입니다.

## Settings

| 항목 | 설정 |
| :--- | :--- |
| 공통 기준 | trim0, 특징 110개(g6 50지점), seed 42, 학습 데이터 안의 층화 5-fold |
| 전처리 | 없음 (표준화·log 변환·상수 특징 제거 안 함) |
| 필수 실험·실험 1·2 | 트리 100개, 깊이 20, `max_features=sqrt`, 최소 리프 1 |
| 실험 3 선택 | Closed: 트리 500개·깊이 20 / 다중·이진: 트리 100개·깊이 제한 없음 (나머지 sqrt·리프 1) |

- 실험 4: CV로 고른 RF를 학습 데이터 전체로 학습한 뒤 test로 평가
- 실험 5: OOF에서 임계값을 고른 뒤 test에 고정 적용 (test로 다시 고르지 않음)
- 실험 2는 test 평가가 없습니다.
- Open-world 결과는 수집 흔적의 영향을 고려해 해석합니다.

<details>
<summary><b>교차검증 fold 배정 (펼치기)</b></summary>
<br>

실험 3·4·5 노트북은 fold를 직접 만듭니다. 공유 분할과 특징 CSV로 재현해 비교한 결과, 세 과제 모두 공통 fold 파일(`splits/cv_folds_seed42.csv`)과 배정이 같았습니다. 노트북의 fold 번호 1~5는 공통 파일의 0~4에 대응합니다. 입력이나 행 순서가 바뀌면 배정을 다시 확인해야 합니다.

</details>

## Ensemble Probability Files

실험 3·4·5 노트북은 `results/random_forest/`에 앙상블용 확률을 저장합니다.

| 과제 | OOF | test |
| :--- | :--- | :--- |
| Closed-world | `rf_oof_closed.npz` | `rf_test_proba_closed.npz` |
| Open-world 다중 | `rf_oof_multi.npz` | `rf_test_proba_multi.npz` |
| Open-world 이진 | `rf_oof_binary.npz` | `rf_test_proba_binary.npz` |

<details>
<summary><b>기존 실행 결과로 확률 파일 만들기 (펼치기)</b></summary>
<br>

재학습 없이 기존 실행 결과(`rf_experiments3_4_5_110features/runs/<RUN_ID>/`)를 쓰려면, 과제 폴더의 두 파일을 위 표의 이름으로 복사합니다.

| 기존 과제 폴더 | `oof_probabilities.npz` → | `test_probabilities.npz` → |
| :--- | :--- | :--- |
| `closed_world/` | `rf_oof_closed.npz` | `rf_test_proba_closed.npz` |
| `open_multi/` | `rf_oof_multi.npz` | `rf_test_proba_multi.npz` |
| `open_binary/` | `rf_oof_binary.npz` | `rf_test_proba_binary.npz` |

</details>

## Results

- [과제별 결과 CSV](../../results/random_forest/)
- 보고서: [필수 실험](../../docs/reports/MLB_RF.md) · [실험 1·2](../../docs/reports/MLB_RF_Experiment1_2.md) · [실험 3·4·5](../../docs/reports/MLB_RF_Experiment3_4_5.md)
