# flink-bda

一个面向 Flink 新手的模拟公司项目，用来练习：

- 本地 clone 仓库，用 IDEA 修改代码。
- 用 Maven build。
- 写 Flink SQL。
- 在 dev 环境跑通 Kafka -> Flink -> MySQL/Kafka。
- 在 UAT 环境验数。
- 了解生产发布、savepoint、回滚的基本流程。

## 项目结构

```text
.
├── src/main/java/com/example/flinkbda/SqlJobRunner.java
├── src/main/resources/sql/order_metrics.sql
├── src/main/resources/env/
├── docker/docker-compose.yml
├── docker/mysql-init/001_ads_tables.sql
├── scripts/
└── docs/
```

## 快速开始

```bash
cd docker
docker compose up -d
cd ..

./scripts/produce_sample_events.sh
./scripts/run_local_job.sh
./scripts/query_results.sh
```

## 学习顺序

1. 先读 [docs/git-workflow.md](docs/git-workflow.md)，理解公司里的 Git/MR 流程。
2. 再读 [docs/flink-sql-guide.md](docs/flink-sql-guide.md)，看懂 SQL 文件。
3. 跟着 [docs/local-dev.md](docs/local-dev.md) 跑本地 dev。
4. 按 [docs/uat-data-check.md](docs/uat-data-check.md) 做一次验数。
5. 最后读 [docs/prod-release.md](docs/prod-release.md)，理解生产发布和回滚。

## 这个项目里的业务口径

从 Kafka topic `orders` 和 `payments` 读取订单和支付事件，只统计：

- 订单状态 `CREATED`
- 支付状态 `SUCCESS`

输出：

- `ads_minute_gmv`：每分钟 GMV。
- `ads_user_pay_amount`：每个用户累计支付金额。
- `paid_order_audit`：成功支付订单审计 topic。

## IDEA 使用建议

用 IDEA 打开仓库根目录，等待 Maven 导入完成。日常改动主要看：

- `src/main/resources/sql/order_metrics.sql`
- `src/main/java/com/example/flinkbda/SqlJobRunner.java`

真正工作中，很多 Flink SQL 项目也会让你主要改 SQL、环境配置和发布参数，而不是每天写大量 Java。
