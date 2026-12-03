package com.lapstore.chat.ws;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class ChatSocketHubTest {
    @Test
    void escapesQuotesBackslashesAndControlCharsForJson() {
        assertThat(ChatSocketHub.q("a\"b\\c\nd\te")).isEqualTo("\"a\\\"b\\\\c\\nd\\te\"");
        assertThat(ChatSocketHub.q("\u0001")).isEqualTo("\"\\u0001\"");
    }

    @Test
    void nullBecomesEmptyString() {
        assertThat(ChatSocketHub.q(null)).isEqualTo("\"\"");
    }

    @Test
    void keepsVietnameseText() {
        assertThat(ChatSocketHub.q("Chào bạn")).isEqualTo("\"Chào bạn\"");
    }
}
