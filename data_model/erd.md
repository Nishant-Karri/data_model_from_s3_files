# Entity Relationship Diagram — Retail Sales Data Model

## Star Schema

```
                    ┌──────────────────────────────────┐
                    │           DIM_DATE               │
                    │──────────────────────────────────│
                    │ PK  DATE          DATE           │
                    │     WEEK          SMALLINT       │
                    │     MONTH         VARCHAR(10)    │
                    │     MONTH_NUMBER  TINYINT        │
                    │     QUARTER       CHAR(2)        │
                    │     YEAR          SMALLINT       │
                    └─────────────┬────────────────────┘
                                  │ FK: DATE (1:Many)
                                  │
┌─────────────────────────┐       │       ┌──────────────────────────────────┐
│        DIM_STORE        │       │       │           FACT_SALES             │
│─────────────────────────│       │       │──────────────────────────────────│
│ PK  STORE_NUMBER  INT   │       │       │ PK  ORDER_ID       VARCHAR(20)   │
│     ADDRESS       VAR   │       │       │ FK  DATE           DATE          │
│     AREA          VAR   ├───────┴───────┤ FK  STORE_NUMBER   INT           │
│     CITY          VAR   │ FK: STORE_NUM │     NET_SALES      DECIMAL(10,2) │
│     ZIP           VAR   │  (1:Many)     │     TAX            DECIMAL(10,2) │
└─────────────────────────┘               │     GROSS_SALES    DECIMAL(10,2) │
                                          │     PAYMENT_STATUS VARCHAR(20)   │
                                          │     PAYMENT_TYPE   VARCHAR(30)   │
                                          │     ORDER_SOURCE   VARCHAR(30)   │
                                          │     ORDER_DEST     VARCHAR(30)   │
                                          └──────────────────────────────────┘
```

## Relationships

| From | To | Join Key | Type | Description |
|------|----|----------|------|-------------|
| `DIM_DATE` | `FACT_SALES` | `DATE` | 1 → Many | One date has many orders |
| `DIM_STORE` | `FACT_SALES` | `STORE_NUMBER` | 1 → Many | One store has many orders |

## Schema Type
**Star Schema** — `FACT_SALES` is the central fact table joined directly to 2 dimension tables.

## Grain
`FACT_SALES` — **one row per individual customer order** (`ORDER_ID` is the natural key).

## Data Volumes

| Table | Rows | Date Range |
|-------|------|-----------|
| `DIM_DATE` | 436 | 2025-01-01 → 2026-03-12 |
| `DIM_STORE` | 10 | — |
| `FACT_SALES` | 115,862 | 2025-01-01 → 2026-03-12 |

## Categorical Values in FACT_SALES

| Column | Values |
|--------|--------|
| `PAYMENT_STATUS` | Completed, Refunded, Pending |
| `PAYMENT_TYPE` | Credit Card, Debit Card, Cash, Apple Pay, Google Pay, Gift Card |
| `ORDER_SOURCE` | In-Store, Mobile App, Website, Kiosk, Phone |
| `ORDER_DESTINATION` | Dine-In, Takeout, Delivery, Curbside Pickup, Drive-Thru |
