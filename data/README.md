# Data

원본 데이터 위치와 extra credit 특징 파일입니다.

## Files

| 파일 | 내용 | 기록 수 | 저장소 |
| :--- | :--- | ---: | :---: |
| `mon_standard.pkl` | monitored 95개 사이트 (페이지 950개 × 접속 20회) | 19,000 | X |
| `unmon_standard10.pkl` | unmonitored | 10,000 | X |
| `unmon_standard10_3000.pkl` | unmonitored 축소판 (10,000의 일부) | 3,000 | X |
| `extra/features_extra_split_trim0.csv.gz` | Extra credit split 특징 (약 79MB) | 190,000 | O |
| `extra/features_extra_join_trim0.csv.gz` | Extra credit join 특징 (약 22MB) | 38,000 | O |

> 원본 pkl과 ZIP은 수업 제공 데이터이고 용량이 커서(최대 716MB) 저장소에 올리지 않았습니다. 특징을 다시 추출할 때만 필요합니다.

## Layout

```
data/
├── mon_standard.pkl          메인 특징 재추출용 (직접 추가)
├── unmon_standard10.pkl      메인 특징 재추출용 (직접 추가)
├── extra/                    저장소에 포함
│   ├── features_extra_split_trim0.csv.gz
│   └── features_extra_join_trim0.csv.gz
└── extra_raw/                Extra credit 특징 재추출용 (직접 추가)
    ├── mon.zip
    └── unmon.zip
```
