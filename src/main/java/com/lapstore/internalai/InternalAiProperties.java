package com.lapstore.internalai;

import java.util.Map;
import com.lapstore.config.Portal;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.boot.context.properties.bind.DefaultValue;

@ConfigurationProperties("app.internal-ai")
public record InternalAiProperties(@DefaultValue("true") boolean enabled,
        @DefaultValue("openai/gpt-oss-20b") String model, Map<Portal, Credentials> pools) {
    public record Credentials(String username, String password) {
        @Override public String toString() { return "Credentials[redacted]"; }
    }
}
