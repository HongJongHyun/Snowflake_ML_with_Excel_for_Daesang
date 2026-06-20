-- ============================================================
-- 대상그룹 식품 판매 ML 분석 데모 - 환경 설정 DDL
-- 실행 계정: SFCOGSOPS-SNOWHOUSE_AWS_US_WEST_2
-- 실행 순서: 이 파일 전체를 순서대로 실행하세요
-- ※ Step 1 (Role/권한 설정)은 ACCOUNTADMIN으로 실행하세요
-- ============================================================

-- 1. ROLE 생성 및 권한 부여 (ACCOUNTADMIN으로 실행)
-- ============================================================
USE ROLE ACCOUNTADMIN;

CREATE ROLE IF NOT EXISTS DS_ROLE
    COMMENT = '데이터 사이언스 팀 - 식품 판매 ML 분석 데모';

-- DB/스키마/테이블 생성 권한
GRANT CREATE DATABASE ON ACCOUNT          TO ROLE DS_ROLE;
GRANT USAGE ON WAREHOUSE COMPUTE_WH       TO ROLE DS_ROLE;

-- SYSADMIN에 DS_ROLE 상속 (역할 계층 유지)
GRANT ROLE DS_ROLE TO ROLE SYSADMIN;

-- 2. DATABASE / SCHEMA 생성
-- ============================================================
USE ROLE DS_ROLE;

CREATE DATABASE IF NOT EXISTS SALES_ML_DEMO;
CREATE SCHEMA   IF NOT EXISTS SALES_ML_DEMO.FOOD_SALES;

-- DS_ROLE에 생성된 DB/스키마 권한 부여
USE ROLE ACCOUNTADMIN;
GRANT OWNERSHIP ON DATABASE SALES_ML_DEMO          TO ROLE DS_ROLE REVOKE CURRENT GRANTS;
GRANT OWNERSHIP ON SCHEMA SALES_ML_DEMO.FOOD_SALES TO ROLE DS_ROLE REVOKE CURRENT GRANTS;

USE ROLE DS_ROLE;
USE DATABASE SALES_ML_DEMO;
USE SCHEMA   FOOD_SALES;

-- 2. 제품 마스터 테이블
-- ============================================================
CREATE OR REPLACE TABLE PRODUCTS (
    PRODUCT_CODE   VARCHAR(20)    NOT NULL PRIMARY KEY,
    PRODUCT_NAME   VARCHAR(100)   NOT NULL,
    CATEGORY       VARCHAR(50)    NOT NULL,
    BASE_PRICE     NUMBER(10, 0)  NOT NULL,
    BRAND          VARCHAR(50),
    IS_ACTIVE      BOOLEAN        DEFAULT TRUE,
    CREATED_AT     TIMESTAMP_NTZ  DEFAULT CURRENT_TIMESTAMP()
);

INSERT INTO PRODUCTS (PRODUCT_CODE, PRODUCT_NAME, CATEGORY, BASE_PRICE, BRAND) VALUES
    ('CHJ-001', '청정원 순창 고추장 500g',    '장류',    3500, '청정원'),
    ('CHJ-002', '청정원 재래 된장 450g',      '장류',    4200, '청정원'),
    ('CHJ-003', '청정원 양조간장 500ml',      '장류',    5800, '청정원'),
    ('MWN-001', '미원 복합조미료 100g',       '조미료',   980, '미원'),
    ('MWN-002', '미원 다시다 소고기 100g',    '조미료',  1200, '미원'),
    ('BSL-001', '백설 하얀설탕 1kg',          '제분/당류', 2300, '백설'),
    ('BSL-002', '백설 중력분 밀가루 1kg',     '제분/당류', 1900, '백설'),
    ('BSL-003', '백설 포도씨유 900ml',        '오일',    6500, '백설'),
    ('HCD-001', '해찬들 태양초 고추장 500g',  '장류',    4800, '해찬들'),
    ('CJN-001', '청정원 올리브 마요네즈 300g', '소스',   3200, '청정원');

-- 3. 채널 마스터 테이블
-- ============================================================
CREATE OR REPLACE TABLE CHANNELS (
    CHANNEL_CODE  VARCHAR(20)   NOT NULL PRIMARY KEY,
    CHANNEL_NAME  VARCHAR(50)   NOT NULL,
    CHANNEL_TYPE  VARCHAR(30),
    DESCRIPTION   VARCHAR(200)
);

INSERT INTO CHANNELS VALUES
    ('MART',   '대형마트',   '오프라인', '이마트/홈플러스/롯데마트 등 대형 유통'),
    ('CVS',    '편의점',     '오프라인', 'GS25/CU/세븐일레븐 등 편의점 채널'),
    ('ONLINE', '온라인',     '온라인',   'SSG/쿠팡/11번가 등 이커머스'),
    ('B2B',    'B2B식자재',  'B2B',      '급식/외식업체 등 기업간 거래');

-- 4. 판매 이력 테이블 (2023~2024 학습용 누적 데이터)
-- ============================================================
CREATE OR REPLACE TABLE SALES_HISTORY (
    SALE_ID        NUMBER AUTOINCREMENT PRIMARY KEY,
    DATE           DATE           NOT NULL,
    PRODUCT_CODE   VARCHAR(20)    NOT NULL,
    PRODUCT_NAME   VARCHAR(100),
    CATEGORY       VARCHAR(50),
    CHANNEL        VARCHAR(20),
    REGION         VARCHAR(20),
    QUANTITY       NUMBER(10, 0),
    UNIT_PRICE     NUMBER(10, 0),
    REVENUE        NUMBER(15, 0),
    DISCOUNT_RATE  NUMBER(5, 2),
    TEMPERATURE    NUMBER(5, 1),
    IS_HOLIDAY_WEEK NUMBER(1, 0),
    DATA_SOURCE    VARCHAR(20)    DEFAULT 'HISTORY',
    LOADED_AT      TIMESTAMP_NTZ  DEFAULT CURRENT_TIMESTAMP()
);

-- 5. ML 분석 결과 테이블 (이상 탐지 결과 저장용)
-- ============================================================
CREATE OR REPLACE TABLE ANOMALY_RESULTS (
    DATE           DATE,
    PRODUCT_NAME   VARCHAR(100),
    CHANNEL        VARCHAR(20),
    REGION         VARCHAR(20),
    REVENUE        NUMBER(15, 0),
    IS_ANOMALY     BOOLEAN,
    ANOMALY_SCORE  NUMBER(10, 6),
    CREATED_AT     TIMESTAMP_NTZ  DEFAULT CURRENT_TIMESTAMP()
);

-- ※ Excel 업로드 데이터는 Snowflake 테이블에 저장하지 않고
--    노트북 메모리(DataFrame)에서만 읽고 처리합니다.
-- ※ SALES_HISTORY는 노트북 Python 셀에서 pandas로 직접 적재합니다.

-- 6. 확인
-- ============================================================
SHOW TABLES IN SCHEMA SALES_ML_DEMO.FOOD_SALES;
SELECT * FROM PRODUCTS;
