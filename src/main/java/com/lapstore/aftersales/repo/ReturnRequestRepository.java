package com.lapstore.aftersales.repo;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.lapstore.aftersales.domain.ReturnRequest;

public interface ReturnRequestRepository extends JpaRepository<ReturnRequest, Long> {

    boolean existsByCode(String code);

    @EntityGraph(attributePaths = { "order" })
    Optional<ReturnRequest> findByCode(String code);

    @EntityGraph(attributePaths = { "order" })
    List<ReturnRequest> findByOrder_IdOrderByRequestedAtDesc(Long orderId);

    @EntityGraph(attributePaths = { "order" })
    @Query("""
            select r from ReturnRequest r
            where (:status is null or r.status = :status)
            order by r.requestedAt desc, r.id desc
            """)
    List<ReturnRequest> search(@Param("status") String status);
}
