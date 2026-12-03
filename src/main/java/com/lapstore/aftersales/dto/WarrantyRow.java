package com.lapstore.aftersales.dto;

/** Một phiếu bảo hành cho màn nhân viên. */
public record WarrantyRow(String code, String serial, String product, String customerName, String issue,
        boolean inWarranty, String status, String receivedAt, String resolution, String repairCost) {}
