# SVM

RBF 커널 SVM 실험입니다.

## Notebooks

| 노트북 | 내용 |
| :--- | :--- |
| [`MLB_SVM_results.ipynb`](MLB_SVM_results.ipynb) | 필수 실험 ①②③, 누적 흐름 50/100 비교, 클래스 가중치, 초반 제거 비교, 오류 분석, 그룹 제거 |
| [`MLB_SVM_group_only_results.ipynb`](MLB_SVM_group_only_results.ipynb) | 추가 실험 1: 특징 그룹 단독 학습 |
| [`MLB_SVM_exp345_results.ipynb`](MLB_SVM_exp345_results.ipynb) | 추가 실험 3·4·5: 하이퍼파라미터 적정성, 공통 110개 특징 비교, 이진 임계값 |
| [`MLB_SVM_extra.ipynb`](MLB_SVM_extra.ipynb) | Extra credit: 분할 트래픽 |

앙상블용 SVM 확률은 [`ensemble/MLB_SVM_probability.ipynb`](../../ensemble/MLB_SVM_probability.ipynb)가 만듭니다.

## How to Run

- 위 표 순서대로, 각 노트북을 위에서 아래로 실행합니다.
- 입력: [`features/기본 실험/`](../../features/기본%20실험/)의 특징 CSV, [`splits/split_seed42.csv`](../../splits/split_seed42.csv)
- 출력: [`results/svm/`](../../results/svm/)
- Extra credit은 실행 방법이 따로 있습니다 → [Extra credit README](../../extra_credit/README.md#svm)

## Settings

- 전처리: g1~g5 `log1p` → 상수 특징 제거 → 표준화 (학습 구간에서만 적합)
- 튜닝: 학습 데이터 안의 5-fold 교차검증으로 C·gamma 선택

## Reports

- [Extra credit 보고서](../../docs/reports/MLB_SVM_ExtraCredit.md)
