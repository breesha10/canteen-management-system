package com.queuebite.entity;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "preparation_tasks")
public class PreparationTask {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    public Long id;

    public Long orderId;

    @Enumerated(EnumType.STRING)
    public Category category;

    @Enumerated(EnumType.STRING)
    public TaskStatus status;

    public long workloadSeconds;
    public Instant startedAt;
    public Instant readyAt;
}
