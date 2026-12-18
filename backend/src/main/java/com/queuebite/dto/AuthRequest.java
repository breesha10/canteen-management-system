package com.queuebite.dto;

import jakarta.validation.constraints.*;

public class AuthRequest {

    public record Register(
        @NotBlank String name,
        @NotBlank @Email String email,
        @NotBlank @Size(min=8,max=72) String password
    ) {}

    public record Login(
        @NotBlank @Email String email,
        @NotBlank String password
    ) {}
}
