# AGENTS.md

This repository is the implementation of **DataOps Lab 04 — Airflow**.

Before changing anything, read the umbrella context:

1. <https://github.com/jonathangueedes/dataops/blob/main/AGENTS.md>
2. <https://github.com/jonathangueedes/dataops/blob/main/docs/handoff.md>
3. <https://github.com/jonathangueedes/dataops/blob/main/docs/architecture.md>
4. `SPEC.md` and `docs/runbook.md`

## Local scope

Airflow 3 on minikube with KubernetesExecutor, a daily DataOps DAG, backfill, and a dbt quality gate.

## Current state

Implemented. `make up`, `make test`, and `make down` pass.

## Rules

- Pin Airflow chart/image and dbt versions.
- DAGs and scripts live on PVCs, not ConfigMaps (Airflow cannot walk ConfigMap symlinks).
- Run `scripts/migrate.sh` after installing/upgrading the chart.
- Use `airflow backfill create` in Airflow 3.
- A failed quality gate must block downstream tasks.
- No real credentials or customer data.
- Update the README Mermaid diagram and umbrella handoff when the architecture changes.

## Commands

```bash
make up
make test
make down
make lint
```

## Known constraints

- DuckDB/Parquet data plane on a PVC; Trino/Spark orchestration is deferred (firewalld).
- OpenLineage backend not deployed; lineage evidence in logs.
