package com.queuebite.service;

import com.queuebite.entity.*;
import com.queuebite.repository.*;
import com.queuebite.datastructures.CartList;
import com.queuebite.exception.ApiException;

import java.util.*;
import java.math.BigDecimal;
import jakarta.persistence.*;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class CartService {

    private final CartItemRepository cartRepo;
    private final FoodRepository foodRepo;

    @PersistenceContext
    private EntityManager entityManager;

    public CartService(
        CartItemRepository cartRepo,
        FoodRepository foodRepo
    ) {
        this.cartRepo = cartRepo;
        this.foodRepo = foodRepo;
    }

    private CartList load(Long userId) {

        CartList cart = new CartList();

        for (CartItem item :
             cartRepo.findByUserIdOrderByIdAsc(userId)) {

            cart.put(item.foodId, item.quantity);
        }

        return cart;
    }

    private Food getFood(Long foodId) {

        return foodRepo.findById(foodId)
            .orElseThrow(() -> new ApiException(
                404, "FOOD_NOT_FOUND", "Food not found"
            ));
    }

    private Object response(CartList cart) {

        List<Map<String,Object>> items = new ArrayList<>();

        BigDecimal total = BigDecimal.ZERO;

        for (CartList.Line line : cart.getItems()) {

            Food food = getFood(line.foodId());

            items.add(Map.of(
                "foodId", food.id,
                "foodName", food.name,
                "quantity", line.quantity(),
                "unitPrice", food.price
            ));

            total = total.add(
                food.price.multiply(
                    BigDecimal.valueOf(line.quantity())
                )
            );
        }

        return Map.of(
            "items", items,
            "totalAmount", total
        );
    }

    @Transactional(readOnly = true)
    public Object getCart(Long userId) {

        return response(load(userId));
    }

    @Transactional
    public Object changeItem(
        Long userId,
        Long foodId,
        int quantity,
        boolean add
    ) {

        entityManager.find(
            User.class,
            userId,
            LockModeType.PESSIMISTIC_WRITE
        );

        CartList cart = load(userId);

        Food food = getFood(foodId);

        if (!add && cart.getQuantity(foodId) == 0) {

            throw new ApiException(
                404, "ITEM_NOT_FOUND", "Item not in cart"
            );
        }

        int requestedQuantity = add
            ? cart.getQuantity(foodId) + quantity
            : quantity;

        if (!food.available ||
            requestedQuantity > food.getAvailableQuantity() ||
            requestedQuantity > 100) {

            throw new ApiException(
                409, "OUT_OF_STOCK",
                "Requested quantity unavailable"
            );
        }

        cart.put(foodId, requestedQuantity);

        CartItem item = cartRepo
            .findByUserIdAndFoodId(userId, foodId)
            .orElseGet(CartItem::new);

        item.userId = userId;
        item.foodId = foodId;
        item.quantity = requestedQuantity;

        cartRepo.save(item);

        return response(cart);
    }

    @Transactional
    public Object removeItem(Long userId, Long foodId) {

        entityManager.find(
            User.class,
            userId,
            LockModeType.PESSIMISTIC_WRITE
        );

        CartList cart = load(userId);

        cart.remove(foodId);

        cartRepo.findByUserIdAndFoodId(userId, foodId)
                .ifPresent(cartRepo::delete);

        return response(cart);
    }
}

