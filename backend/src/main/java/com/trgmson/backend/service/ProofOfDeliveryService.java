package com.trgmson.backend.service;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.web.multipart.MultipartFile;

import com.trgmson.backend.dto.pod.CreatePodRequest;
import com.trgmson.backend.dto.pod.PodResponse;
import com.trgmson.backend.model.User;

public interface ProofOfDeliveryService {
    PodResponse createPod(CreatePodRequest request, MultipartFile image, User currentUser);

    PodResponse getPodByShipmentId(Long shipmentId, User currentUser);

    Page<PodResponse> getPodByDriverId(Long driverId, Pageable pageable, User currentUser);
}
