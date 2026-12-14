select
    order_id,
    customer_id,
    amount
from read_parquet('/lab/data/*/curated/orders.parquet')
