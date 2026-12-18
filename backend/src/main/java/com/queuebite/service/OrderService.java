package com.queuebite.service;

import com.queuebite.entity.*;
import com.queuebite.repository.*;
import com.queuebite.dto.OrderRequest;
import com.queuebite.algorithm.Haversine;
import com.queuebite.exception.ApiException;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
import java.time.format.DateTimeFormatter;
import java.util.*;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.env.Environment;

@Service
public class OrderService {

    @Autowired OrderRepository orders;
    @Autowired OrderItemRepository items;
    @Autowired FoodRepository foods;
    @Autowired CartItemRepository carts;
    @Autowired PreparationTaskRepository tasks;
    @Autowired NotificationService notifications;
    @Autowired OrderViewService views;
    @Autowired Environment environment;

    @PersistenceContext
    EntityManager em;

    @Value("${queuebite.payment-seconds:180}")
    int paymentSeconds;

    @Value("${queuebite.latitude:0}")
    double latitude;

    @Value("${queuebite.longitude:0}")
    double longitude;

    @Value("${queuebite.simulation:false}")
    boolean simulation;

    private void validateLocation(OrderRequest.Checkout r) {

        if(simulation &&
           environment.matchesProfiles("dev") &&
           r.latitude() == null &&
           r.longitude() == null) {

            System.out.println("DEV ONLY: Simulated location");
            return;
        }

        if(r.latitude() == null ||
           r.longitude() == null ||
           !Double.isFinite(r.latitude()) ||
           !Double.isFinite(r.longitude()) ||
           Math.abs(r.latitude()) > 90 ||
           Math.abs(r.longitude()) > 180) {

            throw new ApiException(
                400,"INVALID_LOCATION","Valid GPS required"
            );
        }

        if(latitude == 0 && longitude == 0) {
            throw new ApiException(
                503,"LOCATION_CONFIG","Canteen location missing"
            );
        }

        double distance = Haversine.distance(
            r.latitude(),r.longitude(),
            latitude,longitude
        );

        if(distance > 100) {
            throw new ApiException(
                400,"OUTSIDE_RANGE",
                "You must be within 100 metres"
            );
        }
    }

    private CustomerOrder locked(Long id) {

        return orders.findByIdForUpdate(id)
            .orElseThrow(() -> new ApiException(
                404,"NOT_FOUND","Order not found"
            ));
    }

    private CustomerOrder owned(Long userId,Long id) {

        CustomerOrder o = locked(id);

        if(!o.userId.equals(userId)) {
            throw new ApiException(
                403,"FORBIDDEN","Access denied"
            );
        }

        return o;
    }

    private void checkTimer(CustomerOrder o) {

        if(o.expiresAt != null &&
           !Instant.now().isBefore(o.expiresAt)) {

            throw new ApiException(
                409,"ORDER_EXPIRED","Order expired"
            );
        }
    }

    @Transactional
    public Object checkout(
        Long userId,
        OrderRequest.Checkout request
    ) {

        validateLocation(request);

        em.find(User.class,userId,
            LockModeType.PESSIMISTIC_WRITE);

        List<CartItem> cart =
            carts.findByUserIdOrderByIdAsc(userId);

        if(cart.isEmpty()) {
            throw new ApiException(
                400,"EMPTY_CART","Cart is empty"
            );
        }

        cart.sort(Comparator.comparing(c -> c.foodId));

        CustomerOrder order = new CustomerOrder();

        order.userId = userId;
        order.status = OrderStatus.PENDING_CONFIRMATION;
        order.paymentMethod = request.paymentMethod();
        order.paymentStatus = PaymentStatus.PENDING;
        order.totalAmount = BigDecimal.ZERO;

        List<OrderItem> reserved = new ArrayList<>();

        for(CartItem c : cart) {

            Food food = foods.findByIdForUpdate(c.foodId)
                .orElseThrow(() -> new ApiException(
                    404,"FOOD_NOT_FOUND","Food missing"
                ));

            if(!food.available ||
               c.quantity <= 0 ||
               food.getAvailableQuantity() < c.quantity) {

                throw new ApiException(
                    409,"OUT_OF_STOCK",
                    food.name + " unavailable"
                );
            }

            food.reservedQuantity += c.quantity;

            OrderItem item = new OrderItem();

            item.foodId = food.id;
            item.foodName = food.name;
            item.quantity = c.quantity;
            item.unitPrice = food.price;
            item.category = food.category;

            item.preparationTimeMinutes =
                food.preparationTimeMinutes;

            reserved.add(item);

            order.totalAmount = order.totalAmount.add(
                food.price.multiply(
                    BigDecimal.valueOf(c.quantity)
                )
            );
        }

        order.createdAt = Instant.now();
        order.expiresAt = order.createdAt.plusSeconds(25);

        orders.save(order);

        for(OrderItem item : reserved) {

            item.orderId = order.id;
            items.save(item);
        }

        carts.deleteAll(cart);

        return views.view(order);
    }

