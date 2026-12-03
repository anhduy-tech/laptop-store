package com.lapstore.web.shop;

import com.lapstore.catalog.dto.ProductDetail;
import com.lapstore.catalog.dto.ProductCard;
import com.lapstore.catalog.dto.ProductSearchFilter;
import com.lapstore.catalog.service.CatalogService;
import com.lapstore.common.web.Text;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.util.UriComponentsBuilder;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;

/** SH-01 danh sách laptop · SH-02 chi tiết sản phẩm. */
@Controller
@RequestMapping("/shop")
class ShopCatalogController {
    private static final int PAGE_SIZE = 12;

    private final CatalogService catalog;

    ShopCatalogController(CatalogService catalog) { this.catalog = catalog; }

    @GetMapping({"", "/"})
    String index(@RequestParam(required = false) String q,
                 @RequestParam(required = false) String brand,
                 @RequestParam(required = false) Long minPrice,
                 @RequestParam(required = false) Long maxPrice,
                 @RequestParam(required = false) String cpu,
                 @RequestParam(required = false) String gpu,
                 @RequestParam(required = false) Integer ramGb,
                 @RequestParam(required = false) Integer storageGb,
                 @RequestParam(defaultValue = "false") boolean inStock,
                 @RequestParam(name = "page", defaultValue = "0") int pageNo,
                 Model model) {
        String keyword = Text.orEmpty(q);
        String selected = Text.orEmpty(brand);
        ProductSearchFilter filter = new ProductSearchFilter(minPrice, maxPrice, Text.blankToNull(cpu),
                Text.blankToNull(gpu), ramGb, storageGb, inStock);
        Page<ProductCard> results = catalog.searchProducts(keyword, selected, filter,
                PageRequest.of(Math.max(pageNo, 0), PAGE_SIZE));
        if (results.getTotalPages() > 0 && results.getNumber() >= results.getTotalPages()) {
            results = catalog.searchProducts(keyword, selected, filter,
                    PageRequest.of(results.getTotalPages() - 1, PAGE_SIZE));
        }
        model.addAttribute("page", results);
        model.addAttribute("brands", catalog.brandNames());
        model.addAttribute("specs", catalog.filterChoices());
        model.addAttribute("filter", filter);
        model.addAttribute("q", keyword);
        model.addAttribute("selectedBrand", selected);
        UriComponentsBuilder pager = UriComponentsBuilder.fromPath("/shop");
        boolean hasPagerParams = false;
        if (!keyword.isBlank()) {
            pager.queryParam("q", keyword);
            hasPagerParams = true;
        }
        if (!selected.isBlank()) {
            pager.queryParam("brand", selected);
            hasPagerParams = true;
        }
        if (minPrice != null) {
            pager.queryParam("minPrice", minPrice);
            hasPagerParams = true;
        }
        if (maxPrice != null) {
            pager.queryParam("maxPrice", maxPrice);
            hasPagerParams = true;
        }
        if (filter.cpu() != null) {
            pager.queryParam("cpu", filter.cpu());
            hasPagerParams = true;
        }
        if (filter.gpu() != null) {
            pager.queryParam("gpu", filter.gpu());
            hasPagerParams = true;
        }
        if (ramGb != null) {
            pager.queryParam("ramGb", ramGb);
            hasPagerParams = true;
        }
        if (storageGb != null) {
            pager.queryParam("storageGb", storageGb);
            hasPagerParams = true;
        }
        if (inStock) {
            pager.queryParam("inStock", true);
            hasPagerParams = true;
        }
        model.addAttribute("pagerBase", pager.build().encode().toUriString() + (hasPagerParams ? "&" : "?"));
        return "shop/index";
    }

    @GetMapping("/products/{id}")
    String detail(@PathVariable long id, Model model) {
        ProductDetail product = catalog.getProduct(id);
        model.addAttribute("product", product);
        model.addAttribute("variants", product.variants());
        var selectedVariant = product.variants().stream().filter(v -> v.available()).findFirst()
                .orElse(product.variants().stream().findFirst().orElse(null));
        model.addAttribute("selectedVariantId", selectedVariant == null ? null : selectedVariant.id());
        model.addAttribute("selectedColorId", selectedVariant == null ? null : selectedVariant.colorId());
        model.addAttribute("hasAvailableVariant", selectedVariant != null && selectedVariant.available());
        return "shop/product-detail";
    }
}
