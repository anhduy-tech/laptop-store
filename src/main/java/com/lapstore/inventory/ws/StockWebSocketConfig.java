package com.lapstore.inventory.ws;

import org.springframework.context.annotation.Configuration;
import org.springframework.web.socket.config.annotation.WebSocketConfigurer;
import org.springframework.web.socket.config.annotation.WebSocketHandlerRegistry;

/** Mỗi cổng nhân viên một đường dẫn để đi qua đúng bộ lọc quyền: kho (8083) và bán hàng/quầy (8081). */
@Configuration
class StockWebSocketConfig implements WebSocketConfigurer {
    private final StockLiveHub hub;

    StockWebSocketConfig(StockLiveHub hub) { this.hub = hub; }

    @Override
    public void registerWebSocketHandlers(WebSocketHandlerRegistry registry) {
        registry.addHandler(new StockSocketHandler(hub), "/staff/warehouse/ws/stock", "/staff/sales/ws/stock");
    }
}
