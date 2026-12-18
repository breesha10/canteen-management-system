package com.queuebite.controller;

import com.queuebite.service.OrderService;
import com.queuebite.dto.OrderRequest;

import jakarta.validation.Valid;

import org.springframework.web.bind.annotation.*;
import org.springframework.security.core.Authentication;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;

@RestController
@RequestMapping("/api")
public class OrderController {

    @Autowired OrderService service;

    @PostMapping("/orders")
    @ResponseStatus(HttpStatus.CREATED)
    public Object checkout(
        Authentication auth,
        @Valid @RequestBody OrderRequest.Checkout request
    ) {

        return service.checkout(
            (Long)auth.getPrincipal(),request
        );
    }

    @PostMapping("/orders/{id}/confirm")
    public Object confirm(
        Authentication auth,
        @PathVariable Long id
    ) {

        return service.confirm(
            (Long)auth.getPrincipal(),id
        );
    }

    @PostMapping("/orders/{id}/cancel")
    public Object cancel(
        Authentication auth,
        @PathVariable Long id
    ) {

        return service.cancel(
            (Long)auth.getPrincipal(),id
        );
    }

    @PostMapping("/orders/{id}/payment/demo-confirm")
    public Object payment(
        Authentication auth,
        @PathVariable Long id
    ) {

        return service.demoPayment(
            (Long)auth.getPrincipal(),id
        );
    }

    @GetMapping("/orders/{id}")
    public Object get(
        Authentication auth,
        @PathVariable Long id
    ) {

        return service.getOrder(
            (Long)auth.getPrincipal(),id
        );
    }
}
