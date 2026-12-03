package com.lapstore.aftersales.dto;

/** Một yêu cầu đổi trả cho màn nhân viên. type: RETURN | EXCHANGE; status: REQUESTED | APPROVED | RECEIVED | COMPLETED | REJECTED. */
public record ReturnRow(String code, String orderCode, String customerName, String type, String serial,
        String condition, String decision, String reason, String status, String requestedAt) {}
