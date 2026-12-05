package com.lapstore.aftersales.service;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ThreadLocalRandom;

import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.lapstore.aftersales.domain.WarrantyClaim;
import com.lapstore.aftersales.dto.WarrantyRow;
import com.lapstore.aftersales.dto.WarrantyStatusView;
import com.lapstore.aftersales.repo.WarrantyClaimRepository;
import com.lapstore.common.exception.BusinessException;
import com.lapstore.common.exception.NotFoundException;
import com.lapstore.inventory.domain.SerialItem;
import com.lapstore.inventory.repo.SerialItemRepository;
import com.lapstore.sales.domain.CustomerOrder;
import com.lapstore.staff.domain.AppUser;
import com.lapstore.staff.repo.AppUserRepository;

@Service
class WarrantyServiceImpl implements WarrantyService {
    private static final ZoneId ZONE = ZoneId.of("Asia/Ho_Chi_Minh");
    private static final DateTimeFormatter DATE = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final DateTimeFormatter DT = DateTimeFormatter.ofPattern("HH:mm dd/MM/yyyy").withZone(ZONE);
    private static final DateTimeFormatter YYMM = DateTimeFormatter.ofPattern("yyMM").withZone(ZONE);
    private static final String NOT_MATCH = "Không tìm thấy máy khớp với số serial và số điện thoại đã nhập.";
    private static final String FULFILL = "hasAuthority('ORDER_FULFILL')";

    /** Luồng chuyển trạng thái hợp lệ. */
    private static final Map<String, Set<String>> NEXT = Map.of(
            "RECEIVED", Set.of("DIAGNOSING", "REJECTED"),
            "DIAGNOSING", Set.of("REPAIRING", "WAITING_PARTS", "DONE", "REJECTED"),
            "REPAIRING", Set.of("WAITING_PARTS", "DONE"),
            "WAITING_PARTS", Set.of("REPAIRING", "DONE"),
            "DONE", Set.of("RETURNED"),
            "REJECTED", Set.of("RETURNED"));

    private final WarrantyClaimRepository claims;
    private final SerialItemRepository serials;
    private final AppUserRepository users;

    WarrantyServiceImpl(WarrantyClaimRepository claims, SerialItemRepository serials, AppUserRepository users) {
        this.claims = claims;
        this.serials = serials;
        this.users = users;
    }

    @Override
    @Transactional(readOnly = true)
    public WarrantyStatusView lookup(String serial, String phone) {
        SerialItem s = verified(serial, phone);
        var v = s.getVariant();
        List<WarrantyStatusView.ClaimView> history = claims.findBySerial_IdOrderByReceivedAtDescIdDesc(s.getId()).stream()
                .map(c -> new WarrantyStatusView.ClaimView(c.getCode(), c.getStatus(), DT.format(c.getReceivedAt()),
                        c.getResolution()))
                .toList();
        return new WarrantyStatusView(s.getSerialNumber(), v.getProduct().getName(), v.getVariantName(),
                s.getWarrantyStart() == null ? "—" : DATE.format(s.getWarrantyStart()),
                s.getWarrantyEnd() == null ? "—" : DATE.format(s.getWarrantyEnd()), inWarranty(s), history);
    }

    @Override
    @Transactional
    public String submitClaim(String serial, String phone, String issue) {
        if (issue == null || issue.isBlank()) throw new BusinessException("Vui lòng mô tả lỗi của máy.");
        SerialItem s = verified(serial, phone);
        if (claims.existsOpenForSerial(s.getId()))
            throw new BusinessException("Máy này đã có phiếu bảo hành đang được xử lý.");

        CustomerOrder order = s.getOrderItem().getOrder();
        WarrantyClaim c = new WarrantyClaim();
        c.setCode(newCode());
        c.setSerial(s);
        c.setCustomer(order.getCustomer());
        c.setIssueDescription(issue.trim());
        c.setReceivedAt(Instant.now());
        c.setInWarranty(inWarranty(s));
        c.setStatus("RECEIVED");
        claims.save(c);
        return c.getCode();
    }

