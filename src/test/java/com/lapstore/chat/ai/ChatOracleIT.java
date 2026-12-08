package com.lapstore.chat.ai;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import com.lapstore.chat.service.ChatService;
import com.lapstore.chat.service.AdvisorCatalogService;
import com.lapstore.config.Portal;
import com.lapstore.config.PortalContext;
import jakarta.persistence.EntityManager;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.context.bean.override.mockito.MockitoSpyBean;
import org.springframework.transaction.support.TransactionTemplate;

/** Opt-in: mvnw -Dtest=ChatOracleIT test. Real Oracle, mocked AI, cleans only its own sessions. */
@SpringBootTest(properties = {"app.chat.ai.api-key=test-only-never-sent", "app.chat.ai.enabled=true", "app.db.routing.enabled=true"})
class ChatOracleIT {
    @Autowired ChatService chat;
    @Autowired AdvisorCatalogService catalog;
    @Autowired TransactionTemplate tx;
    @Autowired EntityManager em;
    @MockitoBean AdvisorModel model;
    @MockitoSpyBean AdvisorTools tools;
    private final List<Long> created = new ArrayList<>();

    private String start() {
        PortalContext.set(Portal.SHOP);
        String token = chat.startChat("Chat integration test", ""); created.add(chat.sessionIdOf(token)); return token;
    }
    @AfterEach void cleanup() {
        // Wait for worker callbacks to finish before removing rows owned by this test.
        PortalContext.clear();
        for (Long id : created) tx.executeWithoutResult(s -> {
            em.createQuery("delete from AiToolCallLog l where l.chatSession.id = :id").setParameter("id", id).executeUpdate();
            em.createQuery("delete from ChatMessage m where m.session.id = :id").setParameter("id", id).executeUpdate();
            em.createQuery("delete from ChatSession c where c.id = :id").setParameter("id", id).executeUpdate();
        });
    }

    @Test void realCatalogToolRoundTripPersistsAiReply() throws Exception {
        doAnswer(invocation -> {
            assertThat(PortalContext.get()).isEqualTo(Portal.SHOP);
            String actualUser = tx.execute(s -> (String) em.createNativeQuery(
                    "select SYS_CONTEXT('USERENV', 'SESSION_USER') from dual", String.class).getSingleResult());
            assertThat(actualUser).isEqualTo("LAP_APP_SHOP");
            return invocation.callRealMethod();
        }).when(tools).execute(eq("searchLaptops"), anyString());
        when(model.plan(anyList(), anyMap(), any())).thenReturn(
                new AdvisorModel.Reply("", List.of(new AdvisorModel.ToolCall("test_plan", "resolveCustomerRequest",
                        AdvisorPlannerTest.request("search", "none", ""))), 10, 10));
        PortalContext.set(Portal.SHOP);
        String token = start();
        chat.customerSend(token, "Tìm laptop còn hàng");
        awaitOpen(token);
        var snapshot = chat.snapshot(token);
        assertThat(snapshot.mode()).isEqualTo("AI");
        assertThat(snapshot.messages()).anySatisfy(m -> {
            assertThat(m.sender()).isEqualTo("AI"); assertThat(m.content()).contains("Mình tìm được"); assertThat(m.id()).isNotNull();
        });
        verify(model).plan(anyList(), anyMap(), any());
        PortalContext.set(Portal.CONSULT);
        Long logCount = tx.execute(s -> em.createQuery("select count(l) from AiToolCallLog l where l.chatSession.id = :id", Long.class)
                .setParameter("id", created.getFirst()).getSingleResult());
        assertThat(logCount).isEqualTo(3L);
    }

