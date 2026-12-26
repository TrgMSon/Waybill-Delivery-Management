package com.trgmson.backend.service.impl;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.Objects;

import org.hibernate.exception.ConstraintViolationException;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.trgmson.backend.dto.cod.CodSettlementRequest;
import com.trgmson.backend.dto.cod.CodSettlementResponse;
import com.trgmson.backend.exception.BadRequestException;
import com.trgmson.backend.exception.ConflictException;
import com.trgmson.backend.exception.NotFoundException;
import com.trgmson.backend.model.CodSettlement;
import com.trgmson.backend.model.Driver;
import com.trgmson.backend.model.User;
import com.trgmson.backend.model.enums.CodSettlementStatus;
import com.trgmson.backend.repository.CodRepository;
import com.trgmson.backend.repository.DriverRepository;
import com.trgmson.backend.repository.ProofOfDeliveryRepository;
import com.trgmson.backend.service.CodService;

@Service
public class CodServiceImpl implements CodService {
    private static final ZoneId SETTLEMENT_ZONE = ZoneId.of("Asia/Ho_Chi_Minh");
    private static final String UNIQUE_DRIVER_DATE_CONSTRAINT = "uq_cod_driver_date";

    private final CodRepository codRepository;
    private final DriverRepository driverRepository;
    private final ProofOfDeliveryRepository proofOfDeliveryRepository;

    public CodServiceImpl(
            CodRepository codRepository,
            DriverRepository driverRepository,
            ProofOfDeliveryRepository proofOfDeliveryRepository) {
        this.codRepository = codRepository;
        this.driverRepository = driverRepository;
        this.proofOfDeliveryRepository = proofOfDeliveryRepository;
    }

    @Override
    @Transactional
    public CodSettlementResponse submitSettlement(CodSettlementRequest request, User user) {
        if (request == null
                || request.getSettlementDate() == null
                || request.getSubmittedAmount() == null
                || request.getSubmittedAmount().compareTo(BigDecimal.ZERO) < 0) {
            throw new BadRequestException("Thông tin đối soát COD không hợp lệ");
        }
        LocalDate settlementDate = request.getSettlementDate();
        if (settlementDate.isAfter(LocalDate.now(SETTLEMENT_ZONE))) {
            throw new BadRequestException("Không thể đối soát cho ngày trong tương lai");
        }

        Driver driver = driverRepository.findByUserId(user.getId())
                .orElseThrow(() -> new NotFoundException("Không tìm thấy hồ sơ tài xế."));

        if (codRepository.existsByDriverIdAndSettlementDate(driver.getId(), settlementDate)) {
            throw new ConflictException("Bạn đã nộp đối soát COD cho ngày này.");
        }

        Instant from = settlementDate.atStartOfDay(SETTLEMENT_ZONE).toInstant();
        Instant to = settlementDate.plusDays(1).atStartOfDay(SETTLEMENT_ZONE).toInstant();
        BigDecimal expectedAmount = proofOfDeliveryRepository.sumCodAmountForDriverBetween(
                driver.getId(), from, to);
        BigDecimal submittedAmount = request.getSubmittedAmount();
        Objects.requireNonNull(expectedAmount, "Tổng COD kỳ vọng không được để trống");

        CodSettlement settlement = CodSettlement.builder()
                .driver(driver)
                .settlementDate(settlementDate)
                .expectedAmount(expectedAmount)
                .submittedAmount(submittedAmount)
                .status(expectedAmount.compareTo(submittedAmount) == 0
                        ? CodSettlementStatus.MATCHED
                        : CodSettlementStatus.DISCREPANCY)
                .note(normalizeNote(request.getNote()))
                .build();

        try {
            return toResponse(codRepository.saveAndFlush(settlement));
        } catch (DataIntegrityViolationException exception) {
            if (isDriverDateConstraintViolation(exception)) {
                throw new ConflictException("Bạn đã nộp đối soát COD cho ngày này.");
            }
            throw exception;
        }
    }

    @Override
    @Transactional(readOnly = true)
    public Page<CodSettlementResponse> getMySettlements(
            LocalDate settlementDate, Pageable pageable, User user) {
        Driver driver = driverRepository.findByUserId(user.getId())
                .orElseThrow(() -> new NotFoundException("Không tìm thấy hồ sơ tài xế."));
        return codRepository.findFiltered(driver.getId(), settlementDate, pageable)
                .map(this::toResponse);
    }

    @Override
    @Transactional(readOnly = true)
    public Page<CodSettlementResponse> getSettlements(
            Long driverId, LocalDate settlementDate, Pageable pageable) {
        if (driverId != null && !driverRepository.existsById(driverId)) {
            throw new NotFoundException("Không tìm thấy hồ sơ tài xế.");
        }
        return codRepository.findFiltered(driverId, settlementDate, pageable)
                .map(this::toResponse);
    }

    private CodSettlementResponse toResponse(CodSettlement settlement) {
        return CodSettlementResponse.builder()
                .id(settlement.getId())
                .driverId(settlement.getDriver().getId())
                .driverName(settlement.getDriver().getUser().getFullName())
                .settlementDate(settlement.getSettlementDate())
                .expectedAmount(settlement.getExpectedAmount())
                .submittedAmount(settlement.getSubmittedAmount())
                .status(settlement.getStatus())
                .note(settlement.getNote())
                .createdAt(settlement.getCreatedAt())
                .updatedAt(settlement.getUpdatedAt())
                .build();
    }

    private String normalizeNote(String note) {
        return note == null || note.isBlank() ? null : note.trim();
    }

    private boolean isDriverDateConstraintViolation(DataIntegrityViolationException exception) {
        Throwable cause = exception;
        while (cause != null) {
            if (cause instanceof ConstraintViolationException violation
                    && UNIQUE_DRIVER_DATE_CONSTRAINT.equals(violation.getConstraintName())) {
                return true;
            }
            cause = cause.getCause();
        }
        return false;
    }
}
