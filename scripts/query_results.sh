#!/usr/bin/env bash
set -euo pipefail

docker exec -i flink-bda-mysql mysql -uflink -pflink flink_bda <<'SQL'
SELECT * FROM ads_minute_gmv ORDER BY window_start;
SELECT * FROM ads_user_pay_amount ORDER BY user_id;
SQL

echo "Kafka audit topic sample:"
docker exec -i flink-bda-redpanda rpk topic consume paid_order_audit --num 5 || true
