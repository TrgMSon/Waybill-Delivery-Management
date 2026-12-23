package com.trgmson.backend.repository;

import java.util.Optional;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

import com.trgmson.backend.model.Driver;
import com.trgmson.backend.model.ProofOfDelivery;


public interface ProofOfDeliveryRepository extends JpaRepository<ProofOfDelivery, Long> {
    Optional<ProofOfDelivery> findByShipmentId(long id);

    Page<ProofOfDelivery> findByDriver(Driver driver, Pageable pageable);

    boolean existsByShipmentId(Long shipmentId);
}
