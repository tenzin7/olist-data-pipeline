import snowflake.connector
import os
from datetime import date

conn = snowflake.connector.connect(
    account=os.environ["SNOWFLAKE_ACCOUNT"],
    user=os.environ["SNOWFLAKE_USER"],
    password=os.environ["SNOWFLAKE_PASSWORD"],
    role="SYSADMIN",
    warehouse="olist_wh",
    database="olist",
    schema="raw",
)

cursor = conn.cursor()

TABLES = [
    "orders",
    "order_items",
    "customers",
    "products",
    "reviews",
    "category_translation",
    "sellers",
]

DATE = os.environ.get("INGEST_DATE", str(date.today()))

for table in TABLES:
    print(f"Loading {table}...")
    cursor.execute(f"TRUNCATE TABLE olist.raw.{table}")
    cursor.execute(f"""
        COPY INTO olist.raw.{table}
        FROM @olist.raw.s3_stage/{table}/{DATE}/
        MATCH_BY_COLUMN_NAME = CASE_INSENSITIVE
        FORCE = TRUE
    """)
    result = cursor.fetchone()
    print(f"  {result}")

cursor.close()
conn.close()
print("Done.")
