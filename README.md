# Website Fingerprinting on Tor

![Python](https://img.shields.io/badge/Python-3.10+-3776AB?logo=python&logoColor=white)
![scikit-learn](https://img.shields.io/badge/scikit--learn-1.6+-F7931E?logo=scikitlearn&logoColor=white)
![Colab](https://img.shields.io/badge/Google%20Colab-CPU-F9AB00?logo=googlecolab&logoColor=white)

Tor 트래픽의 패킷 방향·시간 정보만으로 사용자가 접속한 웹사이트를 식별합니다. 트래픽 기록에서 특징 110개를 직접 설계·추출하고, **Logistic Regression · SVM · Random Forest**를 같은 조건에서 비교했습니다.

이화여자대학교 기계학습(2026-2) 팀 프로젝트 · Team MLB

<br>

## Highlights

- **Closed-world 95개 사이트 식별 정확도 86.0%** (Random Forest), SVM + RF 앙상블로 **88.8%**
- 데이터의 **수집 흔적**을 발견: 7번째 패킷 방향 하나로 monitored/unmonitored가 99.99% 구분됨 → Open-world 결과 해석에 반영
- **TrafficSliver 분할 방어** 평가(Extra credit): 일반 트래픽으로 학습한 모델은 무작위 수준(약 1%)으로 떨어지고, 분할 트래픽으로 학습해도 최고 28.0%

<br>

## Results

최종 평가 데이터 정확도. 공통 특징 110개, 하이퍼파라미터는 학습 데이터의 5-fold 교차검증으로만 선택했습니다.

| Model | Closed-world<br><sub>95 classes</sub> | Open-world 이진<br><sub>mon / unmon</sub> | Open-world 다중<br><sub>96 classes</sub> |
| :--- | :---: | :---: | :---: |
| 기준선 | 0.0105 | 0.6552 | 0.3448 |
| Logistic Regression | 0.6884 | 0.7745 | 0.6343 |
| SVM (RBF) | 0.8521 | 0.8984 | **0.8384** |
| Random Forest | **0.8600** | **0.9031** | 0.8312 |
| **SVM + RF 앙상블** | **0.8876** | **0.9145** | **0.8564** |

<sub>기준선: Closed는 균등 무작위, 이진은 전부 mon, 다중은 전부 unmon으로 답한 정확도. 앙상블은 확률을 1:1로 평균한 soft voting. SVM은 특징 53개(g1+g6)만 쓸 때 Closed-world 0.8650.</sub>

<details>
<summary><b>Extra credit — TrafficSliver 분할 트래픽 (Closed-world 방문 정확도)</b></summary>
<br>

한 방문을 5개 경로로 나눈 트래픽에서, 학습 데이터만 바꿔 같은 split test 3,800방문을 평가했습니다.

| 학습 데이터 | LR | SVM | RF |
| :--- | :---: | :---: | :---: |
| A. 일반 트래픽 | 0.0139 | 0.0118 | 0.0216 |
| B. 분할 트래픽 | **0.1668** | 0.2047 | 0.2703 |
| C. 일반 + 분할 | 0.1397 | **0.2203** | **0.2800** |

- 빈 split 제외 버전 기준. 포함·제외 차이는 세 모델 모두 1%p 이내
- 자세한 내용: [`extra_credit/`](extra_credit/)

</details>

<details>
<summary><b>데이터의 수집 흔적</b></summary>
<br>

monitored 기록의 99.98%가 처음 14개 패킷(인덱스 0~13)의 방향 패턴을 공유하고, unmonitored에서는 이 패턴이 거의 나타나지 않습니다. unmonitored 데이터를 축소하는 과정에서 생긴 것으로 확인했습니다.

- 특정 번째 패킷의 방향을 직접 쓰는 특징·규칙은 사용하지 않습니다.
- Closed-world는 영향이 없고, Open-world 결과는 이 영향을 고려해 모델 간 상대 비교로만 해석합니다.
- 앞 10개 패킷을 제거한 조건(trim10)의 이진 정확도 상승(0.7745 → 0.8817)은 성능 향상이 아니라 이 흔적이 특징에 더 직접 드러난 결과입니다.

</details>

<br>

## Tasks

| Task | 설명 | 클래스 |
| :--- | :--- | :---: |
| Closed-world | monitored 95개 사이트 중 어디에 접속했는지 | 95 |
| Open-world 이진 | 관심 사이트(monitored)인지 아닌지 | 2 |
| Open-world 다중 | 95개 사이트 + 관심 밖(unmonitored) | 96 |

**Features (110개)** — g1 총량 3 · g2 송신 위치·구간 17 · g3 버스트 6 · g4 초반·후반 방향 3 · g5 시간 31 · g6 누적 흐름 50. 정의: [`features/공통 규칙 문서 정의.md`](features/공통%20규칙%20문서%20정의.md)

<br>

## How to Run

모든 노트북은 **저장소 안에서 위에서 아래로 실행(Run All)** 하면 됩니다. 경로를 고칠 필요가 없고, Google Drive 연결도 필요 없습니다. 각 노트북의 첫 코드 셀이 저장소 루트(`splits/` 폴더가 있는 위치)를 찾아 모든 입력·출력 경로를 잡습니다.

### 1. 환경 준비

**방법 A. 로컬 Jupyter (전체 재현 권장)**

```bash
git clone https://github.com/EWHA-MLB/website-fingerprinting.git
cd website-fingerprinting
python -m pip install -r requirements.txt notebook
jupyter notebook
```

- Python 3.10 이상, GPU 불필요
- 브라우저에서 노트북을 열고 메뉴 **Kernel → Restart & Run All**
- 데이터(특징 CSV, 분할 파일, extra credit 특징)는 저장소에 모두 들어 있어 추가로 받을 파일이 없습니다. `data/extra/`의 파일이 커서(약 79MB) ZIP 다운로드보다 `git clone`을 권장합니다.

**방법 B. Google Colab (노트북 하나씩 실행)**

1. [colab.research.google.com](https://colab.research.google.com) → **파일 → 노트북 열기 → GitHub** 탭
2. `EWHA-MLB/website-fingerprinting` 입력 → 실행할 노트북 선택
3. **런타임 → 런타임 유형 변경 → CPU**
4. **런타임 → 모두 실행**. 첫 셀이 저장소를 `/content/website-fingerprinting`에 자동으로 내려받습니다.

Colab은 노트북마다 런타임이 따로라, 다른 노트북이 만든 파일을 이어서 쓰는 단계(아래 표의 ③ 앙상블)는 로컬 Jupyter에서 실행하는 것이 편합니다.

### 2. 실행 순서

| 단계 | 노트북 | 만드는 결과 |
| :---: | :--- | :--- |
| ① LR | [`models/logistic_regression/01_lr_main.ipynb`](models/logistic_regression/01_lr_main.ipynb) | `results/logistic_regression/` 요약 CSV, 앙상블용 확률 |
| ① SVM | [`MLB_SVM_results`](models/svm/MLB_SVM_results.ipynb) → [`MLB_SVM_group_only_results`](models/svm/MLB_SVM_group_only_results.ipynb) → [`MLB_SVM_exp345_results`](models/svm/MLB_SVM_exp345_results.ipynb) | `results/svm/` |
| ① RF | [`MLB_RF`](models/random_forest/MLB_RF.ipynb) → [`Experiment1`](models/random_forest/MLB_RF_Experiment1.ipynb) → [`Experiment2`](models/random_forest/MLB_RF_Experiment2.ipynb) → [`Experiment3_4_5`](models/random_forest/MLB_RF_Experiment3_4_5.ipynb) | `results/random_forest/`, 앙상블용 확률 |
| ② | [`ensemble/MLB_SVM_probability.ipynb`](ensemble/MLB_SVM_probability.ipynb) | 앙상블용 SVM 확률 (`results/svm/`) |
| ③ 앙상블 | [`ensemble/MLB_Experiment6_Ensemble.ipynb`](ensemble/MLB_Experiment6_Ensemble.ipynb) | `results/ensemble/` |
| ④ Extra credit | [LR](models/logistic_regression/02_lr_extra_credit.ipynb) · [SVM](models/svm/MLB_SVM_extra.ipynb) · [RF](models/random_forest/MLB_RF_ExtraCredit.ipynb) | `results/{모델}/extra_credit/` |

- ①의 세 모델과 ④는 서로 독립적이라 어떤 순서로 실행해도 됩니다.
- ③ 앙상블은 ① LR, ① RF의 `Experiment3_4_5`, ②가 만든 확률 파일이 있어야 합니다. 노트북 첫 부분의 입력 확인 표에서 세 모델 파일이 모두 있는지 확인할 수 있습니다.
- 확률 파일은 용량이 커서 저장소에 올리지 않았습니다. ③을 실행하려면 ①·②를 먼저 실행해야 합니다.
- 모델별 세부 설정과 실행 시간은 각 폴더의 README에 있습니다: [LR](models/logistic_regression/README.md) · [RF](models/random_forest/README.md) · [앙상블](ensemble/README.md) · [Extra credit](extra_credit/README.md)

### 3. 실행할 때 알아둘 점

- **실행 시간**: 하이퍼파라미터를 교차검증으로 고르는 노트북은 오래 걸립니다. 예를 들어 LR `01_lr_main`은 Colab CPU에서 수 시간, LR `02_lr_extra_credit`은 약 1시간이 걸립니다.
- **이미 계산한 결과 건너뛰기**: `SKIP_IF_EXISTS = True`인 노트북(LR, SVM 확률·extra credit)은 결과 파일이 있으면 그 단계를 다시 계산하지 않습니다. 처음부터 다시 계산하려면 설정 셀에서 `False`로 바꿉니다.
- **SVM Extra credit**: Linux·macOS의 로컬 Jupyter나 서버에서 실행합니다. Windows에서 지원하지 않는 모듈(`fcntl`)을 쓰고, 학습량이 커서 Colab 무료 런타임에는 맞지 않습니다. 기본값은 학습 방문 30% 샘플링이고, 위 표의 100% 결과는 환경 변수 `EC_CLOSED_FRAC=1`로 실행한 값입니다. 실행 명령은 [Extra credit 안내](extra_credit/README.md#svm-modelssvmmlb_svm_extraipynb)에 있습니다.
- **재현성**: 분할·교차검증·모델의 난수 시드는 모두 42로 고정했습니다.
- **`FileNotFoundError: 저장소 안에서 실행해야 한다`**: 노트북 파일만 따로 내려받아 실행한 경우입니다. 저장소 전체를 clone한 뒤 그 안에서 노트북을 엽니다.

### 4. 원본 데이터부터 다시 만들 때 (선택)

특징 CSV와 분할 파일은 저장소에 있으므로 이 단계 없이 위 실험을 모두 실행할 수 있습니다.

| 작업 | 준비할 파일 | 노트북 |
| --- | --- | --- |
| 메인 특징 재추출 | 수업 제공 `mon_standard.pkl`, `unmon_standard10.pkl` → `data/` | [`features/기본 실험/feature_extraction.ipynb`](features/기본%20실험/feature_extraction.ipynb) |
| Extra credit 특징 재추출 | 수업 제공 `mon.zip`, `unmon.zip` → `data/extra_raw/` | [`features/extra_credit/`](features/extra_credit/) |
| Extra credit 공통 분할 확인 | 없음 | [`extra_credit/make_extra_split.ipynb`](extra_credit/make_extra_split.ipynb) |

원본 파일 형식과 위치는 [`data/README.md`](data/README.md)에 있습니다.

## Repository Structure

```
├── data/                원본 데이터 위치, extra credit 특징 (data/extra/)
├── features/            특징 추출 노트북, 특징 CSV, 특징 정의서
├── splits/              공통 학습/평가 분할, 교차검증 fold
├── models/
│   ├── logistic_regression/
│   ├── svm/
│   └── random_forest/
├── ensemble/            실험 6. soft voting 앙상블
├── extra_credit/        TrafficSliver 분할 트래픽 실험 (공통 분할, 노트북 위치)
├── results/             모델별 결과 요약 CSV
└── docs/reports/        모델별 실험 보고서
```

<br>

## Experimental Setup

- **분할**: 학습 80 : 평가 20 (`splits/split_seed42.csv`). monitored는 하위 페이지별 비율을 유지하고, unmonitored는 무작위로 나눔. 세 모델이 같은 파일을 사용
- **튜닝**: `StratifiedKFold(n_splits=5, shuffle=True, random_state=42)`로 학습 데이터 안에서만 수행
- **평가**: 최종 평가 데이터는 특징·하이퍼파라미터·임계값 선택에 사용하지 않음
- **환경**: LR은 Google Colab CPU 런타임(CPU 2코어, RAM 12.7GB). SVM Extra credit의 100% 학습은 서버(24코어, RAM 251GB)에서 실행. 모델별 환경은 각 README 참고

<br>

## Team

| <img src="https://github.com/mirikim404.png" width="90"> | <img src="https://github.com/jasmin0202.png" width="90"> | <img src="https://github.com/arky02.png" width="90"> | <img src="https://github.com/Yangyoonseo27.png" width="90"> | <img src="https://github.com/kimyujin8575.png" width="90"> | <img src="https://github.com/angmang24.png" width="90"> |
| :---: | :---: | :---: | :---: | :---: | :---: |
| [김미리](https://github.com/mirikim404) | [김가영](https://github.com/jasmin0202) | [김기연](https://github.com/arky02) | [양윤서](https://github.com/Yangyoonseo27) | [김유진](https://github.com/kimyujin8575) | [김은규](https://github.com/angmang24) |
| Model · LR, 앙상블 | Model · SVM | Model · RF | Data · 특징 | Data · 특징 | Data · 특징 |
