package com.lapstore.config;

import java.io.IOException;

import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * Xác định cổng theo cổng TCP mà yêu cầu đi vào (8080 shop, 8081 bán hàng, 8082 tư vấn,
 * 8083 kho, 8084 quản trị) và ghi vào PortalContext trước khi Spring Security chạy,
 * để cả bước đăng nhập cũng dùng đúng tài khoản DB của cổng đó.
 */
@Component
@Order(Ordered.HIGHEST_PRECEDENCE)
@ConditionalOnProperty(prefix = "app.db.routing", name = "enabled", havingValue = "true")
public class PortalContextFilter extends OncePerRequestFilter {

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response,
                                    FilterChain chain) throws ServletException, IOException {
        Portal.byPort(request.getLocalPort()).ifPresent(PortalContext::set);
        try {
            chain.doFilter(request, response);
        } finally {
            PortalContext.clear();
        }
    }
}
