"""
Load Olist CSVs into PostgreSQL using the proper typed schema (sql/schema.sql).

Run order:
    1. Apply the schema first:  psql -d ecommerce -f sql/schema.sql
    2. Then run this script:    python load/load_csvs.py
"""

import logging
import os
from pathlib import Path

import pandas as pd
from sqlalchemy import create_engine, text

logging.basicConfig(format="%(asctime)s %(levelname)s — %(message)s", level=logging.INFO)
log = logging.getLogger(__name__)

DB_URL   = os.environ.get("DATABASE_URL", "postgresql+psycopg2://localhost:5432/ecommerce")
DATA_DIR = Path("brazilian_e-commerce/olist_dataset")

TIMESTAMP_COLS = {
    "orders": [
        "order_purchase_timestamp",
        "order_approved_at",
        "order_delivered_carrier_date",
        "order_delivered_customer_date",
        "order_estimated_delivery_date",
    ],
    "order_items":   ["shipping_limit_date"],
    "order_reviews": ["review_creation_date", "review_answer_timestamp"],
}

# Parents before children — foreign key dependency order
LOAD_SEQUENCE = [
    ("olist_customers_dataset.csv",           "customers",                    {}),
    ("olist_products_dataset.csv",            "products",                     {}),
    ("olist_sellers_dataset.csv",             "sellers",                      {}),
    ("product_category_name_translation.csv", "product_category_translation", {"encoding": "utf-8-sig"}),
    ("olist_orders_dataset.csv",              "orders",                       {}),
    ("olist_order_items_dataset.csv",         "order_items",                  {}),
    ("olist_order_payments_dataset.csv",      "order_payments",               {}),
    ("olist_order_reviews_dataset.csv",       "order_reviews",                {},   ["review_id"]),
    ("olist_geolocation_dataset.csv",         "geolocation",                  {}),
]


def load_table(filepath: Path, table: str, engine, read_kwargs: dict, dedup_subset=None) -> int:
    parse_dates = TIMESTAMP_COLS.get(table, [])
    df = pd.read_csv(filepath, parse_dates=parse_dates or False, **read_kwargs)

    if dedup_subset:
        before = len(df)
        df = df.drop_duplicates(subset=dedup_subset)
        log.info("  deduped %s on %s: %s → %s rows", table, dedup_subset, before, len(df))

    with engine.begin() as conn:
        conn.execute(text(f"TRUNCATE TABLE {table} CASCADE"))

    df.to_sql(table, engine, if_exists="append", index=False, method="multi", chunksize=5_000)
    return len(df)


def main():
    engine = create_engine(DB_URL)

    for entry in LOAD_SEQUENCE:
        filename, table, kwargs = entry[0], entry[1], entry[2]
        dedup = entry[3] if len(entry) > 3 else None
        log.info("Loading %s → %s", filename, table)
        n = load_table(DATA_DIR / filename, table, engine, kwargs, dedup)
        log.info("  %s rows loaded into '%s'", f"{n:,}", table)

    log.info("Done.")


if __name__ == "__main__":
    main()
