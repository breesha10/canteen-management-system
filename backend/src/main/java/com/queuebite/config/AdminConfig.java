package com.queuebite.config;

import com.queuebite.service.AuthService;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.*;
import org.springframework.beans.factory.annotation.Value;

@Configuration
public class AdminConfig {

    @Bean
    CommandLineRunner createAdmin(
        AuthService authService,
        @Value("${QUEUEBITE_ADMIN_EMAIL:admin@queuebite.local}")
        String email,
        @Value("${QUEUEBITE_ADMIN_PASSWORD:}")
        String password
    ) {

        return args -> authService.createAdmin(email, password);
    }
}
