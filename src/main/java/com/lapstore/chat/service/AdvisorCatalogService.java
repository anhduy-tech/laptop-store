package com.lapstore.chat.service;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Comparator;
import com.lapstore.catalog.domain.ProductVariant;
import com.lapstore.inventory.domain.InventoryBalance;
import com.lapstore.sales.domain.Campaign;
import com.lapstore.sales.pricing.PricingEngine;
import com.lapstore.sales.pricing.PricingEngine.CampaignRule;
import com.lapstore.sales.service.PricingService;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Public catalog projections only. All model arguments are bound values, never SQL fragments. */
@Service
@Transactional(readOnly = true)
public class AdvisorCatalogService {
    private final EntityManager em;
    private final PricingService pricing;
    public AdvisorCatalogService(EntityManager em, PricingService pricing) { this.em = em; this.pricing = pricing; }

    public enum PriceSort { PRICE_ASC, PRICE_DESC }
    public record Filter(String query, String brand, Long minPrice, Long maxPrice, String cpu, String gpu,
                         Integer ramGb, Integer storageGb, boolean inStock, Long variantId, Long productId,
                         PriceSort sort, int limit) {
        public Filter {
            sort = sort == null ? PriceSort.PRICE_ASC : sort;
            if (limit < 1 || limit > 5) throw new IllegalArgumentException("Giới hạn kết quả từ 1 đến 5");
        }
        public Filter(String query, String brand, Long minPrice, Long maxPrice, String cpu, String gpu,
                      Integer ramGb, Integer storageGb, boolean inStock, Long variantId, Long productId) {
            this(query, brand, minPrice, maxPrice, cpu, gpu, ramGb, storageGb, inStock, variantId, productId, PriceSort.PRICE_ASC, 5);
        }
    }
    private record Candidate(ProductVariant variant, long basePrice, PricingEngine.Result calculation) {
        long sellingPrice() { return basePrice - calculation.campaignDiscount(); }
    }

    public List<Map<String, Object>> search(Filter filter) {
        StringBuilder jpql = new StringBuilder("""
            select v, ph.price from ProductVariant v
            join fetch v.product p join fetch p.brand join fetch p.category join fetch v.color
            join PriceHistory ph on ph.variant = v
            where v.status = 'ACTIVE' and p.status = 'ACTIVE' and p.deletedAt is null
              and ph.status = 'APPROVED' and ph.effectiveFrom <= :now
              and (ph.effectiveTo is null or ph.effectiveTo > :now)
              and not exists (select newer.id from PriceHistory newer where newer.variant = v
                and newer.status = 'APPROVED' and newer.effectiveFrom <= :now
                and (newer.effectiveTo is null or newer.effectiveTo > :now)
                and (newer.effectiveFrom > ph.effectiveFrom or
                    (newer.effectiveFrom = ph.effectiveFrom and newer.id > ph.id)))
            """);
        Instant now = Instant.now();
        List<CampaignRule> rules = pricing.runningCampaigns(now);
        Map<String, Object> params = new LinkedHashMap<>(); params.put("now", now);
        if (filter.query() != null) {
            jpql.append(" and (lower(p.name) like :q or lower(v.sku) like :q or lower(v.variantName) like :q)");
            params.put("q", like(filter.query()));
        }
        if (filter.brand() != null) { jpql.append(" and lower(p.brand.name) like :brand"); params.put("brand", like(filter.brand())); }
        if (filter.cpu() != null) { jpql.append(" and lower(v.cpu) like :cpu"); params.put("cpu", like(filter.cpu())); }
        if (filter.gpu() != null) { jpql.append(" and lower(v.gpu) like :gpu"); params.put("gpu", like(filter.gpu())); }
        if (filter.minPrice() != null) { jpql.append(" and ph.price >= :min"); params.put("min", filter.minPrice()); }
        // A promotion can move a higher base price into the customer's budget.
        if (filter.maxPrice() != null && rules.isEmpty()) { jpql.append(" and ph.price <= :max"); params.put("max", filter.maxPrice()); }
        if (filter.ramGb() != null) { jpql.append(" and v.ramGb >= :ram"); params.put("ram", filter.ramGb()); }
        if (filter.storageGb() != null) { jpql.append(" and v.storageGb >= :ssd"); params.put("ssd", filter.storageGb()); }
        if (filter.variantId() != null) { jpql.append(" and v.id = :variant"); params.put("variant", filter.variantId()); }
        if (filter.productId() != null) { jpql.append(" and p.id = :product"); params.put("product", filter.productId()); }
        if (filter.inStock()) jpql.append(" and exists (select b.id from InventoryBalance b where b.variant = v and b.branch.active = true and b.onHand > b.heldQty)");
        jpql.append(filter.sort() == PriceSort.PRICE_DESC ? " order by ph.price desc, v.id" : " order by ph.price asc, v.id");
        var query = em.createQuery(jpql.toString(), Object[].class);
        // Without campaigns, SQL ordering and bounds already equal the final selling price.
        if (rules.isEmpty()) query.setMaxResults(filter.limit());
        params.forEach(query::setParameter);
        Comparator<Candidate> ranking = Comparator.comparingLong(Candidate::sellingPrice);
        if (filter.sort() == PriceSort.PRICE_DESC) ranking = ranking.reversed();
        ranking = ranking.thenComparing(c -> c.variant().getId());
        // Keep only the best K while scanning: never truncate cheap rows before ranking after discounts.
        var best = new java.util.PriorityQueue<Candidate>(filter.limit(), ranking.reversed());
        try (var rows = query.getResultStream()) {
            rows.forEach(row -> {
                ProductVariant v = (ProductVariant) row[0];
                long price = ((BigDecimal) row[1]).longValue();
                var p = v.getProduct();
                var calculation = PricingEngine.price(List.of(new PricingEngine.Line(v.getId(), v.getId(), p.getId(),
                        p.getBrand().getId(), p.getCategory().getId(), price, 1)), rules);
                Candidate candidate = new Candidate(v, price, calculation);
                if ((filter.minPrice() == null || candidate.sellingPrice() >= filter.minPrice())
                        && (filter.maxPrice() == null || candidate.sellingPrice() <= filter.maxPrice())) {
                    best.add(candidate);
                    if (best.size() > filter.limit()) best.poll();
                }
            });
        }
        List<Map<String, Object>> out = new ArrayList<>();
        for (Candidate candidate : best.stream().sorted(ranking).toList()) {
            ProductVariant v = candidate.variant();
            long price = candidate.basePrice();
            var p = v.getProduct();
            var calculation = candidate.calculation();
            Map<String, Object> card = new LinkedHashMap<>();
            card.put("productId", p.getId()); card.put("variantId", v.getId()); card.put("name", p.getName());
            card.put("variant", v.getVariantName()); card.put("sku", v.getSku()); card.put("brand", p.getBrand().getName());
            card.put("cpu", v.getCpu()); card.put("gpu", v.getGpu()); card.put("ramGb", v.getRamGb());
            card.put("storageGb", v.getStorageGb()); card.put("color", v.getColor().getName());
            card.put("basePriceVnd", price); card.put("estimatedPriceForOneVnd", price - calculation.campaignDiscount());
            card.put("campaignDiscountVnd", calculation.campaignDiscount());
            card.put("campaignNote", calculation.campaignDiscount() > 0
                    ? "Đã giảm " + PricingEngine.money(calculation.campaignDiscount()) + " so với giá niêm yết; đây là giảm giá, không phải quà tặng."
                    : "Chưa có khoản giảm campaign cho cấu hình này.");
            card.put("warrantyMonths", v.getWarrantyMonths());
            card.put("branches", stock(v.getId())); card.put("url", "/shop/products/" + p.getId());
            if (filter.productId() != null || filter.variantId() != null) {
                String description = p.getDescription();
                card.put("description", description == null ? "" : description.substring(0, Math.min(1200, description.length())));
            }
            out.add(card);
        }
        return out;
    }

