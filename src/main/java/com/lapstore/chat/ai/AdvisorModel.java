package com.lapstore.chat.ai;

import java.time.Duration;
import java.util.List;
import java.util.Map;

public interface AdvisorModel {
    Reply complete(List<Map<String, Object>> messages, List<Map<String, Object>> tools, Duration timeout);
    default Reply plan(List<Map<String, Object>> messages, Map<String, Object> tool, Duration timeout) {
        return complete(messages, List.of(tool), timeout);
    }
    default Reply plan(List<Map<String, Object>> messages, Map<String, Object> tool, Duration timeout, String model) {
        return plan(messages, tool, timeout);
    }

    record ToolCall(String id, String name, String arguments) {}
    record Reply(String content, List<ToolCall> calls, long promptTokens, long completionTokens,
                 Map<String, Object> continuation) {
        public Reply(String content, List<ToolCall> calls, long promptTokens, long completionTokens) {
            this(content, calls, promptTokens, completionTokens, Map.of());
        }
    }
}
