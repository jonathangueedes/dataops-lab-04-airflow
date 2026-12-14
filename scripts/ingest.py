from __future__ import annotations

import csv
import sys
from pathlib import Path

ds = sys.argv[1]
target = Path("/lab/data") / ds / "raw.csv"
target.parent.mkdir(parents=True, exist_ok=True)

with target.open("w", newline="") as handle:
    writer = csv.writer(handle)
    writer.writerow(["order_id", "customer_id", "amount"])
    for i in range(1, 6):
        writer.writerow([f"o-{ds}-{i}", f"c{i:03d}", 10.0 * i])

print(f"ingested {target}")
