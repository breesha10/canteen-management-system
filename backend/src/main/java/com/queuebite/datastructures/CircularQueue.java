package com.queuebite.datastructures;

import java.util.*;
import java.util.function.Predicate;

public class CircularQueue<T> {

    private static class Node<T> {

        T data;
        Node<T> next;

        Node(T data) {
            this.data = data;
        }
    }

    private Node<T> front;
    private Node<T> rear;
    private int size;

    public synchronized void enqueue(T data) {

        Node<T> node = new Node<>(
            Objects.requireNonNull(data)
        );

        if(front == null) {

            front = rear = node;
            node.next = front;

        } else {

            rear.next = node;
            node.next = front;
            rear = node;
        }

        size++;
    }

    public synchronized T dequeue() {

        if(front == null) return null;

        T value = front.data;

        if(front == rear) {

            front = rear = null;

        } else {

            front = front.next;
            rear.next = front;
        }

        size--;

        return value;
    }

    public synchronized T peek() {
        return front == null ? null : front.data;
    }

    public synchronized int size() {
        return size;
    }

    public synchronized boolean isEmpty() {
        return size == 0;
    }

    public synchronized List<T> traverse() {

        List<T> result = new ArrayList<>();

        Node<T> current = front;

        for(int i = 0; i < size; i++) {

            result.add(current.data);
            current = current.next;
        }

        return result;
    }

    public synchronized boolean cancel(Predicate<T> condition) {

        if(front == null) return false;

        Node<T> current = front;
        Node<T> previous = rear;

        for(int i = 0; i < size; i++) {

            if(condition.test(current.data)) {

                if(size == 1) {

                    front = rear = null;

                } else {

                    previous.next = current.next;

                    if(current == front)
                        front = current.next;

                    if(current == rear)
                        rear = previous;

                    rear.next = front;
                }

                size--;

                return true;
            }

            previous = current;
            current = current.next;
        }

        return false;
    }
}
