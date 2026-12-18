package com.queuebite.entity;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "auth_tokens")
public class AuthToken {

    @Id
    @Column(length = 64)
    public String tokenHash;

    public Long userId;

    public Instant expiresAt;
}
