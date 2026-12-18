package com.queuebite.service;

import com.queuebite.entity.*;
import com.queuebite.repository.*;
import com.queuebite.dto.AuthRequest.*;
import com.queuebite.exception.ApiException;

import java.util.*;
import java.time.Instant;
import java.security.*;
import java.nio.charset.StandardCharsets;

import org.springframework.stereotype.Service;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AuthService {

    private final UserRepository users;
    private final AuthTokenRepository tokens;
    private final PasswordEncoder encoder;

    public AuthService(UserRepository users,
                       AuthTokenRepository tokens,
                       PasswordEncoder encoder) {
        this.users = users;
        this.tokens = tokens;
        this.encoder = encoder;
    }

    @Transactional
    public Map<String,Object> register(Register request) {

        String email = request.email().trim().toLowerCase(Locale.ROOT);

        if (users.existsByEmail(email)) {
            throw new ApiException(409, "EMAIL_EXISTS",
                                   "Email already registered");
        }

        if (request.password().getBytes(StandardCharsets.UTF_8).length > 72) {
            throw new ApiException(400, "INVALID_PASSWORD",
                                   "Password is too long");
        }

        User user = new User();

        user.name = request.name().trim();
        user.email = email;
        user.password = encoder.encode(request.password());
        user.role = Role.STUDENT;

        users.save(user);

        return Map.of(
            "id", user.id,
            "name", user.name,
            "email", user.email,
            "role", user.role
        );
    }

    @Transactional
    public Map<String,Object> login(Login request) {

        User user = users.findByEmail(
            request.email().trim().toLowerCase(Locale.ROOT)
        ).orElseThrow(() -> new ApiException(
            401, "INVALID_LOGIN", "Invalid credentials"
        ));

        if (request.password().getBytes(StandardCharsets.UTF_8).length > 72
            || !encoder.matches(request.password(), user.password)) {
            throw new ApiException(
                401, "INVALID_LOGIN", "Invalid credentials"
            );
        }

        byte[] random = new byte[32];

        new SecureRandom().nextBytes(random);

        String accessToken = Base64.getUrlEncoder()
                                  .withoutPadding()
                                  .encodeToString(random);

        AuthToken token = new AuthToken();

        token.tokenHash = hash(accessToken);
        token.userId = user.id;
        token.expiresAt = Instant.now().plusSeconds(43200);

        tokens.save(token);

        return Map.of(
            "accessToken", accessToken,
            "userId", user.id,
            "name", user.name,
            "role", user.role
        );
    }

    private String hash(String token) {
        try {
            return HexFormat.of().formatHex(
                MessageDigest.getInstance("SHA-256")
                    .digest(token.getBytes(StandardCharsets.UTF_8))
            );
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }

    public User authenticate(String accessToken) {

        AuthToken token = tokens.findById(
            hash(accessToken)
        ).orElse(null);

        if (token == null ||
            !token.expiresAt.isAfter(Instant.now())) {
            return null;
        }

        return users.findById(token.userId).orElse(null);
    }

    @Transactional
    public void createAdmin(String email, String password) {

        if (password.isBlank()) return;

        email = email.trim().toLowerCase(Locale.ROOT);

        if (users.existsByEmail(email)) return;

        User admin = new User();

        admin.name = "Canteen Admin";
        admin.email = email;
        admin.password = encoder.encode(password);
        admin.role = Role.ADMIN;

        users.save(admin);
    }
}
