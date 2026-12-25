package com.trgmson.backend.repository;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.Optional;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.trgmson.backend.model.Driver;
import com.trgmson.backend.model.ProofOfDelivery;


public interface ProofOfDeliveryRepository extends JpaRepository<ProofOfDelivery, Long> {
    Optional<ProofOfDelivery> findByShipmentId(long id);

    Page<ProofOfDelivery> findByDriver(Driver driver, Pageable pageable);

    boolean existsByShipmentId(Long shipmentId);

    @Query("""
            select coalesce(sum(pod.shipment.codAmount), 0)
            from ProofOfDelivery pod
            where pod.driver.id = :driverId
              and pod.deliveredAt >= :from
              and pod.deliveredAt < :to
            """)
    BigDecimal sumCodAmountForDriverBetween(
            @Param("driverId") Long driverId,
            @Param("from") Instant from,
            @Param("to") Instant to);
}
