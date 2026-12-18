package com.queuebite.repository;

import com.queuebite.entity.*;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;
import jakarta.persistence.LockModeType;
import java.util.*;

public interface OrderRepository
        extends JpaRepository<CustomerOrder,Long> {

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT o FROM CustomerOrder o WHERE o.id = :id")
    Optional<CustomerOrder> findByIdForUpdate(@Param("id") Long id);

    List<CustomerOrder> findByUserIdOrderByIdDesc(Long userId);

    List<CustomerOrder> findByStatusIn(Collection<OrderStatus> statuses);

    List<CustomerOrder> findAllByOrderByIdDesc();
}
