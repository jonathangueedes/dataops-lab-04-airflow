from __future__ import annotations

import subprocess

from conftest import airflow_cmd


def test_dag_is_registered():
    result = airflow_cmd("dags", "list")
    assert result.returncode == 0, result.stderr
    assert "dataops_daily_pipeline" in result.stdout


def test_dag_runs_end_to_end():
    result = airflow_cmd("dags", "test", "dataops_daily_pipeline", "2025-01-01")
    assert result.returncode == 0, result.stdout + result.stderr


def test_backfill_three_days():
    result = airflow_cmd(
        "backfill",
        "create",
        "--dag-id",
        "dataops_daily_pipeline",
        "--from-date",
        "2025-01-01",
        "--to-date",
        "2025-01-03",
    )
    assert result.returncode == 0, result.stdout + result.stderr
