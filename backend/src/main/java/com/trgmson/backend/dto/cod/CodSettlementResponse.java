package com.trgmson.backend.dto.cod;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;

import com.trgmson.backend.model.enums.CodSettlementStatus;

import lombok.Builder;
import lombok.Value;

@Value
@Builder
public class CodSettlementResponse {
    Long id;
    Long driverId;
    String driverName;
    LocalDate settlementDate;
    BigDecimal expectedAmount;
    BigDecimal submittedAmount;
    CodSettlementStatus status;
    String note;
    Instant createdAt;
    Instant updatedAt;
}
