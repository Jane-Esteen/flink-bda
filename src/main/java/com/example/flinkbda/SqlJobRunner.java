package com.example.flinkbda;

import org.apache.flink.streaming.api.environment.StreamExecutionEnvironment;
import org.apache.flink.table.api.EnvironmentSettings;
import org.apache.flink.table.api.TableResult;
import org.apache.flink.table.api.bridge.java.StreamTableEnvironment;

import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;

public final class SqlJobRunner {
    private SqlJobRunner() {
    }

    public static void main(String[] args) throws Exception {
        Map<String, String> options = parseArgs(args);
        String sqlPath = options.getOrDefault("sql", "sql/order_metrics.sql");

        StreamExecutionEnvironment env = StreamExecutionEnvironment.getExecutionEnvironment();
        env.enableCheckpointing(Long.parseLong(env("CHECKPOINT_INTERVAL_MS", "30000")));
        env.setParallelism(Integer.parseInt(env("FLINK_PARALLELISM", "1")));

        EnvironmentSettings settings = EnvironmentSettings.newInstance().inStreamingMode().build();
        StreamTableEnvironment tableEnv = StreamTableEnvironment.create(env, settings);

        String sql = loadSql(sqlPath);
        String renderedSql = renderPlaceholders(sql, defaultVariables());
        List<String> statements = splitStatements(renderedSql);

        System.out.printf("Loaded %d SQL statements from %s%n", statements.size(), sqlPath);
        List<TableResult> runningInserts = new ArrayList<>();
        for (String statement : statements) {
            String normalized = statement.trim().toLowerCase(Locale.ROOT);
            if (normalized.isEmpty()) {
                continue;
            }
            System.out.println("Executing: " + firstLine(statement));
            TableResult result = tableEnv.executeSql(statement);
            if (normalized.startsWith("insert")) {
                runningInserts.add(result);
            }
        }

        System.out.printf("Submitted %d INSERT job(s). Check Flink Web UI or logs for runtime status.%n",
                runningInserts.size());
    }

    private static Map<String, String> parseArgs(String[] args) {
        Map<String, String> options = new HashMap<>();
        for (int i = 0; i < args.length; i++) {
            String arg = args[i];
            if (arg.startsWith("--") && i + 1 < args.length) {
                options.put(arg.substring(2), args[++i]);
            }
        }
        return options;
    }

    private static String loadSql(String sqlPath) throws IOException {
        Path path = Path.of(sqlPath);
        if (Files.exists(path)) {
            return Files.readString(path, StandardCharsets.UTF_8);
        }

        try (InputStream stream = SqlJobRunner.class.getClassLoader().getResourceAsStream(sqlPath)) {
            if (stream == null) {
                throw new IOException("SQL file not found on filesystem or classpath: " + sqlPath);
            }
            return new String(stream.readAllBytes(), StandardCharsets.UTF_8);
        }
    }

    private static Map<String, String> defaultVariables() {
        Map<String, String> values = new HashMap<>();
        values.put("KAFKA_BOOTSTRAP_SERVERS", env("KAFKA_BOOTSTRAP_SERVERS", "localhost:9092"));
        values.put("MYSQL_URL", env("MYSQL_URL", "jdbc:mysql://localhost:3306/flink_bda"));
        values.put("MYSQL_USERNAME", env("MYSQL_USERNAME", "flink"));
        values.put("MYSQL_PASSWORD", env("MYSQL_PASSWORD", "flink"));
        values.put("KAFKA_SCAN_STARTUP_MODE", env("KAFKA_SCAN_STARTUP_MODE", "earliest-offset"));
        return values;
    }

    private static String renderPlaceholders(String sql, Map<String, String> variables) {
        String rendered = sql;
        for (Map.Entry<String, String> entry : variables.entrySet()) {
            rendered = rendered.replace("${" + entry.getKey() + "}", entry.getValue());
        }
        return rendered;
    }

    static List<String> splitStatements(String sql) {
        List<String> statements = new ArrayList<>();
        StringBuilder current = new StringBuilder();
        boolean inSingleQuote = false;
        boolean inLineComment = false;

        for (int i = 0; i < sql.length(); i++) {
            char c = sql.charAt(i);
            char next = i + 1 < sql.length() ? sql.charAt(i + 1) : '\0';

            if (!inSingleQuote && c == '-' && next == '-') {
                inLineComment = true;
            }
            if (inLineComment) {
                if (c == '\n') {
                    inLineComment = false;
                    current.append(c);
                }
                continue;
            }
            if (c == '\'') {
                inSingleQuote = !inSingleQuote;
            }
            if (c == ';' && !inSingleQuote) {
                String statement = current.toString().trim();
                if (!statement.isEmpty()) {
                    statements.add(statement);
                }
                current.setLength(0);
            } else {
                current.append(c);
            }
        }

        String tail = current.toString().trim();
        if (!tail.isEmpty()) {
            statements.add(tail);
        }
        return statements;
    }

    private static String env(String key, String defaultValue) {
        return Optional.ofNullable(System.getenv(key)).filter(value -> !value.isBlank()).orElse(defaultValue);
    }

    private static String firstLine(String statement) {
        String compact = statement.strip().replaceAll("\\s+", " ");
        return compact.length() > 100 ? compact.substring(0, 100) + "..." : compact;
    }
}
