# Data Dictionary — Retail Sales Data Model

**Source:** `s3://nishant-retail-sales-datasets`
**Schema:** `RETAIL`
**Generated:** 2026-03-12

---

## DIM_DATE

**Description:** Date dimension covering every calendar day from 2025-01-01 through 2026-03-12. One row per day.
**Source file:** `dim_date.csv` | **Rows:** 436

| Column | Data Type | Nullable | Description |
|--------|-----------|----------|-------------|
| `DATE` | DATE | NO (PK) | Calendar date in `YYYY-MM-DD` format. Primary key. |
| `WEEK` | SMALLINT | NO | ISO week number within the year (1–53). |
| `MONTH` | VARCHAR(10) | NO | Full month name (e.g. `January`, `February`). |
| `MONTH_NUMBER` | TINYINT | NO | Numeric month (1 = January … 12 = December). |
| `QUARTER` | CHAR(2) | NO | Calendar quarter (`Q1`, `Q2`, `Q3`, `Q4`). |
| `YEAR` | SMALLINT | NO | Four-digit calendar year (`2025` or `2026`). |

---

## DIM_STORE

**Description:** Store master dimension. One row per physical retail store location.
**Source file:** `dim_store.csv` | **Rows:** 10

| Column | Data Type | Nullable | Description |
|--------|-----------|----------|-------------|
| `STORE_NUMBER` | INT | NO (PK) | Unique store identifier (1001–1010). Primary key and foreign key in FACT_SALES. |
| `ADDRESS` | VARCHAR(200) | NO | Full street address of the store. |
| `AREA` | VARCHAR(100) | NO | Local neighbourhood or district name (e.g. `Manhattan`, `Galleria`, `LoDo`). |
| `CITY` | VARCHAR(100) | NO | City where the store is located. |
| `ZIP` | VARCHAR(10) | NO | US postal ZIP code. |

**Store Reference:**

| STORE_NUMBER | CITY | AREA |
|-------------|------|------|
| 1001 | New York | Manhattan |
| 1002 | Los Angeles | Westside |
| 1003 | Chicago | The Loop |
| 1004 | Houston | Galleria |
| 1005 | Phoenix | Desert Ridge |
| 1006 | Philadelphia | Center City |
| 1007 | Seattle | Capitol Hill |
| 1008 | Denver | LoDo |
| 1009 | San Antonio | Riverwalk |
| 1010 | Atlanta | Buckhead |

---

## FACT_SALES

**Description:** Central fact table. One row per individual customer order. Covers all 10 stores across all dates (2025-01-01 to 2026-03-12). Each store generates 20–35 orders per day depending on weekday vs weekend/holiday.
**Source file:** `fact_sales.csv` | **Rows:** 115,862 | **Grain:** Order

| Column | Data Type | Nullable | PK/FK | Description |
|--------|-----------|----------|-------|-------------|
| `ORDER_ID` | VARCHAR(20) | NO | PK | Unique order identifier. Format: `ORD-XXXXXX` (e.g. `ORD-100001`). Sequential, unique across all stores and dates. |
| `DATE` | DATE | NO | FK → DIM_DATE | Transaction date of the order. Links to `DIM_DATE.DATE`. |
| `STORE_NUMBER` | INT | NO | FK → DIM_STORE | Store where the order was placed. Links to `DIM_STORE.STORE_NUMBER`. |
| `NET_SALES` | DECIMAL(10,2) | NO | — | Order total after tax is removed. `NET_SALES = GROSS_SALES − TAX`. In USD. |
| `TAX` | DECIMAL(10,2) | NO | — | Sales tax amount applied to the order. Calculated at 8% of `GROSS_SALES`. In USD. |
| `GROSS_SALES` | DECIMAL(10,2) | NO | — | Pre-tax total order value in USD. This is the revenue recognised amount before tax deduction. |
| `PAYMENT_STATUS` | VARCHAR(20) | NO | — | Current status of the payment. See values below. |
| `PAYMENT_TYPE` | VARCHAR(30) | NO | — | Payment method used by the customer. See values below. |
| `ORDER_SOURCE` | VARCHAR(30) | NO | — | Channel through which the order was placed. See values below. |
| `ORDER_DESTINATION` | VARCHAR(30) | NO | — | How/where the order was fulfilled. See values below. |

### PAYMENT_STATUS Values

| Value | Description |
|-------|-------------|
| `Completed` | Payment successfully processed and order fulfilled. |
| `Refunded` | Order was returned and payment refunded to customer. |
| `Pending` | Payment initiated but not yet confirmed or settled. |

### PAYMENT_TYPE Values

| Value | Description |
|-------|-------------|
| `Credit Card` | Visa, Mastercard, Amex, or Discover credit card. |
| `Debit Card` | Bank-issued debit card (PIN or tap). |
| `Cash` | Physical cash payment at point of sale. |
| `Apple Pay` | NFC contactless payment via Apple device. |
| `Google Pay` | NFC contactless payment via Android device. |
| `Gift Card` | Pre-loaded store gift card. |

### ORDER_SOURCE Values

| Value | Description |
|-------|-------------|
| `In-Store` | Order placed directly at the store counter or POS. |
| `Mobile App` | Order placed via the brand's mobile application. |
| `Website` | Order placed via the brand's web portal. |
| `Kiosk` | Self-service kiosk order placed inside the store. |
| `Phone` | Order placed via telephone call. |

### ORDER_DESTINATION Values

| Value | Description |
|-------|-------------|
| `Dine-In` | Customer eats/consumes at the store premises. |
| `Takeout` | Customer collects order to consume off-premises. |
| `Delivery` | Order dispatched to customer's address. |
| `Curbside Pickup` | Customer collects order from outside without entering the store. |
| `Drive-Thru` | Customer collects order from a drive-through window. |

---

## Calculated Measures

| Measure | Formula | Stored? |
|---------|---------|---------|
| Tax Amount | `GROSS_SALES × 0.08` | Yes — `TAX` |
| Net Sales | `GROSS_SALES − TAX` | Yes — `NET_SALES` |
| Gross Margin % | `NET_SALES / GROSS_SALES × 100` | No — compute at query time |
| Average Order Value | `SUM(GROSS_SALES) / COUNT(ORDER_ID)` | No — compute at query time |
| Refund Rate | `COUNT(refunded) / COUNT(ORDER_ID) × 100` | No — compute at query time |
| Orders Per Day Per Store | `COUNT(ORDER_ID) GROUP BY DATE, STORE_NUMBER` | No — compute at query time |
