FROM apache/airflow:3.2.2

USER airflow
RUN pip install --no-cache-dir \
    dbt-core==1.12.8 \
    dbt-duckdb==1.12.0 \
    pyarrow==26.0.1
