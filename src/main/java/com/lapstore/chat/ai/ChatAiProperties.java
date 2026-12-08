package com.lapstore.chat.ai;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.boot.context.properties.bind.DefaultValue;

@ConfigurationProperties("app.chat.ai")
public record ChatAiProperties(
        @DefaultValue("true") boolean enabled,
        @DefaultValue("") String apiKey,
        @DefaultValue("openai/gpt-oss-20b") String model,
        @DefaultValue("https://openrouter.ai/api/v1/chat/completions") String endpoint,
        @DefaultValue("25") int requestTimeoutSeconds,
        @DefaultValue("90") int turnTimeoutSeconds,
        @DefaultValue("1800") int maxOutputTokens,
        @DefaultValue("16") int historyMessages,
        @DefaultValue("2") int workers,
        @DefaultValue("16") int queueCapacity,
        @DefaultValue("100") int maxSessionMessages,
        @DefaultValue("2") int minMessageIntervalSeconds) {
    public boolean available() { return enabled && apiKey != null && !apiKey.isBlank(); }

    // Deliberately omit credentials from diagnostic output.
    @Override public String toString() { return "ChatAiProperties[model=" + model + ", available=" + available() + "]"; }
}
