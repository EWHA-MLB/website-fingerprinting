# extra_credit

TrafficSliver(BWR)로 트래픽을 5개로 분할한 데이터에서 일반·분할·혼합 학습을 비교한다.

- 같은 기록의 `split_0~4.cell`은 반드시 같은 쪽(학습/평가)에 배치한다.

노트북 위치

| 내용 | 노트북 |
| --- | --- |
| 공통 분할 | `extra_credit/make_extra_split.ipynb` |
| LR | `models/logistic_regression/02_lr_extra_credit.ipynb` |
| SVM | `models/svm/MLB_SVM_extra.ipynb` |
| RF | [MLB_RF_ExtraCredit.ipynb](../models/random_forest/MLB_RF_ExtraCredit.ipynb) |
| 특징 추출 | `features/extra_credit/` |

모델 노트북은 모델 폴더에 두고, 이 폴더에는 공통 분할 노트북과 실행 스크립트(`run_notebook.py`)만 둔다.

## 공통 분할 (`make_extra_split.ipynb`)

`splits/extra_split_seed42.csv`를 만든다. extra credit 방문은 메인 pkl 기록과 같은 방문이다(mon 19,000개 모두 대응하는 메인 기록과 패킷 수가 일치). 그래서 메인 `split_seed42.csv`의 train/test를 그대로 따르고, 메인에 없는 unmon만 따로 80:20으로 나눈다. 저장소에 분할 파일이 있으면 새로 만든 결과와 같은지만 확인한다.

## LR (`models/logistic_regression/02_lr_extra_credit.ipynb`)

결과: `results/logistic_regression/extra_credit/ec_summary.csv` · 설명: `models/logistic_regression/README.md`

## RF

1. 저장소를 내려받고 CPU 런타임에서 [RF Extra Credit 노트북](../models/random_forest/MLB_RF_ExtraCredit.ipynb)을 위부터 실행한다. 로컬에서는 저장소 루트에서 `python -m pip install -r requirements.txt notebook`으로 환경을 준비한 뒤 `jupyter notebook`으로 연다.
2. 저장소의 메인 특징, 공통 분할, `data/extra/`의 split CSV를 사용한다. 빈 split 제외 조건은 포함 파일에서 특징 110개가 모두 0인 행을 제거해 만든다.
3. `RUN_JOIN_REFERENCE=True`이면 일반만(A) 모델로 별도 join 평가를 실행한다. 재실행 파일은 `results/random_forest/extra_credit/rerun/`에 저장한다.

[제출 결과 요약](../results/random_forest/extra_credit/)은 기존 Colab 실행 결과다. 방문 정확도는 혼합(C)의 빈 split 제외 조건에서 **28.00%**, 별도 join 평가에서 **82.55%**였다. 요약 CSV는 노트북에 표시된 정밀도를 따르며, 재실행 결과는 계산한 정밀도로 저장한다.

기존 실행의 환경은 Python 3.13, scikit-learn 1.6.1, NumPy 2.4.6, pandas 2.2.3이다. 결과를 비교할 때 이 패키지 버전을 사용한다.

```bash
python -m pip install -r requirements.txt notebook scikit-learn==1.6.1 numpy==2.4.6 pandas==2.2.3
```

## SVM (`models/svm/MLB_SVM_extra.ipynb`)

결과 보고서: `docs/reports/MLB_SVM_ExtraCredit.md` · 결과: `results/svm/extra_credit/`

### 실행

로컬 또는 서버에서 실행한다 (Colab 아님). 필요한 파일:

| 파일 | 위치 | 비고 |
| --- | --- | --- |
| `features_extra_split_trim0.csv.gz` | `data/extra/` | 저장소에 포함된 빈 split 포함 특징 |
| `features_extra_join_trim0.csv.gz` | `data/extra/` | 선택 (join 참고 평가) |
| 메인 특징, 분할 파일 | `features/기본 실험/`, `splits/` | 저장소에 있음 |

