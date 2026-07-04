#!/usr/bin/env bash
set -euo pipefail

export KAFKA_BOOTSTRAP_SERVERS="${KAFKA_BOOTSTRAP_SERVERS:-localhost:9092}"
export MYSQL_URL="${MYSQL_URL:-jdbc:mysql://localhost:3306/flink_bda}"
export MYSQL_USERNAME="${MYSQL_USERNAME:-flink}"
export MYSQL_PASSWORD="${MYSQL_PASSWORD:-flink}"
export KAFKA_SCAN_STARTUP_MODE="${KAFKA_SCAN_STARTUP_MODE:-earliest-offset}"
export FLINK_PARALLELISM="${FLINK_PARALLELISM:-1}"

mvn clean package
java -jar target/flink-bda-0.1.0-SNAPSHOT.jar --sql sql/order_metrics.sql
