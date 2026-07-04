#!/usr/bin/env bash
set -euo pipefail

docker exec -i flink-bda-redpanda rpk topic create orders payments paid_order_audit >/dev/null 2>&1 || true

docker exec -i flink-bda-redpanda rpk topic produce orders <<'DATA'
{"order_id":"o1001","user_id":"u001","product_id":"p101","amount":99.90,"status":"CREATED","order_time":"2026-07-04 10:00:03"}
{"order_id":"o1002","user_id":"u002","product_id":"p201","amount":35.50,"status":"CREATED","order_time":"2026-07-04 10:00:15"}
{"order_id":"o1003","user_id":"u001","product_id":"p301","amount":120.00,"status":"CANCELLED","order_time":"2026-07-04 10:00:20"}
{"order_id":"o1004","user_id":"u003","product_id":"p401","amount":260.00,"status":"CREATED","order_time":"2026-07-04 10:01:08"}
DATA

docker exec -i flink-bda-redpanda rpk topic produce payments <<'DATA'
{"payment_id":"pay9001","order_id":"o1001","pay_status":"SUCCESS","pay_time":"2026-07-04 10:00:08"}
{"payment_id":"pay9002","order_id":"o1002","pay_status":"SUCCESS","pay_time":"2026-07-04 10:00:27"}
{"payment_id":"pay9003","order_id":"o1003","pay_status":"SUCCESS","pay_time":"2026-07-04 10:00:30"}
{"payment_id":"pay9004","order_id":"o1004","pay_status":"FAILED","pay_time":"2026-07-04 10:01:10"}
DATA

echo "Sample Kafka events produced."
