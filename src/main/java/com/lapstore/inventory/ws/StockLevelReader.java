package com.lapstore.inventory.ws;

import java.util.List;

import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import com.lapstore.inventory.repo.InventoryBalanceRepository;

/** Đọc số tồn/giữ hiện tại để đẩy cho màn hình đang mở (chạy ở luồng nền, nên có transaction riêng). */
@Component
class StockLevelReader {
    /** onHand/held: tại chi nhánh; totalOnHand/totalHeld: cộng mọi chi nhánh của biến thể. */
    record Level(long variantId, long branchId, long onHand, long held, long totalOnHand, long totalHeld) {
        long available() { return onHand - held; }
    }

    private final InventoryBalanceRepository balances;

    StockLevelReader(InventoryBalanceRepository balances) { this.balances = balances; }

    @Transactional(readOnly = true)
    Level read(long variantId, long branchId) {
        List<Object[]> at = balances.levels(variantId, branchId);
        long onHand = at.isEmpty() ? 0 : ((Number) at.get(0)[0]).longValue();
        long held = at.isEmpty() ? 0 : ((Number) at.get(0)[1]).longValue();
        Object[] t = balances.totals(variantId).get(0);
        return new Level(variantId, branchId, onHand, held, ((Number) t[0]).longValue(), ((Number) t[1]).longValue());
    }
}
