# Git 分支流程

这个仓库模拟公司里最常见的一套流程：本地开发、推送分支、发起 PR/MR、CI 构建、UAT 验数、生产发布。

## 第一次拉代码

```bash
git clone https://github.com/Jane-Esteen/flink-bda.git
cd flink-bda
```

## 每个需求一条分支

```bash
git switch -c feature/add-order-metric
```

修改 SQL 或 Java 代码后，本地先 build：

```bash
mvn clean package
```

提交：

```bash
git add .
git commit -m "Add order metric Flink SQL job"
git push -u origin feature/add-order-metric
```

然后在 GitHub 上创建 Pull Request。公司 GitLab 里通常叫 Merge Request，本质一样。

## 推荐的合并门禁

- Maven build 必须成功。
- SQL 变更需要说明输入 topic、输出表、口径变化、影响范围。
- UAT 验数结果需要贴到 PR/MR 评论里。
- 生产发布需要有发布人、发布时间、回滚方案。