    public List<Map<String, Object>> availability(long variantId) {
        // Reuse visibility and effective-price checks before returning stock for an arbitrary ID.
        var visible = search(new Filter(null, null, null, null, null, null, null, null, false, variantId, null));
        if (visible.isEmpty()) return List.of();
        return stock(variantId);
    }

    private List<Map<String, Object>> stock(long variantId) {
        return em.createQuery("select b from InventoryBalance b join fetch b.branch where b.variant.id = :id "
                + "and b.branch.active = true order by b.branch.id", InventoryBalance.class)
                .setParameter("id", variantId).setMaxResults(30).getResultList().stream()
                .<Map<String, Object>>map(b -> Map.of("branch", b.getBranch().getName(), "address", b.getBranch().getAddress(),
                        "type", b.getBranch().getBranchType(), "available", Math.max(0, b.getOnHand() - b.getHeldQty()))).toList();
    }

    public List<Map<String, Object>> offers() {
        Instant now = Instant.now();
        List<Campaign> running = em.createQuery("select c from Campaign c where c.status = 'ACTIVE' and c.startAt <= :now "
                + "and c.endAt > :now order by c.priority desc, c.id", Campaign.class)
                .setParameter("now", now).setMaxResults(10).getResultList();
        var rules = pricing.runningCampaigns(now);
        return running.stream().<Map<String, Object>>map(c -> {
            Map<String, Object> offer = new LinkedHashMap<>();
            offer.put("name", c.getName()); offer.put("type", c.getDiscountType()); offer.put("value", c.getDiscountValue());
            offer.put("minOrderVnd", c.getMinOrderValue()); offer.put("maxDiscountVnd", c.getMaxDiscount());
            offer.put("endAt", c.getEndAt().toString()); offer.put("stackable", c.isStackable());
            offer.put("scopes", rules.stream().filter(r -> r.id() == c.getId()).findFirst().map(CampaignRule::scopes).orElse(List.of()));
            offer.put("note", "Chỉ áp dụng đúng phạm vi và điều kiện; giá cuối cùng được kiểm tra lại tại checkout.");
            return offer;
        }).toList();
    }

    private static String like(String s) {
        return "%" + s.toLowerCase(java.util.Locale.ROOT).replace("%", "").replace("_", "") + "%";
    }
}