    @Override
    @Transactional(readOnly = true)
    @PreAuthorize(FULFILL)
    public List<WarrantyRow> claims(String status) {
        String filter = status == null || status.isBlank() ? null : status.trim();
        return claims.search(filter).stream().map(c -> {
            CustomerOrder o = c.getSerial().getOrderItem() == null ? null : c.getSerial().getOrderItem().getOrder();
            String name = c.getCustomer() != null && c.getCustomer().getFullName() != null ? c.getCustomer().getFullName()
                    : o != null ? o.getCustomerName() : "—";
            return new WarrantyRow(c.getCode(), c.getSerial().getSerialNumber(),
                    c.getSerial().getVariant().getProduct().getName(), name, c.getIssueDescription(), c.isInWarranty(),
                    c.getStatus(), DT.format(c.getReceivedAt()), c.getResolution(),
                    c.getRepairCost() == null ? "" : c.getRepairCost().toPlainString());
        }).toList();
    }

    @Override
    @Transactional
    @PreAuthorize(FULFILL)
    public void advance(String code, String newStatus, String resolution, BigDecimal repairCost, String username) {
        WarrantyClaim c = claims.findByCode(code).orElseThrow(() -> new NotFoundException("Không tìm thấy phiếu " + code));
        if (!NEXT.getOrDefault(c.getStatus(), Set.of()).contains(newStatus))
            throw new BusinessException("Không thể chuyển từ " + c.getStatus() + " sang " + newStatus + ".");
        boolean closing = "DONE".equals(newStatus) || "REJECTED".equals(newStatus);
        if (closing && (resolution == null || resolution.isBlank()))
            throw new BusinessException("Vui lòng nhập kết quả xử lý.");
        if (repairCost != null && repairCost.signum() < 0) throw new BusinessException("Chi phí không hợp lệ.");

        AppUser me = users.findByUsernameAndDeletedAtIsNull(username)
                .orElseThrow(() -> new BusinessException("Không tìm thấy tài khoản nhân viên: " + username));
        c.setStatus(newStatus);
        c.setHandledBy(me);
        if (closing) {
            c.setResolution(resolution.trim().length() > 255 ? resolution.trim().substring(0, 255) : resolution.trim());
            c.setCompletedAt(Instant.now());
        }
        if (repairCost != null && !c.isInWarranty()) c.setRepairCost(repairCost); // trong bảo hành thì không thu phí
    }

    /** Serial phải thuộc đúng đơn đã bán và SĐT khớp (0912… = +84912…). */
    private SerialItem verified(String serial, String phone) {
        if (serial == null || serial.isBlank() || phone == null || phone.isBlank()) throw new BusinessException(NOT_MATCH);
        String sn = serial.trim();
        SerialItem s = serials.findBySerialNumber(sn).or(() -> serials.findBySerialNumber(sn.toUpperCase(Locale.ROOT)))
                .orElseThrow(() -> new BusinessException(NOT_MATCH));
        if (s.getOrderItem() == null || s.getOrderItem().getOrder() == null) throw new BusinessException(NOT_MATCH);
        String orderPhone = AftersalesServiceImpl.digits(s.getOrderItem().getOrder().getCustomerPhone());
        if (!orderPhone.equals(AftersalesServiceImpl.digits(phone))) throw new BusinessException(NOT_MATCH);
        return s;
    }

    private static boolean inWarranty(SerialItem s) {
        return s.getWarrantyEnd() != null && !LocalDate.now(ZONE).isAfter(s.getWarrantyEnd());
    }

    private String newCode() {
        String ym = YYMM.format(Instant.now());
        for (int i = 0; i < 20; i++) {
            String code = "BH" + ym + "-" + ThreadLocalRandom.current().nextInt(1000, 10000);
            if (!claims.existsByCode(code)) return code;
        }
        return "BH" + ym + "-" + (System.currentTimeMillis() % 100000);
    }
}
