# Flink SQL 学习路线

这个项目先练最常用的实时数仓场景：Kafka 输入，Flink SQL 清洗/关联/聚合，结果写入 MySQL 和 Kafka。

## 你需要先看懂的 SQL 结构

1. `CREATE TABLE orders_raw`

   这是 Kafka source 表。Flink 不会真的在 Kafka 里创建表，它只是告诉 Flink：topic 里的 JSON 应该按哪些字段解析。

2. `event_time AS TO_TIMESTAMP(order_time)`

   这是计算列，把字符串时间转成 Flink 可以识别的事件时间。

3. `WATERMARK FOR event_time AS event_time - INTERVAL '5' SECOND`

   Watermark 是 Flink 判断“窗口可以结算”的依据。真实业务里它用于处理乱序数据。

4. `CREATE TABLE minute_gmv_sink`

   这是 JDBC sink 表，结果会写到 MySQL 的 `ads_minute_gmv`。

5. `INSERT INTO ... SELECT ...`

   这是实时任务本体。Source 是持续流入的数据，Sink 会持续更新。

## 常见 Flink SQL 排错方向

- JSON 字段名和 SQL 字段名是否一致。
- 时间字段能不能被 `TO_TIMESTAMP` 正确解析。
- Kafka group id 是否导致你从旧 offset 开始读。
- 维表或双流 join 是否导致数据迟迟不出。
- Sink 主键是否和聚合粒度一致。
- Flink Web UI 中是否有 failed task、checkpoint 失败、反压。
