package com.bancocore;

import static org.junit.jupiter.api.Assertions.assertEquals;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;

@SpringBootTest
class DatabaseConnectionTest {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    @Test
    void debeConectarConPostgreSQL() {
        Integer resultado = jdbcTemplate.queryForObject(
                "SELECT 1",
                Integer.class
        );

        assertEquals(Integer.valueOf(1), resultado);
    }

    @Test
    void debeTenerDiecisieteTablas() {
        Long total = jdbcTemplate.queryForObject(
                """
                SELECT COUNT(*)
                FROM information_schema.tables
                WHERE table_schema = 'bancocore'
                AND table_type = 'BASE TABLE'
                """,
                Long.class
        );

        assertEquals(Long.valueOf(17), total);
    }
}