    private void generateToken(CustomerOrder order) {

        String date = LocalDate.now(
            ZoneId.of("Asia/Kolkata")
        ).format(DateTimeFormatter.BASIC_ISO_DATE);

        order.token = "QB-" + date + "-" + order.id;

        order.status = OrderStatus.PLACED;
        order.expiresAt = null;

        Map<Category,Long> workload =
            new EnumMap<>(Category.class);

        for(OrderItem item :
            items.findByOrderIdOrderByIdAsc(order.id)) {

            long seconds =
                60L * item.preparationTimeMinutes
                * item.quantity;

            workload.merge(
                item.category,seconds,Long::sum
            );
        }

        for(var entry : workload.entrySet()) {

            PreparationTask task = new PreparationTask();

            task.orderId = order.id;
            task.category = entry.getKey();
            task.workloadSeconds = entry.getValue();
            task.status = TaskStatus.PENDING;

            tasks.save(task);
        }

        notifications.send(
            order,"Your token is " + order.token
        );
    }

    @Transactional
    public Object confirm(Long userId,Long id) {

        CustomerOrder o = owned(userId,id);

        if(o.status != OrderStatus.PENDING_CONFIRMATION) {

            throw new ApiException(
                409,"INVALID_STATUS","Already confirmed"
            );
        }

        checkTimer(o);

        o.confirmedAt = Instant.now();

        notifications.send(o,"Order confirmed.");

        if(o.paymentMethod == PaymentMethod.CASH) {

            generateToken(o);

            notifications.send(
                o,"Please pay cash during food collection."
            );

        } else {

            o.status = OrderStatus.PAYMENT_PENDING;

            o.expiresAt =
                o.confirmedAt.plusSeconds(paymentSeconds);
        }

        return views.view(o);
    }

    @Transactional
    public Object demoPayment(Long userId,Long id) {

        CustomerOrder o = owned(userId,id);

        if(o.paymentMethod != PaymentMethod.ONLINE ||
           o.status != OrderStatus.PAYMENT_PENDING ||
           o.paymentStatus != PaymentStatus.PENDING) {

            throw new ApiException(
                409,"INVALID_PAYMENT",
                "Payment already processed or invalid"
            );
        }

        checkTimer(o);

        o.paymentStatus = PaymentStatus.PAID;
        o.paidAt = Instant.now();

        notifications.send(
            o,"Demo UPI payment successful."
        );

        generateToken(o);

        return views.view(o);
    }

    private void releaseStock(CustomerOrder o) {

        if(o.stockReleased) return;

        List<OrderItem> list =
            items.findByOrderIdOrderByIdAsc(o.id);

        list.sort(Comparator.comparing(i -> i.foodId));

        for(OrderItem item : list) {

            Food food = foods.findByIdForUpdate(item.foodId)
                .orElseThrow(() -> new ApiException(
                    409,"FOOD_MISSING","Food missing"
                ));

            if(food.reservedQuantity < item.quantity) {

                throw new ApiException(
                    409,"STOCK_ERROR","Invalid reservation"
                );
            }

            food.reservedQuantity -= item.quantity;
        }

        o.stockReleased = true;
    }

    private boolean waiting(CustomerOrder o) {

        return o.status == OrderStatus.PENDING_CONFIRMATION
            || o.status == OrderStatus.PAYMENT_PENDING;
    }

    @Transactional
    public Object cancel(Long userId,Long id) {

        CustomerOrder o = owned(userId,id);

        boolean cashPlaced =
            o.paymentMethod == PaymentMethod.CASH &&
            o.status == OrderStatus.PLACED;

        if(!waiting(o) && !cashPlaced) {

            throw new ApiException(
                409,"INVALID_STATUS","Cannot cancel order"
            );
        }

        checkTimer(o);

        releaseStock(o);

        if(cashPlaced) {
            tasks.deleteAll(
                tasks.findByOrderIdOrderByIdAsc(o.id)
            );
        }

        o.status = OrderStatus.CANCELLED;
        o.paymentStatus = PaymentStatus.FAILED;
        o.expiresAt = null;

        notifications.send(o,"Order cancelled.");

        return views.view(o);
    }

    @Transactional
    public void expire(Long id) {

        CustomerOrder o = locked(id);

        if(waiting(o) &&
           o.expiresAt != null &&
           !Instant.now().isBefore(o.expiresAt)) {

            releaseStock(o);

            o.status = OrderStatus.EXPIRED;
            o.paymentStatus = PaymentStatus.EXPIRED;
            o.expiresAt = null;

            notifications.send(
                o,"Order expired. Reservation released."
            );
        }
    }

    @Transactional(readOnly = true)
    public Object getOrder(Long userId,Long id) {

        CustomerOrder o = orders.findById(id)
            .orElseThrow(() -> new ApiException(
                404,"NOT_FOUND","Order not found"
            ));

        if(!o.userId.equals(userId)) {

            throw new ApiException(
                403,"FORBIDDEN","Access denied"
            );
        }

        return views.view(o);
    }
}
