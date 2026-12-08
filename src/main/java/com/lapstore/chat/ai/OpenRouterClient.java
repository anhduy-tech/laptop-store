package com.lapstore.chat.ai;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.springframework.stereotype.Component;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/** OpenAI-compatible Chat Completions; credentials and provider bodies never enter logs. */
@Component
public class OpenRouterClient implements AdvisorModel {
    private final ChatAiProperties config;
    private final HttpClient http;
    private final JsonMapper json = JsonMapper.builder().build();

    @org.springframework.beans.factory.annotation.Autowired
    public OpenRouterClient(ChatAiProperties config) {
        this(config, HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(10))
                .followRedirects(HttpClient.Redirect.NEVER).build());
    }

    OpenRouterClient(ChatAiProperties config, HttpClient http) { this.config = config; this.http = http; }

    @Override
    public Reply complete(List<Map<String, Object>> messages, List<Map<String, Object>> tools, Duration timeout) {
        if (!config.available()) throw new ModelUnavailable("AI chưa được cấu hình");
        return request(messages, tools, timeout, "auto", "low");
    }

    @Override
    public Reply plan(List<Map<String, Object>> messages, Map<String, Object> tool, Duration timeout) {
        if (!config.available()) throw new ModelUnavailable("AI chưa được cấu hình");
        return plan(messages, tool, timeout, config.model());
    }

    @Override
    public Reply plan(List<Map<String, Object>> messages, Map<String, Object> tool, Duration timeout, String model) {
        String name = String.valueOf(((Map<?, ?>) tool.get("function")).get("name"));
        return request(messages, List.of(tool), timeout,
                Map.of("type", "function", "function", Map.of("name", name)), "medium", model);
    }

    private Reply request(List<Map<String, Object>> messages, List<Map<String, Object>> tools, Duration timeout, Object toolChoice, String effort) {
        return request(messages, tools, timeout, toolChoice, effort, config.model());
    }

    private Reply request(List<Map<String, Object>> messages, List<Map<String, Object>> tools, Duration timeout, Object toolChoice, String effort, String model) {
        if (config.apiKey() == null || config.apiKey().isBlank()) throw new ModelUnavailable("AI chưa được cấu hình");
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("model", model);
        body.put("messages", messages);
        body.put("tools", tools);
        body.put("tool_choice", toolChoice);
        if (toolChoice instanceof Map<?, ?>) body.put("temperature", 0);
        body.put("provider", Map.of("require_parameters", true));
        body.put("max_tokens", Math.clamp(config.maxOutputTokens(), 256, 4096));
        body.put("stream", false);
        body.put("reasoning", Map.of("effort", effort));
        HttpRequest request = HttpRequest.newBuilder(URI.create(config.endpoint())).timeout(timeout)
                .header("Authorization", "Bearer " + config.apiKey().trim())
                .header("Content-Type", "application/json")
                .header("X-Title", "Lapstore Advisor")
                .POST(HttpRequest.BodyPublishers.ofString(json.writeValueAsString(body))).build();
        try {
            HttpResponse<String> response = http.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() != 200) throw new ModelUnavailable("OpenRouter HTTP " + response.statusCode());
            if (response.body().length() > 262144) throw new ModelUnavailable("Phản hồi AI quá lớn");
            JsonNode root = json.readTree(response.body());
            JsonNode choice = root.path("choices").path(0);
            if (choice.isMissingNode() || root.has("error")) throw new ModelUnavailable("Phản hồi AI không hợp lệ");
            if ("length".equals(choice.path("finish_reason").asText())) throw new ModelUnavailable("Phản hồi AI bị cắt");
            JsonNode message = choice.path("message");
            Map<String, Object> continuation = new LinkedHashMap<>();
            if (message.path("reasoning_details").isArray()) continuation.put("reasoning_details", message.get("reasoning_details"));
            else if (message.path("reasoning").isString()) continuation.put("reasoning", message.get("reasoning").asText());
            List<ToolCall> calls = new ArrayList<>();
            JsonNode toolCalls = message.path("tool_calls");
            if (toolCalls.isArray()) for (JsonNode call : toolCalls) {
                String id = call.path("id").asText("");
                String name = call.path("function").path("name").asText("");
                String arguments = call.path("function").path("arguments").asText("");
                if (id.isBlank() || name.isBlank() || arguments.length() > 4000 || calls.size() >= 4)
                    throw new ModelUnavailable("Yêu cầu công cụ không hợp lệ");
                calls.add(new ToolCall(id, name, arguments));
            }
            String content = message.path("content").asText("").trim();
            if (calls.isEmpty() && (content.isBlank() || content.length() > 12000))
                throw new ModelUnavailable("AI chưa trả lời được");
            return new Reply(content, calls, root.path("usage").path("prompt_tokens").asLong(0),
                    root.path("usage").path("completion_tokens").asLong(0), continuation);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new ModelUnavailable("Yêu cầu AI bị ngắt");
        } catch (IOException e) {
            throw new ModelUnavailable("Không kết nối được AI");
        }
    }

    public static final class ModelUnavailable extends RuntimeException {
        public ModelUnavailable(String message) { super(message); }
    }
}
