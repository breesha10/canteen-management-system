package com.queuebite.controller;

import com.queuebite.service.MenuService;
import com.queuebite.dto.FoodRequest;

import jakarta.validation.Valid;

import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpStatus;

@RestController
@RequestMapping("/api")
public class MenuController {

    private final MenuService service;

    public MenuController(MenuService service) {
        this.service = service;
    }

    @GetMapping("/menu")
    public Object getMenu() {
        return service.getMenu();
    }

    @PostMapping("/admin/menu")
    @ResponseStatus(HttpStatus.CREATED)
    public Object addFood(@Valid @RequestBody FoodRequest request) {
        return service.addFood(request);
    }

    @PutMapping("/admin/menu/{id}")
    public Object updateFood(
        @PathVariable Long id,
        @Valid @RequestBody FoodRequest request
    ) {
        return service.updateFood(id, request);
    }

    @DeleteMapping("/admin/menu/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteFood(@PathVariable Long id) {
        service.deleteFood(id);
    }
}
