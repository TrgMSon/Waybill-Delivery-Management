package com.trgmson.backend.config;

import java.time.Instant;
import java.util.Locale;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.context.annotation.Profile;
import org.springframework.core.annotation.Order;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import com.trgmson.backend.model.User;
import com.trgmson.backend.model.enums.Role;
import com.trgmson.backend.repository.UserRepository;

import org.springframework.transaction.annotation.Transactional;

@Component
@Profile("prod")
@Order(20)
public class AdminBootstrapRunner implements ApplicationRunner {
    private static final Logger log = LoggerFactory.getLogger(AdminBootstrapRunner.class);

    private final AdminBootstrapProperties props;
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    public AdminBootstrapRunner(AdminBootstrapProperties props, UserRepository userRepository, PasswordEncoder passwordEncoder) {
        this.props = props;
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        if (!props.enabled()) return;

        if (props.email() == null || props.email().isBlank() || props.passwordHash() == null || props.passwordHash().isBlank()) {
            throw new IllegalStateException("APP_ADMIN_BOOTSTRAP_ENABLED=true nhưng thiếu EMAIL hoặc PASSWORD_HASH");
        } 

        String normalizedEmail = props.email().trim().toLowerCase(Locale.ROOT);
        if (userRepository.existsByEmailIgnoreCase(normalizedEmail)) {
            log.info("Admin bootstrap skipped: account already exists for {}", normalizedEmail);
            return;
        }

        String hash = props.passwordHash().trim();
        if (!hash.startsWith("$2a$") && !hash.startsWith("$2b$") && !hash.startsWith("$2y$")) {
            // Dự phòng nếu chỉ dùng mật khẩu thô tạm thời trong lần đầu chạy
            hash = passwordEncoder.encode(hash); 
        }

        User admin = new User();
        admin.setEmail(normalizedEmail);
        admin.setFullName(props.fullName());
        admin.setPasswordHash(hash);
        admin.setRole(Role.ADMIN);
        admin.setCreatedAt(Instant.now());

        userRepository.save(admin);
        log.warn("Bootstrapped initial ADMIN account for {}. Disable APP_ADMIN_BOOTSTRAP_ENABLED after verification!", normalizedEmail);
    }
}
