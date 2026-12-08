package com.lapstore.chat.ws;

import java.net.URI;

import org.springframework.web.socket.CloseStatus;
import org.springframework.web.socket.TextMessage;
import org.springframework.web.socket.WebSocketSession;
import org.springframework.web.socket.handler.TextWebSocketHandler;
import org.springframework.web.util.UriComponentsBuilder;

import com.lapstore.chat.service.ChatService;
import com.lapstore.config.Portal;
import com.lapstore.config.PortalContext;
import com.lapstore.common.exception.NotFoundException;

/**
 * Kết nối chỉ để NHẬN tin realtime; gửi tin đi qua REST (có CSRF, kiểm tra nghiệp vụ). Hai kiểu:
 * khách (/ws/chat?token=...) và nhân viên (/staff/consult/ws?session=ID hoặc ?inbox=1 — đã được
 * Spring Security chặn theo quyền PORTAL_CONSULT ngay từ bước handshake).
 */
class ChatSocketHandler extends TextWebSocketHandler {
    private static final String SAFE = "chat.safeSession";

    private final ChatSocketHub hub;
    private final ChatService chat;
    private final boolean staff;

    ChatSocketHandler(ChatSocketHub hub, ChatService chat, boolean staff) {
        this.hub = hub;
        this.chat = chat;
        this.staff = staff;
    }

    @Override
    public void afterConnectionEstablished(WebSocketSession ws) throws Exception {
        var q = UriComponentsBuilder.fromUri(uri(ws)).build().getQueryParams();
        Portal previous = PortalContext.get();
        PortalContext.set(staff ? Portal.CONSULT : Portal.SHOP);
        try {
            if (staff) {
                if (ws.getPrincipal() == null) throw new NotFoundException("unauthenticated");
                String id = q.getFirst("session");
                if (id != null) chat.validateStaffSubscription(Long.parseLong(id), ws.getPrincipal().getName());
                ws.getAttributes().put(SAFE, id != null ? hub.addToSession(Long.parseLong(id), ws) : hub.addToInbox(ws));
            } else {
                ws.getAttributes().put(SAFE, hub.addToSession(chat.sessionIdOf(q.getFirst("token")), ws));
            }
        } catch (NotFoundException | NumberFormatException | com.lapstore.common.exception.BusinessException e) {
            ws.close(CloseStatus.POLICY_VIOLATION);
        } finally {
            if (previous == null) PortalContext.clear(); else PortalContext.set(previous);
        }
    }

    @Override
    protected void handleTextMessage(WebSocketSession ws, TextMessage message) {
        // chỉ nhận; "ping" từ trình duyệt để giữ kết nối thì bỏ qua
    }

    @Override
    public void afterConnectionClosed(WebSocketSession ws, CloseStatus status) {
        Object safe = ws.getAttributes().get(SAFE);
        if (safe instanceof WebSocketSession s) hub.remove(s);
    }

    private static URI uri(WebSocketSession ws) {
        return ws.getUri() == null ? URI.create("/") : ws.getUri();
    }
}
