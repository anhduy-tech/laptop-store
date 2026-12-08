package com.lapstore.internalai;

import com.lapstore.config.Portal;
import java.util.Set;
import java.util.stream.Collectors;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;

/** Capabilities are determined by the authenticated principal AND the current portal, never by the model. */
public record InternalAiAccess(String username, Portal portal, Set<String> authorities) {
    public static InternalAiAccess of(Authentication auth, Portal portal) {
        if (auth == null || !auth.isAuthenticated() || "anonymousUser".equals(auth.getPrincipal()))
            throw new AccessDeniedException("Cần đăng nhập");
        var access = new InternalAiAccess(auth.getName(), portal,
                auth.getAuthorities().stream().map(a -> a.getAuthority()).collect(Collectors.toUnmodifiableSet()));
        String required = switch (portal) {
            case ADMIN -> "ADMIN_ACCESS";
            case SALES -> "PORTAL_SALES";
            case CONSULT -> "PORTAL_CONSULT";
            case WAREHOUSE -> "PORTAL_WAREHOUSE";
            default -> throw new AccessDeniedException("Không có trợ lý nội bộ tại cổng khách hàng");
        };
        if (!access.authorities.contains(required)) throw new AccessDeniedException("Không có quyền vào cổng này");
        return access;
    }
    public boolean admin() { return portal == Portal.ADMIN && authorities.contains("ADMIN_ACCESS"); }
    public boolean warehouse() { return admin() || portal == Portal.WAREHOUSE && authorities.contains("PORTAL_WAREHOUSE"); }
    public boolean sales() { return admin() || portal == Portal.SALES && authorities.contains("PORTAL_SALES"); }
    public boolean aftersales() { return admin() || sales() && authorities.contains("ORDER_FULFILL"); }
    public void require(String action) {
        boolean allowed = switch (action) {
            case "catalog", "product_count", "availability", "offers", "clarify", "advice", "refuse" -> true;
            case "inventory", "serials", "receipts", "transfers" -> warehouse();
            case "orders", "order_details", "customers" -> sales();
            case "warranty", "returns" -> aftersales();
            case "report", "bestsellers" -> admin();
            default -> false;
        };
        if (!allowed) throw new AccessDeniedException("Bạn không có quyền tra cứu nhóm dữ liệu này.");
    }
}
