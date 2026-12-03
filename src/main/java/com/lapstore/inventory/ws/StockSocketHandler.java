package com.lapstore.inventory.ws;

import org.springframework.web.socket.CloseStatus;
import org.springframework.web.socket.TextMessage;
import org.springframework.web.socket.WebSocketSession;
import org.springframework.web.socket.handler.TextWebSocketHandler;

/** Kết nối chỉ để nhận số tồn/giữ mới. Quyền do Spring Security kiểm tra ngay lúc handshake (PORTAL_WAREHOUSE / PORTAL_SALES). */
class StockSocketHandler extends TextWebSocketHandler {
    private static final String SAFE = "stock.safeSession";

    private final StockLiveHub hub;

    StockSocketHandler(StockLiveHub hub) { this.hub = hub; }

    @Override
    public void afterConnectionEstablished(WebSocketSession ws) throws Exception {
        if (ws.getPrincipal() == null) {
            ws.close(CloseStatus.POLICY_VIOLATION);
            return;
        }
        ws.getAttributes().put(SAFE, hub.add(ws));
    }

    @Override
    protected void handleTextMessage(WebSocketSession ws, TextMessage message) {
        // chỉ nhận; tin từ trình duyệt (nếu có) được bỏ qua
    }

    @Override
    public void afterConnectionClosed(WebSocketSession ws, CloseStatus status) {
        if (ws.getAttributes().get(SAFE) instanceof WebSocketSession s) hub.remove(s);
    }
}
