package com.lapstore.reporting.repo;

import java.time.LocalDate;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.lapstore.reporting.domain.DailyVariantSales;

public interface DailyVariantSalesRepository extends JpaRepository<DailyVariantSales, Long> {

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("delete from DailyVariantSales d where d.reportDate = :date")
    int deleteByDate(@Param("date") LocalDate date);
}
