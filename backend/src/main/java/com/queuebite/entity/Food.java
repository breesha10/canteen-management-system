package com.queuebite.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.Instant;

@Entity
@Table(name = "foods")
public class Food {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    public Long id;

    @Column(nullable = false)
    public String name;

    @Enumerated(EnumType.STRING)
    public Category category;

    @Column(precision = 12, scale = 2)
    public BigDecimal price;

    public int quantity;

    @Column(name = "reserved_quantity", nullable = false)
    public int reservedQuantity = 0;

    public int preparationTimeMinutes;

    public boolean available;

    public Instant restockAt;

    public int getAvailableQuantity() {
        return quantity - reservedQuantity;
    }
}
