#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

if ! minikube status >/dev/null 2>&1; then
  minikube start --driver=docker
fi

docker build -t dataops/airflow:3.2.2 airflow >/dev/null
minikube image load dataops/airflow:3.2.2

kubectl create namespace airflow --dry-run=client -o yaml | kubectl apply -f - >/dev/null
kubectl -n airflow apply -f manifests/pvc.yaml >/dev/null

kubectl create configmap lab-dags-cm \
  --from-file=dataops_daily_pipeline.py=dags/dataops_daily_pipeline.py \
  --dry-run=client -o yaml | kubectl -n airflow apply -f - >/dev/null

kubectl create configmap lab-scripts-cm \
  --from-file=ingest.py=scripts/ingest.py \
  --from-file=transform.py=scripts/transform.py \
  --from-file=dbt_project.yml=dbt/dbt_project.yml \
  --from-file=profiles.yml=dbt/profiles.yml \
  --from-file=fct_orders.sql=dbt/models/fct_orders.sql \
  --from-file=schema.yml=dbt/models/schema.yml \
  --dry-run=client -o yaml | kubectl -n airflow apply -f - >/dev/null

kubectl -n airflow delete pod dag-copy --ignore-not-found=true >/dev/null 2>&1 || true
kubectl -n airflow run dag-copy --image=busybox:1.36 --restart=Never \
  --overrides='{"spec":{"volumes":[{"name":"src","configMap":{"name":"lab-dags-cm"}},{"name":"dst","persistentVolumeClaim":{"claimName":"lab-dags-pvc"}}],"containers":[{"name":"copy","image":"busybox:1.36","command":["sh","-c","cp /src/*.py /lab/dags/"],"volumeMounts":[{"name":"src","mountPath":"/src"},{"name":"dst","mountPath":"/lab/dags"}]}]}}' \
  >/dev/null
for _ in $(seq 1 60); do
  phase="$(kubectl -n airflow get pod dag-copy -o jsonpath='{.status.phase}' 2>/dev/null || true)"
  [[ "$phase" == "Succeeded" ]] && break
  sleep 2
done
[[ "$phase" == "Succeeded" ]] || { echo "dag-copy failed" >&2; exit 1; }
kubectl -n airflow delete pod dag-copy --ignore-not-found=true >/dev/null

kubectl -n airflow delete pod scripts-copy --ignore-not-found=true >/dev/null 2>&1 || true
kubectl -n airflow run scripts-copy --image=busybox:1.36 --restart=Never \
  --overrides='{"spec":{"volumes":[{"name":"src","configMap":{"name":"lab-scripts-cm"}},{"name":"dst","persistentVolumeClaim":{"claimName":"lab-data"}}],"containers":[{"name":"copy","image":"busybox:1.36","command":["sh","-c","mkdir -p /lab/scripts /lab/dbt/models && cp /src/ingest.py /lab/scripts/ingest.py && cp /src/transform.py /lab/scripts/transform.py && cp /src/dbt_project.yml /lab/dbt/dbt_project.yml && cp /src/profiles.yml /lab/dbt/profiles.yml && cp /src/fct_orders.sql /lab/dbt/models/fct_orders.sql && cp /src/schema.yml /lab/dbt/models/schema.yml"],"volumeMounts":[{"name":"src","mountPath":"/src"},{"name":"dst","mountPath":"/lab"}]}]}}' \
  >/dev/null
for _ in $(seq 1 60); do
  phase="$(kubectl -n airflow get pod scripts-copy -o jsonpath='{.status.phase}' 2>/dev/null || true)"
  [[ "$phase" == "Succeeded" ]] && break
  sleep 2
done
[[ "$phase" == "Succeeded" ]] || { echo "scripts-copy failed" >&2; exit 1; }
kubectl -n airflow delete pod scripts-copy --ignore-not-found=true >/dev/null

helm repo add apache-airflow https://airflow.apache.org >/dev/null 2>&1 || true
helm repo update >/dev/null 2>&1
helm upgrade --install airflow apache-airflow/airflow \
  --version 1.22.0 \
  --namespace airflow \
  -f helm/airflow-values.yaml \
  --wait=false >/dev/null

bash scripts/migrate.sh

echo "ready: airflow"

if [[ -f .runtime/port-forward.pid ]]; then
  kill "$(cat .runtime/port-forward.pid)" 2>/dev/null || true
fi
mkdir -p .runtime
nohup kubectl -n airflow port-forward svc/airflow-api-server 8081:8080 \
  > .runtime/port-forward.log 2>&1 &
echo $! > .runtime/port-forward.pid

for _ in $(seq 1 30); do
  if curl -s -o /dev/null http://127.0.0.1:8081/; then
    echo "ready: airflow UI on 8081"
    exit 0
  fi
  sleep 1
done
echo "airflow UI not reachable" >&2
exit 1
