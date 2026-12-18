package com.queuebite.service;

import com.queuebite.entity.*;
import com.queuebite.repository.NotificationRepository;

import java.time.Instant;
import org.springframework.stereotype.Service;

@Service
public class NotificationService {

    private final NotificationRepository repository;

    public NotificationService(NotificationRepository repository) {
        this.repository = repository;
    }

    public void send(CustomerOrder order, String message) {

        Notification n = new Notification();

        n.userId = order.userId;
        n.orderId = order.id;
        n.message = message;
        n.createdAt = Instant.now();

        repository.save(n);
    }
}
