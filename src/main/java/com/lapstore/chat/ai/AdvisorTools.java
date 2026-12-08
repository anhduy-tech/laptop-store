package com.lapstore.chat.ai;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import com.lapstore.chat.service.AdvisorCatalogService;
import com.lapstore.chat.service.AdvisorCatalogService.Filter;
import com.lapstore.chat.service.AdvisorCatalogService.PriceSort;
import org.springframework.stereotype.Component;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

@Component
public class AdvisorTools {
    private final AdvisorCatalogService catalog;
    private final JsonMapper json = JsonMapper.builder().build();
    public AdvisorTools(AdvisorCatalogService catalog) { this.catalog = catalog; }

    public List<Map<String, Object>> definitions() {
        Map<String, Object> filters = new LinkedHashMap<>();
        for (String name : List.of("query", "brand", "cpu", "gpu")) filters.put(name, Map.of("type", "string", "maxLength", 80));
        filters.put("minPrice", Map.of("type", "integer", "minimum", 0, "maximum", 1000000000,
                "description", "Giá bán tối thiểu (đồng), gồm biên. Nếu khách muốn lớn hơn nghiêm ngặt, tăng cận một đồng. Bỏ qua nếu không có cận dưới."));
        filters.put("maxPrice", Map.of("type", "integer", "minimum", 0, "maximum", 1000000000,
                "description", "Giá bán tối đa (đồng), gồm biên. Nếu khách muốn nhỏ hơn nghiêm ngặt, giảm cận một đồng. Bỏ qua nếu không có cận trên."));
        filters.put("sort", Map.of("type", "string", "enum", List.of("price_asc", "price_desc"),
                "description", "price_desc cho đắt nhất/giá cao nhất; price_asc cho rẻ nhất. Sắp trước khi lấy kết quả."));
        filters.put("limit", number(1, 5));
        filters.put("ramGb", number(1, 1024)); filters.put("storageGb", number(1, 65536));
        filters.put("inStock", Map.of("type", "boolean", "default", false,
                "description", "true chỉ khi cần giới hạn máy còn hàng. false tìm toàn bộ máy đang được niêm yết, kể cả tạm hết hàng."));
        return List.of(
            definition("searchLaptops", "Tìm cấu hình đang bán, lọc và xếp theo giá sau campaign cho 1 máy, chưa voucher/phí ship. "
                    + "Giới hạn/thứ tự/phạm vi do bạn suy ra từ ý khách trong hội thoại, không yêu cầu khách nhập tham số. "
                    + "query chỉ là tên/SKU, không đưa cả câu hỏi hoặc nhu cầu như 'học lập trình' vào query. Dùng tham số có cấu trúc.", filters, List.of()),
            definition("getLaptopDetails", "Thông số và giá mới nhất. Dùng productId đã tra cứu; thêm variantId để lấy đúng cấu hình đã nói tới, tránh nhầm sang bản rẻ hơn cùng tên.",
                    Map.of("productId", number(1, Long.MAX_VALUE), "variantId", number(1, Long.MAX_VALUE)), List.of("productId")),
            definition("getAvailability", "Tồn khả dụng hiện tại theo chi nhánh của một variantId đã tra cứu.",
                    Map.of("variantId", number(1, Long.MAX_VALUE)), List.of("variantId")),
            definition("getCurrentOffers", "Khuyến mãi đang có hiệu lực kèm điều kiện và phạm vi. Không bao gồm voucher cá nhân.", Map.of(), List.of()),
            definition("handoffToStaff", "Chuyển cùng phiên và lịch sử sang nhân viên khi khách yêu cầu hoặc cần hỗ trợ ngoài phạm vi.", Map.of(), List.of()));
    }

