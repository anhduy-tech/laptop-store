package com.lapstore.config;

import java.util.EnumMap;
import java.util.Map;

import org.springframework.boot.context.properties.ConfigurationProperties;

/** Cấu hình app.db.routing: mỗi cổng một tài khoản DB. */
@ConfigurationProperties(prefix = "app.db.routing")
public class PortalDbProperties {

    private boolean enabled;
    private String url;
    private String schema = "LAPSTORE";
    private int maxPoolSize = 10;
    private Map<Portal, Pool> pools = new EnumMap<>(Portal.class);

    public boolean isEnabled() { return enabled; }
    public void setEnabled(boolean enabled) { this.enabled = enabled; }
    public String getUrl() { return url; }
    public void setUrl(String url) { this.url = url; }
    public String getSchema() { return schema; }
    public void setSchema(String schema) { this.schema = schema; }
    public int getMaxPoolSize() { return maxPoolSize; }
    public void setMaxPoolSize(int maxPoolSize) { this.maxPoolSize = maxPoolSize; }
    public Map<Portal, Pool> getPools() { return pools; }
    public void setPools(Map<Portal, Pool> pools) { this.pools = pools; }

    public static class Pool {
        private String username;
        private String password;

        public String getUsername() { return username; }
        public void setUsername(String username) { this.username = username; }
        public String getPassword() { return password; }
        public void setPassword(String password) { this.password = password; }
    }
}
