package com.queuebite.repository;

import com.queuebite.entity.CartItem;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.*;

public interface CartItemRepository
        extends JpaRepository<CartItem, Long> {

    List<CartItem> findByUserIdOrderByIdAsc(Long userId);

    Optional<CartItem> findByUserIdAndFoodId(
        Long userId, Long foodId
    );

    void deleteByUserId(Long userId);
}
