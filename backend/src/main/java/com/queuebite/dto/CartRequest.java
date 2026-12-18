package com.queuebite.dto;

import jakarta.validation.constraints.*;

public class CartRequest {

    public record Add(
        @NotNull @Positive Long foodId,
        @NotNull @Min(1) @Max(100) Integer quantity
    ) {}

    public record Update(
        @NotNull @Min(1) @Max(100) Integer quantity
    ) {}
}
