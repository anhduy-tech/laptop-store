package com.lapstore.web.shop;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.lapstore.aftersales.service.WarrantyService;
import com.lapstore.common.exception.BusinessException;

/** Khách tra cứu bảo hành bằng serial + SĐT và gửi phiếu bảo hành. */
@Controller
@RequestMapping("/shop/warranty")
class WarrantyController {
    private final WarrantyService warranty;

    WarrantyController(WarrantyService warranty) { this.warranty = warranty; }

    @GetMapping
    String form() { return "aftersales/warranty"; }

    @PostMapping("/lookup")
    String lookup(@RequestParam String serial, @RequestParam String phone, Model model) {
        model.addAttribute("serial", serial);
        model.addAttribute("phone", phone);
        try {
            model.addAttribute("status", warranty.lookup(serial, phone));
        } catch (BusinessException e) {
            model.addAttribute("error", e.getMessage());
        }
        return "aftersales/warranty";
    }

    @PostMapping("/claim")
    String claim(@RequestParam String serial, @RequestParam String phone, @RequestParam String issue,
            RedirectAttributes ra) {
        try {
            String code = warranty.submitClaim(serial, phone, issue);
            ra.addFlashAttribute("success", "Đã tạo phiếu bảo hành " + code + ". Vui lòng mang máy đến cửa hàng gần nhất.");
        } catch (BusinessException e) {
            ra.addFlashAttribute("error", e.getMessage());
        }
        return "redirect:/shop/warranty";
    }
}
