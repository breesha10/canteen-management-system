package com.queuebite.service;

import com.queuebite.entity.Food;
import com.queuebite.repository.FoodRepository;
import com.queuebite.dto.FoodRequest;
import com.queuebite.exception.ApiException;

import java.util.*;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class MenuService {

    private final FoodRepository repository;

    public MenuService(FoodRepository repository) {
        this.repository = repository;
    }

    private Map<String,Object> response(Food food) {

        Map<String,Object> data = new LinkedHashMap<>();

        data.put("id", food.id);
        data.put("name", food.name);
        data.put("category", food.category);
        data.put("price", food.price);
        data.put("quantity", food.getAvailableQuantity());
        data.put("preparationTimeMinutes", food.preparationTimeMinutes);
        data.put("available", food.available && food.getAvailableQuantity() > 0);
        data.put("restockAt", food.restockAt);

        return data;
    }

    @Transactional(readOnly = true)
    public List<Map<String,Object>> getMenu() {

        TreeMap<Long,Food> menu = new TreeMap<>();

        for (Food food : repository.findAll()) {
            menu.put(food.id, food);
        }

        return menu.values()
                   .stream()
                   .map(this::response)
                   .toList();
    }

    private void setValues(Food food, FoodRequest request) {

        food.name = request.name();
        food.category = request.category();
        food.price = request.price();
        if(request.quantity() < food.reservedQuantity) throw new ApiException(409,"RESERVED_STOCK","Quantity below reserved stock"); food.quantity = request.quantity();
        food.preparationTimeMinutes = request.preparationTimeMinutes();
        food.available = request.available();
        food.restockAt = request.restockAt();
    }

    @Transactional
    public Object addFood(FoodRequest request) {

        Food food = new Food();

        setValues(food, request);

        return response(repository.save(food));
    }

    @Transactional
    public Object updateFood(Long id, FoodRequest request) {

        Food food = repository.findByIdForUpdate(id)
            .orElseThrow(() -> new ApiException(
                404, "FOOD_NOT_FOUND", "Food not found"
            ));

        setValues(food, request);

        return response(repository.save(food));
    }

    @Transactional
    public void deleteFood(Long id) {

        Food food = repository.findByIdForUpdate(id)
            .orElseThrow(() -> new ApiException(
                404, "FOOD_NOT_FOUND", "Food not found"
            ));

        if(food.reservedQuantity > 0) throw new ApiException(409,"ACTIVE_ORDER","Food has active reservations"); repository.delete(food);
    }
}

