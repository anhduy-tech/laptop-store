package com.lapstore.sales.service;

import com.lapstore.sales.dto.CheckoutRequest;
import com.lapstore.sales.dto.PickupBranchOption;
import com.lapstore.sales.dto.VoucherPreview;
import java.util.List;

/** Chốt đơn online (mục 4.5, 4.7, 4.8): giữ số lượng, tính giá/voucher, tạo đơn, xóa giỏ. */
public interface OnlineOrderService {
    /**
     * @return mã đơn
     * @throws com.lapstore.common.exception.BusinessException giỏ trống, hết hàng, voucher sai...
     */
    String placeOrder(String cartToken, CheckoutRequest request);

    List<PickupBranchOption> pickupBranches(String cartToken);

    /**
     * Xem trước giảm giá voucher cho giỏ hiện tại và gợi ý voucher dùng được (không ghi gì).
     * @param code mã khách đang nhập, có thể rỗng
     * @param phone SĐT khách (để kiểm tra giới hạn theo khách), có thể rỗng
     */
    VoucherPreview previewVoucher(String cartToken, String code, String phone);
}
