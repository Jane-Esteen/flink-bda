# 生产发布流程

这是模拟流程，真实公司会接入内部平台、审批和权限系统。

## 1. 发布前检查

- `main` 分支代码已经合并。
- CI 中 `mvn clean package` 成功。
- UAT 验数通过，并且 PR/MR 里有验数记录。
- 生产参数已经确认：Kafka 地址、group id、MySQL/Doris/Hive 地址、并行度、checkpoint 间隔。
- 已确认 savepoint 策略。

## 2. 首次发布

```bash
mvn clean package
flink run -d \
  -c com.example.flinkbda.SqlJobRunner \
  target/flink-bda-0.1.0-SNAPSHOT.jar \
  --sql sql/order_metrics.sql
```

## 3. 升级发布

升级实时作业时，不建议直接 kill 旧任务再裸跑新任务。常见做法是先做 savepoint。

```bash
flink savepoint <old-job-id> hdfs:///flink/savepoints/order-metrics
flink cancel <old-job-id>
flink run -d \
  -s hdfs:///flink/savepoints/order-metrics/savepoint-xxx \
  -c com.example.flinkbda.SqlJobRunner \
  target/flink-bda-0.1.0-SNAPSHOT.jar \
  --sql sql/order_metrics.sql
```

## 4. 发布后观察

至少观察这些指标：

- Job 是否稳定 `RUNNING`。
- Checkpoint 是否连续成功。
- Kafka lag 是否下降或稳定。
- Sink 写入是否正常。
- 结果表关键指标是否在合理范围。
- 日志里是否有 parse error、主键冲突、连接超时。

## 5. 回滚思路

- 如果只是 SQL 逻辑问题：从上一个稳定 tag 的 jar 和 SQL 重新提交。
- 如果状态兼容：从发布前 savepoint 恢复。
- 如果状态不兼容：需要业务确认是否从指定 offset 或指定时间重新消费。

发布实时任务时，回滚不是只换 jar，还要考虑状态和 Kafka offset。
