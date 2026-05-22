from airflow import DAG
from airflow.operators.bash import BashOperator
from datetime import datetime

PROJECT_DIR = "/opt/airflow/project"

with DAG(
    dag_id="olist_pipeline",
    start_date=datetime(2026, 5, 21),
    schedule="@daily",
    catchup=False,
) as dag:

    ingest = BashOperator(
        task_id="ingest",
        bash_command=f"cd {PROJECT_DIR} && python load/ingest.py",
    )

    copy_to_snowflake = BashOperator(
        task_id="copy_to_snowflake",
        bash_command=f"cd {PROJECT_DIR} && python load/load_snowflake.py",
    )

    dbt_run = BashOperator(
        task_id="dbt_run",
        bash_command=f"cd {PROJECT_DIR}/olist && dbt run --target snowflake",
    )

    dbt_test = BashOperator(
        task_id="dbt_test",
        bash_command=f"cd {PROJECT_DIR}/olist && dbt test --target snowflake",
    )

    ingest >> copy_to_snowflake >> dbt_run >> dbt_test
