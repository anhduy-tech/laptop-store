package com.lapstore.aftersales.repo;

import java.util.Collection;
import java.util.List;

import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.lapstore.aftersales.domain.ReturnRequestItem;

public interface ReturnRequestItemRepository extends JpaRepository<ReturnRequestItem, Long> {

    @EntityGraph(attributePaths = { "serial", "serial.variant", "serial.variant.product", "orderItem" })
    List<ReturnRequestItem> findByReturnRequest_IdOrderByIdAsc(Long returnRequestId);

    @EntityGraph(attributePaths = { "serial", "returnRequest" })
    List<ReturnRequestItem> findByReturnRequest_IdIn(Collection<Long> returnRequestIds);

    /** Serial đã nằm trong một yêu cầu còn đang xử lý (chưa COMPLETED/REJECTED)? */
    @Query("""
            select count(i) > 0 from ReturnRequestItem i
            where i.serial.id = :serialId and i.returnRequest.status in ('REQUESTED', 'APPROVED', 'RECEIVED')
            """)
    boolean existsOpenRequestForSerial(@Param("serialId") Long serialId);
}
