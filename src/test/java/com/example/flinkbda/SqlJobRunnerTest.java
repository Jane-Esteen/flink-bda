package com.example.flinkbda;

import org.junit.jupiter.api.Test;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;

class SqlJobRunnerTest {
    @Test
    void splitsSqlStatementsAndIgnoresLineComments() {
        String sql = "-- comment;\n"
                + "CREATE TABLE t (name STRING) WITH ('connector' = 'values');\n"
                + "INSERT INTO t SELECT 'a;b';\n";

        List<String> statements = SqlJobRunner.splitStatements(sql);

        assertEquals(2, statements.size());
        assertEquals("CREATE TABLE t (name STRING) WITH ('connector' = 'values')", statements.get(0));
        assertEquals("INSERT INTO t SELECT 'a;b'", statements.get(1));
    }
}
