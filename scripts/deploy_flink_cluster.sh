#!/usr/bin/env bash
set -euo pipefail

PROFILE="${1:-dev}"
JAR="target/flink-bda-0.1.0-SNAPSHOT.jar"

if [[ ! -f "$JAR" ]]; then
  mvn clean package
fi

echo "Deploying $JAR to local Flink Docker cluster with profile=$PROFILE"
docker cp "$JAR" flink-bda-jobmanager:/tmp/flink-bda.jar
docker exec \
  -e KAFKA_BOOTSTRAP_SERVERS=redpanda:29092 \
  -e MYSQL_URL=jdbc:mysql://mysql:3306/flink_bda \
  -e MYSQL_USERNAME=flink \
  -e MYSQL_PASSWORD=flink \
  -e KAFKA_SCAN_STARTUP_MODE=earliest-offset \
  -i flink-bda-jobmanager \
  flink run -d -c com.example.flinkbda.SqlJobRunner /tmp/flink-bda.jar --sql sql/order_metrics.sql