    @Test void handoffDuringModelCallPreventsLateAiAnswer() throws Exception {
        CountDownLatch started = new CountDownLatch(1), release = new CountDownLatch(1), finished = new CountDownLatch(1);
        when(model.plan(anyList(), anyMap(), any())).thenAnswer(invocation -> {
            started.countDown(); release.await(5, TimeUnit.SECONDS); finished.countDown();
            return new AdvisorModel.Reply("", List.of(new AdvisorModel.ToolCall("late_plan", "resolveCustomerRequest",
                    AdvisorPlannerTest.request("search", "highest", ""))), 1, 1);
        });
        String token = start(); chat.customerSend(token, "Cần tư vấn");
        try {
            assertThat(started.await(5, TimeUnit.SECONDS)).isTrue();
            chat.handoff(token); release.countDown(); assertThat(finished.await(5, TimeUnit.SECONDS)).isTrue();
            // Completion/log transaction can finish just after model returns.
            Thread.sleep(300);
            assertThat(chat.snapshot(token).mode()).isEqualTo("HUMAN");
            assertThat(chat.history(token)).noneMatch(m -> m.content().contains("LATE_AI_ANSWER_MUST_NOT_APPEAR"));
        } finally { release.countDown(); }
    }

    @Test void detailsStockAndOffersQueriesExecuteOnOracle() {
        PortalContext.set(Portal.SHOP);
        String actualUser = tx.execute(s -> (String) em.createNativeQuery(
                "select SYS_CONTEXT('USERENV', 'SESSION_USER') from dual", String.class).getSingleResult());
        assertThat(actualUser).isEqualTo("LAP_APP_SHOP");
        var rows = catalog.search(new AdvisorCatalogService.Filter(null, null, null, null, null, null, null, null, false, null, null));
        assertThat(rows).isNotEmpty();
        long productId = ((Number) rows.getFirst().get("productId")).longValue();
        long variantId = ((Number) rows.getFirst().get("variantId")).longValue();
        var details = catalog.search(new AdvisorCatalogService.Filter(null, null, null, null, null, null, null, null, false, null, productId));
        assertThat(details).allSatisfy(row -> assertThat(row).containsKeys("basePriceVnd", "estimatedPriceForOneVnd", "description"));
        assertThat(catalog.availability(variantId)).isNotNull(); assertThat(catalog.offers()).isNotNull();
    }

    @Test void priceBoundsAndDescendingOrderExecuteAsShopOnOracle() {
        PortalContext.set(Portal.SHOP);
        var above = catalog.search(new AdvisorCatalogService.Filter(null, null, 30000001L, null, null, null, null, null,
                false, null, null, AdvisorCatalogService.PriceSort.PRICE_DESC, 5));
        assertThat(above).isNotEmpty().allSatisfy(row ->
                assertThat(((Number) row.get("estimatedPriceForOneVnd")).longValue()).isGreaterThan(30000000L));
        assertThat(above.stream().map(row -> ((Number) row.get("estimatedPriceForOneVnd")).longValue()).toList())
                .isSortedAccordingTo(java.util.Comparator.reverseOrder());
        var highest = catalog.search(new AdvisorCatalogService.Filter(null, null, null, null, null, null, null, null,
                false, null, null, AdvisorCatalogService.PriceSort.PRICE_DESC, 1));
        assertThat(highest).hasSize(1);
        assertThat(highest.getFirst().get("variantId")).isEqualTo(above.getFirst().get("variantId"));
        var cheapest = catalog.search(new AdvisorCatalogService.Filter(null, null, null, null, null, null, null, null,
                false, null, null, AdvisorCatalogService.PriceSort.PRICE_ASC, 1));
        assertThat(((Number) highest.getFirst().get("estimatedPriceForOneVnd")).longValue())
                .isGreaterThan(((Number) cheapest.getFirst().get("estimatedPriceForOneVnd")).longValue());
    }

    private void awaitOpen(String token) throws Exception {
        long deadline = System.nanoTime() + Duration.ofSeconds(10).toNanos();
        while (System.nanoTime() < deadline) {
            if (!"WAITING".equals(chat.snapshot(token).status())) return;
            Thread.sleep(50);
        }
        fail("AI test turn did not complete before deadline");
    }
}
