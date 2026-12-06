# Features

트래픽 기록 하나를 특징 110개로 요약하는 노트북과, 그 결과 CSV입니다.

## Folders

| 폴더 | 내용 |
| :--- | :--- |
| [`기본 실험/`](기본%20실험/) | 메인 실험 특징 추출 노트북과 특징 CSV |
| [`extra_credit/`](extra_credit/) | Extra credit 특징 추출 노트북 (결과는 [`data/extra/`](../data/extra/)) |

## Output Files

| 파일 | 내용 |
| :--- | :--- |
| `features_mon_trim{0,10,20}.csv` | monitored, 정보 열 6개 + 특징 110개 |
| `features_unmon10k_trim{0,10,20}.csv` | unmonitored, 정보 열 6개 + 특징 110개 |
| `cumul100_mon_trim0.csv` | 누적 흐름 100지점 비교용 |

- `trimN`: 앞에서 N개 패킷을 지우고 계산한 특징
- 특징 정의: [`공통 규칙 문서 정의.md`](공통%20규칙%20문서%20정의.md)
