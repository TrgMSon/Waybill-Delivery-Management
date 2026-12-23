package com.trgmson.backend.service;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.web.multipart.MultipartFile;

import com.trgmson.backend.dto.pod.CreatePodRequest;
import com.trgmson.backend.dto.pod.PodResponse;

public interface ProofOfDeliveryService {
    PodResponse createPod(CreatePodRequest request, MultipartFile image);

    PodResponse getPodByShipmentId(Long shipmentId);

    Page<PodResponse> getPodByDriverId(Long driverId, Pageable pageable);
}
