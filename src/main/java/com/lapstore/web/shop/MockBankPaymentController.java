package com.lapstore.web.shop;

import java.util.Objects;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.lapstore.common.exception.BusinessException;
import com.lapstore.common.exception.NotFoundException;
import com.lapstore.sales.dto.MockBankPaymentView;
import com.lapstore.sales.service.MockBankPaymentService;

import jakarta.servlet.http.HttpSession;

@Controller
@RequestMapping("/shop/payments/bank/{orderCode}")
class MockBankPaymentController {
    private final MockBankPaymentService payments;

    MockBankPaymentController(MockBankPaymentService payments) {
        this.payments = payments;
    }

    @GetMapping
    String page(@PathVariable String orderCode, HttpSession session, Model model) {
        requireSessionOrder(orderCode, session);
        MockBankPaymentView payment = payments.view(orderCode);
        model.addAttribute("payment", payment);
        return "shop/mock-bank-payment";
    }

    @PostMapping("/result")
    String recordOutcome(@PathVariable String orderCode, @RequestParam String outcome, HttpSession session,
                         RedirectAttributes ra) {
        requireSessionOrder(orderCode, session);
        if (!"SUCCESS".equals(outcome) && !"FAILURE".equals(outcome))
            throw new BusinessException("Kết quả mô phỏng thanh toán không hợp lệ.");
        MockBankPaymentView payment = payments.recordOutcome(orderCode, "SUCCESS".equals(outcome));
        if ("PAID".equals(payment.status())) {
            ra.addFlashAttribute("orderCode", payment.orderCode());
            return "redirect:/shop/orders/success";
        }
        ra.addFlashAttribute("paymentFailure", "Giao dịch giả lập thất bại. Đơn chưa được thanh toán.");
        return "redirect:/shop/payments/bank/" + orderCode;
    }

    @PostMapping("/retry")
    String retry(@PathVariable String orderCode, HttpSession session) {
        requireSessionOrder(orderCode, session);
        payments.retry(orderCode);
        return "redirect:/shop/payments/bank/" + orderCode;
    }

    private static void requireSessionOrder(String orderCode, HttpSession session) {
        if (!Objects.equals(orderCode, session.getAttribute(CheckoutController.MOCK_BANK_ORDER_SESSION)))
            throw new NotFoundException("Không tìm thấy giao dịch trong phiên hiện tại.");
    }
}
