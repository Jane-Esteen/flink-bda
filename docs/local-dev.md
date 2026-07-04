# 本地开发环境

## 1. 启动依赖

```bash
cd docker
docker compose up -d
```

服务：

- Kafka 兼容服务：Redpanda，端口 `9092`
- MySQL：端口 `3306`，账号密码 `flink/flink`
- Flink Web UI：<http://localhost:8081>

## 2. 产生样例数据

```bash
./scripts/produce_sample_events.sh
```

## 3. 本地 build

```bash
mvn clean package
```

成功后会生成：

```text
target/flink-bda-0.1.0-SNAPSHOT.jar
```

## 4. 本地运行 SQL job

```bash
./scripts/run_local_job.sh
```

也可以提交到 Docker 里的 Flink 集群：

```bash
./scripts/deploy_flink_cluster.sh dev
```

## 5. 看结果

```bash
./scripts/query_results.sh
```

预期口径：

- `o1001` 和 `o1002` 是成功支付订单，会进入结果。
- `o1003` 是取消订单，即使支付成功，也应该被过滤。
- `o1004` 支付失败，应该被过滤。
