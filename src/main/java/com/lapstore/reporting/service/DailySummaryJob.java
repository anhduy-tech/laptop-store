package com.lapstore.reporting.service;

import java.time.LocalDate;
import java.time.ZoneId;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/** 00:10 hằng ngày (giờ VN) tổng hợp doanh thu của hôm qua; dựng lại cả hôm kia phòng đơn hoàn tất muộn. */
@Component
class DailySummaryJob {
    private static final Logger log = LoggerFactory.getLogger(DailySummaryJob.class);
    private static final ZoneId ZONE = ZoneId.of("Asia/Ho_Chi_Minh");

    private final DailySummaryService service;

    DailySummaryJob(DailySummaryService service) { this.service = service; }

    @Scheduled(cron = "0 10 0 * * *", zone = "Asia/Ho_Chi_Minh")
    void run() {
        LocalDate yesterday = LocalDate.now(ZONE).minusDays(1);
        try {
            service.rebuild(yesterday.minusDays(1));
            service.rebuild(yesterday);
        } catch (RuntimeException e) {
            log.error("Job tổng hợp doanh thu lỗi", e);
        }
    }
}
