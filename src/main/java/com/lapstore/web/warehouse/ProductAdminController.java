package com.lapstore.web.warehouse;

import java.io.IOException;
import java.util.Objects;

import org.springframework.data.domain.PageRequest;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.lapstore.catalog.dto.ProductEditRequest;
import com.lapstore.catalog.dto.ProductEditView;
import com.lapstore.catalog.service.ProductAdminService;
import com.lapstore.catalog.service.SpecService;
import com.lapstore.common.exception.BusinessException;
import com.lapstore.common.web.FormErrors;
import com.lapstore.common.web.Pages;
import com.lapstore.common.web.Text;

import jakarta.validation.Valid;

/** WH-05 bảng sản phẩm (xem) và sửa thông tin sản phẩm. Quyền sửa PRODUCT_MANAGE được kiểm ở service. */
@Controller
@RequestMapping("/staff/warehouse/products")
class ProductAdminController {
    private static final Logger log = LoggerFactory.getLogger(ProductAdminController.class);
    private static final int PAGE_SIZE = Pages.SIZE;

    private final ProductAdminService products;
    private final SpecService specs;
    private final ProductImageStorage images;

    ProductAdminController(ProductAdminService products, SpecService specs, ProductImageStorage images) {
        this.products = products;
        this.specs = specs;
        this.images = images;
    }

    @GetMapping
    String list(@RequestParam(required = false) String q, @RequestParam(required = false) String brand,
            @RequestParam(required = false) String status, @RequestParam(defaultValue = "0") int page, Model model) {
        String qq = Text.blankToNull(q);
        String bb = Text.blankToNull(brand);
        String ss = Text.blankToNull(status);
        if (ss != null && !ss.equals("ACTIVE") && !ss.equals("INACTIVE"))
            ss = null;
        model.addAttribute("page", products.search(qq, bb, ss, PageRequest.of(Math.max(page, 0), PAGE_SIZE)));
        model.addAttribute("brands", products.brandNames());
        model.addAttribute("q", qq);
        model.addAttribute("selectedBrand", bb);
        model.addAttribute("selectedStatus", ss);
        return "warehouse/products";
    }

    @GetMapping("/{productId}")
    String detail(@PathVariable long productId, Model model) {
        model.addAttribute("product", products.detail(productId));
        return "warehouse/product-detail";
    }

    @GetMapping("/{variantId}/edit")
    String editForm(@PathVariable long variantId, Model model) {
        ProductEditView item = products.get(variantId);
        if (!model.containsAttribute("form"))
            model.addAttribute("form", toForm(item));
        model.addAttribute("item", item);
        model.addAttribute("specs", specs.choices());
        return "warehouse/product-edit";
    }

    @PostMapping("/{variantId}/edit")
    String update(@PathVariable long variantId, @Valid @ModelAttribute("form") ProductEditForm form,
            BindingResult br, @RequestParam(required = false) MultipartFile imageFile,
            @RequestParam(defaultValue = "false") boolean deleteImage, RedirectAttributes ra) {
        String path = "/staff/warehouse/products/" + variantId + "/edit";
        if (br.hasErrors())
            return backToForm(form, FormErrors.of(br), null, path, ra);

        ProductEditView current = products.get(variantId);
        String oldImageUrl = current.thumbnailUrl();
        String imageUrl = oldImageUrl;
        String uploadedImageUrl = null;
        if (imageFile != null && !imageFile.isEmpty()) {
            try {
                uploadedImageUrl = images.store(imageFile);
                imageUrl = uploadedImageUrl;
            } catch (BusinessException e) {
                return backToForm(form, null, e.getMessage(), path, ra);
            } catch (IOException e) {
                log.error("Không lưu được ảnh sản phẩm cho variant {}", variantId, e);
                return backToForm(form, null, "Không lưu được ảnh tải lên. Vui lòng thử lại.", path, ra);
            }
        } else if (deleteImage) {
            imageUrl = null;
        }

        try {
            products.update(variantId, new ProductEditRequest(form.getName(), form.getSeries(), form.getReleaseYear(),
                    form.getDescription(), imageUrl, form.getProductStatus(), form.getVariantName(),
                    form.getCpu(), form.getGpu(), form.getRamGb(), form.getStorageGb(), form.getWarrantyMonths(),
                    form.getLowStockThreshold(), form.getReturnWindowDays(), form.getVariantStatus()));
        } catch (BusinessException e) {
            deleteUploadedImageAfterFailure(uploadedImageUrl, variantId);
            return backToForm(form, null, e.getMessage(), path, ra);
        } catch (RuntimeException e) {
            deleteUploadedImageAfterFailure(uploadedImageUrl, variantId);
            throw e;
        }
        String successMessage = "Đã cập nhật sản phẩm.";
        if (!Objects.equals(oldImageUrl, imageUrl) && !products.thumbnailUsedByOtherProduct(current.productId(), oldImageUrl)) {
            try {
                images.deleteManaged(oldImageUrl);
            } catch (IOException e) {
                log.error("Không xóa được ảnh cũ {} của sản phẩm {}", oldImageUrl, current.productId(), e);
                successMessage += " Không xóa được file ảnh cũ khỏi thư mục hệ thống; vui lòng kiểm tra log.";
            }
        }
        ra.addFlashAttribute("success", successMessage);
        return "redirect:/staff/warehouse/products/" + products.get(variantId).productId();
    }

    private void deleteUploadedImageAfterFailure(String imageUrl, long variantId) {
        if (imageUrl == null)
            return;
        try {
            images.deleteManaged(imageUrl);
        } catch (IOException cleanupError) {
            log.error("Không dọn được ảnh tải lên {} sau khi cập nhật sản phẩm thất bại (variant {})",
                    imageUrl, variantId, cleanupError);
        }
    }

    private static String backToForm(ProductEditForm form, java.util.Map<String, String> errors, String error,
            String path, RedirectAttributes ra) {
        ra.addFlashAttribute("form", form);
        if (errors != null)
            ra.addFlashAttribute("errors", errors);
        if (error != null)
            ra.addFlashAttribute("error", error);
        return "redirect:" + path;
    }

    private static ProductEditForm toForm(ProductEditView v) {
        ProductEditForm f = new ProductEditForm();
        f.setName(v.name());
        f.setSeries(v.series());
        f.setReleaseYear(v.releaseYear());
        f.setDescription(v.description());
        f.setProductStatus(v.productStatus());
        f.setVariantName(v.variantName());
        f.setCpu(v.cpu());
        f.setGpu(v.gpu());
        f.setRamGb(v.ramGb());
        f.setStorageGb(v.storageGb());
        f.setWarrantyMonths(v.warrantyMonths());
        f.setLowStockThreshold(v.lowStockThreshold());
        f.setReturnWindowDays(v.returnWindowDays());
        f.setVariantStatus(v.variantStatus());
        return f;
    }
}
