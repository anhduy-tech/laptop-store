package com.lapstore.inventory.repo;

import java.time.Instant;
import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.lapstore.inventory.domain.InventoryBalance;

public interface InventoryBalanceRepository extends JpaRepository<InventoryBalance, InventoryBalance.Id> {

    /**
     * Đổi held_qty bằng MỘT lệnh UPDATE: vừa kiểm điều kiện vừa ghi, không "đọc rồi
     * mới ghi".
     * Hai luồng cùng giữ chiếc cuối cùng -> Oracle xếp hàng, luồng sau kiểm lại
     * WHERE và nhận 0 dòng.
     * Điều kiện giữ 0 ≤ held_qty ≤ on_hand (khớp CHECK của bảng).
     *
     * @return số dòng bị ảnh hưởng: 1 = thành công, 0 = không đủ tồn (hoặc chưa có
     *         dòng tồn)
     */
    @Modifying(flushAutomatically = true)
    @Query("""
            update InventoryBalance b
               set b.heldQty = b.heldQty + :delta,
                   b.version = b.version + 1,
                   b.updatedAt = :now
             where b.id.variantId = :variantId
               and b.id.branchId = :branchId
               and b.heldQty + :delta >= 0
               and b.heldQty + :delta <= b.onHand
            """)
    int addHeld(@Param("variantId") Long variantId, @Param("branchId") Long branchId,
            @Param("delta") int delta, @Param("now") Instant now);

    /**
     * Đổi on_hand bằng MỘT lệnh UPDATE có điều kiện (nhập kho: delta > 0, xuất/chuyển đi: delta < 0).
     * Không cho on_hand xuống dưới 0 hoặc dưới held_qty (khớp CHECK của bảng).
     *
     * @return 1 = thành công; 0 = chưa có dòng tồn (khi delta > 0) hoặc không đủ tồn khả dụng
     */
    @Modifying(flushAutomatically = true)
    @Query("""
            update InventoryBalance b
               set b.onHand = b.onHand + :delta,
                   b.version = b.version + 1,
                   b.updatedAt = :now
             where b.id.variantId = :variantId
               and b.id.branchId = :branchId
               and b.onHand + :delta >= 0
               and b.onHand + :delta >= b.heldQty
            """)
    int addOnHand(@Param("variantId") Long variantId, @Param("branchId") Long branchId,
            @Param("delta") int delta, @Param("now") Instant now);

    @Query("select coalesce(sum(b.onHand - b.heldQty), 0) from InventoryBalance b where b.id.variantId = :variantId")
    long sumAvailableByVariantId(@Param("variantId") Long variantId);

    @Query("""
            select b.id.variantId, sum(b.onHand - b.heldQty)
            from InventoryBalance b
            where b.id.variantId in :variantIds and b.branch.active = true
            group by b.id.variantId
            """)
    List<Object[]> sumAvailableByVariantIds(@Param("variantIds") List<Long> variantIds);

    @Query("""
            select coalesce(max(b.onHand - b.heldQty), 0)
            from InventoryBalance b
            where b.id.variantId = :variantId and b.branch.active = true
            """)
    long maxAvailableByVariantId(@Param("variantId") Long variantId);

    List<InventoryBalance> findById_VariantId(Long variantId);


    /** [on_hand, held_qty] của một biến thể tại một chi nhánh (rỗng nếu chưa có dòng tồn). */
    @Query("select b.onHand, b.heldQty from InventoryBalance b where b.id.variantId = :variantId and b.id.branchId = :branchId")
    List<Object[]> levels(@Param("variantId") Long variantId, @Param("branchId") Long branchId);

    /** [tổng on_hand, tổng held_qty] của một biến thể trên mọi chi nhánh. */
    @Query("select coalesce(sum(b.onHand), 0), coalesce(sum(b.heldQty), 0) from InventoryBalance b where b.id.variantId = :variantId")
    List<Object[]> totals(@Param("variantId") Long variantId);
}
