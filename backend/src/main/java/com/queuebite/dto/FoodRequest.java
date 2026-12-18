package com.queuebite.dto;

import com.queuebite.entity.Category;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;
import java.time.Instant;

public record FoodRequest(

    @NotBlank String name,

    @NotNull Category category,

    @NotNull @DecimalMin("0.01")
    @Digits(integer=10, fraction=2)
    BigDecimal price,

    @NotNull @Min(0) Integer quantity,

    @NotNull @Min(1) @Max(180) Integer preparationTimeMinutes,

    @NotNull Boolean available,

    Instant restockAt
) {}
