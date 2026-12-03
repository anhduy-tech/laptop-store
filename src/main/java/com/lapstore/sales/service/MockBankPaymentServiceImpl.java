package com.lapstore.sales.service;

import java.time.Instant;
import java.util.List;
import java.util.Locale;
import java.util.UUID;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.lapstore.common.exception.BusinessException;
import com.lapstore.common.exception.NotFoundException;
import com.lapstore.sales.domain.CustomerOrder;
import com.lapstore.sales.domain.Payment;
import com.lapstore.sales.dto.MockBankPaymentView;

import jakarta.persistence.EntityManager;
import jakarta.persistence.LockModeType;

@Service
class MockBankPaymentServiceImpl implements MockBankPaymentService {
    private final EntityManager em;

    MockBankPaymentServiceImpl(EntityManager em) {
        this.em = em;
    }

    @Override
    @Transactional(readOnly = true)
    public MockBankPaymentView view(String orderCode) {
        return toView(payment(orderCode, false));
    }

    @Override
    @Transactional
    public MockBankPaymentView recordOutcome(String orderCode, boolean succeeded) {
        Payment payment = payment(orderCode, true);
        CustomerOrder order = payment.getOrder();
        if (!"NEW".equals(order.getStatus()))
            throw new BusinessException("Đơn hàng không còn ở trạng thái chờ thanh toán.");
        if (!"PENDING".equals(payment.getStatus()))
            throw new BusinessException("Giao dịch này đã được xử lý. Hãy tải lại trạng thái.");

        Instant now = Instant.now();
        if (succeeded) {
            payment.setStatus("PAID");
            payment.setReferenceCode("SIM-" + UUID.randomUUID().toString().replace("-", "").substring(0, 24));
            payment.setPaidAt(now);
            order.setPaymentStatus("PAID");
        } else {
            payment.setStatus("FAILED");
            payment.setReferenceCode("SIM-FAIL-" + UUID.randomUUID().toString().replace("-", "").substring(0, 20));
            order.setPaymentStatus("FAILED");
        }
        return toView(payment);
    }

    @Override
    @Transactional
    public MockBankPaymentView retry(String orderCode) {
        Payment payment = payment(orderCode, true);
        CustomerOrder order = payment.getOrder();
        if (!"NEW".equals(order.getStatus()) || !"FAILED".equals(payment.getStatus()))
            throw new BusinessException("Chỉ có thể thử lại giao dịch đang thất bại của đơn chưa xử lý.");
        payment.setStatus("PENDING");
        payment.setReferenceCode(null);
        payment.setPaidAt(null);
        order.setPaymentStatus("PENDING");
        return toView(payment);
    }

    private Payment payment(String orderCode, boolean lock) {
        var query = em.createQuery(
                "select p from Payment p where upper(p.order.orderCode) = :code and p.method = 'BANK_TRANSFER' "
                        + "order by p.id desc",
                Payment.class).setParameter("code", orderCode.trim().toUpperCase(Locale.ROOT)).setMaxResults(1);
        if (lock) query.setLockMode(LockModeType.PESSIMISTIC_WRITE);
        List<Payment> matches = query.getResultList();
        if (matches.isEmpty())
            throw new NotFoundException("Không tìm thấy giao dịch ngân hàng giả lập.");
        return matches.get(0);
    }

    private static MockBankPaymentView toView(Payment payment) {
        String label = switch (payment.getStatus()) {
            case "PENDING" -> "Đang chờ thanh toán";
            case "PAID" -> "Thanh toán thành công";
            case "FAILED" -> "Giao dịch thất bại";
            case "CANCELLED" -> "Đơn hàng đã hủy";
            default -> payment.getStatus();
        };
        return new MockBankPaymentView(payment.getOrder().getOrderCode(), payment.getAmount().longValue(),
                payment.getStatus(), label);
    }
}
