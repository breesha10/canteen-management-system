package com.queuebite.scheduler;

import com.queuebite.entity.*;
import com.queuebite.repository.OrderRepository;
import com.queuebite.service.OrderService;

import java.time.Instant;
import java.util.*;

import org.springframework.stereotype.Component;
import org.springframework.scheduling.annotation.*;
import org.springframework.beans.factory.annotation.Autowired;

@Component
@EnableScheduling
public class ExpiryScheduler {

    @Autowired
    OrderRepository orders;

    @Autowired
    OrderService service;

    @Scheduled(fixedDelay = 1000)
    public void checkExpiry() {

        PriorityQueue<CustomerOrder> queue =
            new PriorityQueue<>(
                Comparator.comparing(o -> o.expiresAt)
            );

        for(CustomerOrder o : orders.findByStatusIn(
            List.of(
                OrderStatus.PENDING_CONFIRMATION,
                OrderStatus.PAYMENT_PENDING
            )
        )) {
            if(o.expiresAt != null) {
                queue.offer(o);
            }
        }

        Instant now = Instant.now();

        while(!queue.isEmpty() &&
              !queue.peek().expiresAt.isAfter(now)) {

            CustomerOrder expired = queue.poll();

            service.expire(expired.id);
        }
    }
}
