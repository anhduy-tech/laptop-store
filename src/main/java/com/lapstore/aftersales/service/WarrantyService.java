package com.lapstore.aftersales.service;

import java.math.BigDecimal;
import java.util.List;

import com.lapstore.aftersales.dto.WarrantyRow;
import com.lapstore.aftersales.dto.WarrantyStatusView;

/**
 * Bảo hành (BR-13). Khách tra cứu bằng serial + SĐT đặt hàng. Phiếu đi theo luồng
 * RECEIVED → DIAGNOSING → REPAIRING ⇄ WAITING_PARTS → DONE → RETURNED (hoặc REJECTED).
 */
public interface WarrantyService {

    /** @throws com.lapstore.common.exception.BusinessException serial/SĐT không khớp (thông báo chung, BR-08) */
    WarrantyStatusView lookup(String serial, String phone);

    /** Khách gửi máy bảo hành; trả mã phiếu. */
    String submitClaim(String serial, String phone, String issue);

    // ---- nhân viên (ORDER_FULFILL) ----
    List<WarrantyRow> claims(String status);

    /**
     * Chuyển trạng thái phiếu theo luồng hợp lệ.
     * @param resolution bắt buộc khi DONE hoặc REJECTED
     * @param repairCost chi phí sửa (tuỳ chọn; ngoài bảo hành thì thu khách)
     */
    void advance(String code, String newStatus, String resolution, BigDecimal repairCost, String username);
}
