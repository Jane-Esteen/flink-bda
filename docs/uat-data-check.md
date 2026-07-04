# UAT 验数方法

UAT 不是只看 job 是否 running，而是要证明“数据口径对”。可以按下面顺序查。

## 1. 先查输入 topic

什么时候查 topic：

- 你怀疑源数据没有来。
- 你怀疑 JSON 字段名、时间格式、枚举值不符合 SQL。
- 你想确认测试订单是否真的进入 UAT。

示例：

```bash
docker exec -i flink-bda-redpanda rpk topic consume orders --num 10
docker exec -i flink-bda-redpanda rpk topic consume payments --num 10
```

公司环境里可能是：

```bash
kafka-console-consumer --bootstrap-server uat-kafka:9092 --topic orders --from-beginning --max-messages 10
```

## 2. 再查 Flink 作业

看这些点：

- 作业状态是否 `RUNNING`。
- Task 是否有 `FAILED` 或频繁重启。
- Checkpoint 是否成功。
- Source 端是否有消费速率。
- Sink 端是否有写出速率。
- 是否有 backpressure。

## 3. 最后查结果表

MySQL 示例：

```sql
SELECT *
FROM ads_minute_gmv
ORDER BY window_start;

SELECT *
FROM ads_user_pay_amount
ORDER BY user_id;
```

## 4. 对账口径

样例数据的手工口径：

| order_id | 是否入结果 | 原因 |
| --- | --- | --- |
| o1001 | 是 | 订单创建且支付成功 |
| o1002 | 是 | 订单创建且支付成功 |
| o1003 | 否 | 订单取消 |
| o1004 | 否 | 支付失败 |

所以用户维度预期：

| user_id | paid_order_count | paid_amount |
| --- | ---: | ---: |
| u001 | 1 | 99.90 |
| u002 | 1 | 35.50 |

分钟 GMV 预期：

| window_start | paid_order_count | gmv |
| --- | ---: | ---: |
| 2026-07-04 10:00:00 | 2 | 135.40 |

## 5. UAT 验数结论模板

```text
需求/任务：
发布分支：
Flink job id：
输入 topic：
输出表：
测试数据范围：
源端抽样结果：
目标表查询结果：
对账结论：
遗留风险：
验数人：
验数时间：
```
