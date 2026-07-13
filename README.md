# Brazilian E-Commerce Data Pipeline

![Python](https://img.shields.io/badge/Python-3.10+-3776AB?logo=python&logoColor=white)
![AWS S3](https://img.shields.io/badge/AWS_S3-Parquet-FF9900?logo=amazonaws&logoColor=white)
![Snowflake](https://img.shields.io/badge/Snowflake-Data_Warehouse-29B5E8?logo=snowflake&logoColor=white)
![dbt](https://img.shields.io/badge/dbt-Transformations-FF694B?logo=dbt&logoColor=white)
![Airflow](https://img.shields.io/badge/Airflow-Orchestration-017CEE?logo=apacheairflow&logoColor=white)

An end-to-end data engineering portfolio project built on the [Olist Brazilian E-Commerce dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). Built progressively across three phases to demonstrate real-world data engineering patterns.

> **100k orders · 8 tables · 2016–2018 · Brazilian marketplace data**

---

## Architecture

```
REST API (FastAPI)
       │
       ▼
  ingest.py
  (Python + requests)
       │
       ▼
Amazon S3
(raw Parquet, date-partitioned)
       │
       ▼
Snowflake
(COPY INTO → raw schema)
       │
       ▼
dbt (staging → marts)
       │
       ▼
Business-ready views
       │
       ▼
Orchestrated by Apache Airflow
```

---

## Tech Stack

| Layer | Tool |
|---|---|
| Ingestion | Python, FastAPI, requests |
| Storage | AWS S3 (Parquet) |
| Warehouse | Snowflake |
| Transformation | dbt (dbt-snowflake) |
| Orchestration | Apache Airflow (Docker) |
| Earlier phases | PostgreSQL, psycopg2 |

---

## Project Phases

### Phase 1 — CSV → PostgreSQL + SQL Analysis
- Loaded 7 raw CSV tables into a local PostgreSQL database using Python (psycopg2)
- Wrote analytical SQL queries answering 6 business questions
- Handled real data quirks: hex string IDs, Portuguese category names, timestamp casting, UTF-8 BOM

### Phase 2 — dbt on PostgreSQL
- Built a dbt project with staging and mart layers on top of PostgreSQL
- Staging models: clean column names, cast types, filter nulls
- Mart models: answer business questions as reusable views
- Added dbt tests: uniqueness, not-null, accepted values

### Phase 3 — Full Cloud Pipeline
- Built a FastAPI server to serve CSV data as a REST API (simulates real vendor APIs)
- Wrote an ingestion script that hits the API, converts to Parquet, and uploads to S3
- Loaded S3 Parquet files into Snowflake using `COPY INTO` with schema inference (`INFER_SCHEMA`)
- Ported dbt project to Snowflake (updated adapter, declared sources, fixed SQL compatibility)
- Orchestrated the full pipeline with an Airflow DAG running on a daily schedule

---

## Pipeline DAG

```
ingest → copy_to_snowflake → dbt_run → dbt_test
```

Each task depends on the previous — if ingestion fails, nothing downstream runs.

---

## Business Questions Answered

| Question | dbt Mart |
|---|---|
| Monthly revenue trend | `monthly_revenue` |
| Revenue by product category (English) | `revenue_by_category` |
| Late delivery rate | `late_delivery_rate` |
| Late delivery vs. review score | `late_delivery_vs_review` |
| Top sellers by revenue | `seller_performance` |
| Customer repeat purchase rate | `repeat_purchase_rate` |

---

## Data Model

```
customers ──→ orders ──→ order_items ──→ products
                    │──→ order_payments     └──→ category_translation
                    │──→ order_reviews
                    └──→ order_items ──→ sellers
```

---

## Project Structure

```
brazilian_e-commerce/
├── olist_dataset/          # raw CSVs (source of truth, not in git)
├── load/
│   ├── api_server.py       # FastAPI serving CSV data as JSON endpoints
│   ├── ingest.py           # hits API → Parquet → S3
│   ├── load_csvs.py        # Phase 1: CSV → PostgreSQL loader
│   └── load_snowflake.py   # COPY INTO Snowflake raw tables
├── olist/                  # dbt project
│   ├── models/
│   │   ├── staging/        # 7 staging models + sources.yml
│   │   └── marts/          # 6 business mart models
│   └── dbt_project.yml
├── airflow/
│   ├── dags/
│   │   └── olist_pipeline.py  # Airflow DAG
│   └── docker-compose.yaml
├── sql/
│   ├── schema.sql          # PostgreSQL schema DDL
│   └── analysis/           # 6 analytical SQL queries (Phase 1)
└── docs/
    └── erd-olist.png       # Entity relationship diagram
```

---

## Screenshots

### Airflow DAG — Successful Run
![Airflow DAG](docs/airflow_dag.png)

### Airflow Gantt Chart
![Airflow Gantt](docs/airflow_gantt.png)

### Snowflake — Raw Schema Tables
![Snowflake Raw](docs/snowflake_raw.png)

### Snowflake — Monthly Revenue Mart
![Monthly Revenue](docs/snowflake_monthly_revenue.png)

### S3 Bucket Structure
![S3 Structure](docs/s3_structure.png)

### dbt Lineage Graph
![dbt Lineage](docs/dbt_lineage.png)

---

## Key Concepts Demonstrated

- **Data lake pattern** — raw data landed in S3 as immutable, date-partitioned Parquet files
- **Medallion architecture** — raw → staging → marts separation of concerns
- **Idempotency** — truncate-and-reload ensures pipeline produces the same result on every run
- **dbt sources** — explicit declaration of raw table locations enables lineage tracking
- **Snowflake INFER_SCHEMA** — automatic table creation from Parquet column types
- **Airflow task dependencies** — downstream tasks skip automatically on upstream failure
- **Docker-based Airflow** — reproducible local orchestration environment

---

## Setup

### Prerequisites
- Python 3.10+
- AWS account with S3 access
- Snowflake account (free trial works)
- Docker Desktop

### Environment Variables
```bash
export SNOWFLAKE_ACCOUNT="your_snowflake_account"   # e.g. abc123-xy12345
export SNOWFLAKE_USER="your_snowflake_username"
export SNOWFLAKE_PASSWORD="your_snowflake_password"

# Optional — only needed for Phase 1 if your local Postgres user differs from default
export DATABASE_URL="postgresql+psycopg2://your_user@localhost:5432/ecommerce"
```

### Install Dependencies
```bash
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

### Run Locally (without Airflow)
```bash
# 1. Start the API server
uvicorn load.api_server:app --reload

# 2. Ingest to S3 (in a separate terminal, same env vars exported)
python load/ingest.py

# 3. Load into Snowflake
python load/load_snowflake.py

# 4. Run dbt
cd olist && dbt run --target snowflake && dbt test --target snowflake
```
`load/ingest.py` reads the API address from `API_BASE` (defaults to `http://localhost:8000`, which is correct for this local flow). `load/load_snowflake.py` reads the S3 date partition from `INGEST_DATE` (defaults to today, matching whatever `ingest.py` just wrote) — only set it manually if you're re-running against an older ingest.

### Run via Airflow
```bash
cd airflow
# API server still runs on the host — Airflow's containers reach it via host.docker.internal
uvicorn load.api_server:app --reload &

docker compose up -d
# Open http://localhost:8080 (user: airflow / pass: airflow)
# Trigger the olist_pipeline DAG
```
The Airflow containers mount `~/.aws` and `~/.dbt` (read-only) for AWS/Snowflake-via-dbt credentials, and read `SNOWFLAKE_ACCOUNT` / `SNOWFLAKE_USER` / `SNOWFLAKE_PASSWORD` from your shell environment at `docker compose up` time — make sure those are exported first (see [Environment Variables](#environment-variables) above).

---

## Dataset

[Olist Brazilian E-Commerce](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) — 100k orders from 2016–2018 across multiple Brazilian marketplaces. Raw CSVs are not included in this repo due to file size.
