package com.trgmson.backend.controller;

import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import com.trgmson.backend.dto.pod.CreatePodRequest;
import com.trgmson.backend.dto.pod.PodResponse;
import com.trgmson.backend.service.impl.ProofOfDeliveryServiceImpl;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Sort;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;

@RestController
@RequestMapping("/api/pods")
public class ProofOfDeliveryController {
    private final ProofOfDeliveryServiceImpl proofOfDeliveryService;

    public ProofOfDeliveryController(ProofOfDeliveryServiceImpl proofOfDeliveryService) {
        this.proofOfDeliveryService = proofOfDeliveryService;
    }

    @GetMapping("/{id}")
    @PreAuthorize("hasRole('DRIVER')")
    public ResponseEntity<PodResponse> getPodByShipmentId(@RequestParam Long shipmentId) {
        return ResponseEntity.ok(proofOfDeliveryService.getPodByShipmentId(shipmentId));
    }

    @GetMapping
    @PreAuthorize("hasRole('DRIVER')")
    public ResponseEntity<Page<PodResponse>> getPods(@RequestParam("driverId") Long driverId,
            @PageableDefault(size = 10, sort = "deliveredAt", direction = Sort.Direction.DESC) Pageable pageable) {
        return ResponseEntity.ok(proofOfDeliveryService.getPodByDriverId(driverId, pageable));
    }

    @PostMapping
    @PreAuthorize("hasRole('DRIVER')")
    public ResponseEntity<PodResponse> createPod(@RequestBody CreatePodRequest request,
            @RequestPart(value = "image", required = false) MultipartFile image) {
        return ResponseEntity.ok(proofOfDeliveryService.createPod(request, image));
    }
}
