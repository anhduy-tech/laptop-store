package com.lapstore.web.admin;

import com.lapstore.reporting.service.ReportingService;
import com.lapstore.catalog.service.PriceHistoryService;
import com.lapstore.reporting.service.DashboardKpiService;
import java.time.LocalDate;
import java.time.ZoneId;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

/** AD-00 dashboard. Số liệu lỗi không được làm sập trang: thiếu thì hiện 0. */
@Controller
class AdminDashboardController {
    private static final ZoneId BUSINESS_ZONE = ZoneId.of("Asia/Ho_Chi_Minh");

    private final DashboardKpiService dashboard;
    private final PriceHistoryService prices;
    private final ReportingService reports;

    AdminDashboardController(DashboardKpiService dashboard, PriceHistoryService prices, ReportingService reports) {
        this.dashboard = dashboard;
        this.prices = prices;
        this.reports = reports;
    }

    @GetMapping({"/admin", "/admin/"})
    String index(Model model) {
        model.addAttribute("kpi", dashboard.today());
        model.addAttribute("pendingPrices", prices.pendingCount());
        LocalDate today = LocalDate.now(BUSINESS_ZONE);
        model.addAttribute("chartEnd", today);
        model.addAttribute("chartRows", reports.dailySales(today.minusDays(6), today, null).rows());
        return "admin/index";
    }
}
