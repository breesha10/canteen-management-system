package com.queuebite.service;

import com.queuebite.entity.*;
import com.queuebite.repository.*;
import com.queuebite.exception.ApiException;

import java.util.*;
import java.time.*;
import java.math.BigDecimal;

import org.springframework.stereotype.Service;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AdminService {

    @Autowired OrderRepository orders;
    @Autowired PreparationTaskRepository tasks;
    @Autowired NotificationService notifications;
    @Autowired OrderViewService views;
    @Autowired QueueService queues;
    @Autowired FoodRepository foods;
    @Autowired OrderItemRepository items;

    private CustomerOrder getOrder(Long id) {

        return orders.findByIdForUpdate(id)
            .orElseThrow(() -> new ApiException(
                404,"NOT_FOUND","Order not found"
            ));
    }

    @Transactional(readOnly = true)
    public Object allOrders() {

        var snapshot = queues.snapshot();

        return orders.findAllByOrderByIdDesc()
            .stream()
            .map(o -> views.view(o,snapshot))
            .toList();
    }

    @Transactional
    public Object updateStatus(Long id,OrderStatus status) {

        CustomerOrder order = getOrder(id);

        if(order.paymentMethod == PaymentMethod.ONLINE &&
           order.paymentStatus != PaymentStatus.PAID) {

            throw new ApiException(
                409,"UNPAID","Online payment required"
            );
        }

        List<PreparationTask> list =
            tasks.findByOrderIdOrderByIdAsc(id);

        if(list.isEmpty()) {

            throw new ApiException(
                409,"NO_TASKS","Preparation tasks missing"
            );
        }

        if(status == OrderStatus.PROCESSING &&
           order.status == OrderStatus.PLACED) {

            var snapshot = queues.snapshot();

            for(PreparationTask task : list) {

                PreparationTask first =
                    snapshot.queues.get(task.category).peek();

                if(first == null ||
                   !first.id.equals(task.id)) {

                    throw new ApiException(
                        409,"STATION_BUSY",
                        "Earlier order pending in " + task.category
                    );
                }
            }

            order.startedAt = Instant.now();

            for(PreparationTask task : list) {

                task.status = TaskStatus.PROCESSING;
                task.startedAt = order.startedAt;
            }

            order.status = OrderStatus.PROCESSING;

            notifications.send(
                order,"Your food preparation has started."
            );

        } else if(status == OrderStatus.READY &&
                  order.status == OrderStatus.PROCESSING) {

            Instant now = Instant.now();

            for(PreparationTask task : list) {

                if(task.status != TaskStatus.PROCESSING) {

                    throw new ApiException(
                        409,"INVALID_TASK",
                        "Preparation incomplete"
                    );
                }

                task.status = TaskStatus.READY;
                task.readyAt = now;
            }

            order.status = OrderStatus.READY;
            order.readyAt = now;

            if(order.paymentMethod == PaymentMethod.CASH) {

                notifications.send(
                    order,
                    "Food ready! Pay Rs. " +
                    order.totalAmount +
                    " at the collection counter."
                );

            } else {

                notifications.send(
                    order,"Food ready! Collect your order."
                );
            }

        } else {

            throw new ApiException(
                409,"INVALID_TRANSITION",
                "Invalid order status change"
            );
        }

        tasks.saveAll(list);
        orders.saveAndFlush(order);

        return views.view(order);
    }

    private void deductStock(CustomerOrder order) {

        if(order.stockReleased) {

            throw new ApiException(
                409,"STOCK_SETTLED",
                "Stock already settled"
            );
        }

        List<OrderItem> list =
            items.findByOrderIdOrderByIdAsc(order.id);

        list.sort(Comparator.comparing(i -> i.foodId));

        for(OrderItem item : list) {

            Food food = foods
                .findByIdForUpdate(item.foodId)
                .orElseThrow(() -> new ApiException(
                    404,"FOOD_MISSING","Food missing"
                ));

            if(food.quantity < item.quantity ||
               food.reservedQuantity < item.quantity) {

                throw new ApiException(
                    409,"INVALID_STOCK",
                    "Insufficient reserved stock"
                );
            }

            food.quantity -= item.quantity;

            food.reservedQuantity -= item.quantity;

            foods.save(food);
        }

        order.stockReleased = true;
    }

    @Transactional
    public Object complete(Long id, boolean cashOnly) {

        CustomerOrder order = getOrder(id);

        if(order.status != OrderStatus.READY) {

            throw new ApiException(
                409,"NOT_READY",
                "Order not ready or already supplied"
            );
        }

        if(cashOnly &&
           order.paymentMethod != PaymentMethod.CASH) {

            throw new ApiException(
                400,"WRONG_METHOD","Not a cash order"
            );
        }

        if(order.paymentMethod == PaymentMethod.CASH) {

            if(order.paymentStatus != PaymentStatus.PENDING) {

                throw new ApiException(
                    409,"INVALID_PAYMENT",
                    "Invalid cash payment state"
                );
            }

            order.paymentStatus = PaymentStatus.PAID;
            order.paidAt = Instant.now();

            notifications.send(
                order,"Cash payment received."
            );

        } else if(order.paymentStatus != PaymentStatus.PAID) {

            throw new ApiException(
                409,"UNPAID","Payment not completed"
            );
        }

        deductStock(order);

        order.status = OrderStatus.COMPLETED;
        order.completedAt = Instant.now();

        order.paymentQr = null;
        order.pickupQr = null;

        notifications.send(
            order,"Food supplied successfully. Thank you!"
        );

        orders.saveAndFlush(order);

        return views.view(order);
    }

    @Transactional(readOnly = true)
    public Object dashboard() {

        List<CustomerOrder> all = orders.findAll();

        long completed = 0;
        long pending = 0;
        long totalSeconds = 0;
        long measured = 0;

        BigDecimal revenue = BigDecimal.ZERO;

        for(CustomerOrder order : all) {

            if(order.status == OrderStatus.COMPLETED) {

                completed++;

                revenue = revenue.add(order.totalAmount);

                Instant start =
                    order.paymentMethod == PaymentMethod.CASH
                    ? order.confirmedAt
                    : order.paidAt;

                if(start != null && order.readyAt != null) {

                    totalSeconds += Math.max(
                        0,
                        Duration.between(
                            start,order.readyAt
                        ).getSeconds()
                    );

                    measured++;
                }

            } else if(order.status != OrderStatus.CANCELLED &&
                      order.status != OrderStatus.EXPIRED) {

                pending++;
            }
        }

        double average = measured == 0
            ? 0
            : totalSeconds / (60.0 * measured);

        return Map.of(
            "totalOrders",all.size(),
            "completedOrders",completed,
            "pendingOrders",pending,
            "totalRevenue",revenue,
            "averageWaitingTimeMinutes",
            Math.round(average * 100.0)/100.0
        );
    }
}
