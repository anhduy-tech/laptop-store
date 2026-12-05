package com.lapstore.config;

import java.util.HashMap;
import java.util.Map;

import javax.sql.DataSource;

import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Primary;
import org.springframework.jdbc.datasource.LazyConnectionDataSourceProxy;
import org.springframework.jdbc.datasource.lookup.AbstractRoutingDataSource;

import com.zaxxer.hikari.HikariDataSource;

/**
 * Tạo một connection pool riêng cho từng cổng, mỗi pool dùng một tài khoản Oracle riêng
 * (LAP_APP_SHOP, LAP_APP_SALES, ...) chỉ có quyền DML theo ma trận trong db/04_bao_mat_ung_dung.
 * Luồng không thuộc yêu cầu web (scheduler, WebSocket, khởi động) dùng pool ADMIN.
 * Mặc định TẮT: đặt app.db.routing.enabled=true để bật.
 */
@Configuration
@EnableConfigurationProperties(PortalDbProperties.class)
@ConditionalOnProperty(prefix = "app.db.routing", name = "enabled", havingValue = "true")
public class PortalRoutingDataSourceConfig {

    @Bean
    @Primary
    public DataSource dataSource(PortalDbProperties props) {
        Map<Object, Object> targets = new HashMap<>();
        for (Portal portal : Portal.values()) {
            PortalDbProperties.Pool pool = props.getPools().get(portal);
            if (pool == null || pool.getUsername() == null) {
                throw new IllegalStateException(
                    "Thiếu cấu hình app.db.routing.pools." + portal.name().toLowerCase());
            }
            HikariDataSource ds = new HikariDataSource();
            ds.setPoolName("lap-" + portal.name().toLowerCase());
            ds.setDriverClassName("oracle.jdbc.OracleDriver");
            ds.setJdbcUrl(props.getUrl());
            ds.setUsername(pool.getUsername());
            ds.setPassword(pool.getPassword());
            ds.setMaximumPoolSize(props.getMaxPoolSize());
            // Tài khoản ứng dụng không sở hữu bảng: trỏ schema mặc định về chủ sở hữu
            ds.setConnectionInitSql("ALTER SESSION SET CURRENT_SCHEMA = " + props.getSchema());
            targets.put(portal, ds);
        }
        AbstractRoutingDataSource routing = new AbstractRoutingDataSource() {
            @Override
            protected Object determineCurrentLookupKey() {
                Portal portal = PortalContext.get();
                return portal != null ? portal : Portal.ADMIN;
            }
        };
        routing.setTargetDataSources(targets);
        routing.setDefaultTargetDataSource(targets.get(Portal.ADMIN));
        routing.afterPropertiesSet();
        // Lazy: chỉ lấy kết nối thật khi câu lệnh đầu tiên chạy, lúc đó PortalContext đã được đặt
        return new LazyConnectionDataSourceProxy(routing);
    }
}
