package com.queuebite.algorithm;

import com.queuebite.entity.*;
import com.queuebite.datastructures.CircularQueue;

import java.time.*;
import java.util.*;

public class WaitingTimeAlgorithm {

    public static long remaining(
        PreparationTask task,
        Instant now
    ) {

        if(task.status == TaskStatus.READY)
            return 0;

        if(task.status == TaskStatus.PROCESSING &&
           task.startedAt != null) {

            long elapsed = Math.max(
                0,
                Duration.between(
                    task.startedAt, now
                ).getSeconds()
            );

            return Math.max(
                0,
                task.workloadSeconds - elapsed
            );
        }

        return task.workloadSeconds;
    }

    public static Map<Long,Long> calculate(
        Map<Category,CircularQueue<PreparationTask>> queues,
        Instant now
    ) {

        Map<Long,Long> estimates = new HashMap<>();

        for(CircularQueue<PreparationTask> queue :
            queues.values()) {

            long workload = 0;

            for(PreparationTask task : queue.traverse()) {

                workload += remaining(task,now);

                estimates.merge(
                    task.orderId,
                    workload,
                    Long::max
                );
            }
        }

        return estimates;
    }
}
