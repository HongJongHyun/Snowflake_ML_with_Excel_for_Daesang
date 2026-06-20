# Snowflake ML with Excel for Daesang

대상그룹 식품 판매 데이터를 **Excel/CSV**로 준비하고, **Snowflake Workspace Notebook**에서 ML 분석(매출 예측 · 이상 탐지)을 수행하는 데모 프로젝트입니다.

- **GitHub**: https://github.com/HongJongHyun/Snowflake_ML_with_Excel_for_Daesang
- **대상 DB/Schema**: `SALES_ML_DEMO.FOOD_SALES`

---

## 프로젝트 구조

```
.
├── sql/
│   ├── 01_ddl.sql                  # DB/Schema/테이블 생성 및 마스터 데이터 적재
│   └── 02_load_history.sql         # SALES_HISTORY 적재 확인용 SQL
├── data/
│   ├── sales_history_2023_2024.csv # 2023~2024 학습용 판매 이력
│   └── daesang_sales_2025.xlsx     # 2025년 Excel 업로드 데모 데이터
└── notebooks/
    └── daesang_ml_demo.ipynb       # Workspace Notebook ML 데모
```

---

## Snowflake 환경 사전 준비

### 1. DDL 실행

Snowsight **Worksheets** 또는 **Workspace**에서 `sql/01_ddl.sql`을 순서대로 실행합니다.

```sql
-- sql/01_ddl.sql 전체 실행
-- 생성 객체: SALES_ML_DEMO.FOOD_SALES
--   PRODUCTS, CHANNELS, SALES_HISTORY, ANOMALY_RESULTS
```

### 2. 판매 이력 데이터 적재

`SALES_HISTORY`는 노트북 Python 셀에서 pandas로 적재합니다. (`02_load_history.sql` 참고)

```python
import pandas as pd
from snowflake.snowpark.context import get_active_session

session = get_active_session()
df = pd.read_csv('/workspace/data/sales_history_2023_2024.csv')
df['DATE'] = df['DATE'].astype(str)

session.create_dataframe(df).write.mode('overwrite').save_as_table(
    'SALES_ML_DEMO.FOOD_SALES.SALES_HISTORY'
)
```

적재 후 확인:

```sql
USE DATABASE SALES_ML_DEMO;
USE SCHEMA FOOD_SALES;

SELECT COUNT(*) AS total_rows, MIN(DATE) AS from_date, MAX(DATE) AS to_date
FROM SALES_HISTORY;
```

---

## Snowsight Git Workspace 연결

Public GitHub 저장소를 Snowflake에 연결하는 SQL입니다.  
Worksheets에서 순서대로 실행하세요.

```sql
-- 데이터베이스와 스키마 사용
USE ROLE ACCOUNTADMIN;
USE DATABASE SALES_ML_DEMO;
USE SCHEMA FOOD_SALES;

-- API Integration 생성 (Public Repository용)
CREATE OR REPLACE API INTEGRATION my_git_api_integration
  API_PROVIDER = git_https_api
  API_ALLOWED_PREFIXES = ('https://github.com/HongJongHyun')
  ENABLED = TRUE;

-- 역할 사용 및 권한 부여
GRANT CREATE GIT REPOSITORY ON SCHEMA SALES_ML_DEMO.FOOD_SALES TO ROLE DS_ROLE;
GRANT USAGE ON INTEGRATION my_git_api_integration TO ROLE DS_ROLE;

-- Git Repository 생성
USE ROLE DS_ROLE;
CREATE OR REPLACE GIT REPOSITORY Daesang_ML_repository
  API_INTEGRATION = my_git_api_integration
  ORIGIN = 'https://github.com/HongJongHyun/Snowflake_ML_with_Excel_for_Daesang';
```

연결 후 Snowsight → **Projects** → **Workspaces** → **From Git repository**에서  
동일한 Repository URL과 `my_git_api_integration`을 선택하고, Authentication은 **Public repository**로 설정합니다.

---

## Workspace Notebook 실행 가이드

1. Git Workspace에서 `notebooks/daesang_ml_demo.ipynb` 열기
2. `data/daesang_sales_2025.xlsx`를 노트북 좌측 파일 패널에 업로드하거나, Git에서 `data/` 경로 사용
3. 노트북 순서대로 실행:

| 단계 | 내용 |
|------|------|
| ① Excel 로드 | `pd.read_excel('/workspace/data/daesang_sales_2025.xlsx')` |
| ② EDA | 카테고리·채널·지역별 매출 시각화 |
| ③ 피처 엔지니어링 | 이력 데이터와 합산 후 시계열 피처 생성 |
| ④ 매출 예측 | XGBoost 회귀 모델 |
| ⑤ 이상 탐지 | Isolation Forest |
| ⑥ Model Registry | (선택) Snowflake Model Registry 등록 |

> Legacy Notebook과 달리 Workspace Notebook은 Stage/COPY INTO 없이  
> `/workspace/` 경로에서 Excel/CSV를 직접 읽을 수 있습니다.

---

## 참고 문서

- [Snowsight Workspaces + Git](https://docs.snowflake.com/en/user-guide/ui-snowsight/workspaces-git)
