package com.trgmson.backend.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import com.trgmson.backend.model.CodSettlement;

public interface CodRepository extends JpaRepository<CodSettlement, Long> {
    
}
