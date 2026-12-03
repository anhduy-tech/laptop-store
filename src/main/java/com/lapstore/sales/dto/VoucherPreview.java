package com.lapstore.sales.dto;

import java.util.List;

/**
 * Xem trước giá ở bước thanh toán (không ghi gì vào CSDL).
 * @param applied true nếu mã đang nhập dùng được; khi false, {@code message} nêu lý do (rỗng nếu chưa nhập mã)
 */
public record VoucherPreview(boolean applied, String message, long subtotal, long campaignDiscount, long voucherDiscount,
        long total, List<VoucherSuggestion> suggestions) {}
