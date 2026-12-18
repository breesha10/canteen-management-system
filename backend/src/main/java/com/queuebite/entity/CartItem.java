package com.queuebite.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "cart_items",
       uniqueConstraints = @UniqueConstraint(
           columnNames = {"user_id", "food_id"}
       ))
public class CartItem {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    public Long id;

    @Column(name = "user_id", nullable = false)
    public Long userId;

    @Column(name = "food_id", nullable = false)
    public Long foodId;

    public int quantity;
}
