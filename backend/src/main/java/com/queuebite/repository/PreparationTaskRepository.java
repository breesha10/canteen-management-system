package com.queuebite.repository;

import com.queuebite.entity.*;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.*;

public interface PreparationTaskRepository
    extends JpaRepository<PreparationTask,Long> {

    List<PreparationTask> findByOrderIdOrderByIdAsc(Long orderId);

    List<PreparationTask> findByStatusInOrderByIdAsc(
        Collection<TaskStatus> statuses
    );
}
