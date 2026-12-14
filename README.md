# DataOps Lab 04 — Airflow

[![Status](https://img.shields.io/badge/status-shell-lightgrey)](#)
[![Part of dataops](https://img.shields.io/badge/part%20of-dataops-blue)](https://github.com/jonathangueedes/dataops)

> **Status:** shell. This repository contains the structure and architecture only.
> Part of the [dataops](https://github.com/jonathangueedes/dataops) platform.

## Goal

Orchestrate the full local pipeline with Airflow: ingest, Spark, dbt, and a quality gate.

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

## Scope

- Airflow on minikube with KubernetesExecutor.
- DAGs for ingestion, Spark, dbt, and quality checks.
- Backfill, retries, SLA, and alerting.
- OpenLineage integration.
- Runbook for failed DAG triage.

## Repository layout

```text
.
├── dags/          # Airflow DAGs
├── helm/          # Airflow Helm values
├── tests/         # DAG and integration tests
├── docs/          # runbooks and design notes
├── Makefile
├── .env.example
└── README.md
```

## Acceptance criteria

- The DAG succeeds end to end.
- A backfill produces the expected partitions.
- A failed dbt test blocks downstream tasks.
- Lineage is visible for the pipeline.
- The runbook can be followed by someone new to the lab.

## Out of scope

- Managed Airflow (MWAA).
- Multi-team Airflow security and RBAC.
- Production-scale scheduling.

## Links

- [Umbrella repository](https://github.com/jonathangueedes/dataops)
- [Lab charter](https://github.com/jonathangueedes/dataops/blob/main/labs/04-airflow/README.md)
- [Architecture](https://github.com/jonathangueedes/dataops/blob/main/docs/architecture.md)
