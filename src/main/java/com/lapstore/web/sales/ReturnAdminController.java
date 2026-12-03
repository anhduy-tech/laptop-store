package com.lapstore.web.sales;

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

import com.lapstore.aftersales.service.AftersalesService;
import com.lapstore.common.exception.BusinessException;

/** Nhân viên xử lý yêu cầu đổi trả của khách (BR-12). */
@Controller
@RequestMapping("/staff/sales/returns")
class ReturnAdminController {
    private static final List<String> STATUSES = List.of("REQUESTED", "APPROVED", "RECEIVED", "COMPLETED", "REJECTED");

    private final AftersalesService aftersales;

    ReturnAdminController(AftersalesService aftersales) { this.aftersales = aftersales; }

    @GetMapping
    String list(@RequestParam(defaultValue = "") String status, Model model) {
        String s = STATUSES.contains(status) ? status : "";
        model.addAttribute("returns", aftersales.returns(s));
        model.addAttribute("statuses", STATUSES);
        model.addAttribute("status", s);
        return "sales/return-list";
    }

    @PostMapping("/{code}/approve")
    String approve(@PathVariable String code, Principal p, RedirectAttributes ra) {
        return run(ra, "Đã duyệt yêu cầu " + code + ".", () -> aftersales.approve(code, p.getName()));
    }

    @PostMapping("/{code}/reject")
    String reject(@PathVariable String code, @RequestParam(defaultValue = "") String note, Principal p,
            RedirectAttributes ra) {
        return run(ra, "Đã từ chối yêu cầu " + code + ".", () -> aftersales.reject(code, note, p.getName()));
    }

    @PostMapping("/{code}/receive")
    String receive(@PathVariable String code, @RequestParam String condition, Principal p, RedirectAttributes ra) {
        return run(ra, "Đã nhận máy cho yêu cầu " + code + ".", () -> aftersales.receive(code, condition, p.getName()));
    }

    @PostMapping("/{code}/complete")
    String complete(@PathVariable String code, @RequestParam String decision,
            @RequestParam(defaultValue = "") String note, Principal p, RedirectAttributes ra) {
        return run(ra, "Đã hoàn tất yêu cầu " + code + ".",
                () -> aftersales.complete(code, decision, note, p.getName()));
    }

    private static String run(RedirectAttributes ra, String ok, Runnable action) {
        try {
            action.run();
            ra.addFlashAttribute("success", ok);
        } catch (BusinessException e) {
            ra.addFlashAttribute("error", e.getMessage());
        }
        return "redirect:/staff/sales/returns";
    }
}
