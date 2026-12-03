package com.lapstore.reporting.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;

import org.junit.jupiter.api.Test;

import com.lapstore.common.exception.BusinessException;
import com.lapstore.reporting.dto.SalesReport;
import com.lapstore.reporting.repo.SalesReportRepository;

class ReportingServiceImplTest {
    private static final ZoneId ZONE = ZoneId.of("Asia/Ho_Chi_Minh");

    private final SalesReportRepository repo = mock(SalesReportRepository.class);
    private final ReportingServiceImpl service = new ReportingServiceImpl(repo, mock(DashboardKpiService.class));

    private static Instant at(LocalDate d, int hour) {
        return d.atTime(hour, 0).atZone(ZONE).toInstant();
    }

    @Test
    void groupsByVietnamDayAndBranchAndSubtractsCost() {
        LocalDate d1 = LocalDate.of(2026, 11, 20);
        LocalDate d2 = d1.plusDays(1);
        when(repo.completedOrders(any(), any(), eq(0L))).thenReturn(List.of(
                new Object[] { 1L, at(d1, 9), 10L, "SG14", new BigDecimal("20000000") },
                new Object[] { 2L, at(d1, 23), 10L, "SG14", new BigDecimal("10000000") },
                new Object[] { 3L, at(d2, 1), 10L, "SG14", new BigDecimal("5000000") }));
        when(repo.costByOrder(any(), any())).thenReturn(List.of(
                new Object[] { 1L, new BigDecimal("17000000") },
                new Object[] { 2L, new BigDecimal("8000000") }));

        SalesReport r = service.dailySales(d1, d2, null);

        assertThat(r.rows()).hasSize(2);
        assertThat(r.rows().get(0).date()).isEqualTo("20/11");
        assertThat(r.rows().get(0).orders()).isEqualTo(2);
        assertThat(r.rows().get(0).revenue()).isEqualTo(30_000_000L);
        assertThat(r.rows().get(0).profit()).isEqualTo(5_000_000L);
        // đơn 3 chưa có giá vốn -> lãi = doanh thu
        assertThat(r.rows().get(1).profit()).isEqualTo(5_000_000L);
        assertThat(r.totalOrders()).isEqualTo(3);
        assertThat(r.totalRevenue()).isEqualTo(35_000_000L);
        assertThat(r.totalProfit()).isEqualTo(10_000_000L);
    }

    @Test
    void emptyRangeGivesEmptyReport() {
        when(repo.completedOrders(any(), any(), eq(5L))).thenReturn(List.of());
        SalesReport r = service.dailySales(LocalDate.of(2026, 11, 1), LocalDate.of(2026, 11, 2), 5L);
        assertThat(r.rows()).isEmpty();
        assertThat(r.totalRevenue()).isZero();
    }

    @Test
    void rejectsInvertedOrTooLongRange() {
        LocalDate d = LocalDate.of(2026, 11, 10);
        assertThatThrownBy(() -> service.dailySales(d, d.minusDays(1), null)).isInstanceOf(BusinessException.class);
        assertThatThrownBy(() -> service.dailySales(d, d.plusDays(400), null)).isInstanceOf(BusinessException.class);
    }

    @Test
    void exportProducesXlsxFile() {
        when(repo.completedOrders(any(), any(), eq(0L))).thenReturn(List.of());
        byte[] file = service.exportDailySalesXlsx(LocalDate.of(2026, 11, 1), LocalDate.of(2026, 11, 2), null);
        // .xlsx là file zip: bắt đầu bằng "PK"
        assertThat(file).hasSizeGreaterThan(100);
        assertThat((char) file[0]).isEqualTo('P');
        assertThat((char) file[1]).isEqualTo('K');
    }
}
