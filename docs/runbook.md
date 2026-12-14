# Runbook — Airflow

## Start and stop

```bash
make up     # build image, copy DAGs/scripts to PVCs, install chart, migrate DB, port-forward
make test   # DAG registration, end-to-end test, 3-day backfill
make down
```

## Health

- UI/API: <http://127.0.0.1:8081> (port-forward).
- Scheduler: `kubectl -n airflow get deploy airflow-scheduler`.
- DAG registration: `kubectl -n airflow exec deploy/airflow-scheduler -- airflow dags list`.

## Common operations

```bash
# Test one logical date
kubectl -n airflow exec deploy/airflow-scheduler -- \
  airflow dags test dataops_daily_pipeline 2025-01-01

# Backfill in Airflow 3
kubectl -n airflow exec deploy/airflow-scheduler -- \
  airflow backfill create --dag-id dataops_daily_pipeline \
  --from-date 2025-01-01 --to-date 2025-01-03

# Import errors
kubectl -n airflow exec deploy/airflow-scheduler -- airflow dags list-import-errors
```

## Failure triage

1. Check `airflow dags list-import-errors` for parse failures.
2. Check task logs: `kubectl -n airflow logs <task-pod>`.
3. Verify the DAG PVC contains `dataops_daily_pipeline.py`:
   `kubectl -n airflow exec deploy/airflow-scheduler -- ls /lab/dags`.
4. Verify scripts in `/lab/scripts` and dbt project in `/lab/dbt` on the `lab-data` PVC.
5. If the scheduler is stuck in `wait-for-airflow-migrations`, run `bash scripts/migrate.sh`.

## Quality gate

`quality_gate` runs `dbt test --select unique_fct_orders`. If a duplicate `order_id` is present,
the task fails and `publish` is skipped.

## Limitations

- The data plane is local DuckDB/Parquet on a PVC; this lab does not orchestrate the Trino/Spark
  stack from labs 02/03 because pod-to-host traffic is blocked by the workstation firewall.
- OpenLineage backend is not deployed; lineage evidence is limited to task logs.
