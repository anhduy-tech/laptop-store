package com.lapstore.config;

import java.io.IOException;
import java.time.Clock;
import java.util.LinkedHashMap;
import java.util.Map;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

/** Bounded in-process abuse limits for anonymous chat. Do not trust spoofable forwarded headers. */
@Component
@Order(10)
public class ChatRateLimitFilter extends OncePerRequestFilter {
    private final Clock clock;
    private final Map<String, Window> windows = new LinkedHashMap<>();
    private record Window(long until, int count) {}
    @org.springframework.beans.factory.annotation.Autowired
    public ChatRateLimitFilter() { this(Clock.systemUTC()); }
    ChatRateLimitFilter(Clock clock) { this.clock = clock; }

    @Override protected void doFilterInternal(HttpServletRequest req, HttpServletResponse res, FilterChain chain)
            throws ServletException, IOException {
        String path = req.getRequestURI();
        boolean start = "/shop/chat/start".equals(path);
        boolean limited = start || "/shop/chat/send".equals(path) || "/shop/chat/handoff".equals(path) || "/shop/chat/end".equals(path);
        if ("POST".equals(req.getMethod()) && limited && !allow(req.getRemoteAddr() + ":" + (start ? "start" : "send"), start)) {
            res.setStatus(429); res.setHeader("Retry-After", start ? "600" : "60");
            res.setContentType("application/json;charset=UTF-8");
            res.getWriter().write("{\"message\":\"Bạn gửi yêu cầu quá nhanh. Vui lòng chờ rồi thử lại.\"}");
            return;
        }
        chain.doFilter(req, res);
    }

    synchronized boolean allow(String key, boolean start) {
        long now = clock.millis();
        Window current = windows.get(key);
        if (current != null && now < current.until() && current.count() >= (start ? 5 : 20)) return false;
        if (current == null || now >= current.until()) {
            if (windows.size() >= 10000) windows.entrySet().removeIf(e -> e.getValue().until() <= now);
            if (windows.size() >= 10000 && current == null) return false;
            current = new Window(now + (start ? 600000 : 60000), 0);
        }
        windows.put(key, new Window(current.until(), current.count() + 1));
        return true;
    }
}
