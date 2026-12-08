package com.lapstore.chat.ai;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import com.lapstore.chat.event.AiReplyRequested;
import com.lapstore.chat.service.AiConversationStore;
import com.lapstore.config.Portal;
import com.lapstore.config.PortalContext;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;

class AiReplyWorkerTest {
    private final AdvisorPlanner planner = mock(AdvisorPlanner.class);
    private final AdvisorTools tools = mock(AdvisorTools.class);
    private final AiConversationStore store = mock(AiConversationStore.class);
    private final AiReplyWorker worker = new AiReplyWorker(AiTestConfig.configured(), planner, tools, store, new AdvisorReplyFormatter());
    @AfterEach void close() { worker.shutdown(); PortalContext.clear(); }
    private long deadline() { return System.nanoTime() + Duration.ofSeconds(20).toNanos(); }
    private void pending() {
        when(store.context(1, 2)).thenReturn(List.of(Map.of("role", "user", "content", "Cho mình chiếc giá chạm nóc")));
        when(store.selectionContext(1)).thenReturn("[]"); when(store.isPending(1, 2)).thenReturn(true);
    }
    private AdvisorPlanner.Plan plan(String action, String args, Integer index) {
        return new AdvisorPlanner.Plan(action, args, index, "KHÔNG ĐƯỢC BỊA MÀN HÌNH 8K", "highest", "{}");
    }
    private Map<String, Object> product(long id) {
        return Map.of("name", "ProArt", "variant", "32GB/1TB", "productId", id, "variantId", id + 10,
                "estimatedPriceForOneVnd", 60990000, "basePriceVnd", 62990000, "campaignDiscountVnd", 2000000,
                "url", "/shop/products/" + id, "branches", List.of());
    }

    @Test void interpretsConversationThenLooksUpAsShopAndRendersOnlyDatabaseFacts() {
        pending(); var args = "{\"sort\":\"price_desc\",\"limit\":1}";
        when(planner.resolve(anyList(), anyString(), anyString(), anyLong())).thenReturn(plan("search", args, null));
        when(tools.execute("searchLaptops", args)).thenAnswer(i -> {
            assertThat(PortalContext.get()).isEqualTo(Portal.SHOP); return Map.of("products", List.of(product(3)));
        });
        worker.process(new AiReplyRequested(1, 2), deadline());
        var answer = ArgumentCaptor.forClass(String.class); var selection = ArgumentCaptor.forClass(String.class);
        verify(store).completeWithSelection(eq(1L), eq(2L), answer.capture(), selection.capture());
        assertThat(answer.getValue()).contains("ProArt", "60.990.000", "2.000.000").doesNotContain("8K", "KHÔNG ĐƯỢC");
        assertThat(selection.getValue()).contains("\"variantId\":13"); verify(store, never()).fallback(anyLong(), anyLong());
    }

    @Test void exactPreviousSelectionIsUsedForTheSecondMachine() {
        pending(); when(store.selectionContext(1)).thenReturn("[{\"productId\":1,\"variantId\":11},{\"productId\":2,\"variantId\":22}]");
        when(planner.resolve(anyList(), anyString(), anyString(), anyLong())).thenReturn(plan("details", "{}", 2));
        when(tools.execute(eq("getLaptopDetails"), anyString())).thenReturn(Map.of("variants", List.of(product(2))));
        worker.process(new AiReplyRequested(1, 2), deadline());
        var args = ArgumentCaptor.forClass(String.class); verify(tools).execute(eq("getLaptopDetails"), args.capture());
        assertThat(args.getValue()).contains("\"productId\":2", "\"variantId\":22");
    }

    @Test void preservesConversationAndModelInterpretedFiltersWithoutKeywordOverrides() {
        pending(); var history = List.<Map<String, Object>>of(Map.of("role", "user", "content", "Tôi muốn máy dưới 25 triệu"),
                Map.of("role", "user", "content", "Trong tầm đó kiếm chiếc nhỉnh giá nhất nhưng RAM 32GB nhé"));
        when(store.context(1, 2)).thenReturn(history);
        String args = "{\"maxPrice\":25000000,\"ramGb\":32,\"sort\":\"price_desc\",\"limit\":1}";
        when(planner.resolve(eq(history), anyString(), anyString(), anyLong())).thenReturn(plan("search", args, null));
        when(tools.execute("searchLaptops", args)).thenReturn(Map.of("products", List.of()));
        worker.process(new AiReplyRequested(1, 2), deadline()); verify(tools).execute("searchLaptops", args);
    }

    @Test void clarificationDoesNotForceAnUnrelatedSearch() {
        pending(); when(planner.resolve(anyList(), anyString(), anyString(), anyLong())).thenReturn(
                new AdvisorPlanner.Plan("clarify", "{}", null, "Bạn thường dùng máy cho công việc gì?", "none", "{}"));
        worker.process(new AiReplyRequested(1, 2), deadline()); verify(store).complete(1, 2, "Bạn thường dùng máy cho công việc gì?");
        verifyNoInteractions(tools);
    }

    @Test void canceledTurnDoesNotProduceAnyAnswer() {
        when(store.context(1, 2)).thenReturn(List.of()); worker.process(new AiReplyRequested(1, 2), deadline());
        verifyNoInteractions(planner, tools);
        pending(); when(store.isPending(1, 2)).thenReturn(false);
        when(planner.resolve(anyList(), anyString(), anyString(), anyLong())).thenReturn(plan("search", "{}", null));
        worker.process(new AiReplyRequested(1, 2), deadline()); verifyNoInteractions(tools);
        verify(store, never()).completeWithSelection(anyLong(), anyLong(), anyString(), anyString());
    }

    @Test void handoffStopsDatabaseLookup() {
        pending(); when(planner.resolve(anyList(), anyString(), anyString(), anyLong())).thenReturn(plan("handoff", "{}", null));
        worker.process(new AiReplyRequested(1, 2), deadline()); verify(store).handoff(1, 2); verifyNoInteractions(tools);
    }

    @Test void failureAndDeadlineFallBackWithoutInventingProducts() {
        pending(); when(planner.resolve(anyList(), anyString(), anyString(), anyLong())).thenThrow(new OpenRouterClient.ModelUnavailable("timeout"));
        worker.process(new AiReplyRequested(1, 2), deadline()); verify(store).fallback(1, 2);
        clearInvocations(store, planner); worker.process(new AiReplyRequested(1, 2), System.nanoTime() - 1);
        verifyNoInteractions(planner); verify(store).fallback(1, 2);
    }

    @Test void bothPortalContextsAreRestoredOnFailure() {
        PortalContext.set(Portal.SHOP);
        assertThatThrownBy(() -> AiReplyWorker.withConsult(() -> {
            assertThat(PortalContext.get()).isEqualTo(Portal.CONSULT); throw new IllegalStateException();
        })).isInstanceOf(IllegalStateException.class);
        assertThat(PortalContext.get()).isEqualTo(Portal.SHOP);
        PortalContext.set(Portal.CONSULT);
        assertThatThrownBy(() -> AiReplyWorker.withShop(() -> { throw new IllegalStateException(); })).isInstanceOf(IllegalStateException.class);
        assertThat(PortalContext.get()).isEqualTo(Portal.CONSULT);
    }
}
