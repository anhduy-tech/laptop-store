package com.lapstore.config;

import static org.mockito.Mockito.*;
import java.util.List;
import javax.sql.DataSource;
import com.zaxxer.hikari.HikariDataSource;
import org.junit.jupiter.api.Test;

class PortalRoutingDataSourceConfigTest {
    @Test void contextShutdownClosesEveryChildPool() {
        HikariDataSource shop = mock(HikariDataSource.class), admin = mock(HikariDataSource.class);
        var source = new PortalRoutingDataSourceConfig.RoutedDataSource(mock(DataSource.class), List.of(shop, admin));
        source.close(); verify(shop).close(); verify(admin).close();
    }
}
