package com.lapstore.chat.ai;

import static org.assertj.core.api.Assertions.*;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.json.JsonMapper;

class AdvisorReplyFormatterTest {
    private final AdvisorReplyFormatter formatter = new AdvisorReplyFormatter();

    @Test void productFactsAndSelectionOrderComeOnlyFromDatabaseRows() {
        var first = Map.<String, Object>ofEntries(Map.entry("productId", 1), Map.entry("variantId", 11), Map.entry("name", "Máy A"),
                Map.entry("variant", "16GB/512GB"), Map.entry("cpu", "CPU A"), Map.entry("ramGb", 16), Map.entry("storageGb", 512),
                Map.entry("estimatedPriceForOneVnd", 30000000), Map.entry("basePriceVnd", 32000000), Map.entry("campaignDiscountVnd", 2000000),
                Map.entry("url", "/shop/products/1"), Map.entry("branches", List.of(Map.of("branch", "Kho tổng Long Biên", "available", 1))));
        var second = Map.<String, Object>of("productId", 2, "variantId", 22, "name", "Máy B", "variant", "32GB/1TB",
                "ramGb", 32, "storageGb", 1024, "estimatedPriceForOneVnd", 40000000, "url", "/shop/products/2", "branches", List.of());
        var rendered = formatter.products(Map.of("products", List.of(first, second)), false, "none");
        assertThat(rendered.text()).contains("30.000.000đ", "32.000.000đ", "Kho tổng Long Biên", "2.000.000đ")
                .doesNotContain("8K", "DDR5", "Wi-Fi", "tặng");
        var selection = JsonMapper.builder().build().readTree(rendered.selection());
        assertThat(selection.path(0).path("variantId").asLong()).isEqualTo(11);
        assertThat(selection.path(1).path("variantId").asLong()).isEqualTo(22);
    }

    @Test void noResultsDoesNotSubstituteAnUnrelatedProduct() {
        var result = formatter.products(Map.of("products", List.of()), false, "highest");
        assertThat(result.text()).contains("chưa tìm thấy"); assertThat(result.selection()).isEqualTo("[]");
    }

    @Test void discountCapIsNotDescribedAsAGift() {
        String result = formatter.offers(Map.of("offers", List.of(Map.of("name", "Ưu đãi", "type", "PERCENT", "value", 8,
                "maxDiscountVnd", 2000000, "minOrderVnd", 0))));
        assertThat(result).contains("Giảm 8%", "tối đa 2.000.000đ").doesNotContain("tặng");
    }
}
