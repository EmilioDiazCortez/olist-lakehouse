# Source Analysis: Olist Brazilian E-Commerce

> **Stage:** Source | **Author:** Emilio Diaz | **Last updated:** YYYY-MM-DD
> **Dataset:** [Brazilian E-Commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

## 1. Business context

Olist is a Brazilian marketplace that connects small sellers to large online stores.
The dataset is a real, anonymized extract of about 100k orders placed between 2016 and 2018.

**Business process captured:** purchase → payment → shipping → delivery → customer review.

**Goal of this project:** give management a trusted view of sales, delivery performance and customer satisfaction.

## 2. Source system questions

| # | Question | Answer for Olist |
|---|----------|------------------|
| 1 | What business process does the data capture? | Marketplace orders from purchase to customer review |
| 2 | Who owns the data? | Olist (public, anonymized, published on Kaggle) |
| 3 | What is the source format? | 9 CSV files, UTF-8, comma-separated, text in double quotes |
| 4 | How is the data delivered? | Manual download or Kaggle CLI (`kaggle datasets download -d olistbr/brazilian-ecommerce`) |
| 5 | How often does it update? | Never. Static snapshot |
| 6 | Full or incremental load? | Full load. (In a real business this would be a daily incremental load.) |
| 7 | Total volume? | ~1.5M rows; geolocation is ~1M of them |
| 8 | Time period covered? | _fill in from profiling: min to max `order_purchase_timestamp`_ |
| 9 | What are the main keys? | `order_id`, `customer_id`, `customer_unique_id`, `product_id`, `seller_id`, zip code prefix |
| 10 | Are there licensing or usage limits? | Non-commercial use; link to Kaggle instead of re-uploading the files |
| 11 | Is there sensitive data? | No personal names or contact details; customers and sellers are anonymized IDs |
| 12 | How will the data land in the platform? | Uploaded to Fabric Lakehouse `lh_bronze` → `Files/landing/olist/` |

## 3. Tables and grain

| Table | File | Type | Grain (one row =) | Rows |
|-------|------|------|-------------------|------|
| orders | olist_orders_dataset.csv | Transaction (center) | one order with its status timestamps | 99,441 |
| order_items | olist_order_items_dataset.csv | Transaction | one item within an order | 112,650 |
| order_payments | olist_order_payments_dataset.csv | Transaction | one payment of an order | 103,886 |
| order_reviews | olist_order_reviews_dataset.csv | Transaction | one customer review | 99,224 |
| customers | olist_customers_dataset.csv | Master | one customer **per order** (`customer_unique_id` = real person) | 99,441 |
| products | olist_products_dataset.csv | Master | one product | 32,951 |
| sellers | olist_sellers_dataset.csv | Master | one seller | 3,095 |
| geolocation | olist_geolocation_dataset.csv | Reference | one lat/long point per zip (repeated) | 1,000,163 |
| category_translation | product_category_name_translation.csv | Reference | one Portuguese → English category | 71 |

_Row counts: confirm against your own profiling run._

## 4. Relationships

```
customers ──< orders ──< order_items >── products ── category_translation
                 │              │
                 ├──< payments  └──> sellers
                 └──< reviews
customers / sellers ── zip prefix ──> geolocation
```

See `docs/diagrams/olist_erd.drawio` for the full diagram.

## 5. Known data quality issues (summary)

Full details and silver-layer rules: see `docs/data_profile.md`.

- Zip codes lose leading zeros if read as numbers
- Geolocation has many rows per zip and inconsistent city spellings
- Product categories are in Portuguese; some have no translation
- Misspelled columns (`product_name_lenght`, `product_description_lenght`)
- Orders can have several payment rows
- Duplicate `review_id`s; review comments contain line breaks
- Some delivered orders are missing a delivered date

## 6. Business questions for the gold layer

1. How do revenue and order volume change over time, by state and by category?
2. Which sellers and categories deliver late most often?
3. Do late deliveries lead to lower review scores?
4. How many customers buy again?
5. Which payment methods and installment plans do customers use?
