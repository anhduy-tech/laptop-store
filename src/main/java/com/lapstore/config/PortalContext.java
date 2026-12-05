package com.lapstore.config;

/**
 * Cổng (Portal) đang xử lý yêu cầu hiện tại, dùng để chọn tài khoản DB tương ứng.
 * Chỉ có hiệu lực khi bật app.db.routing.enabled=true.
 */
public final class PortalContext {

    private static final ThreadLocal<Portal> CURRENT = new ThreadLocal<>();

    private PortalContext() {
    }

    public static void set(Portal portal) {
        CURRENT.set(portal);
    }

    public static Portal get() {
        return CURRENT.get();
    }

    public static void clear() {
        CURRENT.remove();
    }
}
