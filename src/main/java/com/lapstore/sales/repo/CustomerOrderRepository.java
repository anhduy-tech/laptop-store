package com.lapstore.sales.repo;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.Set;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.lapstore.sales.domain.CustomerOrder;

public interface CustomerOrderRepository extends JpaRepository<CustomerOrder, Long> {

    boolean existsByOrderCode(String orderCode);

    Optional<CustomerOrder> findByOrderCodeIgnoreCase(String orderCode);

    long countByPlacedAtGreaterThanEqualAndPlacedAtLessThanAndStatusNot(
            Instant from, Instant to, String excludedStatus);

    @Query("""
            select coalesce(sum(o.totalAmount), 0)
            from CustomerOrder o
            where o.status = 'COMPLETED'
              and o.completedAt >= :from and o.completedAt < :to
            """)
    BigDecimal sumCompletedRevenueBetween(@Param("from") Instant from, @Param("to") Instant to);

    Optional<CustomerOrder> findByOrderCodeIgnoreCaseAndCustomerPhone(String orderCode, String customerPhone);

    Optional<CustomerOrder> findFirstByChannelAndStatusAndHandledBy_UsernameOrderByIdDesc(
            String channel, String status, String username);

    long countByHandledBy_IdAndChannelAndStatus(Long staffId, String channel, String status);

    boolean existsByShiftAssignment_Id(Long assignmentId);

    @Query("select distinct o.shiftAssignment.id from CustomerOrder o where o.shiftAssignment.id in :ids")
    Set<Long> findShiftAssignmentIdsWithOrders(@Param("ids") Collection<Long> ids);

    @Query("""
            select o from CustomerOrder o
            where (:status is null or o.status = :status)
              and (:kw is null
                   or lower(o.orderCode) like lower(concat('%', :kw, '%'))
                   or o.customerPhone like concat('%', :kw, '%')
                   or lower(o.customerName) like lower(concat('%', :kw, '%')))
            order by o.placedAt desc, o.id desc
            """)
    List<CustomerOrder> search(@Param("status") String status, @Param("kw") String kw);
}
