#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

if [[ -f .runtime/port-forward.pid ]]; then
  kill "$(cat .runtime/port-forward.pid)" 2>/dev/null || true
fi

helm uninstall airflow --namespace airflow >/dev/null 2>&1 || true
kubectl delete configmap lab-dags-cm lab-scripts-cm --namespace airflow --ignore-not-found=true >/dev/null 2>&1 || true
kubectl delete pvc lab-data lab-dags-pvc --namespace airflow --ignore-not-found=true >/dev/null 2>&1 || true
kubectl delete namespace airflow --ignore-not-found=true >/dev/null 2>&1 || true
rm -rf .runtime
