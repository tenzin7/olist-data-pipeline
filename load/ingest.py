import os
import requests
import pandas as pd
import boto3
from io import BytesIO
from datetime import date

API_BASE = os.environ.get("API_BASE", "http://localhost:8000")
BUCKET = "olist-pipeline"
TODAY = str(date.today())

TABLES = [
    "orders",
    "order_items",
    "customers",
    "products",
    "reviews",
    "category_translation",
    "sellers",
]

s3 = boto3.client("s3")

def ingest_table(table):
    print(f"Fetching {table}...")
    response = requests.get(f"{API_BASE}/{table}")
    response.raise_for_status()

    df = pd.DataFrame(response.json())
    print(f"  {len(df)} rows fetched")

    buffer = BytesIO()
    df.to_parquet(buffer, index=False)
    buffer.seek(0)

    s3_key = f"raw/{table}/{TODAY}/{table}.parquet"
    s3.upload_fileobj(buffer, BUCKET, s3_key)
    print(f"  Uploaded to s3://{BUCKET}/{s3_key}")

for table in TABLES:
    ingest_table(table)

print("Done.")
