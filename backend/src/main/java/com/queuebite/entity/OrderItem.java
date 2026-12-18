package com.queuebite.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;

@Entity
@Table(name = "order_items")
public class OrderItem {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    public Long id;

    public Long orderId;

    public Long foodId;

    public String foodName;

    public int quantity;

    @Column(precision = 12, scale = 2)
    public BigDecimal unitPrice;

    @Enumerated(EnumType.STRING)
    public Category category;

    public int preparationTimeMinutes;
}
