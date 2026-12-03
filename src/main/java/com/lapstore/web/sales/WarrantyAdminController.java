package com.lapstore.web.sales;

import java.math.BigDecimal;
import java.security.Principal;
import java.util.List;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.lapstore.aftersales.service.WarrantyService;
import com.lapstore.common.exception.BusinessException;

/** Nhân viên xử lý phiếu bảo hành. */
@Controller
@RequestMapping("/staff/sales/warranty")
class WarrantyAdminController {
    private static final List<String> STATUSES = List.of("RECEIVED", "DIAGNOSING", "REPAIRING", "WAITING_PARTS",
            "DONE", "RETURNED", "REJECTED");

    private final WarrantyService warranty;

    WarrantyAdminController(WarrantyService warranty) { this.warranty = warranty; }

    @GetMapping
    String list(@RequestParam(defaultValue = "") String status, Model model) {
        String s = STATUSES.contains(status) ? status : "";
        model.addAttribute("claims", warranty.claims(s));
        model.addAttribute("statuses", STATUSES);
        model.addAttribute("status", s);
        return "sales/warranty-list";
    }

    @PostMapping("/{code}/advance")
    String advance(@PathVariable String code, @RequestParam String to,
            @RequestParam(defaultValue = "") String resolution, @RequestParam(defaultValue = "") String cost,
            Principal p, RedirectAttributes ra) {
        try {
            BigDecimal c = cost.isBlank() ? null : new BigDecimal(cost.trim());
            warranty.advance(code, to, resolution, c, p.getName());
            ra.addFlashAttribute("success", "Đã cập nhật phiếu " + code + " → " + to + ".");
        } catch (NumberFormatException e) {
            ra.addFlashAttribute("error", "Chi phí phải là số.");
        } catch (BusinessException e) {
            ra.addFlashAttribute("error", e.getMessage());
        }
        return "redirect:/staff/sales/warranty";
    }
}
