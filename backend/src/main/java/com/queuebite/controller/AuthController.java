package com.queuebite.controller;

import com.queuebite.service.AuthService;
import com.queuebite.dto.AuthRequest.*;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/register")
    @ResponseStatus(HttpStatus.CREATED)
    public Object register(@Valid @RequestBody Register request) {

        return authService.register(request);
    }

    @PostMapping("/login")
    public Object login(@Valid @RequestBody Login request) {

        return authService.login(request);
    }
}
