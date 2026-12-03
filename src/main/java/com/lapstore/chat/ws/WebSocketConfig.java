package com.lapstore.chat.ws;

import org.springframework.context.annotation.Configuration;
import org.springframework.web.socket.config.annotation.EnableWebSocket;
import org.springframework.web.socket.config.annotation.WebSocketConfigurer;
import org.springframework.web.socket.config.annotation.WebSocketHandlerRegistry;

import com.lapstore.chat.service.ChatService;

/**
 * /ws/chat dành cho khách (cổng 8080, định danh bằng token phiên chat);
 * /staff/consult/ws dành cho nhân viên tư vấn (cổng 8082, đi qua staffChain nên bắt buộc PORTAL_CONSULT).
 * Không đặt allowedOrigins: mặc định chỉ chấp nhận cùng origin.
 */
@Configuration
@EnableWebSocket
class WebSocketConfig implements WebSocketConfigurer {
    private final ChatSocketHub hub;
    private final ChatService chat;

    WebSocketConfig(ChatSocketHub hub, ChatService chat) {
        this.hub = hub;
        this.chat = chat;
    }

    @Override
    public void registerWebSocketHandlers(WebSocketHandlerRegistry registry) {
        registry.addHandler(new ChatSocketHandler(hub, chat, false), "/ws/chat");
        registry.addHandler(new ChatSocketHandler(hub, chat, true), "/staff/consult/ws");
    }
}
