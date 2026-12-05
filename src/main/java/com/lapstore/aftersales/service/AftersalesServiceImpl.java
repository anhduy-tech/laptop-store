package com.lapstore.aftersales.service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.function.Function;
import java.util.stream.Collectors;
import java.util.concurrent.ThreadLocalRandom;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.lapstore.aftersales.domain.ReturnRequest;
import com.lapstore.aftersales.domain.ReturnRequestItem;
import com.lapstore.aftersales.dto.ReturnCommand;
import com.lapstore.aftersales.dto.ReturnRow;
import com.lapstore.aftersales.dto.ReturnStatusView;
import com.lapstore.aftersales.repo.ReturnRequestItemRepository;
import com.lapstore.aftersales.repo.ReturnRequestRepository;
import com.lapstore.common.exception.BusinessException;
import com.lapstore.common.exception.NotFoundException;
import com.lapstore.inventory.domain.SerialItem;
import com.lapstore.inventory.domain.SerialStatusHistory;
import com.lapstore.inventory.event.StockChanged;
import com.lapstore.inventory.repo.InventoryBalanceRepository;
import com.lapstore.inventory.repo.SerialStatusHistoryRepository;
import com.lapstore.inventory.repo.SerialItemRepository;
import com.lapstore.sales.domain.CustomerOrder;
import com.lapstore.sales.repo.CustomerOrderRepository;
import com.lapstore.staff.domain.AppUser;
import com.lapstore.staff.repo.AppUserRepository;

/**
 * Hậu mãi (BR-08, BR-12). Khách gửi yêu cầu bằng mã đơn + SĐT + serial; chỉ đơn đã COMPLETED, serial thuộc đúng
 * đơn đó, còn trong hạn đổi trả và chưa có yêu cầu nào đang xử lý cho serial đó.
 */
@Service
class AftersalesServiceImpl implements AftersalesService {
    private static final ZoneId ZONE = ZoneId.of("Asia/Ho_Chi_Minh");
    private static final DateTimeFormatter YYMM = DateTimeFormatter.ofPattern("yyMM").withZone(ZONE);
    /** Không tiết lộ đơn có tồn tại hay không khi sai SĐT (BR-08). */
    private static final String NOT_MATCH = "Không tìm thấy đơn khớp với mã đơn và số điện thoại đã nhập.";

    private final CustomerOrderRepository orders;
    private final SerialItemRepository serials;
    private final ReturnRequestRepository requests;
    private final ReturnRequestItemRepository items;
    private final InventoryBalanceRepository balances;
    private final SerialStatusHistoryRepository serialHistories;
    private final AppUserRepository users;
    private final ApplicationEventPublisher events;
    private final long windowDays;

    AftersalesServiceImpl(CustomerOrderRepository orders, SerialItemRepository serials,
            ReturnRequestRepository requests, ReturnRequestItemRepository items,
            InventoryBalanceRepository balances, SerialStatusHistoryRepository serialHistories,
            AppUserRepository users, ApplicationEventPublisher events,
            @Value("${app.aftersales.return-window-days:7}") long windowDays) {
        this.orders = orders;
        this.serials = serials;
        this.requests = requests;
        this.items = items;
        this.balances = balances;
        this.serialHistories = serialHistories;
        this.users = users;
        this.events = events;
        this.windowDays = windowDays;
    }

    @Override
    @Transactional
    public void createReturnRequest(ReturnCommand cmd) {
        String type = cmd.type();
        if (!"RETURN".equals(type) && !"EXCHANGE".equals(type))
            throw new BusinessException("Loại yêu cầu không hợp lệ.");

        CustomerOrder order = findOrder(cmd.orderCode(), cmd.phone());
        if (!"COMPLETED".equals(order.getStatus()))
            throw new BusinessException("Chỉ đơn đã hoàn tất mới được yêu cầu đổi trả.");

        Instant now = Instant.now();
        Instant doneAt = order.getCompletedAt() != null ? order.getCompletedAt() : order.getPlacedAt();
        if (Duration.between(doneAt, now).toDays() >= windowDays)
            throw new BusinessException("Đơn đã quá hạn đổi trả (" + windowDays + " ngày kể từ khi nhận máy).");

        SerialItem serial = findSerial(cmd.serial());
        if (serial == null || serial.getOrderItem() == null
                || !serial.getOrderItem().getOrder().getId().equals(order.getId()))
            throw new BusinessException("Số serial không thuộc đơn hàng này.");
        if (!"SOLD".equals(serial.getStatus()))
            throw new BusinessException("Máy này hiện không ở trạng thái có thể đổi trả.");
        if (items.existsOpenRequestForSerial(serial.getId()))
            throw new BusinessException("Máy này đã có yêu cầu đổi trả đang được xử lý.");

        ReturnRequest r = new ReturnRequest();
        r.setCode(newCode());
        r.setOrder(order);
        r.setCustomer(order.getCustomer());
        r.setRequestType(type);
        r.setReason(cmd.reason());
        r.setStatus("REQUESTED");
        r.setRequestedAt(now);
        requests.save(r);

        ReturnRequestItem it = new ReturnRequestItem();
        it.setReturnRequest(r);
        it.setSerial(serial);
        it.setOrderItem(serial.getOrderItem());
        it.setCondition("UNCHECKED"); // nhân viên đánh giá khi nhận máy
        items.save(it);
    }

