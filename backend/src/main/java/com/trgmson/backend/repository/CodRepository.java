package com.trgmson.backend.repository;

import java.time.LocalDate;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.trgmson.backend.model.CodSettlement;

public interface CodRepository extends JpaRepository<CodSettlement, Long> {
    boolean existsByDriverIdAndSettlementDate(Long driverId, LocalDate settlementDate);

    @Query("""
            select settlement
            from CodSettlement settlement
            where (:driverId is null or settlement.driver.id = :driverId)
              and (:settlementDate is null or settlement.settlementDate = :settlementDate)
            """)
    Page<CodSettlement> findFiltered(
            @Param("driverId") Long driverId,
            @Param("settlementDate") LocalDate settlementDate,
            Pageable pageable);
}
