package com.trgmson.backend.service.impl;

import java.util.Map;

import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import com.cloudinary.Cloudinary;
import com.cloudinary.utils.ObjectUtils;
import com.trgmson.backend.exception.ConflictException;
import com.trgmson.backend.service.PodStorageService;

@Service
@ConditionalOnProperty(prefix = "app.storage", name = "provider", havingValue = "cloudinary")
public class CloudinaryPodStorageService implements PodStorageService {
    private final Cloudinary cloudinary;

    public CloudinaryPodStorageService(Cloudinary cloudinary) {
        this.cloudinary = cloudinary;
    }

    @Override
    public String uploadPodImage(MultipartFile file, Long shipmentId) {
        if (file.isEmpty()) {
            throw new ConflictException("Không được gửi file rỗng");
        }

        String secureUrl = "";
        try {
            Map<?, ?> uploadResult = cloudinary.uploader().upload(file.getBytes(), ObjectUtils.emptyMap());
            secureUrl = uploadResult.get("secure_url").toString();
        } catch (Exception e) {
            throw new ConflictException("Lỗi tải file");
        }

        return secureUrl;
    }
}
