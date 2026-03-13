# Retail Sales Data Model

Star schema data model built from datasets sourced from **AWS S3** (`s3://nishant-retail-sales-datasets`).

---

## Source

| File | S3 Path | Description |
|------|---------|-------------|
| `dim_date.csv` | `s3://nishant-retail-sales-datasets/dim_date.csv` | Date dimension |
| `dim_store.csv` | `s3://nishant-retail-sales-datasets/dim_store.csv` | Store dimension |
| `fact_sales.csv` | `s3://nishant-retail-sales-datasets/fact_sales.csv` | Sales fact table |

---

## Schema

```
         DIM_DATE (436 rows)
              │
              │ FK: DATE (1:Many)
              │
DIM_STORE ───┴──── FACT_SALES (115,862 rows)
(10 rows)
FK: STORE_NUMBER (1:Many)
```

**Schema type:** Star Schema
**Grain:** One row per customer order (`ORDER_ID`)
**Date coverage:** 2025-01-01 → 2026-03-12
**Stores:** 10 locations across New York, Los Angeles, Chicago, Houston, Phoenix, Philadelphia, Seattle, Denver, San Antonio, Atlanta

---

## Repository Structure

```
data_model_from_s3_files/
├── datasets/
│   ├── dim_date.csv          436 rows  — date dimension
│   ├── dim_store.csv          10 rows  — store dimension
│   └── fact_sales.csv    115,862 rows  — order-level fact table
├── data_model/
│   ├── ddl.sql               CREATE TABLE statements + indexes + views
│   └── erd.md                Entity relationship diagram + relationship table
└── docs/
    ├── data_dictionary.md    Column-level descriptions + categorical value reference
    └── sample_queries.sql    8 ready-to-run analytical queries
```

---

## Tables

### DIM_DATE — 436 rows
| Column | Type | Description |
|--------|------|-------------|
| DATE (PK) | DATE | Calendar date |
| WEEK | SMALLINT | ISO week number |
| MONTH | VARCHAR | Full month name |
| MONTH_NUMBER | TINYINT | 1–12 |
| QUARTER | CHAR(2) | Q1–Q4 |
| YEAR | SMALLINT | 2025 or 2026 |

### DIM_STORE — 10 rows
| Column | Type | Description |
|--------|------|-------------|
| STORE_NUMBER (PK) | INT | Unique store ID (1001–1010) |
| ADDRESS | VARCHAR | Street address |
| AREA | VARCHAR | Neighbourhood / district |
| CITY | VARCHAR | City |
| ZIP | VARCHAR | US ZIP code |

### FACT_SALES — 115,862 rows
| Column | Type | Description |
|--------|------|-------------|
| ORDER_ID (PK) | VARCHAR | Unique order ID e.g. ORD-100001 |
| DATE (FK) | DATE | Transaction date |
| STORE_NUMBER (FK) | INT | Store where order was placed |
| NET_SALES | DECIMAL | Revenue after tax |
| TAX | DECIMAL | 8% sales tax |
| GROSS_SALES | DECIMAL | Pre-tax order total |
| PAYMENT_STATUS | VARCHAR | Completed / Refunded / Pending |
| PAYMENT_TYPE | VARCHAR | Credit Card / Debit Card / Cash / Apple Pay / Google Pay / Gift Card |
| ORDER_SOURCE | VARCHAR | In-Store / Mobile App / Website / Kiosk / Phone |
| ORDER_DESTINATION | VARCHAR | Dine-In / Takeout / Delivery / Curbside Pickup / Drive-Thru |

---

## Quick Start

### Load into Snowflake
```sql
CREATE SCHEMA RETAIL;

-- Load dimensions first
COPY INTO RETAIL.DIM_DATE  FROM @my_stage/dim_date.csv  FILE_FORMAT=(TYPE=CSV FIELD_OPTIONALLY_ENCLOSED_BY='"' SKIP_HEADER=1);
COPY INTO RETAIL.DIM_STORE FROM @my_stage/dim_store.csv FILE_FORMAT=(TYPE=CSV FIELD_OPTIONALLY_ENCLOSED_BY='"' SKIP_HEADER=1);

-- Load fact table last (FK dependencies)
COPY INTO RETAIL.FACT_SALES FROM @my_stage/fact_sales.csv FILE_FORMAT=(TYPE=CSV FIELD_OPTIONALLY_ENCLOSED_BY='"' SKIP_HEADER=1);
```

### Load into pandas
```python
import pandas as pd

dim_date  = pd.read_csv('datasets/dim_date.csv',  parse_dates=['DATE'])
dim_store = pd.read_csv('datasets/dim_store.csv',  dtype={'ZIP': str})
fact      = pd.read_csv('datasets/fact_sales.csv', parse_dates=['DATE'])

# Join all three
df = (fact
      .merge(dim_date,  on='DATE')
      .merge(dim_store, on='STORE_NUMBER'))
```

### Sample Query
```sql
-- Total revenue by city, all time
SELECT s.CITY, SUM(f.GROSS_SALES) AS REVENUE, COUNT(f.ORDER_ID) AS ORDERS
FROM RETAIL.FACT_SALES f
JOIN RETAIL.DIM_STORE  s ON f.STORE_NUMBER = s.STORE_NUMBER
WHERE f.PAYMENT_STATUS = 'Completed'
GROUP BY s.CITY
ORDER BY REVENUE DESC;
```

See [`docs/sample_queries.sql`](docs/sample_queries.sql) for 8 more analytical queries.

---

*Data Model v1.0 — Generated 2026-03-12*
*Source: s3://nishant-retail-sales-datasets | Account: 717728193460*
