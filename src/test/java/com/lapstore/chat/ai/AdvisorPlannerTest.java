package com.lapstore.chat.ai;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;

class AdvisorPlannerTest {
    private final AdvisorModel model = mock(AdvisorModel.class);
    private final AdvisorPlanner planner = new AdvisorPlanner(model, AiTestConfig.configured());
    static String request(String action, String order, String criteria) {
        return "{\"action\":\"" + action + "\",\"priceOrder\":\"" + order + "\",\"inStock\":false,\"limit\":1,\"message\":\"\"" + criteria + "}";
    }
    @Test void semanticPlanCanExpressPriceWordsWithoutBackendParsingCustomerText() {
        var plan = planner.decode(request("search", "highest", ",\"minPrice\":30000001,\"maxPrice\":50000000"));
        assertThat(plan.searchArguments()).contains("\"sort\":\"price_desc\"", "30000001", "50000000");
        assertThat(plan.searchArguments()).doesNotContain("brand", "cpu", "ramGb");
    }
    @Test void invalidPlansAreRejectedRatherThanSilentlyChangingConstraints() {
        assertThatThrownBy(() -> planner.decode(request("search", "none", ",\"minPrice\":50000000,\"maxPrice\":30000000")))
                .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> planner.decode(request("details", "none", ""))).isInstanceOf(IllegalArgumentException.class);
    }
    @Test void modelIsAskedToResolveNaturalConversationAndItsPreviousSelection() {
        var history = List.<Map<String, Object>>of(Map.of("role", "user", "content", "Cho tôi con giá chạm nóc"));
        when(model.plan(anyList(), anyMap(), any())).thenReturn(new AdvisorModel.Reply("", List.of(
                new AdvisorModel.ToolCall("plan", "resolveCustomerRequest", request("search", "highest", ""))), 1, 1));
        var result = planner.resolve(history, "[]", System.nanoTime() + Duration.ofSeconds(10).toNanos());
        assertThat(result.priceOrder()).isEqualTo("highest"); verify(model).plan(anyList(), anyMap(), any());
        @SuppressWarnings("unchecked") var conversation = org.mockito.ArgumentCaptor.forClass((Class<List<Map<String, Object>>>) (Class<?>) List.class);
        verify(model).plan(conversation.capture(), anyMap(), any());
        assertThat(conversation.getValue().getLast()).isEqualTo(history.getLast());
        verify(model, never()).complete(anyList(), anyList(), any());
    }
}
