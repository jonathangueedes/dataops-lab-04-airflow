from __future__ import annotations

import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def airflow_cmd(*args: str) -> subprocess.CompletedProcess[str]:
    command = [
        "kubectl",
        "-n",
        "airflow",
        "exec",
        "deploy/airflow-scheduler",
        "--",
        "airflow",
        *args,
    ]
    return subprocess.run(command, cwd=ROOT, capture_output=True, text=True, check=False)
