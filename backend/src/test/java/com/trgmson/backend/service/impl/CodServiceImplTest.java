package com.trgmson.backend.service.impl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.Optional;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import com.trgmson.backend.dto.cod.CodSettlementRequest;
import com.trgmson.backend.exception.ConflictException;
import com.trgmson.backend.model.CodSettlement;
import com.trgmson.backend.model.Driver;
import com.trgmson.backend.model.User;
import com.trgmson.backend.model.enums.CodSettlementStatus;
import com.trgmson.backend.repository.CodRepository;
import com.trgmson.backend.repository.DriverRepository;
import com.trgmson.backend.repository.ProofOfDeliveryRepository;

@ExtendWith(MockitoExtension.class)
class CodServiceImplTest {
    @Mock
    private CodRepository codRepository;

    @Mock
    private DriverRepository driverRepository;

    @Mock
    private ProofOfDeliveryRepository proofOfDeliveryRepository;

    @InjectMocks
    private CodServiceImpl codService;

    private User user;
    private Driver driver;
    private LocalDate settlementDate;

    @BeforeEach
    void setUp() {
        user = User.builder().id(10L).fullName("Driver One").build();
        driver = Driver.builder().id(20L).user(user).build();
        settlementDate = LocalDate.now();
        when(driverRepository.findByUserId(user.getId())).thenReturn(Optional.of(driver));
    }

    @Test
    void submitSettlementMarksEqualAmountsAsMatched() {
        stubNewSubmission();
        when(proofOfDeliveryRepository.sumCodAmountForDriverBetween(
                eq(driver.getId()), any(), any()))
                .thenReturn(new BigDecimal("125.50"));

        var response = codService.submitSettlement(
                new CodSettlementRequest(settlementDate, new BigDecimal("125.50"), null), user);

        assertEquals(CodSettlementStatus.MATCHED, response.getStatus());
        assertEquals(new BigDecimal("125.50"), response.getExpectedAmount());
        assertEquals(driver.getId(), response.getDriverId());
        verify(codRepository).saveAndFlush(any());
    }

    @Test
    void submitSettlementMarksDifferentAmountsAsDiscrepancy() {
        stubNewSubmission();
        when(proofOfDeliveryRepository.sumCodAmountForDriverBetween(
                eq(driver.getId()), any(), any()))
                .thenReturn(new BigDecimal("125.50"));

        var response = codService.submitSettlement(
                new CodSettlementRequest(settlementDate, new BigDecimal("120.00"), null), user);

        assertEquals(CodSettlementStatus.DISCREPANCY, response.getStatus());
    }

    @Test
    void submitSettlementRejectsSecondSubmissionForSameDriverAndDate() {
        when(codRepository.existsByDriverIdAndSettlementDate(driver.getId(), settlementDate)).thenReturn(true);

        assertThrows(ConflictException.class, () -> codService.submitSettlement(
                new CodSettlementRequest(settlementDate, BigDecimal.ZERO, null), user));

        verify(proofOfDeliveryRepository, never()).sumCodAmountForDriverBetween(any(), any(), any());
        verify(codRepository, never()).saveAndFlush(any());
    }

    private void stubNewSubmission() {
        when(codRepository.existsByDriverIdAndSettlementDate(driver.getId(), settlementDate)).thenReturn(false);
        when(codRepository.saveAndFlush(any(CodSettlement.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));
    }
}
