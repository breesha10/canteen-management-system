package com.queuebite.exception;

import java.util.Map;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.bind.MethodArgumentNotValidException;

@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(ApiException.class)
    public ResponseEntity<?> handle(ApiException e) {

        return ResponseEntity.status(e.status).body(
            Map.of(
                "message", e.getMessage(),
                "code", e.code
            )
        );
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<?> validation(Exception e) {

        return ResponseEntity.badRequest().body(
            Map.of(
                "message", "Invalid input",
                "code", "VALIDATION_ERROR"
            )
        );
    }
}
