package com.lapstore.internalai;

import java.sql.Connection;
import java.util.EnumMap;
import java.util.Map;
import java.util.function.Function;
import com.lapstore.config.Portal;
import com.lapstore.config.PortalDbProperties;
import com.zaxxer.hikari.HikariDataSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.jdbc.datasource.SingleConnectionDataSource;
import org.springframework.stereotype.Component;

/** Separate SELECT-only Oracle identities. No fallback to the application's writable DataSource. */
@Component
public class InternalAiDatabase implements AutoCloseable {
    private final Map<Portal, HikariDataSource> pools = new EnumMap<>(Portal.class);
    public InternalAiDatabase(InternalAiProperties config, PortalDbProperties db) {
        if (!config.enabled() || config.pools() == null) return;
        if (db.getSchema() == null || !db.getSchema().matches("[A-Za-z][A-Za-z0-9_]*"))
            throw new IllegalArgumentException("Schema không hợp lệ");
        config.pools().forEach((portal, credentials) -> {
            if (portal == Portal.SHOP || credentials.password() == null || credentials.password().isBlank()) return;
            var ds = new HikariDataSource();
            ds.setPoolName("ai-read-" + portal.name().toLowerCase());
            ds.setJdbcUrl(db.getUrl()); ds.setUsername(credentials.username()); ds.setPassword(credentials.password());
            ds.setMaximumPoolSize(2); ds.setMinimumIdle(0); ds.setConnectionTimeout(5000);
            ds.setInitializationFailTimeout(-1);
            ds.setConnectionInitSql("ALTER SESSION SET CURRENT_SCHEMA = " + db.getSchema());
            pools.put(portal, ds);
        });
    }
    public boolean configured(Portal portal) { return pools.containsKey(portal); }
    public <T> T read(InternalAiAccess access, Function<NamedParameterJdbcTemplate, T> work) {
        var pool = pools.get(access.portal());
        if (pool == null) throw new IllegalStateException("Chưa cấu hình tài khoản AI chỉ đọc cho cổng này.");
        try (Connection connection = pool.getConnection()) {
            connection.setAutoCommit(false);
            try {
                try (var statement = connection.createStatement()) { statement.execute("SET TRANSACTION READ ONLY"); }
                var jdbc = new NamedParameterJdbcTemplate(new SingleConnectionDataSource(connection, true));
                jdbc.getJdbcTemplate().setQueryTimeout(12);
                return work.apply(jdbc);
            } finally { connection.rollback(); }
        } catch (java.sql.SQLException e) { throw new IllegalStateException("Không kết nối được dữ liệu chỉ đọc.", e); }
    }
    @Override @jakarta.annotation.PreDestroy public void close() { pools.values().forEach(HikariDataSource::close); }
}
