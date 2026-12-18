package com.queuebite.datastructures;

import java.util.*;

public class CartList {

    private static class Node {

        long foodId;
        int quantity;

        Node prev;
        Node next;

        Node(long foodId, int quantity) {
            this.foodId = foodId;
            this.quantity = quantity;
        }
    }

    public record Line(long foodId, int quantity) {}

    private Node head;
    private Node tail;

    private final HashMap<Long,Node> index = new HashMap<>();

    public synchronized void put(long foodId, int quantity) {

        if (quantity <= 0) {
            throw new IllegalArgumentException("Invalid quantity");
        }

        Node existing = index.get(foodId);

        if (existing != null) {
            existing.quantity = quantity;
            return;
        }

        Node node = new Node(foodId, quantity);

        if (head == null) {
            head = tail = node;
        } else {
            tail.next = node;
            node.prev = tail;
            tail = node;
        }

        index.put(foodId, node);
    }

    public synchronized int getQuantity(long foodId) {

        Node node = index.get(foodId);

        return node == null ? 0 : node.quantity;
    }

    public synchronized boolean remove(long foodId) {

        Node node = index.remove(foodId);

        if (node == null) return false;

        if (node.prev != null) {
            node.prev.next = node.next;
        } else {
            head = node.next;
        }

        if (node.next != null) {
            node.next.prev = node.prev;
        } else {
            tail = node.prev;
        }

        return true;
    }

    public synchronized List<Line> getItems() {

        List<Line> items = new ArrayList<>();

        Node current = head;

        while (current != null) {

            items.add(new Line(
                current.foodId,
                current.quantity
            ));

            current = current.next;
        }

        return items;
    }
}
