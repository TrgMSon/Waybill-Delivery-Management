package com.trgmson.backend.service;

import org.springframework.web.multipart.MultipartFile;

public interface PodStorageService {
    String uploadPodImage(MultipartFile file, Long shipmentId);
}
