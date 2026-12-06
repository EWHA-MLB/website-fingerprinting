# Extra Credit

TrafficSliver(BWR)로 한 번의 방문을 5개 경로로 나눈 트래픽에서, 학습 데이터에 따라 성능이 어떻게 달라지는지 비교합니다.

| 조건 | 학습 데이터 | 평가 데이터 |
| :---: | :--- | :--- |
| A | 일반 트래픽 | 분할 트래픽 |
| B | 분할 트래픽 | 분할 트래픽 |
| C | 일반 + 분할 | 분할 트래픽 |

> 한 방문의 split 5개는 항상 같은 쪽(학습 또는 평가)에 둡니다.

## Notebooks

| 내용 | 노트북 |
| :--- | :--- |
| 공통 분할 | [`make_extra_split.ipynb`](make_extra_split.ipynb) |
| LR | [`MLB_LR_ExtraCredit.ipynb`](../models/logistic_regression/MLB_LR_ExtraCredit.ipynb) |
| SVM | [`MLB_SVM_extra.ipynb`](../models/svm/MLB_SVM_extra.ipynb) |
| RF | [`MLB_RF_ExtraCredit.ipynb`](../models/random_forest/MLB_RF_ExtraCredit.ipynb) |
| 특징 추출 | [`features/extra_credit/`](../features/extra_credit/) |

모델 노트북은 각 모델 폴더에 있고, 이 폴더에는 공통 분할 노트북과 실행 스크립트(`run_notebook.py`)만 있습니다.

## Common Split

[`make_extra_split.ipynb`](make_extra_split.ipynb)가 [`splits/extra_split_seed42.csv`](../splits/extra_split_seed42.csv)를 만듭니다.

- Extra credit 방문은 메인 기록과 같은 방문입니다 (mon 19,000개 모두 패킷 수 일치).
- 그래서 메인 `split_seed42.csv`의 train/test를 그대로 따릅니다.
- 메인에 없는 unmonitored만 따로 80 : 20으로 나눕니다.
- 저장소에 분할 파일이 있으면, 새로 만든 결과와 같은지만 확인합니다.

## LR

- 노트북: [`MLB_LR_ExtraCredit.ipynb`](../models/logistic_regression/MLB_LR_ExtraCredit.ipynb)
- 실행: 위에서 아래로 모두 실행 (Colab CPU 약 1시간)
- 결과: [`results/logistic_regression/extra_credit/`](../results/logistic_regression/extra_credit/)
- 설명: [LR README](../models/logistic_regression/README.md#extra-credit)

## RF

- 노트북: [`MLB_RF_ExtraCredit.ipynb`](../models/random_forest/MLB_RF_ExtraCredit.ipynb)
- 실행: CPU에서 위에서 아래로 모두 실행
- 결과: [`results/random_forest/extra_credit/`](../results/random_forest/extra_credit/) (재실행 결과는 `rerun/`)
- 빈 split 제외 조건은 포함 파일에서 특징 110개가 모두 0인 행을 지워서 만듭니다.
- `RUN_JOIN_REFERENCE=True`면 일반만(A) 모델로 join 참고 평가도 실행합니다.

| 결과 | 방문 정확도 |
| :--- | :---: |
| 혼합(C), 빈 split 제외 | 0.2800 |
| join 참고 평가 | 0.8255 |

> 제출 결과는 Python 3.13, scikit-learn 1.6.1, NumPy 2.4.6, pandas 2.2.3에서 실행했습니다. 같은 값을 재현하려면 아래 버전을 씁니다.
>
> `python -m pip install -r requirements.txt notebook scikit-learn==1.6.1 numpy==2.4.6 pandas==2.2.3`

## SVM

- 노트북: [`MLB_SVM_extra.ipynb`](../models/svm/MLB_SVM_extra.ipynb)
- 결과: [`results/svm/extra_credit/`](../results/svm/extra_credit/)
- 보고서: [`docs/reports/MLB_SVM_ExtraCredit.md`](../docs/reports/MLB_SVM_ExtraCredit.md)

> Linux·macOS 로컬이나 서버에서 실행합니다 (Windows·Colab 미지원). 학습량이 커서 아래 스크립트로 실행합니다.

### Run

```bash
pip install numpy pandas scikit-learn nbformat nbclient ipykernel

# 셀마다 출력을 노트북에 저장하며 실행. 이미 끝난 조건은 건너뜀
EC_N_JOBS=5 EC_CLOSED_FRAC=1 EC_RUN_BINARY=0 \
  python extra_credit/run_notebook.py models/svm/MLB_SVM_extra.ipynb models/svm/MLB_SVM_extra.ipynb models/svm
```

루트 README의 Results 표는 학습 방문 100%(`EC_CLOSED_FRAC=1`) 결과입니다.

### Environment Variables

| 변수 | 기본값 | 의미 |
| :--- | :---: | :--- |
| `EC_N_JOBS` | 5 | 확률 보정 5-fold 병렬 수 (작업 하나당 메모리 0.5~0.9GB) |
| `EC_CLOSED_FRAC` | 0.3 | Closed B·C 학습 방문 비율 (`1`이면 전체) |
| `EC_RUN_BINARY` | 0 | `1`이면 Open-world 이진도 실행 |
| `EC_BINARY_FRAC` | 0.3 | 이진 B·C 학습 방문 비율 |
| `EC_GPU` | 0 | `1`이면 RAPIDS `cuml.accel`로 GPU 실행 (Linux + NVIDIA). 이진 분류에만 사용 |
| `EC_OVO_JOBS` | 0 | `2` 이상이면 Closed SVC를 클래스 쌍(4,465개)별로 나눠 CPU 여러 개로 학습. 결과는 같음 |
| `EC_SMOKE`, `EC_SMOKE_DIR` | 0 | `1`이면 방문 3%로 코드만 점검 |

<details>
<summary><b>제출 결과의 실행 환경 (펼치기)</b></summary>
<br>

- 서버: Threadripper PRO 5965WX (24코어 48스레드), RAM 251GB, RTX 2000 Ada
- Closed: `EC_OVO_JOBS=24` (CPU). 학습 방문 100% 기준 110개 특징 11~18분, 53개 특징 3.5~4.4시간, 메모리 최대 13GB
- 이진: `EC_GPU=1 EC_RUN_BINARY=1` (GPU). 학습 방문 100% 기준 34~48분
- 일부 조건만 실행: `EC_FEATSETS=g1g6_53`, `EC_CONDS=B,C`, `EC_RUN_JOIN=0` (`results/svm/extra_credit/logs/run_full100.sh` 참고)
- Closed 110개의 30% 결과·B 포함 100%와 53개 A는 이전 로컬 실행(CPU) 결과
- Closed에 GPU를 쓰지 않은 이유: 53개 모델(C=2¹⁴)은 클래스 쌍 하나가 수십만~수백만 번 반복해야 수렴하고, 이 반복은 순차적이라 GPU가 더 느립니다 (쌍 하나에 CPU 0.3~1.5초, GPU 4.8~12초)
- 저장소의 노트북 출력은 이진 30% 실행 때의 것입니다. 실행별 출력은 `results/svm/extra_credit/logs/MLB_SVM_extra_*.ipynb`에 있습니다.

</details>