    @Override
    @Transactional(readOnly = true)
    public List<ReturnStatusView> lookupReturns(String orderCode, String phone) {
        String code = orderCode == null ? "" : orderCode.trim();
        String submittedPhone = digits(phone);
        if (code.isEmpty() || submittedPhone.isEmpty()) return List.of();
        CustomerOrder order = orders.findByOrderCodeIgnoreCase(code)
                .filter(o -> digits(o.getCustomerPhone()).equals(submittedPhone))
                .orElse(null);
        if (order == null || "DRAFT".equals(order.getStatus())) return List.of();
        return requests.findByOrder_IdOrderByRequestedAtDesc(order.getId()).stream()
                .map(request -> new ReturnStatusView(request.getCode(), request.getRequestType(), request.getStatus(),
                        returnStatusLabel(request.getStatus()), request.getReason(), DT.format(request.getRequestedAt()),
                        request.getResolvedAt() == null ? null : DT.format(request.getResolvedAt()),
                        request.getResolutionNote()))
                .toList();
    }

    // ------------------------------------------------------------ nhân viên xử lý

    private static final String FULFILL = "hasAuthority('ORDER_FULFILL')";
    private static final DateTimeFormatter DT = DateTimeFormatter.ofPattern("HH:mm dd/MM/yyyy").withZone(ZONE);

    @Override
    @Transactional(readOnly = true)
    @PreAuthorize(FULFILL)
    public List<ReturnRow> returns(String status) {
        String filter = status == null || status.isBlank() ? null : status.trim();
        List<ReturnRequest> list = requests.search(filter);
        Map<Long, ReturnRequestItem> firstItem = items
                .findByReturnRequest_IdIn(list.stream().map(ReturnRequest::getId).toList()).stream()
                .collect(Collectors.toMap(i -> i.getReturnRequest().getId(), Function.identity(), (a, b) -> a));
        return list.stream().map(r -> {
            ReturnRequestItem it = firstItem.get(r.getId());
            return new ReturnRow(r.getCode(), r.getOrder().getOrderCode(), r.getOrder().getCustomerName(),
                    r.getRequestType(), it == null ? "" : it.getSerial().getSerialNumber(),
                    it == null ? "" : it.getCondition(), it == null || it.getRestockDecision() == null ? ""
                            : it.getRestockDecision(),
                    r.getReason(), r.getStatus(), DT.format(r.getRequestedAt()));
        }).toList();
    }

    @Override
    @Transactional
    @PreAuthorize(FULFILL)
    public void approve(String code, String username) {
        ReturnRequest r = require(code);
        expect(r, "REQUESTED");
        r.setStatus("APPROVED");
        r.setApprovedBy(user(username));
    }

    @Override
    @Transactional
    @PreAuthorize(FULFILL)
    public void reject(String code, String note, String username) {
        if (note == null || note.isBlank()) throw new BusinessException("Vui lòng nhập lý do từ chối.");
        ReturnRequest r = require(code);
        if (!"REQUESTED".equals(r.getStatus()) && !"APPROVED".equals(r.getStatus()))
            throw new BusinessException("Yêu cầu này không còn có thể từ chối.");
        r.setStatus("REJECTED");
        r.setApprovedBy(user(username));
        r.setResolvedAt(Instant.now());
        r.setResolutionNote(trim255(note));
    }

    @Override
    @Transactional
    @PreAuthorize(FULFILL)
    public void receive(String code, String condition, String username) {
        if (!"GOOD".equals(condition) && !"DEFECTIVE".equals(condition))
            throw new BusinessException("Tình trạng máy không hợp lệ.");
        ReturnRequest r = require(code);
        expect(r, "APPROVED");
        user(username);
        for (ReturnRequestItem it : items.findByReturnRequest_IdOrderByIdAsc(r.getId()))
            it.setCondition(condition);
        r.setStatus("RECEIVED");
    }

    @Override
    @Transactional
    @PreAuthorize(FULFILL)
    public void complete(String code, String decision, String note, String username) {
        if (!"RESTOCK".equals(decision) && !"WARRANTY".equals(decision) && !"DEFECTIVE".equals(decision))
            throw new BusinessException("Quyết định xử lý không hợp lệ.");
        ReturnRequest r = require(code);
        expect(r, "RECEIVED");
        AppUser actor = user(username);
        Instant now = Instant.now();

        for (ReturnRequestItem it : items.findByReturnRequest_IdOrderByIdAsc(r.getId())) {
            if ("RESTOCK".equals(decision) && !"GOOD".equals(it.getCondition()))
                throw new BusinessException("Chỉ máy tình trạng tốt mới được nhập lại kho.");
            applyToSerial(it.getSerial(), decision, r, actor, now);
            it.setRestockDecision(decision);
            if ("RETURN".equals(r.getRequestType())) it.setRefundAmount(unitRefund(it));
        }
        r.setStatus("COMPLETED");
        r.setApprovedBy(r.getApprovedBy() != null ? r.getApprovedBy() : actor);
        r.setResolvedAt(now);
        r.setResolutionNote(note == null || note.isBlank() ? null : trim255(note));
    }

