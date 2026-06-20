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

## 셋업 순서

> `SALES_ML_DEMO` 데이터베이스가 먼저 생성되어야 Git Integration SQL의 `USE DATABASE SALES_ML_DEMO`가 정상 동작합니다.  
> 따라서 **① DDL → ② Git 연동 → ③ 데이터 적재 → ④ 노트북 실행** 순서로 진행하세요.

### ① DDL 실행 (`sql/01_ddl.sql`)

Snowsight **Worksheets**에서 `sql/01_ddl.sql` 전체를 실행합니다.  
(Git 연동 전이라면 GitHub에서 SQL 파일을 열어 복사해 실행하세요.)

```sql
-- sql/01_ddl.sql 전체 실행
-- 생성 객체: SALES_ML_DEMO.FOOD_SALES
--   PRODUCTS, CHANNELS, SALES_HISTORY, ANOMALY_RESULTS
```

### ② Git Integration 연결

①에서 `SALES_ML_DEMO.FOOD_SALES`가 생성된 뒤, Worksheets에서 아래 SQL을 실행합니다.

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

Snowsight → **Projects** → **Workspaces** → **From Git repository**에서  
Repository URL과 `my_git_api_integration`을 선택하고, Authentication은 **Public repository**로 설정합니다.

### ③ 판매 이력 데이터 적재

Git Workspace에서 `notebooks/daesang_ml_demo.ipynb`를 연 뒤, 아래 Python 셀로 `SALES_HISTORY`를 적재합니다.  
(`sql/02_load_history.sql` 참고)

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

### ④ Workspace Notebook 실행

Git Workspace에서 `notebooks/daesang_ml_demo.ipynb`를 순서대로 실행합니다.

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
