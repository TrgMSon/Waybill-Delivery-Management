package com.trgmson.backend.service;

import java.time.LocalDate;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

import com.trgmson.backend.dto.cod.CodSettlementRequest;
import com.trgmson.backend.dto.cod.CodSettlementResponse;
import com.trgmson.backend.model.User;

public interface CodService {
    CodSettlementResponse submitSettlement(CodSettlementRequest request, User user);

    Page<CodSettlementResponse> getMySettlements(LocalDate settlementDate, Pageable pageable, User user);

    Page<CodSettlementResponse> getSettlements(
            Long driverId, LocalDate settlementDate, Pageable pageable);
}
