package com.lapstore.web.admin;

import java.time.LocalDate;
import java.time.ZoneId;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.lapstore.common.web.FormErrors;
import com.lapstore.common.web.Pages;
import com.lapstore.staff.dto.ShiftAssignCommand;
import com.lapstore.staff.dto.ShiftRow;
import com.lapstore.staff.service.StaffService;

import jakarta.validation.Valid;

/** AD-02 xếp ca: tạo, sửa và xóa phân ca (chặn sửa/xóa ca đã chấm công). */
@Controller
@RequestMapping("/admin/shifts")
class AdminShiftController {
    private static final ZoneId ZONE = ZoneId.of("Asia/Ho_Chi_Minh");
    private final StaffService staff;

    AdminShiftController(StaffService staff) {
        this.staff = staff;
    }

    @GetMapping
    String view(@RequestParam(defaultValue = "0") int page,
                @RequestParam(required = false) Long edit,
                Model model, RedirectAttributes ra) {
        ShiftForm form = new ShiftForm();
        ShiftRow editingShift = null;
        if (edit != null) {
            editingShift = staff.shift(edit);
            if (!editingShift.editable()) {
                ra.addFlashAttribute("error", "Không thể sửa ca đã vào / đã chấm công.");
                return "redirect:/admin/shifts";
            }
            form.setUserId(editingShift.userId());
            form.setTemplateId(editingShift.templateId());
            form.setBranchId(editingShift.branchId());
            form.setWorkDate(LocalDate.parse(editingShift.workDateIso()));
        }
        model.addAttribute("form", form);
        model.addAttribute("editingShift", editingShift);
        model.addAttribute("minWorkDate", LocalDate.now(ZONE).toString());
        model.addAttribute("users", staff.userOptions());
        model.addAttribute("templates", staff.shiftTemplates());
        model.addAttribute("branches", staff.branchOptions());
        var p = Pages.of(staff.shifts(), page);
        model.addAttribute("assignments", p.getContent());
        model.addAttribute("assignmentsPage", p);
        return "admin/shifts";
    }

    @PostMapping
    String assign(@Valid @ModelAttribute("form") ShiftForm form, BindingResult br, RedirectAttributes ra) {
        if (br.hasErrors()) {
            ra.addFlashAttribute("error", FormErrors.first(br));
            return "redirect:/admin/shifts";
        }
        staff.assignShift(new ShiftAssignCommand(form.getUserId(), form.getTemplateId(), form.getBranchId(),
                form.getWorkDate()));
        ra.addFlashAttribute("success", "Đã phân ca.");
        return "redirect:/admin/shifts";
    }

    @PostMapping("/{id}/edit")
    String update(@PathVariable long id, @Valid @ModelAttribute("form") ShiftForm form, BindingResult br,
                  RedirectAttributes ra) {
        if (br.hasErrors()) {
            ra.addFlashAttribute("error", FormErrors.first(br));
            return "redirect:/admin/shifts?edit=" + id;
        }
        staff.updateShift(id, new ShiftAssignCommand(form.getUserId(), form.getTemplateId(), form.getBranchId(),
                form.getWorkDate()));
        ra.addFlashAttribute("success", "Đã cập nhật ca làm việc.");
        return "redirect:/admin/shifts";
    }

    @PostMapping("/{id}/delete")
    String delete(@PathVariable long id, RedirectAttributes ra) {
        staff.deleteShift(id);
        ra.addFlashAttribute("success", "Đã xóa ca làm việc.");
        return "redirect:/admin/shifts";
    }
}
