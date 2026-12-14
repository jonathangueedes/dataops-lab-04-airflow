# DataOps Lab 04 — Airflow

[![Status](https://img.shields.io/badge/status-implemented-brightgreen)](#)
[![Part of dataops](https://img.shields.io/badge/part%20of-dataops-blue)](https://github.com/jonathangueedes/dataops)

> **Status:** implemented. Part of the [dataops](https://github.com/jonathangueedes/dataops) platform.

## Goal

Orchestrate a local DataOps pipeline with Airflow on minikube: ingest, transform, dbt, quality gate, publish, and backfill.

## Architecture

```mermaid
flowchart LR
  SCHED[Airflow scheduler] --> ING[ingest_raw]
  ING --> TR[spark_transform]
  TR --> DBT[dbt_build]
  DBT --> QG[quality_gate]
  QG -->|fail| BLOCK[block downstream]
  QG -->|pass| PUB[publish]
  SCHED --> BACK[backfill create]
```

## Quickstart

```bash
minikube start --driver=docker
make up     # install chart, migrate DB, copy DAG/scripts to PVCs, port-forward
make test   # DAG registration, end-to-end run, 3-day backfill
make down
```

## DAG

`dataops_daily_pipeline` (daily, catchup):

1. `ingest_raw` — writes synthetic CSV per logical date.
2. `spark_transform` — converts CSV to Parquet with PyArrow (local stand-in for the Spark job).
3. `dbt_build` — dbt models over Parquet using DuckDB.
4. `quality_gate` — `dbt test --select unique_fct_orders`.
5. `publish` — marker task.

## Tests

| Test | Expected result |
|---|---|
| DAG registration | `dataops_daily_pipeline` present |
| End-to-end test | `airflow dags test ...` returns 0 |
| Backfill | `airflow backfill create` for 3 dates returns 0 |
| Quality gate | Duplicate `order_id` fails downstream |

## Limitations

- Airflow 3 uses `airflow backfill create`, not `airflow dags backfill`.
- Data plane is DuckDB/Parquet on a PVC; orchestration of the Trino/Spark stack from labs 02/03
  is deferred because pod-to-host traffic is blocked by the workstation firewall.
- OpenLineage backend is not deployed; lineage evidence is limited to task logs.
- No real credentials or customer data.

## Links

- [Umbrella repository](https://github.com/jonathangueedes/dataops)
- [Implementation specification](SPEC.md)
- [Runbook](docs/runbook.md)
- [Versions](docs/versions.md)
