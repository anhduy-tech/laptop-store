package com.lapstore.aftersales.dto;

import java.util.List;

/** Kết quả tra cứu bảo hành của một máy (cho khách). */
public record WarrantyStatusView(String serial, String product, String variant, String warrantyStart, String warrantyEnd,
        boolean inWarranty, List<ClaimView> claims) {

    public record ClaimView(String code, String status, String receivedAt, String resolution) {}
}
