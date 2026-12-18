package com.queuebite.repository;

import com.queuebite.entity.Food;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;
import jakarta.persistence.LockModeType;
import java.util.Optional;

public interface FoodRepository
        extends JpaRepository<Food, Long> {

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT f FROM Food f WHERE f.id = :id")
    Optional<Food> findByIdForUpdate(@Param("id") Long id);
}
