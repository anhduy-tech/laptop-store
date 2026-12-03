package com.lapstore.reporting.service;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.UncheckedIOException;
import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.Font;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.lapstore.common.exception.BusinessException;
import com.lapstore.reporting.dto.DashboardKpi;
import com.lapstore.reporting.dto.ReportRow;
import com.lapstore.reporting.dto.SalesReport;
import com.lapstore.reporting.repo.SalesReportRepository;

/**
 * Báo cáo doanh thu theo ngày và chi nhánh (AD-04).
 * <p>
 * Tính trực tiếp từ đơn COMPLETED (không phụ thuộc bảng daily_sales_summary có được job điền hay chưa),
 * nên số liệu luôn khớp đơn thật. Ngày tính theo giờ Việt Nam. Doanh thu = tổng tiền đơn; lãi ước tính =
 * doanh thu − tổng giá vốn các serial đã bán trong đơn.
 */
@Service
@Transactional(readOnly = true)
class ReportingServiceImpl implements ReportingService {
    private static final ZoneId ZONE = ZoneId.of("Asia/Ho_Chi_Minh");
    private static final DateTimeFormatter DD_MM = DateTimeFormatter.ofPattern("dd/MM");
    private static final int MAX_DAYS = 366;

    private final SalesReportRepository repo;
    private final DashboardKpiService dashboard;

    ReportingServiceImpl(SalesReportRepository repo, DashboardKpiService dashboard) {
        this.repo = repo;
        this.dashboard = dashboard;
    }

    @Override
    @PreAuthorize("hasAuthority('ADMIN_ACCESS')")
    public DashboardKpi todayKpi() {
        return dashboard.today();
    }

    @Override
    @PreAuthorize("hasAuthority('ADMIN_ACCESS')")
    public SalesReport dailySales(LocalDate from, LocalDate to, Long branchId) {
        validate(from, to);
        Instant start = from.atStartOfDay(ZONE).toInstant();
        Instant end = to.plusDays(1).atStartOfDay(ZONE).toInstant();
        long branch = branchId == null ? 0L : branchId;

        Map<Long, BigDecimal> costs = new HashMap<>();
        for (Object[] r : repo.costByOrder(start, end)) {
            costs.put((Long) r[0], (BigDecimal) r[1]);
        }

        // key: ngày + tên chi nhánh (TreeMap giữ thứ tự ngày tăng dần)
        record Key(LocalDate date, String branch) {}
        Map<Key, long[]> groups = new TreeMap<>(Comparator
                .comparing(Key::date).thenComparing(Key::branch));
        for (Object[] r : repo.completedOrders(start, end, branch)) {
            Long orderId = (Long) r[0];
            LocalDate day = ((Instant) r[1]).atZone(ZONE).toLocalDate();
            String branchName = r[3] == null ? "—" : (String) r[3];
            BigDecimal total = (BigDecimal) r[4];
            BigDecimal cost = costs.getOrDefault(orderId, BigDecimal.ZERO);

            long[] acc = groups.computeIfAbsent(new Key(day, branchName), k -> new long[3]);
            acc[0] += 1;
            acc[1] += total.longValue();
            acc[2] += total.subtract(cost).longValue();
        }

        List<ReportRow> rows = new ArrayList<>();
        int orders = 0;
        long revenue = 0;
        long profit = 0;
        for (var e : groups.entrySet()) {
            long[] a = e.getValue();
            rows.add(new ReportRow(DD_MM.format(e.getKey().date()), e.getKey().branch(),
                    (int) a[0], a[1], a[2]));
            orders += (int) a[0];
            revenue += a[1];
            profit += a[2];
        }
        return new SalesReport(rows, orders, revenue, profit);
    }

    @Override
    @PreAuthorize("hasAuthority('ADMIN_ACCESS')")
    public byte[] exportDailySalesXlsx(LocalDate from, LocalDate to, Long branchId) {
        SalesReport report = dailySales(from, to, branchId);
        try (Workbook wb = new XSSFWorkbook(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            Sheet sheet = wb.createSheet("Doanh thu");

            Font bold = wb.createFont();
            bold.setBold(true);
            CellStyle head = wb.createCellStyle();
            head.setFont(bold);
            CellStyle money = wb.createCellStyle();
            money.setDataFormat(wb.createDataFormat().getFormat("#,##0"));
            CellStyle moneyBold = wb.createCellStyle();
            moneyBold.cloneStyleFrom(money);
            moneyBold.setFont(bold);

            Row title = sheet.createRow(0);
            title.createCell(0).setCellValue("Báo cáo doanh thu " + from + " → " + to);
            title.getCell(0).setCellStyle(head);

            String[] cols = { "Ngày", "Chi nhánh", "Số đơn", "Doanh thu (đ)", "Lãi ước tính (đ)" };
            Row header = sheet.createRow(2);
            for (int i = 0; i < cols.length; i++) {
                Cell c = header.createCell(i);
                c.setCellValue(cols[i]);
                c.setCellStyle(head);
            }

            int r = 3;
            for (ReportRow row : report.rows()) {
                Row x = sheet.createRow(r++);
                x.createCell(0).setCellValue(row.date());
                x.createCell(1).setCellValue(row.branch());
                x.createCell(2).setCellValue(row.orders());
                Cell rev = x.createCell(3);
                rev.setCellValue(row.revenue());
                rev.setCellStyle(money);
                Cell pro = x.createCell(4);
                pro.setCellValue(row.profit());
                pro.setCellStyle(money);
            }

            Row total = sheet.createRow(r);
            total.createCell(0).setCellValue("Tổng");
            total.getCell(0).setCellStyle(head);
            total.createCell(2).setCellValue(report.totalOrders());
            Cell tr = total.createCell(3);
            tr.setCellValue(report.totalRevenue());
            tr.setCellStyle(moneyBold);
            Cell tp = total.createCell(4);
            tp.setCellValue(report.totalProfit());
            tp.setCellStyle(moneyBold);

            for (int i = 0; i < cols.length; i++) sheet.setColumnWidth(i, i == 1 ? 8000 : 5000);
            wb.write(out);
            return out.toByteArray();
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    private static void validate(LocalDate from, LocalDate to) {
        if (from == null || to == null)
            throw new BusinessException("Vui lòng chọn khoảng ngày.");
        if (to.isBefore(from))
            throw new BusinessException("“Đến ngày” phải sau hoặc bằng “Từ ngày”.");
        if (from.plusDays(MAX_DAYS).isBefore(to))
            throw new BusinessException("Khoảng báo cáo tối đa " + MAX_DAYS + " ngày.");
    }
}
