# Versions

Pinned on 2026-12-14.

| Component | Version / digest |
|---|---|
| Airflow | `3.2.2` (custom image `dataops/airflow:3.2.2`) |
| Helm chart | `apache-airflow/airflow` `1.22.0` |
| Python base | `apache/airflow:3.2.2@sha256:bef4d135ec7b64658cf64089973edd62cab8fd72203f280c7e0952213c17d912` |
| dbt-core | `1.12.8` |
| dbt-duckdb | `1.12.0` |
| pyarrow | `26.0.1` |
| pytest | `9.2.0` |

## Notes

- Executor is `KubernetesExecutor`; PostgreSQL is deployed by the chart.
- DAGs and scripts are copied into PVCs (`lab-dags-pvc`, `lab-data`) because Airflow's directory
  walker fails on ConfigMap symlink layouts.
- The database migration job is rendered from the chart and applied manually by
  `scripts/migrate.sh` before the Airflow pods are restarted.
- Airflow 3 removed `airflow dags backfill`; use `airflow backfill create`.
