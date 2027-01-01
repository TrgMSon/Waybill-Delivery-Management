package com.trgmson.backend.service.impl;

import java.util.List;
import java.util.Optional;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import com.trgmson.backend.dto.pod.CreatePodRequest;
import com.trgmson.backend.dto.pod.PodResponse;
import com.trgmson.backend.exception.ConflictException;
import com.trgmson.backend.exception.ForbiddenException;
import com.trgmson.backend.model.Driver;
import com.trgmson.backend.model.ProofOfDelivery;
import com.trgmson.backend.model.Shipment;
import com.trgmson.backend.model.User;
import com.trgmson.backend.model.enums.AssignmentStatus;
import com.trgmson.backend.model.enums.ShipmentStatus;
import com.trgmson.backend.repository.AssignmentRepository;
import com.trgmson.backend.repository.DriverRepository;
import com.trgmson.backend.repository.ProofOfDeliveryRepository;
import com.trgmson.backend.repository.ShipmentRepository;
import com.trgmson.backend.service.PodStorageService;
import com.trgmson.backend.service.ProofOfDeliveryService;
import com.trgmson.backend.service.ShipmentService;

@Service
public class ProofOfDeliveryServiceImpl implements ProofOfDeliveryService {
    private static final List<AssignmentStatus> ACTIVE_STATUSES = List.of(AssignmentStatus.ACCEPTED);

    private ProofOfDeliveryRepository proofOfDeliveryRepository;
    private ShipmentRepository shipmentRepository;
    private DriverRepository driverRepository;
    private AssignmentRepository assignmentRepository;
    private PodStorageService podStorageService;
    private ShipmentService shipmentService;

    public ProofOfDeliveryServiceImpl(ProofOfDeliveryRepository proofOfDeliveryRepository,
            ShipmentRepository shipmentRepository, DriverRepository driverRepository,
            AssignmentRepository assignmentRepository, PodStorageService podStorageService,
            ShipmentService shipmentService) {
        this.proofOfDeliveryRepository = proofOfDeliveryRepository;
        this.shipmentRepository = shipmentRepository;
        this.driverRepository = driverRepository;
        this.assignmentRepository = assignmentRepository;
        this.podStorageService = podStorageService;
        this.shipmentService = shipmentService;
    }

    @Override
    @Transactional
    public PodResponse createPod(CreatePodRequest request, MultipartFile image, User currentUser) {
        Optional<Driver> driverOpt = driverRepository.findByUserId(currentUser.getId());
        if (driverOpt.isEmpty()) {
            throw new ForbiddenException("Tài khoản không có quyền truy cập chức năng này");
        }
        Driver driver = driverOpt.get();
        if (driver.getId() != request.getDriverId()) {
            throw new ForbiddenException("Tài khoản không có quyền truy cập chức năng này");
        }
        
        Optional<Shipment> shipmentOpt = shipmentRepository.findById(request.getShipmentId());
        if (shipmentOpt.isEmpty()) {
            throw new ConflictException("Đơn hàng không tồn tại");
        }

        Shipment shipment = shipmentOpt.get();
        if (!shipment.getStatus().equals(ShipmentStatus.IN_TRANSIT)) {
            throw new ConflictException("Trạng thái đơn hàng không hợp lệ");
        }

        
        boolean isDriverAccepted = assignmentRepository.existsByShipmentIdAndDriverIdAndStatusIn(
                request.getShipmentId(), request.getDriverId(), ACTIVE_STATUSES);
        if (!isDriverAccepted) {
            throw new ConflictException("Tài xế chưa chấp nhận phân công của đơn hàng này");
        }

        boolean hasPod = proofOfDeliveryRepository.existsByShipmentId(request.getShipmentId());
        if (hasPod) {
            throw new ConflictException("Đơn hàng đã có chứng nhận giao hàng");
        }

        String imageUrl = podStorageService.uploadPodImage(image, shipment.getId());

        ProofOfDelivery pod = new ProofOfDelivery();
        pod.setShipment(shipment);
        pod.setDriver(driver);
        pod.setImageUrl(imageUrl);
        pod.setReceiverName(request.getReceiverName());
        pod.setNote(request.getNote());

        ProofOfDelivery savedPod = proofOfDeliveryRepository.saveAndFlush(pod);
        shipmentService.transitionStatus(
                shipment.getId(),
                ShipmentStatus.DELIVERED,
                driver.getUser(),
                request.getNote());

        return PodResponse.builder()
                .id(savedPod.getId())
                .shipmentId(savedPod.getShipment().getId())
                .driverId(savedPod.getDriver().getId())
                .imageUrl(savedPod.getImageUrl())
                .receiverName(savedPod.getReceiverName())
                .note(savedPod.getNote())
                .build();
    }

    @Override
    public PodResponse getPodByShipmentId(Long shipmentId, User currentUser) {
        Optional<Driver> driverOpt = driverRepository.findByUserId(currentUser.getId());
        if (driverOpt.isEmpty()) {
            throw new ForbiddenException("Tài khoản không có quyền truy cập chức năng này");
        }

        Optional<Shipment> shipmentOpt = shipmentRepository.findById(shipmentId);
        if (shipmentOpt.isEmpty()) {
            throw new ConflictException("Đơn hàng không tồn tại");
        }

        Optional<ProofOfDelivery> proofOfDeliveryOpt = proofOfDeliveryRepository.findByShipmentId(shipmentId);
        if (proofOfDeliveryOpt.isEmpty()) {
            throw new ConflictException("Không tồn tại bằng chứng giao hàng của đơn hàng");
        }

        ProofOfDelivery pod = proofOfDeliveryOpt.get();

        return PodResponse.builder()
                .id(pod.getId())
                .shipmentId(pod.getShipment().getId())
                .driverId(pod.getDriver().getId())
                .imageUrl(pod.getImageUrl())
                .receiverName(pod.getReceiverName())
                .note(pod.getNote())
                .build();
    }

    @Override
    public Page<PodResponse> getPodByDriverId(Long driverId, Pageable pageable, User currentUser) {
        Optional<Driver> driverOpt = driverRepository.findByUserId(currentUser.getId());
        if (driverOpt.isEmpty()) {
            throw new ForbiddenException("Tài khoản không có quyền truy cập chức năng này");
        }
        Driver driver = driverOpt.get();
        if (driver.getId() != driverId) {
            throw new ForbiddenException("Tài khoản không có quyền truy cập chức năng này");
        }

        Page<ProofOfDelivery> pods = proofOfDeliveryRepository.findByDriver(driver, pageable);

        return pods.map(pod -> PodResponse.builder()
                .id(pod.getId())
                .shipmentId(pod.getShipment().getId())
                .driverId(pod.getDriver().getId())
                .imageUrl(pod.getImageUrl())
                .receiverName(pod.getReceiverName())
                .note(pod.getNote())
                .build());
    }
}