```bash
pip install numpy pandas scikit-learn nbformat nbclient ipykernel
# 셀마다 출력을 노트북에 저장하며 실행. 끝난 조건(ec_summary.csv에 행이 있는 것)은 건너뛴다
EC_N_JOBS=5 EC_CLOSED_FRAC=0.3 EC_RUN_BINARY=0 \
  python extra_credit/run_notebook.py models/svm/MLB_SVM_extra.ipynb models/svm/MLB_SVM_extra.ipynb models/svm
```

| 환경 변수 | 기본값 | 의미 |
| --- | --- | --- |
| `EC_N_JOBS` | 5 | 확률 보정 5-fold 병렬 수. 작업 하나당 메모리 약 0.5~0.9GB |
| `EC_CLOSED_FRAC` | 0.3 | Closed B·C 학습 방문 샘플링 비율 |
| `EC_RUN_BINARY` | 0 | 1이면 Open-world 이진도 실행 |
| `EC_BINARY_FRAC` | 0.3 | 이진 B·C 학습 방문 샘플링 비율 |
| `EC_GPU` | 0 | 1이면 RAPIDS `cuml.accel`로 SVC를 GPU에서 실행 (Linux + NVIDIA GPU, `pip install cuml-cu12`). **이진 분류만 GPU에서 돈다.** 다중 클래스(Closed)는 cuml.accel이 CPU로 되돌리고 fold 병렬도 1로 고정돼 오히려 느려지므로 Closed에는 쓰지 않는다. `note`에 기록된다 |
| `EC_OVO_JOBS` | 0 | 2 이상이면 Closed의 다중 클래스 SVC를 클래스 쌍(one-vs-one) 4,465개의 이진 SVC로 나눠 CPU 코어 여러 개로 학습한다. 기존 방식과 모델이 같다(3% 점검에서 지표·support vector 수·확률값 일치). `EC_GPU=1`이면 무시된다 |
| `EC_SMOKE`, `EC_SMOKE_DIR` | 0 | 1이면 방문 3%로 코드 점검, 결과는 `EC_SMOKE_DIR`에 저장 |

### 진행 상황 (2026-11-29)

- 모든 조건 완료. B·C는 학습 방문 30%(`condition = B, C`)와 100%(`B_full100, C_full100`) 둘 다 있다: Closed 110개·53개, Open-world 이진, join 참고 평가(`svm_ec_join_reference.csv`)
- 서버(Threadripper PRO 5965WX 24코어 48스레드, RAM 251GB, RTX 2000 Ada) 실행 방법. 스크립트와 로그는 `results/svm/extra_credit/logs/`
  - Closed: `EC_OVO_JOBS=24` (CPU, `nice 19`). 100% 기준 학습 110개 11~18분, 53개 3.5~4.4시간. 메모리 최대 13GB
  - 이진: `EC_GPU=1 EC_RUN_BINARY=1` (GPU). 100% 기준 학습 34~48분
  - 100%로 돌릴 때: `EC_CLOSED_FRAC=1` / `EC_BINARY_FRAC=1`. 일부만 돌릴 때: `EC_FEATSETS=g1g6_53`, `EC_CONDS=B,C`, `EC_RUN_JOIN=0` (`logs/run_full100.sh` 참고)
  - Closed 110개 30%·B 포함 100%와 53개 A는 이전 로컬 실행(CPU libsvm) 결과 그대로
- GPU를 Closed에 쓰지 않은 이유: 53개 모델(C=2¹⁴)은 클래스 쌍 하나가 수십만~수백만 번 반복해야 수렴한다. 이 반복은 순차적이라 GPU에서 더 느리다 (30% 기준 쌍 하나에 CPU 0.3~1.5초, cuML GPU 4.8~12초).
- 저장소의 노트북 출력은 이진 30% 실행 때의 것이다. 실행별 출력이 남은 노트북 사본은 `results/svm/extra_credit/logs/MLB_SVM_extra_*.ipynb`.
