package com.lapstore.reporting.service;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.HashMap;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.lapstore.catalog.domain.ProductVariant;
import com.lapstore.common.exception.BusinessException;
import com.lapstore.inventory.domain.Branch;
import com.lapstore.reporting.domain.DailySalesSummary;
import com.lapstore.reporting.domain.DailyVariantSales;
import com.lapstore.reporting.repo.DailySalesSummaryRepository;
import com.lapstore.reporting.repo.DailyVariantSalesRepository;
import com.lapstore.reporting.repo.SalesReportRepository;

import jakarta.persistence.EntityManager;

/**
 * Tổng hợp doanh thu theo ngày vào daily_sales_summary / daily_variant_sales. Chạy lại cho cùng một ngày
 * là xoá rồi ghi lại nên idempotent. Chỉ tính đơn đã có chi nhánh xử lý (cột branch_id bắt buộc).
 */
@Service
public class DailySummaryService {
    private static final Logger log = LoggerFactory.getLogger(DailySummaryService.class);
    private static final ZoneId ZONE = ZoneId.of("Asia/Ho_Chi_Minh");
    private static final int MAX_DAYS = 366;

    private final SalesReportRepository stats;
    private final DailySalesSummaryRepository summaries;
    private final DailyVariantSalesRepository variants;
    private final EntityManager em;

    DailySummaryService(SalesReportRepository stats, DailySalesSummaryRepository summaries,
            DailyVariantSalesRepository variants, EntityManager em) {
        this.stats = stats;
        this.summaries = summaries;
        this.variants = variants;
        this.em = em;
    }

    @Transactional
    public void rebuild(LocalDate date) {
        Instant from = date.atStartOfDay(ZONE).toInstant();
        Instant to = date.plusDays(1).atStartOfDay(ZONE).toInstant();
        Instant now = Instant.now();

        summaries.deleteByDate(date);
        variants.deleteByDate(date);

        // theo biến thể + chi nhánh; đồng thời cộng dồn số máy/giá vốn lên cấp chi nhánh
        Map<Long, long[]> unitsByBranch = new HashMap<>();   // [máy]
        Map<Long, BigDecimal> costByBranch = new HashMap<>();
        for (Object[] r : stats.variantStats(from, to)) {
            Long variantId = (Long) r[0];
            Long branchId = (Long) r[1];
            int units = ((Number) r[2]).intValue();
            BigDecimal revenue = (BigDecimal) r[3];
            BigDecimal cost = (BigDecimal) r[4];

            DailyVariantSales d = new DailyVariantSales();
            d.setReportDate(date);
            d.setVariant(em.getReference(ProductVariant.class, variantId));
            d.setBranch(em.getReference(Branch.class, branchId));
            d.setUnitsSold(units);
            d.setUnitsReturned(0);
            d.setRevenue(revenue);
            d.setCost(cost);
            d.setProfit(revenue.subtract(cost));
            variants.save(d);

            unitsByBranch.computeIfAbsent(branchId, k -> new long[1])[0] += units;
            costByBranch.merge(branchId, cost, BigDecimal::add);
        }

        Map<Long, Object[]> returns = new HashMap<>();
        for (Object[] r : stats.returnStatsByBranch(from, to)) returns.put((Long) r[0], r);

        int rows = 0;
        for (Object[] r : stats.orderStatsByBranch(from, to)) {
            Long branchId = (Long) r[0];
            BigDecimal net = (BigDecimal) r[4];
            BigDecimal cost = costByBranch.getOrDefault(branchId, BigDecimal.ZERO);
            Object[] ret = returns.get(branchId);

            DailySalesSummary s = new DailySalesSummary();
            s.setReportDate(date);
            s.setBranch(em.getReference(Branch.class, branchId));
            s.setTotalOrders(((Number) r[1]).intValue());
            s.setCancelledOrders(0); // chưa theo dõi thời điểm huỷ nên chưa tổng hợp
            s.setReturnedOrders(ret == null ? 0 : ((Number) ret[1]).intValue());
            s.setTotalUnits((int) unitsByBranch.getOrDefault(branchId, new long[1])[0]);
            s.setGrossRevenue((BigDecimal) r[2]);
            s.setDiscountTotal((BigDecimal) r[3]);
            s.setRefundTotal(ret == null ? BigDecimal.ZERO : (BigDecimal) ret[2]);
            s.setNetRevenue(net);
            s.setCost(cost);
            s.setProfit(net.subtract(cost));
            s.setGeneratedAt(now);
            summaries.save(s);
            rows++;
        }
        log.info("Tổng hợp doanh thu ngày {}: {} chi nhánh", date, rows);
    }

    /** Dựng lại cả khoảng ngày (tối đa 366 ngày), dùng khi sửa số liệu cũ. */
    public void rebuildRange(LocalDate from, LocalDate to) {
        if (from == null || to == null || to.isBefore(from)) throw new BusinessException("Khoảng ngày không hợp lệ.");
        if (from.plusDays(MAX_DAYS).isBefore(to)) throw new BusinessException("Tối đa " + MAX_DAYS + " ngày.");
        for (LocalDate d = from; !d.isAfter(to); d = d.plusDays(1)) rebuild(d);
    }
}
