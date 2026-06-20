-- ============================================================
-- SALES_HISTORY 2023~2024 학습 데이터 로드
-- 사전 조건: 01_ddl.sql 실행 완료
--
-- ※ COPY FILES는 User Stage(@~) 소스를 지원하지 않으므로
--    노트북 Python 셀에서 pandas로 직접 적재합니다.
--    아래는 적재 후 확인용 SQL입니다.
-- ============================================================

-- [노트북 Python 셀에서 실행]
-- import pandas as pd
-- df = pd.read_csv('/workspace/sales_history_2023_2024.csv')
-- df['DATE'] = df['DATE'].astype(str)
-- session.create_dataframe(df).write.mode('overwrite').save_as_table('SALES_ML_DEMO.FOOD_SALES.SALES_HISTORY')

-- 적재 확인 (워크시트에서 실행)
USE DATABASE SALES_ML_DEMO;
USE SCHEMA   FOOD_SALES;

SELECT COUNT(*) AS total_rows, MIN(DATE) AS from_date, MAX(DATE) AS to_date FROM SALES_HISTORY;
SELECT CATEGORY, COUNT(*) AS cnt, SUM(REVENUE) AS total_revenue FROM SALES_HISTORY GROUP BY 1 ORDER BY 3 DESC;