    /** Serial rời trạng thái SOLD theo quyết định; RESTOCK trả máy về tồn kho chi nhánh cũ. */
    private void applyToSerial(SerialItem s, String decision, ReturnRequest r, AppUser actor, Instant now) {
        if (!"SOLD".equals(s.getStatus()))
            throw new BusinessException("Serial " + s.getSerialNumber() + " không còn ở trạng thái đã bán.");
        String to = switch (decision) {
            case "RESTOCK" -> "IN_STOCK";
            case "WARRANTY" -> "WARRANTY";
            default -> "DEFECTIVE";
        };
        s.setStatus(to);
        if ("RESTOCK".equals(decision)) {
            s.setOrderItem(null);
            s.setSoldAt(null);
            Long variantId = s.getVariant().getId();
            Long branchId = s.getBranch().getId();
            if (balances.addOnHand(variantId, branchId, 1, now) == 0)
                throw new BusinessException("Không cập nhật được tồn kho cho serial " + s.getSerialNumber() + ".");
            events.publishEvent(new StockChanged(variantId, branchId));
        }
        SerialStatusHistory h = new SerialStatusHistory();
        h.setSerial(s);
        h.setFromStatus("SOLD");
        h.setToStatus(to);
        h.setToBranch(s.getBranch());
        h.setRefType("RETURN");
        h.setRefId(r.getId());
        h.setChangedBy(actor);
        h.setChangedAt(now);
        serialHistories.save(h);
    }

    /** Hoàn lại giá của đúng một máy (dòng đơn có thể nhiều máy). Chỉ ghi nhận số tiền; chưa tạo bản ghi Refund. */
    private static BigDecimal unitRefund(ReturnRequestItem it) {
        var oi = it.getOrderItem();
        int qty = oi.getQuantity() == null || oi.getQuantity() < 1 ? 1 : oi.getQuantity();
        return oi.getLineTotal().divide(BigDecimal.valueOf(qty), 2, RoundingMode.HALF_UP);
    }

    private ReturnRequest require(String code) {
        return requests.findByCode(code).orElseThrow(() -> new NotFoundException("Không tìm thấy yêu cầu " + code));
    }

    private static void expect(ReturnRequest r, String status) {
        if (!status.equals(r.getStatus()))
            throw new BusinessException("Yêu cầu đang ở trạng thái " + r.getStatus() + ", không thể thực hiện thao tác này.");
    }

    private static String returnStatusLabel(String status) {
        return switch (status) {
            case "REQUESTED" -> "Đã tiếp nhận";
            case "APPROVED" -> "Đã duyệt";
            case "RECEIVED" -> "Đã nhận máy";
            case "COMPLETED" -> "Đã xử lý xong";
            case "REJECTED" -> "Từ chối";
            default -> status;
        };
    }

    private AppUser user(String username) {
        return users.findByUsernameAndDeletedAtIsNull(username)
                .orElseThrow(() -> new BusinessException("Không tìm thấy tài khoản nhân viên: " + username));
    }

    private static String trim255(String s) {
        String t = s.trim();
        return t.length() > 255 ? t.substring(0, 255) : t;
    }

    private CustomerOrder findOrder(String code, String phone) {
        String c = code == null ? "" : code.trim().toUpperCase(Locale.ROOT);
        String p = digits(phone);
        if (c.isEmpty() || p.isEmpty()) throw new BusinessException(NOT_MATCH);
        return orders.findByOrderCodeIgnoreCase(c)
                .filter(o -> digits(o.getCustomerPhone()).equals(p))
                .orElseThrow(() -> new BusinessException(NOT_MATCH));
    }

    private SerialItem findSerial(String sn) {
        if (sn == null || sn.isBlank()) return null;
        String s = sn.trim();
        return serials.findBySerialNumber(s).or(() -> serials.findBySerialNumber(s.toUpperCase(Locale.ROOT)))
                .orElse(null);
    }

    private String newCode() {
        String ym = YYMM.format(Instant.now());
        for (int i = 0; i < 20; i++) {
            String code = "RT" + ym + "-" + ThreadLocalRandom.current().nextInt(1000, 10000);
            if (!requests.existsByCode(code)) return code;
        }
        return "RT" + ym + "-" + (System.currentTimeMillis() % 100000);
    }

    /** 0912... và +84912... coi như cùng một số. */
    static String digits(String s) {
        String d = s == null ? "" : s.replaceAll("\\D", "");
        return d.startsWith("84") && d.length() >= 11 ? "0" + d.substring(2) : d;
    }
}
