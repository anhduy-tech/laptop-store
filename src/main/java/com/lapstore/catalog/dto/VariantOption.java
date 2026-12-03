package com.lapstore.catalog.dto;

/** Một cấu hình (variant) chọn được ở SH-02. */
public record VariantOption(Long id, String variantName, Long colorId, String colorName, String colorHex,
                            Long currentPrice, boolean available) {}
