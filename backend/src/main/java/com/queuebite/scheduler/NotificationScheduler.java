package com.queuebite.scheduler;

import com.queuebite.entity.*;
import com.queuebite.repository.OrderRepository;
import com.queuebite.service.*;

import org.springframework.stereotype.Component;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.transaction.annotation.Transactional;

@Component
public class NotificationScheduler {

    @Autowired QueueService queues;
    @Autowired OrderRepository orders;
    @Autowired NotificationService notifications;

    @Scheduled(fixedDelay = 3000)
    @Transactional
    public void checkNotifications() {

        var snapshot = queues.snapshot();

        for(var entry : snapshot.estimates.entrySet()) {

            if(entry.getValue() <= 150) {

                CustomerOrder order =
                    orders.findByIdForUpdate(entry.getKey())
                    .orElse(null);

                if(order != null &&
                   !order.advanceNotified &&
                   (order.status == OrderStatus.PLACED ||
                    order.status == OrderStatus.PROCESSING)) {

                    order.advanceNotified = true;

                    notifications.send(
                        order,
                        "Estimated pickup in 2 minutes 30 seconds or less."
                    );

                    orders.save(order);
                }
            }
        }
    }
}
