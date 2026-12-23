package com.trgmson.backend.service.impl;

import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import com.trgmson.backend.service.PodStorageService;

@Service
@ConditionalOnProperty(prefix = "app.storage", name = "provider", havingValue = "local", matchIfMissing = true)
public class LocalPodStorageService implements PodStorageService {
    @Override
    public String uploadPodImage(MultipartFile file, Long shipmentId) {
        // Lưu file vào ./uploads/pod và trả về đường dẫn/URL local
        return "/uploads/pod/" + shipmentId + ".jpg";
    }
}
