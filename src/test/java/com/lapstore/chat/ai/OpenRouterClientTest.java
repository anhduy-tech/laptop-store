package com.lapstore.chat.ai;

import static org.assertj.core.api.Assertions.*;
import com.sun.net.httpserver.HttpServer;
import java.net.InetSocketAddress;
import java.net.http.HttpClient;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.concurrent.atomic.AtomicReference;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.json.JsonMapper;

class OpenRouterClientTest {
    @Test void internalPlannerUsesItsOwnModelAndForcedFunction() throws Exception {
        AtomicReference<String> request=new AtomicReference<>();
        HttpServer server=HttpServer.create(new InetSocketAddress("127.0.0.1",0),0);
        server.createContext("/chat", exchange->{
            request.set(new String(exchange.getRequestBody().readAllBytes(),StandardCharsets.UTF_8));
            byte[] response=JsonMapper.builder().build().writeValueAsBytes(Map.of("choices",List.of(Map.of("finish_reason","tool_calls","message",Map.of("tool_calls",List.of(
                    Map.of("id","internal-1","function",Map.of("name","resolveInternalRequest","arguments","{\"action\":\"catalog\"}"))))))));
            exchange.sendResponseHeaders(200,response.length);exchange.getResponseBody().write(response);exchange.close();
        });server.start();
        try {
            var props=AiTestConfig.at("http://127.0.0.1:"+server.getAddress().getPort()+"/chat","fake-key");
            new OpenRouterClient(props).plan(List.of(),Map.of("type","function","function",Map.of("name","resolveInternalRequest")),Duration.ofSeconds(3),"internal-test-model");
            var body=JsonMapper.builder().build().readTree(request.get());
            assertThat(body.path("model").asText()).isEqualTo("internal-test-model");
            assertThat(body.path("tool_choice").path("function").path("name").asText()).isEqualTo("resolveInternalRequest");
            assertThat(body.path("temperature").asInt()).isZero();
        } finally {server.stop(0);}
    }
    @Test void sendsToolsAndParsesToolCallsWithoutContactingOpenRouter() throws Exception {
        AtomicReference<String> request = new AtomicReference<>();
        AtomicReference<String> auth = new AtomicReference<>();
        HttpServer server = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
        server.createContext("/chat", exchange -> {
            request.set(new String(exchange.getRequestBody().readAllBytes(), StandardCharsets.UTF_8));
            auth.set(exchange.getRequestHeaders().getFirst("Authorization"));
            byte[] response = JsonMapper.builder().build().writeValueAsBytes(Map.of("choices", List.of(Map.of(
                    "finish_reason", "tool_calls", "message", Map.of("content", "", "tool_calls", List.of(Map.of(
                    "id", "call_1", "function", Map.of("name", "searchLaptops", "arguments", "{\"maxPrice\":20000000}")))))),
                    "usage", Map.of("prompt_tokens", 100, "completion_tokens", 20)));
            exchange.sendResponseHeaders(200, response.length); exchange.getResponseBody().write(response); exchange.close();
        });
        server.start();
        try {
            var properties = AiTestConfig.at("http://127.0.0.1:" + server.getAddress().getPort() + "/chat", "test-only-secret");
            var client = new OpenRouterClient(properties, HttpClient.newHttpClient());
            var result = client.complete(List.of(Map.of("role", "user", "content", "Laptop dưới 20 triệu")),
                    List.of(Map.of("type", "function")), Duration.ofSeconds(3));
            assertThat(result.calls()).containsExactly(new AdvisorModel.ToolCall("call_1", "searchLaptops", "{\"maxPrice\":20000000}"));
            assertThat(result.promptTokens()).isEqualTo(100);
            var body = JsonMapper.builder().build().readTree(request.get());
            assertThat(body.path("model").asText()).isEqualTo("openai/gpt-oss-20b");
            assertThat(body.path("provider").path("require_parameters").asBoolean()).isTrue();
            assertThat(body.path("tools").size()).isEqualTo(1);
            assertThat(auth.get()).isEqualTo("Bearer test-only-secret");
            assertThat(properties.toString()).doesNotContain("test-only-secret");
        } finally { server.stop(0); }
    }

    @Test void providerErrorsDoNotExposeBodyOrKey() throws Exception {
        HttpServer server = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
        server.createContext("/chat", e -> {
            byte[] body = "private-provider-error test-only-secret".getBytes(StandardCharsets.UTF_8);
            e.sendResponseHeaders(401, body.length); e.getResponseBody().write(body); e.close();
        }); server.start();
        try {
            var client = new OpenRouterClient(AiTestConfig.at("http://127.0.0.1:" + server.getAddress().getPort() + "/chat", "test-only-secret"));
            assertThatThrownBy(() -> client.complete(List.of(), List.of(), Duration.ofSeconds(3)))
                    .isInstanceOf(OpenRouterClient.ModelUnavailable.class).hasMessage("OpenRouter HTTP 401");
        } finally { server.stop(0); }
    }

    @Test void missingKeyMakesNoHttpRequest() {
        var client = new OpenRouterClient(AiTestConfig.at("http://127.0.0.1:1", ""));
        assertThatThrownBy(() -> client.complete(List.of(), List.of(), Duration.ofSeconds(1)))
                .isInstanceOf(OpenRouterClient.ModelUnavailable.class);
    }
}
