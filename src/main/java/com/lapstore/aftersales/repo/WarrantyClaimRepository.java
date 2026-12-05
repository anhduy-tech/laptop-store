package com.lapstore.aftersales.repo;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.lapstore.aftersales.domain.WarrantyClaim;

public interface WarrantyClaimRepository extends JpaRepository<WarrantyClaim, Long> {

    boolean existsByCode(String code);

    @EntityGraph(attributePaths = { "serial", "serial.variant", "serial.variant.product", "customer" })
    Optional<WarrantyClaim> findByCode(String code);

    @EntityGraph(attributePaths = { "serial", "serial.variant", "serial.variant.product", "customer" })
    @Query("""
            select c from WarrantyClaim c
            where (:status is null or c.status = :status)
            order by c.receivedAt desc, c.id desc
            """)
    List<WarrantyClaim> search(@Param("status") String status);

    List<WarrantyClaim> findBySerial_IdOrderByReceivedAtDescIdDesc(Long serialId);

    /** Máy này còn phiếu chưa xong (chưa DONE/RETURNED/REJECTED)? */
    @Query("""
            select count(c) > 0 from WarrantyClaim c
            where c.serial.id = :serialId and c.status in ('RECEIVED', 'DIAGNOSING', 'REPAIRING', 'WAITING_PARTS')
            """)
    boolean existsOpenForSerial(@Param("serialId") Long serialId);
}
