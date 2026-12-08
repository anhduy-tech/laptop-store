package com.lapstore.chat.ai;

import com.lapstore.sales.pricing.PricingEngine;
import org.springframework.stereotype.Component;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/** Product facts are rendered from the tool result, never expanded by the language model. */
@Component
public class AdvisorReplyFormatter {
    private final JsonMapper json = JsonMapper.builder().build();
    public record Rendered(String text, String selection) {}

    public Rendered products(Object result, boolean details, String priceOrder) {
        JsonNode rows = json.valueToTree(result).path(details ? "variants" : "products");
        if (!rows.isArray() || rows.isEmpty()) return new Rendered(
                "Mình chưa tìm thấy cấu hình khớp các điều kiện bạn vừa yêu cầu. Bạn muốn nới khoảng giá hay đổi một tiêu chí nào không?", "[]");
        StringBuilder text = new StringBuilder(details ? "Đây là thông tin đúng cấu hình bạn vừa chọn:\n\n"
                : priceOrder.equals("highest") ? "Đây là cấu hình có giá cao nhất trong phạm vi bạn đang tìm:\n\n"
                : priceOrder.equals("lowest") ? "Đây là cấu hình có giá thấp nhất trong phạm vi bạn đang tìm:\n\n"
                : "Mình tìm được các lựa chọn sau:\n\n");
        int index = 0;
        for (JsonNode row : rows) {
            text.append("**"); if (rows.size() > 1) text.append(++index).append(". ");
            text.append(value(row, "name")).append(" – ").append(value(row, "variant")).append("**\n");
            text.append("- CPU: ").append(value(row, "cpu")).append('\n');
            if (!row.path("gpu").isNull() && !row.path("gpu").asText("").isBlank()) text.append("- GPU: ").append(value(row, "gpu")).append('\n');
            text.append("- RAM: ").append(row.path("ramGb").asInt()).append(" GB · SSD: ").append(row.path("storageGb").asInt()).append(" GB\n");
            text.append("- Giá hiện tại: **").append(PricingEngine.money(row.path("estimatedPriceForOneVnd").asLong())).append("**\n");
            long discount = row.path("campaignDiscountVnd").asLong();
            if (discount > 0) text.append("- Đã giảm ").append(PricingEngine.money(discount)).append(" từ giá niêm yết ")
                    .append(PricingEngine.money(row.path("basePriceVnd").asLong())).append('\n');
            boolean stocked = false;
            for (JsonNode branch : row.path("branches")) if (branch.path("available").asInt() > 0) {
                stocked = true;
                text.append("- ").append(value(branch, "branch")).append(": ").append(branch.path("available").asInt()).append(" máy\n");
            }
            if (!stocked) text.append("- Hiện chưa ghi nhận tồn khả dụng ở các chi nhánh.\n");
            if (details && row.path("warrantyMonths").asInt() > 0) text.append("- Thời hạn bảo hành theo cấu hình: ").append(row.path("warrantyMonths").asInt()).append(" tháng\n");
            if (details && !row.path("description").asText("").isBlank()) text.append("- Mô tả: ").append(value(row, "description").replaceAll("<[^>]*>", " ")).append('\n');
            text.append("- [Xem sản phẩm](").append(row.path("url").asText()).append(")\n\n");
        }
        text.append("Giá chưa gồm voucher/phí giao hàng; tồn kho được kiểm tra tại thời điểm tư vấn.");
        return new Rendered(text.toString(), json.writeValueAsString(rows));
    }

    public String offers(Object result) {
        JsonNode offers = json.valueToTree(result).path("offers");
        if (!offers.isArray() || offers.isEmpty()) return "Hiện mình chưa thấy chương trình khuyến mãi đang có hiệu lực trong dữ liệu cửa hàng.";
        StringBuilder text = new StringBuilder("Các chương trình đang có hiệu lực:\n\n");
        for (JsonNode offer : offers) {
            text.append("**").append(value(offer, "name")).append("**\n- ");
            String type = offer.path("type").asText(); long amount = offer.path("value").asLong();
            text.append(type.equals("PERCENT") ? "Giảm " + amount + "%" : type.equals("FIXED_PRICE") ? "Đồng giá " + PricingEngine.money(amount) : "Giảm " + PricingEngine.money(amount));
            if (offer.path("maxDiscountVnd").asLong() > 0) text.append(", tối đa ").append(PricingEngine.money(offer.path("maxDiscountVnd").asLong()));
            if (offer.path("minOrderVnd").asLong() > 0) text.append("; đơn từ ").append(PricingEngine.money(offer.path("minOrderVnd").asLong()));
            text.append(".\n- Áp dụng theo phạm vi sản phẩm của chương trình; tổng giảm được kiểm tra lại khi chọn máy/checkout.\n\n");
        }
        return text.toString().trim();
    }

    private static String value(JsonNode row, String name) { return row.path(name).asText("").replace('\n', ' ').replace('\r', ' ').replace("**", ""); }
}
