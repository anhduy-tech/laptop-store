package com.lapstore.catalog.dto;

public record ProductSearchFilter(Long minPrice, Long maxPrice, String cpu, String gpu, Integer ramGb,
                                  Integer storageGb, boolean inStock) {
    public static ProductSearchFilter empty() {
        return new ProductSearchFilter(null, null, null, null, null, null, false);
    }
}
