-- ============================================================
-- Retail Sales Data Model — DDL
-- Source: s3://nishant-retail-sales-datasets
-- Schema: RETAIL
-- Generated: 2026-03-12
-- ============================================================

CREATE SCHEMA IF NOT EXISTS RETAIL;

-- ------------------------------------------------------------
-- DIMENSION: DIM_DATE
-- Source: dim_date.csv (436 rows — 2025-01-01 to 2026-03-12)
-- ------------------------------------------------------------
CREATE TABLE RETAIL.DIM_DATE (
    DATE          DATE         NOT NULL,
    WEEK          SMALLINT     NOT NULL,   -- ISO week number (1–53)
    MONTH         VARCHAR(10)  NOT NULL,   -- Full month name e.g. 'January'
    MONTH_NUMBER  TINYINT      NOT NULL,   -- 1–12
    QUARTER       CHAR(2)      NOT NULL,   -- Q1, Q2, Q3, Q4
    YEAR          SMALLINT     NOT NULL,
    PRIMARY KEY (DATE)
);

-- ------------------------------------------------------------
-- DIMENSION: DIM_STORE
-- Source: dim_store.csv (10 rows)
-- ------------------------------------------------------------
CREATE TABLE RETAIL.DIM_STORE (
    STORE_NUMBER  INT          NOT NULL,
    ADDRESS       VARCHAR(200) NOT NULL,
    AREA          VARCHAR(100) NOT NULL,   -- Neighbourhood / district
    CITY          VARCHAR(100) NOT NULL,
    ZIP           VARCHAR(10)  NOT NULL,
    PRIMARY KEY (STORE_NUMBER)
);

-- ------------------------------------------------------------
-- FACT TABLE: FACT_SALES
-- Source: fact_sales.csv (115,862 rows — order-level grain)
-- Grain: one row per individual customer order
-- ------------------------------------------------------------
CREATE TABLE RETAIL.FACT_SALES (
    ORDER_ID          VARCHAR(20)   NOT NULL,
    DATE              DATE          NOT NULL,
    STORE_NUMBER      INT           NOT NULL,
    NET_SALES         DECIMAL(10,2) NOT NULL,   -- GROSS_SALES - TAX
    TAX               DECIMAL(10,2) NOT NULL,   -- 8% of GROSS_SALES
    GROSS_SALES       DECIMAL(10,2) NOT NULL,   -- Pre-tax order total
    PAYMENT_STATUS    VARCHAR(20)   NOT NULL,   -- Completed | Refunded | Pending
    PAYMENT_TYPE      VARCHAR(30)   NOT NULL,   -- Credit Card | Debit Card | Cash | Apple Pay | Google Pay | Gift Card
    ORDER_SOURCE      VARCHAR(30)   NOT NULL,   -- In-Store | Mobile App | Website | Kiosk | Phone
    ORDER_DESTINATION VARCHAR(30)   NOT NULL,   -- Dine-In | Takeout | Delivery | Curbside Pickup | Drive-Thru
    PRIMARY KEY (ORDER_ID),
    FOREIGN KEY (DATE)         REFERENCES RETAIL.DIM_DATE(DATE),
    FOREIGN KEY (STORE_NUMBER) REFERENCES RETAIL.DIM_STORE(STORE_NUMBER)
);

-- ------------------------------------------------------------
-- INDEXES
-- ------------------------------------------------------------
CREATE INDEX IDX_FACT_SALES_DATE         ON RETAIL.FACT_SALES(DATE);
CREATE INDEX IDX_FACT_SALES_STORE        ON RETAIL.FACT_SALES(STORE_NUMBER);
CREATE INDEX IDX_FACT_SALES_STATUS       ON RETAIL.FACT_SALES(PAYMENT_STATUS);
CREATE INDEX IDX_FACT_SALES_SOURCE       ON RETAIL.FACT_SALES(ORDER_SOURCE);
CREATE INDEX IDX_FACT_SALES_DESTINATION  ON RETAIL.FACT_SALES(ORDER_DESTINATION);
CREATE INDEX IDX_FACT_SALES_DATE_STORE   ON RETAIL.FACT_SALES(DATE, STORE_NUMBER);

-- ------------------------------------------------------------
-- USEFUL VIEWS
-- ------------------------------------------------------------

-- Daily store summary
CREATE OR REPLACE VIEW RETAIL.V_DAILY_STORE_SUMMARY AS
SELECT
    f.DATE,
    d.WEEK,
    d.MONTH,
    d.QUARTER,
    d.YEAR,
    s.STORE_NUMBER,
    s.CITY,
    s.AREA,
    COUNT(f.ORDER_ID)                                          AS TOTAL_ORDERS,
    SUM(f.GROSS_SALES)                                         AS TOTAL_GROSS_SALES,
    SUM(f.TAX)                                                 AS TOTAL_TAX,
    SUM(f.NET_SALES)                                           AS TOTAL_NET_SALES,
    ROUND(AVG(f.GROSS_SALES), 2)                               AS AVG_ORDER_VALUE,
    SUM(CASE WHEN f.PAYMENT_STATUS = 'Refunded' THEN 1 ELSE 0 END) AS REFUNDS,
    SUM(CASE WHEN f.PAYMENT_STATUS = 'Pending'  THEN 1 ELSE 0 END) AS PENDING_ORDERS
FROM RETAIL.FACT_SALES  f
JOIN RETAIL.DIM_DATE    d ON f.DATE         = d.DATE
JOIN RETAIL.DIM_STORE   s ON f.STORE_NUMBER = s.STORE_NUMBER
GROUP BY f.DATE, d.WEEK, d.MONTH, d.QUARTER, d.YEAR,
         s.STORE_NUMBER, s.CITY, s.AREA;

-- Monthly revenue by store
CREATE OR REPLACE VIEW RETAIL.V_MONTHLY_REVENUE AS
SELECT
    d.YEAR,
    d.MONTH,
    d.MONTH_NUMBER,
    d.QUARTER,
    s.STORE_NUMBER,
    s.CITY,
    COUNT(f.ORDER_ID)            AS TOTAL_ORDERS,
    SUM(f.GROSS_SALES)           AS GROSS_REVENUE,
    SUM(f.NET_SALES)             AS NET_REVENUE,
    ROUND(AVG(f.GROSS_SALES), 2) AS AVG_ORDER_VALUE
FROM RETAIL.FACT_SALES  f
JOIN RETAIL.DIM_DATE    d ON f.DATE         = d.DATE
JOIN RETAIL.DIM_STORE   s ON f.STORE_NUMBER = s.STORE_NUMBER
WHERE f.PAYMENT_STATUS = 'Completed'
GROUP BY d.YEAR, d.MONTH, d.MONTH_NUMBER, d.QUARTER, s.STORE_NUMBER, s.CITY
ORDER BY d.YEAR, d.MONTH_NUMBER, s.STORE_NUMBER;