    public Object execute(String name, String arguments) {
        JsonNode a = parse(arguments);
        return switch (name) {
            case "searchLaptops" -> {
                checkKeys(a, Set.of("query", "brand", "cpu", "gpu", "minPrice", "maxPrice", "ramGb", "storageGb", "inStock", "sort", "limit"));
                Long min = integer(a, "minPrice", 0, 1000000000, false);
                Long max = integer(a, "maxPrice", 0, 1000000000, false);
                if (min != null && max != null && min > max) throw new IllegalArgumentException("Khoảng giá không hợp lệ");
                boolean inStock = false;
                if (a.has("inStock")) {
                    if (!a.get("inStock").isBoolean()) throw new IllegalArgumentException("inStock phải là boolean");
                    inStock = a.get("inStock").asBoolean();
                }
                String sort = text(a, "sort");
                if (sort != null && !Set.of("price_asc", "price_desc").contains(sort)) throw new IllegalArgumentException("Thứ tự giá không hợp lệ");
                Long limit = integer(a, "limit", 1, 5, false);
                var rows = catalog.search(new Filter(text(a, "query"), text(a, "brand"), min, max,
                        text(a, "cpu"), text(a, "gpu"), small(a, "ramGb", 1024), small(a, "storageGb", 65536), inStock, null, null,
                        "price_desc".equals(sort) ? PriceSort.PRICE_DESC : PriceSort.PRICE_ASC, limit == null ? 5 : limit.intValue()));
                yield Map.of("products", rows, "currency", "VND", "sort", sort == null ? "price_asc" : sort,
                        "note", "Kết quả đã lọc và xếp theo estimatedPriceForOneVnd sau campaign, chưa voucher/phí giao hàng. Không có kết quả thì không thay bằng máy ngoài khoảng giá.");
            }
            case "getLaptopDetails" -> {
                checkKeys(a, Set.of("productId", "variantId"));
                long id = integer(a, "productId", 1, Long.MAX_VALUE, true);
                Long variantId = integer(a, "variantId", 1, Long.MAX_VALUE, false);
                yield Map.of("variants", catalog.search(new Filter(null, null, null, null, null, null, null, null, false, variantId, id)));
            }
            case "getAvailability" -> {
                checkKeys(a, Set.of("variantId"));
                yield Map.of("branches", catalog.availability(integer(a, "variantId", 1, Long.MAX_VALUE, true)));
            }
            case "getCurrentOffers" -> { checkKeys(a, Set.of()); yield Map.of("offers", catalog.offers()); }
            case "handoffToStaff" -> { checkKeys(a, Set.of()); yield Map.of("handoff", true); }
            default -> throw new IllegalArgumentException("Công cụ không được phép");
        };
    }

    public JsonNode parse(String arguments) {
        if (arguments == null || arguments.length() > 4000) throw new IllegalArgumentException("Tham số quá dài");
        JsonNode a;
        try { a = json.readTree(arguments); } catch (RuntimeException e) { throw new IllegalArgumentException("Tham số phải là JSON object"); }
        if (a == null || !a.isObject()) throw new IllegalArgumentException("Tham số phải là JSON object");
        return a;
    }

    private static void checkKeys(JsonNode a, Set<String> allowed) {
        for (var entry : a.properties()) if (!allowed.contains(entry.getKey()))
            throw new IllegalArgumentException("Tham số không được phép");
    }

    private static Long integer(JsonNode a, String field, long min, long max, boolean required) {
        if (!a.has(field)) {
            if (required) throw new IllegalArgumentException("Thiếu " + field);
            return null;
        }
        JsonNode v = a.get(field);
        if (!v.isIntegralNumber() || !v.canConvertToLong() || v.asLong() < min || v.asLong() > max)
            throw new IllegalArgumentException("Giá trị " + field + " không hợp lệ");
        return v.asLong();
    }

    private static Integer small(JsonNode a, String key, int max) {
        Long n = integer(a, key, 1, max, false); return n == null ? null : n.intValue();
    }

    private static String text(JsonNode a, String key) {
        if (!a.has(key)) return null;
        JsonNode value = a.get(key);
        if (!value.isString() || value.asText().length() > 80) throw new IllegalArgumentException("Giá trị " + key + " không hợp lệ");
        String s = value.asText().trim(); return s.isEmpty() ? null : s;
    }

    private static Map<String, Object> number(long min, long max) { return Map.of("type", "integer", "minimum", min, "maximum", max); }
    private static Map<String, Object> definition(String name, String description, Map<String, Object> properties, List<String> required) {
        return Map.of("type", "function", "function", Map.of("name", name, "description", description,
                "parameters", Map.of("type", "object", "properties", properties, "required", required, "additionalProperties", false)));
    }
}
