package com.lapstore.chat.ws;

import java.io.IOException;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionPhase;
import org.springframework.transaction.event.TransactionalEventListener;
import org.springframework.web.socket.TextMessage;
import org.springframework.web.socket.WebSocketSession;
import org.springframework.web.socket.handler.ConcurrentWebSocketSessionDecorator;

import com.lapstore.chat.event.ChatMessagePosted;
import com.lapstore.chat.event.ChatStateChanged;

/**
 * Danh sách kết nối WebSocket theo phiên chat. Tin chỉ được đẩy sau khi transaction lưu tin đã commit, nên
 * người nhận không bao giờ thấy tin chưa lưu. Một JVM, nhiều cổng (8080 khách, 8082 tư vấn) dùng chung hub này.
 */
@Component
public class ChatSocketHub {
    private static final Logger log = LoggerFactory.getLogger(ChatSocketHub.class);
    private static final int SEND_TIME_LIMIT_MS = 5_000;
    private static final int BUFFER_LIMIT = 64 * 1024;

    private final Map<Long, Set<WebSocketSession>> bySession = new ConcurrentHashMap<>();
    private final Set<WebSocketSession> inbox = ConcurrentHashMap.newKeySet();

    /** @return socket đã bọc an toàn đa luồng; dùng đối tượng này cho remove. */
    WebSocketSession addToSession(long sessionId, WebSocketSession ws) {
        WebSocketSession safe = new ConcurrentWebSocketSessionDecorator(ws, SEND_TIME_LIMIT_MS, BUFFER_LIMIT);
        bySession.computeIfAbsent(sessionId, k -> ConcurrentHashMap.newKeySet()).add(safe);
        return safe;
    }

    WebSocketSession addToInbox(WebSocketSession ws) {
        WebSocketSession safe = new ConcurrentWebSocketSessionDecorator(ws, SEND_TIME_LIMIT_MS, BUFFER_LIMIT);
        inbox.add(safe);
        return safe;
    }

    void remove(WebSocketSession safe) {
        inbox.remove(safe);
        bySession.values().forEach(set -> set.remove(safe));
        bySession.values().removeIf(Set::isEmpty);
    }

    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    void onPosted(ChatMessagePosted e) {
        String json = "{\"type\":\"message\",\"sessionId\":" + e.sessionId() + ",\"id\":" + e.id() + ",\"sender\":" + q(e.sender())
                + ",\"content\":" + q(e.content()) + ",\"time\":" + q(e.time()) + "}";
        send(bySession.get(e.sessionId()), json);
        if ("GUEST".equals(e.sender())) send(inbox, "{\"type\":\"inbox\",\"sessionId\":" + e.sessionId() + "}");
    }

    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    void onState(ChatStateChanged e) {
        send(bySession.get(e.sessionId()), "{\"type\":\"state\",\"mode\":" + q(e.mode()) + ",\"status\":" + q(e.status()) + "}");
        if ("HUMAN".equals(e.mode())) send(inbox, "{\"type\":\"inbox\",\"sessionId\":" + e.sessionId() + "}");
    }

    private void send(Set<WebSocketSession> targets, String json) {
        if (targets == null) return;
        TextMessage frame = new TextMessage(json);
        for (WebSocketSession ws : targets) {
            try {
                if (ws.isOpen()) ws.sendMessage(frame);
                else remove(ws);
            } catch (IOException | RuntimeException ex) {
                log.debug("Bỏ kết nối chat lỗi: {}", ex.toString());
                remove(ws);
            }
        }
    }

    /** Chuỗi JSON an toàn (tránh phụ thuộc phiên bản Jackson). */
    static String q(String s) {
        if (s == null) return "\"\"";
        StringBuilder b = new StringBuilder(s.length() + 2).append('"');
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '"' -> b.append("\\\"");
                case '\\' -> b.append("\\\\");
                case '\n' -> b.append("\\n");
                case '\r' -> b.append("\\r");
                case '\t' -> b.append("\\t");
                default -> {
                    if (c < 0x20) b.append(String.format("\\u%04x", (int) c));
                    else b.append(c);
                }
            }
        }
        return b.append('"').toString();
    }
}
