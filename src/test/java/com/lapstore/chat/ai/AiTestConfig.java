package com.lapstore.chat.ai;

public final class AiTestConfig {
    private AiTestConfig() {}
    public static ChatAiProperties configured() { return at("http://127.0.0.1:1/chat/completions", "test-key"); }
    public static ChatAiProperties at(String endpoint, String key) {
        return new ChatAiProperties(true, key, "openai/gpt-oss-20b", endpoint, 5, 30, 800, 12, 1, 2, 100, 2);
    }
}
