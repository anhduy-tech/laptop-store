package com.lapstore.inventory.ws;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicBoolean;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionPhase;
import org.springframework.transaction.event.TransactionalEventListener;
import org.springframework.web.socket.TextMessage;
import org.springframework.web.socket.WebSocketSession;
import org.springframework.web.socket.handler.ConcurrentWebSocketSessionDecorator;

import com.lapstore.inventory.event.StockChanged;

import jakarta.annotation.PreDestroy;

/**
 * Đẩy số tồn/giữ mới tới các màn hình nhân viên đang mở. Nghe StockChanged sau khi transaction commit
 * (không bao giờ đẩy số chưa lưu), gom các thay đổi cùng (biến thể, chi nhánh) trong 150 ms thành một lần đọc,
 * đọc số thật từ CSDL ở luồng nền nên không làm chậm thao tác bán/giữ máy. Không có ai kết nối thì không đọc gì.
 */
@Component
public class StockLiveHub {
    private static final Logger log = LoggerFactory.getLogger(StockLiveHub.class);
    private static final long COALESCE_MS = 150;

    private record Key(long variantId, long branchId) {}

    private final Set<WebSocketSession> sessions = ConcurrentHashMap.newKeySet();
    private final Set<Key> pending = ConcurrentHashMap.newKeySet();
    private final AtomicBoolean scheduled = new AtomicBoolean();
    private final ScheduledExecutorService worker = Executors.newSingleThreadScheduledExecutor(r -> {
        Thread t = new Thread(r, "stock-live");
        t.setDaemon(true);
        return t;
    });
    private final StockLevelReader reader;

    StockLiveHub(StockLevelReader reader) { this.reader = reader; }

    WebSocketSession add(WebSocketSession ws) {
        WebSocketSession safe = new ConcurrentWebSocketSessionDecorator(ws, 5_000, 64 * 1024);
        sessions.add(safe);
        return safe;
    }

    void remove(WebSocketSession safe) { sessions.remove(safe); }

    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT, fallbackExecution = true)
    void onChanged(StockChanged e) {
        if (sessions.isEmpty() || e.variantId() == null || e.branchId() == null) return;
        pending.add(new Key(e.variantId(), e.branchId()));
        if (scheduled.compareAndSet(false, true)) worker.schedule(this::flush, COALESCE_MS, TimeUnit.MILLISECONDS);
    }

    private void flush() {
        scheduled.set(false);
        List<Key> batch = new ArrayList<>(pending);
        pending.removeAll(batch);
        for (Key k : batch) {
            try {
                broadcast(json(reader.read(k.variantId(), k.branchId())));
            } catch (RuntimeException ex) {
                log.warn("Không đọc được tồn kho để đẩy realtime ({}): {}", k, ex.toString());
            }
        }
    }

    private void broadcast(String json) {
        TextMessage frame = new TextMessage(json);
        for (WebSocketSession ws : sessions) {
            try {
                if (ws.isOpen()) ws.sendMessage(frame);
                else sessions.remove(ws);
            } catch (IOException | RuntimeException ex) {
                sessions.remove(ws);
            }
        }
    }

    static String json(StockLevelReader.Level l) {
        return "{\"type\":\"stock\",\"variantId\":" + l.variantId() + ",\"branchId\":" + l.branchId()
                + ",\"onHand\":" + l.onHand() + ",\"held\":" + l.held() + ",\"available\":" + l.available()
                + ",\"totalOnHand\":" + l.totalOnHand() + ",\"totalHeld\":" + l.totalHeld() + "}";
    }

    @PreDestroy
    void shutdown() { worker.shutdownNow(); }
}
