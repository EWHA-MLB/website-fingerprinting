<div align="center">

# Website Fingerprinting on Tor

**패킷의 방향과 시간만 보고, 사용자가 어떤 웹사이트에 접속했는지 맞힙니다.**

![Python](https://img.shields.io/badge/Python-3.10+-3776AB?logo=python&logoColor=white)
![scikit-learn](https://img.shields.io/badge/scikit--learn-1.6+-F7931E?logo=scikitlearn&logoColor=white)
![Colab](https://img.shields.io/badge/Google%20Colab-CPU-F9AB00?logo=googlecolab&logoColor=white)
[![Notion](https://img.shields.io/badge/Notion-Workspace-000000?logo=notion&logoColor=white)](https://app.notion.com/p/MLB-429d26b15166835aa8f3012bce53b0a2)

이화여자대학교 기계학습(2026-2) 팀 프로젝트 · **Team MLB**

회의록 · 일정 · 실험 보고서는 [Notion 워크스페이스](https://app.notion.com/p/MLB-429d26b15166835aa8f3012bce53b0a2)에서 관리했습니다.

</div>

<br>

## 🔍 Overview

| | |
| :--- | :--- |
| **목표** | Tor 트래픽에서 접속한 웹사이트 식별 |
| **특징** | 트래픽 기록에서 직접 설계한 110개 |
| **모델** | Logistic Regression · SVM · Random Forest |
| **최고 성능** | 95개 사이트 식별 **88.8%** (SVM + RF 앙상블) |

> **데이터의 수집 흔적을 발견했습니다.** 7번째 패킷 방향 하나로 monitored와 unmonitored가 99.99% 구분됩니다. 그래서 Open-world 결과는 모델 간 비교로만 해석합니다. Results의 "데이터의 수집 흔적"을 펼쳐 보세요.

<br>

## 📊 Results

최종 평가 데이터의 정확도입니다.

| 모델 | Closed-world | Open-world 이진 | Open-world 다중 |
| :--- | :---: | :---: | :---: |
| 기준선 | 0.0105 | 0.6552 | 0.3448 |
| Logistic Regression | 0.6884 | 0.7745 | 0.6343 |
| SVM | 0.8521 | 0.8984 | 0.8384 |
| Random Forest | 0.8600 | 0.9031 | 0.8312 |
| **SVM + RF 앙상블** | **0.8876** | **0.9145** | **0.8564** |

- **기준선**: 무작위(Closed), 전부 mon(이진), 전부 unmon(다중)으로 답한 정확도
- **앙상블**: 두 모델의 확률을 1:1로 평균 (soft voting)
- 모델별 자세한 결과: [`docs/reports/`](docs/reports/)

<details>
<summary><b>Extra credit: 트래픽 분할 방어 (TrafficSliver)</b></summary>
<br>

한 번의 방문을 5개 경로로 나눈 트래픽에서 Closed-world를 평가했습니다.

| 학습 데이터 | LR | SVM | RF |
| :--- | :---: | :---: | :---: |
| A. 일반 트래픽 | 0.0139 | 0.0118 | 0.0216 |
| B. 분할 트래픽 | **0.1668** | 0.2047 | 0.2703 |
| C. 일반 + 분할 | 0.1397 | **0.2203** | **0.2800** |

- 일반 트래픽으로만 학습하면 **무작위 수준(약 1%)** 으로 떨어집니다.
- 분할 트래픽으로 학습해도 최고 **28.0%** 입니다.
- 평가는 세 모델 모두 같은 3,800방문, 빈 split 제외 기준입니다.
- 자세한 내용: [`extra_credit/`](extra_credit/)

</details>

<details>
<summary><b>데이터의 수집 흔적</b></summary>
<br>

- monitored 기록의 99.98%가 처음 14개 패킷의 방향 패턴을 공유합니다.
- unmonitored에서는 이 패턴이 거의 나타나지 않습니다.
- 특정 번째 패킷의 방향을 직접 쓰는 특징은 사용하지 않았습니다.
- Closed-world는 영향이 없습니다.
- 앞 10개 패킷을 지운 조건(trim10)에서 이진 정확도가 0.7745 → 0.8817로 오르지만, 성능 향상이 아니라 이 흔적이 드러난 결과입니다.

</details>

<br>

## 🚀 How to Run

> 노트북을 열고 **위에서 아래로 모두 실행**하면 됩니다. 경로 수정이나 Google Drive 연결은 필요 없습니다. 첫 셀이 저장소 위치를 찾아 경로를 자동으로 잡고, 데이터는 저장소에 모두 들어 있습니다.

---

### Step 1. Setup

**Option A. Local Jupyter** (전체 재현 권장)

```bash
git clone https://github.com/EWHA-MLB/website-fingerprinting.git
cd website-fingerprinting
python -m pip install -r requirements.txt notebook
jupyter notebook
```

노트북을 열고 **Kernel → Restart & Run All**

**Option B. Google Colab** (노트북 하나씩)

1. **파일 → 노트북 열기 → GitHub** 탭
2. `EWHA-MLB/website-fingerprinting` 입력 후 노트북 선택
3. **런타임 → 런타임 유형 변경 → CPU**
4. **런타임 → 모두 실행**

---

### Step 2. Run Notebooks

| 모델 | 노트북 (왼쪽부터 순서대로) |
| :--- | :--- |
| **LR** | [필수·추가 실험](models/logistic_regression/MLB_LR.ipynb) |
| **SVM** | [필수 실험](models/svm/MLB_SVM_results.ipynb) → [특징 그룹 단독](models/svm/MLB_SVM_group_only_results.ipynb) → [실험 3·4·5](models/svm/MLB_SVM_exp345_results.ipynb) |
| **RF** | [필수 실험](models/random_forest/MLB_RF.ipynb) → [실험 1](models/random_forest/MLB_RF_Experiment1.ipynb) → [실험 2](models/random_forest/MLB_RF_Experiment2.ipynb) → [실험 3·4·5](models/random_forest/MLB_RF_Experiment3_4_5.ipynb) |
| **Ensemble** | [SVM 확률](ensemble/MLB_SVM_probability.ipynb) → [앙상블](ensemble/MLB_Experiment6_Ensemble.ipynb) |
| **Extra credit** | [LR](models/logistic_regression/MLB_LR_ExtraCredit.ipynb) · [SVM](models/svm/MLB_SVM_extra.ipynb) · [RF](models/random_forest/MLB_RF_ExtraCredit.ipynb) |

결과는 `results/{모델}/`에 저장됩니다.

> **Ensemble은 LR·SVM·RF 노트북을 먼저 실행해야 합니다.** 앞 노트북이 만드는 확률 파일은 용량이 커서 저장소에 없습니다. Colab은 노트북마다 런타임이 따로라, Ensemble은 로컬 Jupyter에서 실행하는 것이 편합니다.
>
> 나머지(LR·SVM·RF·Extra credit)는 서로 독립적이라 어떤 순서로 실행해도 됩니다.

---

### Step 3. Notes

| | |
| :--- | :--- |
| **실행 시간** | 교차검증 탐색이 있는 노트북은 오래 걸립니다 (LR 필수·추가 실험: Colab CPU 수 시간) |
| **결과 재사용** | `SKIP_IF_EXISTS = True`면 저장된 결과는 다시 계산하지 않습니다 |
| **시드** | 분할·교차검증·모델 모두 42 |
| **오류** | "저장소 안에서 실행해야 한다" → 저장소 전체를 clone한 뒤 실행 |

> **SVM Extra credit**은 Linux·macOS 로컬이나 서버에서 실행합니다 (Windows·Colab 미지원). Results 표의 값은 `EC_CLOSED_FRAC=1`로 실행한 결과입니다. → [실행 명령](extra_credit/README.md#svm)

---

### Optional. Rebuild from Raw Data

<details>
<summary><b>원본 데이터부터 다시 만들기 (펼치기)</b></summary>
<br>

특징 CSV와 분할 파일이 저장소에 있으므로, 이 단계 없이도 모든 실험을 실행할 수 있습니다.

| 작업 | 준비 파일 | 노트북 |
| :--- | :--- | :--- |
| 메인 특징 추출 | `mon_standard.pkl`, `unmon_standard10.pkl` → `data/` | [특징 추출](features/기본%20실험/feature_extraction.ipynb) |
| Extra credit 특징 추출 | `mon.zip`, `unmon.zip` → `data/extra_raw/` | [Extra credit 특징 추출](features/extra_credit/) |
| Extra credit 분할 확인 | 없음 | [공통 분할](extra_credit/make_extra_split.ipynb) |

원본 파일 형식: [`data/README.md`](data/README.md)

</details>

<br>

## 🧪 Experimental Setup

### Tasks

| 과제 | 설명 | 클래스 |
| :--- | :--- | :---: |
| Closed-world | monitored 95개 사이트 중 어디인지 | 95 |
| Open-world 이진 | 관심 사이트(monitored)인지 아닌지 | 2 |
| Open-world 다중 | 95개 사이트 + 관심 밖(unmonitored) | 96 |

### Features (110)

| 그룹 | g1 총량 | g2 송신 위치·구간 | g3 버스트 | g4 초반·후반 방향 | g5 시간 | g6 누적 흐름 |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| 개수 | 3 | 17 | 6 | 3 | 31 | 50 |

정의: [`features/공통 규칙 문서 정의.md`](features/공통%20규칙%20문서%20정의.md)

### Settings

- **분할**: 학습 80 : 평가 20, 세 모델이 같은 파일 사용 ([`splits/`](splits/))
- **튜닝**: 학습 데이터 안의 5-fold 교차검증으로만 선택
- **평가**: 최종 평가 데이터는 어떤 선택에도 쓰지 않음
- **환경**: LR은 Colab CPU (2코어, RAM 12.7GB) · SVM Extra credit은 서버 (24코어, RAM 251GB)

<br>

## 📁 Repository Structure

```
├── data/            원본 데이터 위치, extra credit 특징
├── features/        특징 추출 노트북, 특징 CSV, 특징 정의서
├── splits/          공통 학습·평가 분할, 교차검증 fold
├── models/          모델별 실험 노트북 (LR · SVM · RF)
├── ensemble/        soft voting 앙상블
├── extra_credit/    분할 트래픽 실험 안내, 공통 분할
├── results/         모델별 결과 CSV
└── docs/reports/    모델별 실험 보고서
```

<br>

## 🤝 Team

| <img src="https://github.com/mirikim404.png" width="80"> | <img src="https://github.com/jasmin0202.png" width="80"> | <img src="https://github.com/arky02.png" width="80"> | <img src="https://github.com/Yangyoonseo27.png" width="80"> | <img src="https://github.com/kimyujin8575.png" width="80"> | <img src="https://github.com/angmang24.png" width="80"> |
| :---: | :---: | :---: | :---: | :---: | :---: |
| [김미리](https://github.com/mirikim404) | [김가영](https://github.com/jasmin0202) | [김기연](https://github.com/arky02) | [양윤서](https://github.com/Yangyoonseo27) | [김유진](https://github.com/kimyujin8575) | [김은규](https://github.com/angmang24) |
| Model · LR | Model · SVM | Model · RF | Data · 특징 추출 | Data · 특징 추출 | Data · 특징 추출 |
