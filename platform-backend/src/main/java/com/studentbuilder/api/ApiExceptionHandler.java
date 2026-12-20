package com.studentbuilder.api;

import com.studentbuilder.engine.MissingTemplateException;
import com.studentbuilder.engine.ValidationException;
import java.util.List;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

/**
 * Converts validation and lookup exceptions into clean JSON error responses
 * instead of Spring's default stack-trace page.
 */
@RestControllerAdvice
public class ApiExceptionHandler {

    @ExceptionHandler(ValidationException.class)
    public ResponseEntity<Map<String, Object>> handleValidation(ValidationException ex) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of(
                "valid", false,
                "error", "Spec validation failed.",
                "errors", ex.getResult().errors()
        ));
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, Object>> handleBadRequest(IllegalArgumentException ex) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of(
                "valid", false,
                "error", ex.getMessage(),
                "errors", List.of(ex.getMessage())
        ));
    }

    @ExceptionHandler(MissingTemplateException.class)
    public ResponseEntity<Map<String, Object>> handleMissingTemplate(MissingTemplateException ex) {
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of(
                "status", 500,
                "error", ex.getMessage(),
                "pack", ex.getPack(),
                "template", ex.getTemplate(),
                "manifestEntry", ex.getManifestEntry()
        ));
    }
}
