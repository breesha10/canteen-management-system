package com.queuebite.dto;

import com.queuebite.entity.*;
import jakarta.validation.constraints.*;

public class OrderRequest {

    public record Checkout(
        @NotNull PaymentMethod paymentMethod,
        Double latitude,
        Double longitude
    ) {}

    public record Cash(@NotBlank String paymentQr) {}

    public record Pickup(@NotBlank String pickupQr) {}

    public record Status(@NotNull OrderStatus status) {}
}
