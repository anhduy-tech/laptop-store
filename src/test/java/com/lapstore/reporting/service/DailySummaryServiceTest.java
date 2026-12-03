package com.lapstore.reporting.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;

import com.lapstore.common.exception.BusinessException;
import com.lapstore.reporting.domain.DailySalesSummary;
import com.lapstore.reporting.domain.DailyVariantSales;
import com.lapstore.reporting.repo.DailySalesSummaryRepository;
import com.lapstore.reporting.repo.DailyVariantSalesRepository;
import com.lapstore.reporting.repo.SalesReportRepository;

import jakarta.persistence.EntityManager;

class DailySummaryServiceTest {
    private final SalesReportRepository stats = mock(SalesReportRepository.class);
    private final DailySalesSummaryRepository summaries = mock(DailySalesSummaryRepository.class);
    private final DailyVariantSalesRepository variants = mock(DailyVariantSalesRepository.class);
    private final DailySummaryService service = new DailySummaryService(stats, summaries, variants, mock(EntityManager.class));

    @Test
    void rebuildClearsDayThenWritesBranchAndVariantRows() {
        LocalDate day = LocalDate.of(2026, 11, 20);
        when(stats.variantStats(any(), any())).thenReturn(List.<Object[]>of(
                new Object[] { 7L, 1L, 2L, new BigDecimal("60000000"), new BigDecimal("50000000") },
                new Object[] { 8L, 1L, 1L, new BigDecimal("20000000"), new BigDecimal("15000000") }));
        when(stats.orderStatsByBranch(any(), any())).thenReturn(List.<Object[]>of(
                new Object[] { 1L, 3L, new BigDecimal("80000000"), new BigDecimal("1000000"), new BigDecimal("79000000") }));
        when(stats.returnStatsByBranch(any(), any())).thenReturn(List.<Object[]>of(
                new Object[] { 1L, 1L, new BigDecimal("20000000") }));

        service.rebuild(day);

        verify(summaries).deleteByDate(day);
        verify(variants).deleteByDate(day);
        ArgumentCaptor<DailySalesSummary> cap = ArgumentCaptor.forClass(DailySalesSummary.class);
        verify(summaries).save(cap.capture());
        DailySalesSummary s = cap.getValue();
        assertThat(s.getTotalOrders()).isEqualTo(3);
        assertThat(s.getTotalUnits()).isEqualTo(3);
        assertThat(s.getCost()).isEqualByComparingTo("65000000");
        assertThat(s.getProfit()).isEqualByComparingTo("14000000"); // 79 triệu − 65 triệu
        assertThat(s.getReturnedOrders()).isEqualTo(1);
        assertThat(s.getRefundTotal()).isEqualByComparingTo("20000000");
        verify(variants, org.mockito.Mockito.times(2)).save(any(DailyVariantSales.class));
    }

    @Test
    void rebuildRangeValidatesInput() {
        LocalDate d = LocalDate.of(2026, 11, 20);
        assertThatThrownBy(() -> service.rebuildRange(d, d.minusDays(1))).isInstanceOf(BusinessException.class);
        assertThatThrownBy(() -> service.rebuildRange(d, d.plusDays(500))).isInstanceOf(BusinessException.class);
    }
}
