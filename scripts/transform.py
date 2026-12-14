from __future__ import annotations

import csv
import sys
from pathlib import Path

import pyarrow as pa
import pyarrow.parquet as pq

ds = sys.argv[1]
source = Path("/lab/data") / ds / "raw.csv"
target = Path("/lab/data") / ds / "curated" / "orders.parquet"
target.parent.mkdir(parents=True, exist_ok=True)

with source.open(newline="") as handle:
    rows = list(csv.DictReader(handle))

table = pa.table(
    {
        "order_id": [row["order_id"] for row in rows],
        "customer_id": [row["customer_id"] for row in rows],
        "amount": [float(row["amount"]) for row in rows],
    }
)
pq.write_table(table, target)
print(f"transformed {target} ({table.num_rows} rows)")
