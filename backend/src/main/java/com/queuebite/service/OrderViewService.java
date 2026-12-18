package com.queuebite.service;

import com.queuebite.entity.*;
import com.queuebite.repository.OrderItemRepository;
import java.util.*;
import org.springframework.stereotype.Service;

@Service
public class OrderViewService {

    private final OrderItemRepository items;
    private final QueueService queues;

    public OrderViewService(
        OrderItemRepository items,
        QueueService queues
    ) {
        this.items = items;
        this.queues = queues;
    }

    public Map<String,Object> view(CustomerOrder o) {
        return view(o,queues.snapshot());
    }

    public Map<String,Object> view(
        CustomerOrder o,
        QueueService.Snapshot snapshot
    ) {

        Map<String,Object> data = new LinkedHashMap<>();

        data.put("id",o.id);
        data.put("userId",o.userId);
        data.put("token",o.token);

        data.put("items",items
            .findByOrderIdOrderByIdAsc(o.id)
            .stream()
            .map(i -> Map.of(
                "foodId",i.foodId,
                "foodName",i.foodName,
                "quantity",i.quantity,
                "unitPrice",i.unitPrice
            )).toList());

        data.put("totalAmount",o.totalAmount);
        data.put("paymentMethod",o.paymentMethod);
        data.put("paymentStatus",o.paymentStatus);
        data.put("status",o.status);
        data.put("createdAt",o.createdAt);
        data.put("expiresAt",o.expiresAt);

        Long seconds = snapshot.estimates.get(o.id);

        data.put("estimatedReadyAt",
            o.readyAt != null
                ? o.readyAt
                : seconds == null
                    ? null
                    : snapshot.calculatedAt.plusSeconds(seconds)
        );

        data.put("queuePosition",
            snapshot.positions.getOrDefault(o.id,0)
        );

        data.put("paymentQr",o.paymentQr);
        data.put("pickupQr",o.pickupQr);

        return data;
    }
}
