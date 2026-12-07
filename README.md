# Olist E-Commerce Lakehouse on Azure

End-to-end data engineering project that turns the raw [Olist Brazilian E-Commerce dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) into business-ready analytics, using a **medallion architecture (bronze → silver → gold)** on **Azure Data Lake Storage Gen2** and **Azure Databricks**.

> **Status:** 🟢 Source · 🟢 Landing · 🟢 Bronze · 🟡 Silver · ⚪ Gold · ⚪ Dashboard

---

## Business problem

Olist is a Brazilian marketplace that connects small sellers to large online stores. Its data is spread across 9 raw files (orders, items, payments, reviews, customers, sellers, products, geolocation, category names).

**Goal:** give management one trusted view of sales, delivery performance and customer satisfaction.

**Questions the project answers:**
1. How do revenue and order volume change over time, by state and category?
2. Which sellers and categories deliver late most often?
3. Do late deliveries lead to lower review scores?
4. How many customers buy again?
5. Which payment methods and installment plans do customers use?

---

## Architecture

![Architecture diagram](docs/diagrams/architecture.png)

| Layer | What happens | Tool |
|-------|--------------|------|
| **Source** | 9 CSV files from Kaggle, profiled before building | Python, DuckDB |
| **Landing** | Raw files uploaded as-is | ADLS Gen2 (`landing/olist/`) |
| **Bronze** | Raw data loaded into Delta tables, all columns as text, plus load metadata and a load log | Azure Databricks (PySpark, serverless) |
| **Silver** | Cleaned, typed, deduplicated, tested | dbt + SQL |
| **Gold** | Star schema for reporting | dbt + SQL |
| **Serve** | Dashboard and insights | Power BI |

**Storage layout (one storage account, one container per layer):**
```
stolistlakeed (ADLS Gen2)
├── landing/olist/   raw CSVs
├── bronze/          Delta tables → dbw_olist.bronze.*
├── silver/          Delta tables → dbw_olist.silver.*
└── gold/            Delta tables → dbw_olist.gold.*
```

**Security:** Databricks reaches storage through an Azure **managed identity** (access connector) governed by **Unity Catalog** external locations. There are no keys or passwords in code.

---

## Tech stack

`Azure Data Lake Storage Gen2` · `Azure Databricks (serverless)` · `Unity Catalog` · `PySpark` · `Delta Lake` · `dbt` · `SQL` · `Python` · `DuckDB` · `Power BI` · `Git/GitHub`

---

## Repository structure

```
olist-lakehouse/
├── README.md               ← you are here
├── docs/
│   ├── 01_source_analysis.md   source system questions, tables, grain
│   ├── 02_data_profile.md      data quality findings → silver rules
│   └── diagrams/               architecture and ERD diagrams
├── scripts/
│   └── profile_olist.py        data profiling script (local)
├── notebooks/
│   ├── local/                  local DuckDB versions
│   └── azure/
│       └── nb_load_bronze_azure.ipynb   bronze load (Databricks)
├── sql/
│   └── setup_unity_catalog.sql external locations and schemas
├── olist_dbt/                  dbt project (silver and gold models + tests)
└── data/                       local data (not tracked in Git)
```

---

## How to run it

1. **Get the data:** download the dataset from Kaggle into `data/raw/`.
2. **Profile it:** `python scripts/profile_olist.py data/raw`
3. **Azure setup:** create a resource group, an ADLS Gen2 storage account with `landing`, `bronze`, `silver` and `gold` containers, and an Azure Databricks workspace.
4. **Connect storage:** create the storage credential and external locations, then run `sql/setup_unity_catalog.sql`.
5. **Bronze:** upload the CSVs to `landing/olist/`, then run `notebooks/azure/nb_load_bronze_azure.ipynb` on serverless compute.
6. **Silver and gold:** `cd olist_dbt && dbt build` *(in progress)*

---

## Bronze results

| Table | Rows |
|-------|------|
| customers | 99,441 |
| orders | 99,441 |
| order_items | 112,650 |
| order_payments | 103,886 |
| order_reviews | 99,224 |
| products | 32,951 |
| sellers | 3,095 |
| geolocation | 1,000,163 |
| category_translation | 71 |

All row counts validated against the source files. Each run is recorded in `bronze.load_log`.

---

## Key design decisions

- **Bronze keeps everything as text** so values like zip code `01310` keep their leading zero and bad values don't silently become nulls. Types are fixed in silver, where they can be tested.
- **Multi-line CSV parsing** keeps customer review comments that contain line breaks in a single row.
- **Metadata columns** (`_ingested_at`, `_source_file`, `_batch_id`) make every row traceable to the file and run that loaded it.
- **Serverless compute** was used because the free-tier subscription had no available VM capacity in the region. It also removes idle-cluster cost.

---

## Key insights

*Coming once the gold layer and dashboard are complete.*

---

## Author

**Emilio Diaz**
[LinkedIn](#) · [GitHub](#)
