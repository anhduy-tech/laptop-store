package com.lapstore.sales.dto;

/** receiveMethod: PICKUP | DELIVERY. address chỉ bắt buộc khi DELIVERY. */
public record CheckoutRequest(String fullName, String phone, String email, String receiveMethod,
                              String address, String voucherCode, Long expectedSubtotal, Long pickupBranchId,
                              String paymentMethod) {
    public CheckoutRequest(String fullName, String phone, String email, String receiveMethod,
                           String address, String voucherCode) {
        this(fullName, phone, email, receiveMethod, address, voucherCode, null, null, "COD");
    }

    public CheckoutRequest(String fullName, String phone, String email, String receiveMethod,
                           String address, String voucherCode, Long expectedSubtotal) {
        this(fullName, phone, email, receiveMethod, address, voucherCode, expectedSubtotal, null, "COD");
    }

    public CheckoutRequest(String fullName, String phone, String email, String receiveMethod,
                           String address, String voucherCode, Long expectedSubtotal, Long pickupBranchId) {
        this(fullName, phone, email, receiveMethod, address, voucherCode, expectedSubtotal, pickupBranchId, "COD");
    }
}
