package com.lapstore.config;

import static org.assertj.core.api.Assertions.*;
import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import org.junit.jupiter.api.Test;

class ChatRateLimitFilterTest {
    @Test void anonymousStartAndSendHaveSeparateBudgets() {
        var limiter = new ChatRateLimitFilter(Clock.fixed(Instant.parse("2026-01-01T00:00:00Z"), ZoneOffset.UTC));
        for (int i = 0; i < 5; i++) assertThat(limiter.allow("ip:start", true)).isTrue();
        assertThat(limiter.allow("ip:start", true)).isFalse();
        for (int i = 0; i < 20; i++) assertThat(limiter.allow("ip:send", false)).isTrue();
        assertThat(limiter.allow("ip:send", false)).isFalse();
        assertThat(limiter.allow("different-ip:start", true)).isTrue();
    }
}
