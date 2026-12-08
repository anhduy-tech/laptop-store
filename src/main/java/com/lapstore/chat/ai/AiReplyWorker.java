package com.lapstore.chat.ai;

import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.RejectedExecutionException;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.TimeUnit;
import java.util.function.Supplier;
import com.lapstore.chat.event.AiReplyRequested;
import com.lapstore.chat.service.AiConversationStore;
import com.lapstore.config.Portal;
import com.lapstore.config.PortalContext;
import jakarta.annotation.PreDestroy;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionPhase;
import org.springframework.transaction.event.TransactionalEventListener;
import tools.jackson.databind.json.JsonMapper;

/** Semantic interpretation -> constrained database lookup -> fact-grounded product response. */
@Component
public class AiReplyWorker {
    private static final Logger log = LoggerFactory.getLogger(AiReplyWorker.class);
    private final ChatAiProperties config;
    private final AdvisorPlanner planner;
    private final AdvisorTools tools;
    private final AiConversationStore store;
    private final AdvisorReplyFormatter formatter;
    private final JsonMapper json = JsonMapper.builder().build();
    private final ThreadPoolExecutor executor;

    public AiReplyWorker(ChatAiProperties config, AdvisorPlanner planner, AdvisorTools tools,
                         AiConversationStore store, AdvisorReplyFormatter formatter) {
        this.config = config; this.planner = planner; this.tools = tools; this.store = store; this.formatter = formatter;
        int workers = Math.clamp(config.workers(), 1, 4);
        executor = new ThreadPoolExecutor(workers, workers, 0, TimeUnit.SECONDS,
                new ArrayBlockingQueue<>(Math.clamp(config.queueCapacity(), 1, 32)),
                Thread.ofPlatform().daemon().name("chat-ai-", 0).factory(), new ThreadPoolExecutor.AbortPolicy());
    }

    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    public void requested(AiReplyRequested request) {
        long deadline = System.nanoTime() + Duration.ofSeconds(Math.clamp(config.turnTimeoutSeconds(), 10, 180)).toNanos();
        try { executor.execute(() -> withConsult(() -> process(request, deadline))); }
        catch (RejectedExecutionException e) { withConsult(() -> store.fallback(request.sessionId(), request.messageId())); }
    }

    void process(AiReplyRequested request, long deadline) {
        long sessionId = request.sessionId(), messageId = request.messageId(), started = System.nanoTime();
        try {
            if (!config.available()) { store.fallback(sessionId, messageId); return; }
            List<Map<String, Object>> history = store.context(sessionId, messageId);
            if (history.isEmpty()) return;
            if (System.nanoTime() >= deadline) throw new IllegalStateException("Turn deadline");
            String selection = store.selectionContext(sessionId);
            if (selection == null) selection = "[]";
            String previousRequest = store.requirementsContext(sessionId);
            AdvisorPlanner.Plan plan = planner.resolve(history, selection, previousRequest == null ? "{}" : previousRequest, deadline);
            store.toolLog(sessionId, messageId, "resolveCustomerRequest", plan.json(), true, elapsed(started), "action=" + plan.action());
            if (!store.isPending(sessionId, messageId)) return;
            if (System.nanoTime() >= deadline) throw new IllegalStateException("Turn deadline");
            if (plan.action().equals("handoff")) { store.handoff(sessionId, messageId); return; }
            if (plan.action().equals("clarify") || plan.action().equals("advice")) {
                store.complete(sessionId, messageId, plan.message()); return;
            }
            String tool, arguments;
            if (plan.action().equals("details")) {
                var cards = json.readTree(selection);
                if (!cards.isArray() || plan.selectionIndex() > cards.size()) {
                    store.complete(sessionId, messageId, "Mình cần xác nhận lại chiếc máy bạn đang nhắc tới. Bạn cho mình tên máy hoặc chọn lại một máy để mình lấy đúng cấu hình nhé?");
                    return;
                }
                var card = cards.get(plan.selectionIndex() - 1);
                tool = "getLaptopDetails";
                arguments = json.writeValueAsString(Map.of("productId", card.path("productId").asLong(), "variantId", card.path("variantId").asLong()));
            } else if (plan.action().equals("offers")) { tool = "getCurrentOffers"; arguments = "{}"; }
            else { tool = "searchLaptops"; arguments = plan.searchArguments(); }
            long lookupStarted = System.nanoTime();
            Object result = withShop(() -> tools.execute(tool, arguments));
            store.toolLog(sessionId, messageId, tool, arguments, true, elapsed(lookupStarted), "Lookup complete");
            if (System.nanoTime() >= deadline) throw new IllegalStateException("Turn deadline");
            if (tool.equals("getCurrentOffers")) store.complete(sessionId, messageId, formatter.offers(result));
            else {
                var reply = formatter.products(result, tool.equals("getLaptopDetails"), plan.priceOrder());
                store.completeWithSelection(sessionId, messageId, reply.text(), reply.selection());
            }
        } catch (RuntimeException e) {
            log.warn("AI turn failed: session={}, message={}, category={}", sessionId, messageId, e.getClass().getSimpleName());
            try { store.toolLog(sessionId, messageId, "ai_turn", "{}", false, elapsed(started), "category=" + e.getClass().getSimpleName()); }
            catch (RuntimeException ignored) { /* Recovery must remain available if telemetry fails. */ }
            store.fallback(sessionId, messageId);
        }
    }

    @Scheduled(fixedDelay = 60000, initialDelay = 30000)
    public void recover() {
        try { withConsult(store::recoverExpired); }
        catch (RuntimeException e) { log.warn("AI recovery failed: {}", e.getClass().getSimpleName()); }
    }
    static void withConsult(Runnable action) {
        Portal previous = PortalContext.get(); PortalContext.set(Portal.CONSULT);
        try { action.run(); } finally { if (previous == null) PortalContext.clear(); else PortalContext.set(previous); }
    }
    static <T> T withShop(Supplier<T> action) {
        Portal previous = PortalContext.get(); PortalContext.set(Portal.SHOP);
        try { return action.get(); } finally { if (previous == null) PortalContext.clear(); else PortalContext.set(previous); }
    }
    private static int elapsed(long started) { return (int) Math.min(Integer.MAX_VALUE, (System.nanoTime() - started) / 1000000); }
    @PreDestroy public void shutdown() { executor.shutdownNow(); }
}
