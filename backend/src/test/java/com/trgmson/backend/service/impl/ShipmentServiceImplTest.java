package com.trgmson.backend.service.impl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.util.Optional;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import com.trgmson.backend.exception.ConflictException;
import com.trgmson.backend.model.Shipment;
import com.trgmson.backend.model.ShipmentStatusHistory;
import com.trgmson.backend.model.User;
import com.trgmson.backend.model.enums.ShipmentStatus;
import com.trgmson.backend.repository.AssignmentRepository;
import com.trgmson.backend.repository.DriverRepository;
import com.trgmson.backend.repository.ProofOfDeliveryRepository;
import com.trgmson.backend.repository.ShipmentRepository;
import com.trgmson.backend.repository.ShipmentStatusHistoryRepository;

@ExtendWith(MockitoExtension.class)
class ShipmentServiceImplTest {
    @Mock
    private ShipmentRepository shipmentRepository;

    @Mock
    private ShipmentStatusHistoryRepository historyRepository;

    @Mock
    private AssignmentRepository assignmentRepository;

    @Mock
    private DriverRepository driverRepository;

    @Mock
    private ProofOfDeliveryRepository proofOfDeliveryRepository;

    @InjectMocks
    private ShipmentServiceImpl shipmentService;

    private Shipment shipment;

    @BeforeEach
    void setUp() {
        shipment = Shipment.builder()
                .id(100L)
                .status(ShipmentStatus.IN_TRANSIT)
                .build();
        when(shipmentRepository.findById(shipment.getId())).thenReturn(Optional.of(shipment));
    }

    @Test
    void transitionToDeliveredRejectsShipmentWithoutPod() {
        when(proofOfDeliveryRepository.existsByShipmentId(shipment.getId())).thenReturn(false);

        assertThrows(ConflictException.class, () -> shipmentService.transitionStatus(
                shipment.getId(), ShipmentStatus.DELIVERED, User.builder().id(1L).build(), null));

        assertEquals(ShipmentStatus.IN_TRANSIT, shipment.getStatus());
        verify(shipmentRepository, never()).save(any(Shipment.class));
        verify(historyRepository, never()).save(any(ShipmentStatusHistory.class));
    }

    @Test
    void transitionToDeliveredWithPodWritesStatusHistory() {
        when(proofOfDeliveryRepository.existsByShipmentId(shipment.getId())).thenReturn(true);
        when(shipmentRepository.save(any(Shipment.class))).thenAnswer(invocation -> invocation.getArgument(0));

        var response = shipmentService.transitionStatus(
                shipment.getId(), ShipmentStatus.DELIVERED, User.builder().id(1L).build(), "Đã giao");

        assertEquals(ShipmentStatus.DELIVERED.name(), response.getStatus());
        verify(shipmentRepository).save(shipment);
        verify(historyRepository).save(any(ShipmentStatusHistory.class));
    }
}
