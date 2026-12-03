package com.lapstore.sales.dto;

public record MockBankPaymentView(String orderCode, long amount, String status, String statusLabel) {
}
