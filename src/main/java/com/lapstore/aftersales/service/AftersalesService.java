package com.lapstore.aftersales.service;

import java.util.List;

import com.lapstore.aftersales.dto.ReturnCommand;
import com.lapstore.aftersales.dto.ReturnRow;
import com.lapstore.aftersales.dto.ReturnStatusView;

public interface AftersalesService {
    /**
     * Tạo yêu cầu đổi trả ở trạng thái REQUESTED.
     * @throws com.lapstore.common.exception.BusinessException đơn/serial không khớp, quá hạn đổi trả...
     */
    void createReturnRequest(ReturnCommand command);

    List<ReturnStatusView> lookupReturns(String orderCode, String phone);

    // ---- nhân viên xử lý (cần quyền ORDER_FULFILL) ----
    // Luồng: REQUESTED -> APPROVED -> RECEIVED -> COMPLETED; có thể REJECTED khi còn REQUESTED/APPROVED.

    /** @param status null/rỗng = tất cả */
    List<ReturnRow> returns(String status);

    void approve(String code, String username);

    void reject(String code, String note, String username);

    /** Nhận máy về và ghi tình trạng. @param condition GOOD | DEFECTIVE */
    void receive(String code, String condition, String username);

    /**
     * Chốt xử lý (BR-12): cập nhật serial theo quyết định.
     * @param decision RESTOCK (nhập lại kho, chỉ khi tình trạng GOOD) | WARRANTY | DEFECTIVE
     */
    void complete(String code, String decision, String note, String username);
}
