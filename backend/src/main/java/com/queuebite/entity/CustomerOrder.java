package com.queuebite.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.Instant;

@Entity
@Table(name = "orders")
public class CustomerOrder {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    public Long id;

    public Long userId;

    @Column(unique = true)
    public String token;

    @Column(precision = 12, scale = 2)
    public BigDecimal totalAmount;

    @Enumerated(EnumType.STRING)
    public PaymentMethod paymentMethod;

    @Enumerated(EnumType.STRING)
    public PaymentStatus paymentStatus;

    @Enumerated(EnumType.STRING)
    public OrderStatus status;

    public Instant createdAt;
    public Instant expiresAt;
    public Instant confirmedAt;
    public Instant paidAt;
    public Instant startedAt;
    public Instant readyAt;
    public Instant completedAt;

    @Column(unique = true)
    public String paymentQr;

    @Column(unique = true)
    public String pickupQr;

    public boolean stockReleased;

    public boolean advanceNotified;
}
