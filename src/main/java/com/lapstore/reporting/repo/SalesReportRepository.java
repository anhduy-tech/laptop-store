package com.lapstore.reporting.repo;

import java.time.Instant;
import java.util.List;

import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.Repository;
import org.springframework.data.repository.query.Param;

import com.lapstore.sales.domain.CustomerOrder;

/**
 * Truy vấn tổng hợp cho báo cáo. Chỉ đọc. branchId = 0 nghĩa là tất cả chi nhánh
 * (dùng giá trị mốc thay vì null để tránh lỗi bind null không có kiểu trên Oracle).
 */
public interface SalesReportRepository extends Repository<CustomerOrder, Long> {

    /** Mỗi dòng: [orderId, completedAt, branchId, branchName, totalAmount]. */
    @Query("""
            select o.id, o.completedAt, b.id, b.name, o.totalAmount
            from CustomerOrder o left join o.fulfillBranch b
            where o.status = 'COMPLETED'
              and o.completedAt >= :from and o.completedAt < :to
              and (:branchId = 0 or b.id = :branchId)
            """)
    List<Object[]> completedOrders(@Param("from") Instant from, @Param("to") Instant to,
            @Param("branchId") long branchId);

    /** Mỗi dòng: [orderId, tổng giá vốn các serial đã bán trong đơn]. */
    @Query("""
            select o.id, coalesce(sum(s.costPrice), 0)
            from SerialItem s join s.orderItem oi join oi.order o
            where o.status = 'COMPLETED'
              and o.completedAt >= :from and o.completedAt < :to
            group by o.id
            """)
    List<Object[]> costByOrder(@Param("from") Instant from, @Param("to") Instant to);

    // ---- dùng cho job tổng hợp theo ngày ----

    /** [branchId, số đơn, tạm tính, giảm giá, tổng thu] của đơn COMPLETED trong khoảng. */
    @Query("""
            select b.id, count(o), coalesce(sum(o.subtotal), 0), coalesce(sum(o.discountTotal), 0),
                   coalesce(sum(o.totalAmount), 0)
            from CustomerOrder o join o.fulfillBranch b
            where o.status = 'COMPLETED' and o.completedAt >= :from and o.completedAt < :to
            group by b.id
            """)
    List<Object[]> orderStatsByBranch(@Param("from") Instant from, @Param("to") Instant to);

    /** [variantId, branchId, số máy, doanh thu theo đơn giá, giá vốn]. */
    @Query("""
            select v.id, b.id, count(s), coalesce(sum(oi.unitPrice), 0), coalesce(sum(s.costPrice), 0)
            from SerialItem s join s.orderItem oi join oi.order o join o.fulfillBranch b join s.variant v
            where o.status = 'COMPLETED' and o.completedAt >= :from and o.completedAt < :to
            group by v.id, b.id
            """)
    List<Object[]> variantStats(@Param("from") Instant from, @Param("to") Instant to);

    /** [branchId, số yêu cầu trả hàng đã chốt, tổng tiền hoàn]. */
    @Query("""
            select b.id, count(distinct r.id), coalesce(sum(i.refundAmount), 0)
            from ReturnRequestItem i join i.returnRequest r join r.order o join o.fulfillBranch b
            where r.status = 'COMPLETED' and r.requestType = 'RETURN'
              and r.resolvedAt >= :from and r.resolvedAt < :to
            group by b.id
            """)
    List<Object[]> returnStatsByBranch(@Param("from") Instant from, @Param("to") Instant to);
}
