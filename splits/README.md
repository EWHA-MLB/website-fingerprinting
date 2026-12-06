# Splits

모든 모델이 같이 쓰는 학습·평가 분할 파일입니다. 같은 파일을 써야 모델 간 결과를 비교할 수 있습니다.

| 파일 | 용도 | 열 |
| :--- | :--- | :--- |
| `split_seed42.csv` | 메인 실험 학습·평가 분할 (80 : 20) | `record_id`, `split` |
| `cv_folds_seed42.csv` | 실험 5·6 공통 교차검증 fold | `task`, `record_id`, `fold` |
| `extra_split_seed42.csv` | Extra credit 방문 단위 분할 | `source_group_id`, `dataset`, `label`, `split`, `source`, `fold` |

## split_seed42.csv

- monitored는 하위 페이지별 비율을 유지하고, unmonitored는 무작위로 나눴습니다.
- 학습 23,200 (mon 15,200 · unmon 8,000) / 평가 5,800 (mon 3,800 · unmon 2,000)

## extra_split_seed42.csv

- Extra credit 방문은 메인 기록과 같은 방문이라, 메인 `split_seed42.csv`의 train/test를 그대로 따릅니다 (`source = main_matched`).
- 메인에 없는 unmonitored 8,441개만 따로 80 : 20으로 나눴습니다 (`source = new`).
- 학습 30,523 / 평가 7,477 방문
- 생성 노트북: [`extra_credit/make_extra_split.ipynb`](../extra_credit/make_extra_split.ipynb)
