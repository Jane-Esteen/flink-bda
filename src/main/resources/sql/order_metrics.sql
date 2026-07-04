-- Flink SQL learning case: e-commerce real-time order metrics.
-- Runtime variables are injected by SqlJobRunner from environment variables.

CREATE TABLE orders_raw (
  order_id STRING,
  user_id STRING,
  product_id STRING,
  amount DECIMAL(18, 2),
  status STRING,
  order_time STRING,
  event_time AS TO_TIMESTAMP(order_time),
  WATERMARK FOR event_time AS event_time - INTERVAL '5' SECOND
) WITH (
  'connector' = 'kafka',
  'topic' = 'orders',
  'properties.bootstrap.servers' = '${KAFKA_BOOTSTRAP_SERVERS}',
  'properties.group.id' = 'flink-bda-orders',
  'scan.startup.mode' = '${KAFKA_SCAN_STARTUP_MODE}',
  'format' = 'json',
  'json.ignore-parse-errors' = 'true'
);

CREATE TABLE payments_raw (
  payment_id STRING,
  order_id STRING,
  pay_status STRING,
  pay_time STRING,
  event_time AS TO_TIMESTAMP(pay_time),
  WATERMARK FOR event_time AS event_time - INTERVAL '5' SECOND
) WITH (
  'connector' = 'kafka',
  'topic' = 'payments',
  'properties.bootstrap.servers' = '${KAFKA_BOOTSTRAP_SERVERS}',
  'properties.group.id' = 'flink-bda-payments',
  'scan.startup.mode' = '${KAFKA_SCAN_STARTUP_MODE}',
  'format' = 'json',
  'json.ignore-parse-errors' = 'true'
);

CREATE TABLE minute_gmv_sink (
  window_start TIMESTAMP(3),
  window_end TIMESTAMP(3),
  paid_order_count BIGINT,
  gmv DECIMAL(18, 2),
  PRIMARY KEY (window_start, window_end) NOT ENFORCED
) WITH (
  'connector' = 'jdbc',
  'url' = '${MYSQL_URL}',
  'table-name' = 'ads_minute_gmv',
  'username' = '${MYSQL_USERNAME}',
  'password' = '${MYSQL_PASSWORD}',
  'sink.buffer-flush.max-rows' = '1'
);

CREATE TABLE user_pay_amount_sink (
  user_id STRING,
  paid_order_count BIGINT,
  paid_amount DECIMAL(18, 2),
  updated_at TIMESTAMP(3),
  PRIMARY KEY (user_id) NOT ENFORCED
) WITH (
  'connector' = 'jdbc',
  'url' = '${MYSQL_URL}',
  'table-name' = 'ads_user_pay_amount',
  'username' = '${MYSQL_USERNAME}',
  'password' = '${MYSQL_PASSWORD}',
  'sink.buffer-flush.max-rows' = '1'
);

CREATE TABLE paid_order_audit_sink (
  order_id STRING,
  user_id STRING,
  amount DECIMAL(18, 2),
  order_time STRING,
  pay_time STRING
) WITH (
  'connector' = 'kafka',
  'topic' = 'paid_order_audit',
  'properties.bootstrap.servers' = '${KAFKA_BOOTSTRAP_SERVERS}',
  'format' = 'json'
);

CREATE TEMPORARY VIEW paid_orders AS
SELECT
  o.order_id,
  o.user_id,
  o.amount,
  o.order_time,
  p.pay_time,
  p.event_time
FROM orders_raw AS o
INNER JOIN payments_raw AS p
  ON o.order_id = p.order_id
WHERE o.status = 'CREATED'
  AND p.pay_status = 'SUCCESS';

INSERT INTO minute_gmv_sink
SELECT
  window_start,
  window_end,
  COUNT(*) AS paid_order_count,
  SUM(amount) AS gmv
FROM TABLE(
  TUMBLE(
    TABLE payments_raw,
    DESCRIPTOR(event_time),
    INTERVAL '1' MINUTE
  )
) AS p
INNER JOIN orders_raw AS o
  ON o.order_id = p.order_id
WHERE o.status = 'CREATED'
  AND p.pay_status = 'SUCCESS'
GROUP BY window_start, window_end;

INSERT INTO user_pay_amount_sink
SELECT
  user_id,
  COUNT(*) AS paid_order_count,
  SUM(amount) AS paid_amount,
  CURRENT_TIMESTAMP AS updated_at
FROM paid_orders
GROUP BY user_id;

INSERT INTO paid_order_audit_sink
SELECT
  order_id,
  user_id,
  amount,
  order_time,
  pay_time
FROM paid_orders;
