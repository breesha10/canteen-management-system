package com.queuebite.controller;

import com.queuebite.entity.*;
import com.queuebite.service.*;
import com.queuebite.repository.*;

import java.util.*;

import org.springframework.web.bind.annotation.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.transaction.annotation.Transactional;

@RestController
@RequestMapping("/api")
@Transactional(readOnly = true)
public class TrackingController {

    @Autowired OrderRepository orders;
    @Autowired OrderViewService views;
    @Autowired QueueService queues;
    @Autowired NotificationRepository notifications;

    @GetMapping("/orders/history")
    public Object history(Authentication auth) {

        Long userId = (Long) auth.getPrincipal();

        ArrayDeque<CustomerOrder> stack =
            new ArrayDeque<>();

        List<CustomerOrder> list =
            orders.findByUserIdOrderByIdDesc(userId);

        list.stream()
            .filter(o -> o.status == OrderStatus.COMPLETED)
            .sorted(Comparator.comparing(
                (CustomerOrder o) -> o.completedAt
            ).thenComparing(o -> o.id))
            .forEach(stack::push);

        List<Object> result = new ArrayList<>();

        var snapshot = queues.snapshot();

        while(!stack.isEmpty()) {

            result.add(views.view(stack.pop(),snapshot));
        }

        return result;
    }

    @GetMapping("/orders/active")
    public Object active(Authentication auth) {

        Long userId = (Long) auth.getPrincipal();

        var snapshot = queues.snapshot();

        return orders.findByUserIdOrderByIdDesc(userId)
            .stream()
            .filter(o ->
                o.status != OrderStatus.COMPLETED &&
                o.status != OrderStatus.CANCELLED &&
                o.status != OrderStatus.EXPIRED
            )
            .map(o -> views.view(o,snapshot))
            .toList();
    }

    @GetMapping("/queue")
    public Object queue(Authentication auth) {

        var snapshot = queues.snapshot();

        Long userId = (Long)auth.getPrincipal();

        List<CustomerOrder> list = new ArrayList<>(
            snapshot.activeOrders.values()
        );

        list.sort(
            Comparator.comparing(
                (CustomerOrder o) -> o.paymentMethod == PaymentMethod.CASH ? o.confirmedAt : o.paidAt
            ).thenComparing(o -> o.id)
        );

        List<Object> result = new ArrayList<>();

        for(CustomerOrder order : list) {

            Map<String,Object> data =
                views.view(order,snapshot);

            if(!order.userId.equals(userId)) {

                data.put("userId",null);
                data.put("paymentQr",null);
                data.put("pickupQr",null);
                data.put("paymentMethod",null);
                data.put("items",List.of());
                data.put("totalAmount",null);
            }

            result.add(data);
        }

        return result;
    }

    @GetMapping("/notifications")
    public Object notifications(Authentication auth) {

        Long userId = (Long)auth.getPrincipal();

        return notifications
            .findByUserIdOrderByIdDesc(userId)
            .stream()
            .map(n -> Map.of(
                "id",n.id,
                "orderId",n.orderId,
                "message",n.message,
                "createdAt",n.createdAt
            ))
            .toList();
    }
}

