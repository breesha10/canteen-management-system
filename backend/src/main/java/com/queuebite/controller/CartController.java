package com.queuebite.controller;

import com.queuebite.service.CartService;
import com.queuebite.dto.CartRequest.*;

import jakarta.validation.Valid;

import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/cart")
public class CartController {

    private final CartService service;

    public CartController(CartService service) {
        this.service = service;
    }

    @GetMapping
    public Object getCart(Authentication auth) {
        return service.getCart((Long) auth.getPrincipal());
    }

    @PostMapping("/items")
    public Object addItem(
        Authentication auth,
        @Valid @RequestBody Add request
    ) {
        return service.changeItem(
            (Long) auth.getPrincipal(),
            request.foodId(),
            request.quantity(),
            true
        );
    }

    @PutMapping("/items/{foodId}")
    public Object updateItem(
        Authentication auth,
        @PathVariable Long foodId,
        @Valid @RequestBody Update request
    ) {
        return service.changeItem(
            (Long) auth.getPrincipal(),
            foodId,
            request.quantity(),
            false
        );
    }

    @DeleteMapping("/items/{foodId}")
    public Object deleteItem(
        Authentication auth,
        @PathVariable Long foodId
    ) {
        return service.removeItem(
            (Long) auth.getPrincipal(),
            foodId
        );
    }
}
