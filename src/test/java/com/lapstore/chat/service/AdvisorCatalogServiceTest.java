package com.lapstore.chat.service;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import com.lapstore.catalog.domain.Brand;
import com.lapstore.catalog.domain.Category;
import com.lapstore.catalog.domain.Color;
import com.lapstore.catalog.domain.Product;
import com.lapstore.catalog.domain.ProductVariant;
import com.lapstore.chat.service.AdvisorCatalogService.Filter;
import com.lapstore.chat.service.AdvisorCatalogService.PriceSort;
import com.lapstore.inventory.domain.InventoryBalance;
import com.lapstore.sales.pricing.PricingEngine.CampaignRule;
import com.lapstore.sales.pricing.PricingEngine.Scope;
import com.lapstore.sales.service.PricingService;
import jakarta.persistence.EntityManager;
import jakarta.persistence.TypedQuery;
import java.math.BigDecimal;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;

class AdvisorCatalogServiceTest {
    private final EntityManager em = mock(EntityManager.class);
    private final PricingService pricing = mock(PricingService.class);
    private final AdvisorCatalogService catalog = new AdvisorCatalogService(em, pricing);
    @SuppressWarnings("unchecked") private final TypedQuery<Object[]> query = mock(TypedQuery.class, RETURNS_SELF);
    private final List<Object[]> fixture = List.of(row(1, "Cheap", 15000000), row(2, "Mid", 35000000), row(3, "ProArt", 62990000));

    @BeforeEach @SuppressWarnings("unchecked") void setup() {
        when(em.createQuery(anyString(), eq(Object[].class))).thenReturn(query);
        when(query.getResultStream()).thenAnswer(i -> fixture.stream());
        TypedQuery<InventoryBalance> stock = mock(TypedQuery.class, RETURNS_SELF);
        when(stock.getResultList()).thenReturn(List.of());
        when(em.createQuery(anyString(), eq(InventoryBalance.class))).thenReturn(stock);
        when(pricing.runningCampaigns(any())).thenReturn(List.of());
    }

    @Test void mostExpensiveIsNotTruncatedToCheapRows() {
        var result = catalog.search(filter(null, null, PriceSort.PRICE_DESC, 1));
        assertThat(result).hasSize(1); assertThat(result.getFirst().get("name")).isEqualTo("ProArt");
        assertThat(result.getFirst().get("estimatedPriceForOneVnd")).isEqualTo(62990000L);
        var ascending = catalog.search(filter(null, null, PriceSort.PRICE_ASC, 1));
        assertThat(ascending.getFirst().get("name")).isEqualTo("Cheap");
    }

    @Test void overThirtyMillionNeverIncludesFifteenMillion() {
        var result = catalog.search(filter(30000001L, null, PriceSort.PRICE_ASC, 5));
        assertThat(result).extracting(r -> r.get("name")).containsExactly("Mid", "ProArt");
    }

    @Test void filtersAndRanksAfterCampaignsBeforeTakingLimit() {
        // 62.99m machine discounted to 25m: neither the most expensive nor eligible for >30m.
        when(pricing.runningCampaigns(any())).thenReturn(List.of(new CampaignRule(1, "PROMO", "Promo", "FIXED_PRICE", 25000000,
                null, 0, 0, false, List.of(new Scope("VARIANT", 3L, false)))));
        var mostExpensive = catalog.search(filter(null, null, PriceSort.PRICE_DESC, 1));
        assertThat(mostExpensive.getFirst().get("name")).isEqualTo("Mid");
        var overThirty = catalog.search(filter(30000001L, null, PriceSort.PRICE_DESC, 5));
        assertThat(overThirty).extracting(r -> r.get("name")).containsExactly("Mid");
        var underThirty = catalog.search(filter(null, 30000000L, PriceSort.PRICE_DESC, 5));
        assertThat(underThirty).extracting(r -> r.get("name")).containsExactly("ProArt", "Cheap");
        assertThat(underThirty.getFirst().get("campaignDiscountVnd")).isEqualTo(37990000L);
        assertThat(underThirty.getFirst().get("campaignNote").toString()).contains("giảm", "không phải quà tặng");
        verify(query, never()).setMaxResults(anyInt());
    }

    private static Filter filter(Long min, Long max, PriceSort sort, int limit) {
        return new Filter(null, null, min, max, null, null, null, null, false, null, null, sort, limit);
    }
    private static Object[] row(long id, String name, long price) {
        Brand brand = new Brand(); brand.setName("Brand"); ReflectionTestUtils.setField(brand, "id", 1L);
        Category category = new Category(); ReflectionTestUtils.setField(category, "id", 1L);
        Color color = new Color(); color.setName("Black");
        Product p = new Product(); p.setName(name); p.setBrand(brand); p.setCategory(category); ReflectionTestUtils.setField(p, "id", id);
        ProductVariant v = new ProductVariant(); v.setProduct(p); v.setSku(name); v.setVariantName(name); v.setColor(color);
        v.setCpu("CPU"); v.setRamGb(16); v.setStorageGb(512); ReflectionTestUtils.setField(v, "id", id);
        return new Object[] {v, BigDecimal.valueOf(price)};
    }
}
