package com.queuebite.service;

import com.queuebite.entity.*;
import com.queuebite.repository.*;
import com.queuebite.algorithm.WaitingTimeAlgorithm;
import com.queuebite.datastructures.CircularQueue;

import java.time.*;
import java.util.*;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class QueueService {

    private final PreparationTaskRepository tasks;
    private final OrderRepository orders;

    public QueueService(
        PreparationTaskRepository tasks,
        OrderRepository orders
    ) {
        this.tasks = tasks;
        this.orders = orders;
    }

    public static class Snapshot {

        public final Map<Category,CircularQueue<PreparationTask>>
            queues = new EnumMap<>(Category.class);

        public final Map<Long,CustomerOrder>
            activeOrders = new HashMap<>();

        public final Map<String,CustomerOrder>
            tokenLookup = new HashMap<>();

        public final Map<Long,Integer>
            positions = new HashMap<>();

        public Map<Long,Long> estimates;

        public Instant calculatedAt;

        public Snapshot() {

            for(Category category : Category.values()) {

                queues.put(category,new CircularQueue<>());
            }
        }
    }

    @Transactional(readOnly = true)
    public Snapshot snapshot() {

        Snapshot snapshot = new Snapshot();

        List<CustomerOrder> active =
            orders.findByStatusIn(
                List.of(
                    OrderStatus.PLACED,
                    OrderStatus.PROCESSING,
                    OrderStatus.READY
                )
            );

        for(CustomerOrder order : active) {

            if(order.paymentStatus != PaymentStatus.PAID && order.paymentMethod != PaymentMethod.CASH)
                continue;

            snapshot.activeOrders.put(order.id,order);

            if(order.token != null) {
                snapshot.tokenLookup.put(order.token,order);
            }
        }

        List<PreparationTask> pending =
            tasks.findByStatusInOrderByIdAsc(
                List.of(
                    TaskStatus.PENDING,
                    TaskStatus.PROCESSING
                )
            );

        pending.sort(
            Comparator.comparingLong(
                (PreparationTask task) -> task.id
            )
        );

        for(PreparationTask task : pending) {

            if(!snapshot.activeOrders.containsKey(task.orderId))
                continue;

            CircularQueue<PreparationTask> queue =
                snapshot.queues.get(task.category);

            queue.enqueue(task);

            snapshot.positions.merge(
                task.orderId,
                queue.size(),
                Integer::max
            );
        }

        snapshot.calculatedAt = Instant.now();

        snapshot.estimates =
            WaitingTimeAlgorithm.calculate(
                snapshot.queues,
                snapshot.calculatedAt
            );

        return snapshot;
    }
}

