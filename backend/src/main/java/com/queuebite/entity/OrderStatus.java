package com.queuebite.entity;

public enum OrderStatus {
    PENDING_CONFIRMATION,
    PAYMENT_PENDING,
    PLACED,
    PROCESSING,
    READY,
    COMPLETED,
    CANCELLED,
    EXPIRED
}
