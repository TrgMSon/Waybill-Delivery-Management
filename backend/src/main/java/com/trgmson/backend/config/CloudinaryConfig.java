package com.trgmson.backend.config;

import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import com.cloudinary.Cloudinary;
import com.cloudinary.utils.ObjectUtils;

import io.github.cdimascio.dotenv.Dotenv;

@Configuration
public class CloudinaryConfig {

    @Bean
    @ConditionalOnProperty(prefix = "app.storage", name = "provider", havingValue = "cloudinary")
    public Cloudinary cloudinary() {
        Dotenv dotenv = Dotenv.configure().ignoreIfMissing().load();

        String cloudName = firstNonBlank(
                System.getenv("CLOUDINARY_CLOUD_NAME"),
                System.getenv("CLOUDINARY_NAME"),
                dotenv.get("CLOUDINARY_CLOUD_NAME"),
                dotenv.get("CLOUDINARY_NAME"));

        String apiKey = firstNonBlank(
                System.getenv("CLOUDINARY_API_KEY"),
                dotenv.get("CLOUDINARY_API_KEY"));

        String apiSecret = firstNonBlank(
                System.getenv("CLOUDINARY_API_SECRET"),
                dotenv.get("CLOUDINARY_API_SECRET"));

        if (cloudName == null || apiKey == null || apiSecret == null) {
            throw new IllegalStateException(
                    "Thiếu cấu hình Cloudinary (CLOUDINARY_CLOUD_NAME / CLOUDINARY_API_KEY / CLOUDINARY_API_SECRET)");
        }

        return new Cloudinary(ObjectUtils.asMap(
                "cloud_name", cloudName,
                "api_key", apiKey,
                "api_secret", apiSecret));
    }

    private String firstNonBlank(String... candidates) {
        if (candidates == null) {
            return null;
        }
        for (String value : candidates) {
            if (value != null && !value.isBlank()) {
                return value.trim();
            }
        }
        return null;
    }
}
