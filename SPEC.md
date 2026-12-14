# SPEC — Lab 04: Airflow

Status: **specification only**. No implementation yet.

## Goal

Orchestrate the full local DataOps pipeline with Airflow on minikube: ingestion, Spark, dbt, and a quality gate, with backfill and lineage.

## Non-goals

- MWAA or managed Airflow.
- Multi-team RBAC and production-scale scheduling.
- Real AWS credentials or production data.
- Hiding quality failures.

## Architecture

```mermaid
flowchart LR
  SCHED["Airflow scheduler"] --> ING["Ingest"]
  ING --> MINIO[("MinIO")]
  SCHED --> SPARK["Spark on K8s"]
  SPARK --> MINIO
  SCHED --> DBT["dbt"]
  DBT --> TRINO["Trino"]
  DBT --> QG["Quality gate"]
  QG -->|"fail"| ALERT["Alert / block downstream"]
  QG -->|"pass"| PUB["Publish marts"]
  SCHED --> LINEAGE["OpenLineage"]
  SCHED --> METRICS["Prometheus / Grafana"]
```

## Locked decisions

- Airflow runs on minikube via Helm with KubernetesExecutor.
- DAGs are code, reviewed in PRs.
- Quality failures must block downstream work.
- Pin chart and image versions.
- Use MinIO/Trino/Spark from the earlier labs; do not replace them with the emulator.

## Repository structure to create

```text
.
├── helm/
│   └── airflow-values.yaml
├── manifests/
│   ├── namespace.yaml
│   ├── postgres.yaml
│   ├── secret-example.yaml
│   └── networkpolicy.yaml
├── dags/
│   ├── dataops_daily_pipeline.py
│   ├── backfill_example.py
│   └── utils/
├── scripts/
│   ├── up.sh
│   ├── port-forward.sh
│   ├── trigger-dag.sh
│   ├── backfill.sh
│   ├── test-dag.sh
│   └── down.sh
├── tests/
│   ├── test_dag_integrity.py
│   ├── test_quality_gate.sh
│   └── test_backfill.sh
├── docs/
│   ├── runbook-dag-failure.md
│   ├── lineage.md
│   └── versions.md
└── Makefile
```

## Runtime contract

| Item | Required value |
|---|---|
| Chart | Official Airflow Helm chart, pinned |
| Executor | `KubernetesExecutor` |
| Namespace | `airflow` |
| Metadata DB | PostgreSQL `airflow` |
| UI port | `8081` |
| Secrets | Env/SecretManager only; no committed passwords |
| DAG ID | `dataops_daily_pipeline` |
| Schedule | Daily, catchup enabled |
| Retries | 2, with delay |
| Lineage | OpenLineage if feasible; document if deferred |

## DAG contract

`dataops_daily_pipeline` tasks:

1. `ingest_raw` — writes synthetic raw data to MinIO.
2. `spark_transform` — runs the Spark job from Lab 03.
3. `dbt_build` — runs `dbt build` against Trino.
4. `dbt_test` — runs `dbt test`.
5. `quality_gate` — fails if the dbt test fails.
6. `publish` — only runs if the gate passes.

## Implementation tasks

1. Pin Airflow chart and image versions.
2. Create namespace, PostgreSQL, secret example, and NetworkPolicy.
3. Configure Helm values for KubernetesExecutor, resources, persistence, logging, and OpenLineage.
4. Install Airflow and verify UI/API health.
5. Implement the DAG with the task contract.
6. Add a backfill DAG or documented backfill command.
7. Add a deliberate quality failure that blocks `publish`.
8. Add DAG integrity tests and an end-to-end trigger test.
9. Add a failed-DAG runbook and an incident simulation.
10. Document lineage status and any deferred observability work.

## Test plan

| Test | Expected result |
|---|---|
| DAG import | No syntax/import errors or cycles |
| End-to-end trigger | All tasks succeed |
| Backfill | Expected partitions are created |
| dbt test failure | `publish` is skipped/blocked |
| Airflow logs | Task logs are readable |
| Runbook | A newcomer can triage a failed DAG |
| Secret scan | No credentials in repo |

## Definition of done

- Airflow is healthy on minikube.
- `dataops_daily_pipeline` succeeds end to end.
- Backfill works.
- Quality failure blocks downstream publish.
- Runbook and lineage documentation are present.
- No secrets are committed.

## Open decisions for the implementer

- Airflow version and chart version.
- Whether to enable OpenLineage/Marquez now or later.
- Spark task implementation: `SparkKubernetesOperator` vs a pod-based submit.
- Secrets approach for the lab: plain env for local-only vs Sealed Secrets/SOPS.

## References

- `AGENTS.md`
- `docs/handoff.md`
- `docs/architecture.md`
- `docs/roadmap.md`
- Airflow Helm chart and KubernetesExecutor documentation.
