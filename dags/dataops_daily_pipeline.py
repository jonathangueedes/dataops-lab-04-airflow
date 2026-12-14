from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.operators.empty import EmptyOperator
from datetime import datetime, timedelta

default_args = {
    "owner": "dataops",
    "depends_on_past": False,
    "retries": 2,
    "retry_delay": timedelta(minutes=1),
}

with DAG(
    dag_id="dataops_daily_pipeline",
    description="Local DataOps pipeline: ingest, transform, dbt, quality gate, publish",
    start_date=datetime(2025, 1, 1),
    schedule="@daily",
    catchup=True,
    default_args=default_args,
    tags=["dataops", "lab"],
) as dag:
    ingest = BashOperator(
        task_id="ingest_raw",
        bash_command="python /lab/scripts/ingest.py '{{ ds }}'",
    )
    transform = BashOperator(
        task_id="spark_transform",
        bash_command="python /lab/scripts/transform.py '{{ ds }}'",
    )
    dbt_build = BashOperator(
        task_id="dbt_build",
        bash_command="dbt build --project-dir /lab/dbt --profiles-dir /lab/dbt",
    )
    quality_gate = BashOperator(
        task_id="quality_gate",
        bash_command="dbt test --select unique_fct_orders --project-dir /lab/dbt --profiles-dir /lab/dbt",
    )
    publish = EmptyOperator(task_id="publish")

    ingest >> transform >> dbt_build >> quality_gate >> publish
