#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

mkdir -p .runtime

helm -n airflow template airflow apache-airflow/airflow \
  --version 1.22.0 \
  -f helm/airflow-values.yaml \
  --show-only templates/jobs/migrate-database-job.yaml \
  > .runtime/migrate.yaml 2>/dev/null

sed '/helm.sh\/hook/d; s/ttlSecondsAfterFinished: 300/ttlSecondsAfterFinished: 3600/' \
  .runtime/migrate.yaml > .runtime/migrate2.yaml

kubectl -n airflow delete job airflow-run-airflow-migrations --ignore-not-found=true >/dev/null 2>&1 || true
kubectl -n airflow apply -f .runtime/migrate2.yaml >/dev/null

for _ in $(seq 1 120); do
  succeeded="$(kubectl -n airflow get job airflow-run-airflow-migrations \
    -o jsonpath='{.status.succeeded}' 2>/dev/null || true)"
  [[ "${succeeded:-0}" -ge 1 ]] && break
  sleep 2
done
[[ "${succeeded:-0}" -ge 1 ]] || { echo "database migration failed" >&2; exit 1; }
echo "ready: airflow database migrations"

# Restart Airflow pods so init containers see the new migrations.
kubectl -n airflow get pods -o name | grep -v postgresql \
  | xargs -r kubectl -n airflow delete --grace-period=0 --force >/dev/null 2>&1 || true

for deployment in airflow-api-server airflow-dag-processor airflow-scheduler; do
  kubectl -n airflow rollout status "deployment/$deployment" --timeout=300s >/dev/null
done
kubectl -n airflow rollout status statefulset/airflow-triggerer --timeout=300s >/dev/null
