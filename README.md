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

노트북을 열고 **위에서 아래로 모두 실행**하면 됩니다.

- 경로 수정, Google Drive 연결은 필요 없습니다.
- 첫 코드 셀이 저장소 위치를 찾아 경로를 자동으로 잡습니다.
- 데이터(특징 CSV, 분할 파일)는 저장소에 모두 들어 있습니다.

### 1. 환경 준비

**로컬 Jupyter** (전체 재현 권장)

```bash
git clone https://github.com/EWHA-MLB/website-fingerprinting.git
cd website-fingerprinting
python -m pip install -r requirements.txt notebook
jupyter notebook
```

노트북을 연 뒤 **Kernel → Restart & Run All**을 누릅니다.

**Google Colab** (노트북 하나씩 실행)

1. **파일 → 노트북 열기 → GitHub** 탭
2. `EWHA-MLB/website-fingerprinting` 입력 후 노트북 선택
3. **런타임 → 런타임 유형 변경 → CPU**
4. **런타임 → 모두 실행** (첫 셀이 저장소를 자동으로 내려받음)

### 2. 실행 순서

| 단계 | 노트북 | 결과 위치 |
| :---: | :--- | :--- |
| ① LR | [필수·추가 실험](models/logistic_regression/MLB_LR.ipynb) | `results/logistic_regression/` |
| ① SVM | [필수 실험](models/svm/MLB_SVM_results.ipynb) → [특징 그룹 단독](models/svm/MLB_SVM_group_only_results.ipynb) → [실험 3·4·5](models/svm/MLB_SVM_exp345_results.ipynb) | `results/svm/` |
| ① RF | [필수 실험](models/random_forest/MLB_RF.ipynb) → [실험 1](models/random_forest/MLB_RF_Experiment1.ipynb) → [실험 2](models/random_forest/MLB_RF_Experiment2.ipynb) → [실험 3·4·5](models/random_forest/MLB_RF_Experiment3_4_5.ipynb) | `results/random_forest/` |
| ② 앙상블 | [SVM 확률](ensemble/MLB_SVM_probability.ipynb) → [앙상블](ensemble/MLB_Experiment6_Ensemble.ipynb) | `results/ensemble/` |
| ③ Extra credit | [LR](models/logistic_regression/MLB_LR_ExtraCredit.ipynb) · [SVM](models/svm/MLB_SVM_extra.ipynb) · [RF](models/random_forest/MLB_RF_ExtraCredit.ipynb) | `results/{모델}/extra_credit/` |

- ①의 세 모델과 ③은 순서와 상관없이 실행할 수 있습니다.
- ② 앙상블은 ①의 LR·RF 확률 파일이 있어야 합니다. 확률 파일은 용량이 커서 저장소에 없으니 ①을 먼저 실행합니다.
- Colab은 노트북마다 런타임이 따로라, ②는 로컬 Jupyter에서 실행하는 것이 편합니다.
- 모델별 설정: [LR](models/logistic_regression/README.md) · [RF](models/random_forest/README.md) · [앙상블](ensemble/README.md) · [Extra credit](extra_credit/README.md)

### 3. 참고

| 항목 | 내용 |
| :--- | :--- |
| 실행 시간 | 교차검증 탐색이 있는 노트북은 오래 걸림 (예: LR 필수·추가 실험은 Colab CPU 수 시간) |
| 결과 재사용 | `SKIP_IF_EXISTS = True`이면 저장된 결과를 다시 계산하지 않음. 새로 계산하려면 `False` |
| SVM Extra credit | Linux·macOS 로컬 또는 서버에서 실행 (Windows·Colab 미지원). README 표의 값은 `EC_CLOSED_FRAC=1`로 실행한 결과 ([실행 명령](extra_credit/README.md#svm-modelssvmmlb_svm_extraipynb)) |
| 시드 | 분할·교차검증·모델 모두 42 |
| `저장소 안에서 실행해야 한다` 오류 | 노트북 파일만 따로 받은 경우. 저장소 전체를 clone한 뒤 실행 |

### 4. 원본 데이터부터 다시 만들기 (선택)

특징 CSV와 분할 파일이 저장소에 있으므로 이 단계 없이도 위 실험을 모두 실행할 수 있습니다.

| 작업 | 준비 파일 | 노트북 |
| :--- | :--- | :--- |
| 메인 특징 추출 | `mon_standard.pkl`, `unmon_standard10.pkl` → `data/` | [특징 추출](features/기본%20실험/feature_extraction.ipynb) |
| Extra credit 특징 추출 | `mon.zip`, `unmon.zip` → `data/extra_raw/` | [Extra credit 특징 추출](features/extra_credit/) |
| Extra credit 분할 확인 | 없음 | [공통 분할](extra_credit/make_extra_split.ipynb) |

원본 파일 형식: [`data/README.md`](data/README.md)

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
