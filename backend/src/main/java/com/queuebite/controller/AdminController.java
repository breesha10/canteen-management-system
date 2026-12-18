package com.queuebite.controller;

import com.queuebite.service.AdminService;
import com.queuebite.dto.OrderRequest;

import jakarta.validation.Valid;

import org.springframework.web.bind.annotation.*;
import org.springframework.beans.factory.annotation.Autowired;

@RestController
@RequestMapping("/api/admin")
public class AdminController {

    @Autowired AdminService service;

    @GetMapping("/orders")
    public Object orders() {
        return service.allOrders();
    }

    @PatchMapping("/orders/{id}/status")
    public Object update(
        @PathVariable Long id,
        @Valid @RequestBody OrderRequest.Status request
    ) {

        return service.updateStatus(id,request.status());
    }

    @PostMapping("/orders/{id}/complete")
    public Object complete(@PathVariable Long id) {

        return service.complete(id,false);
    }

    @PostMapping("/orders/{id}/approve-cash")
    public Object approveCash(@PathVariable Long id) {

        return service.complete(id,true);
    }

    @GetMapping("/dashboard")
    public Object dashboard() {

        return service.dashboard();
    }
}
