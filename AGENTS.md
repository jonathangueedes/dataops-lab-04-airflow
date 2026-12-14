# AGENTS.md

This repository is the implementation shell for **DataOps Lab 04 — Airflow**.

Before changing anything, read the umbrella context:

1. <https://github.com/jonathangueedes/dataops/blob/main/AGENTS.md>
2. <https://github.com/jonathangueedes/dataops/blob/main/docs/handoff.md>
3. <https://github.com/jonathangueedes/dataops/blob/main/docs/architecture.md>
4. <https://github.com/jonathangueedes/dataops/blob/main/docs/roadmap.md>

5. `SPEC.md` (implementation specification for this lab)

## Local scope

Orchestrate the full local pipeline with Airflow: ingest, Spark, dbt, and a quality gate.

In scope: Airflow on minikube with KubernetesExecutor, DAGs, backfill, retries, SLA, OpenLineage, runbooks.

## Current state

Shell only. No implementation. `make up` is a placeholder. The README contains the lab architecture in Mermaid.

## Rules

- Pin the Airflow chart and image versions.
- Keep the control plane (AWS Emulator) and data plane (Spark/MinIO/Trino) separate.
- A failed quality gate must block downstream tasks.
- Do not use real AWS or customer data.
- Update the README Mermaid diagram if the implementation changes the architecture.
- Update the umbrella handoff when the lab state changes.

## Next task

1. Add Airflow Helm values for minikube.
2. Configure PostgreSQL and the KubernetesExecutor.
3. Add the end-to-end DAG.
4. Add a backfill example.
5. Add a quality gate that blocks downstream tasks.
6. Add lineage and a failed-DAG runbook.
