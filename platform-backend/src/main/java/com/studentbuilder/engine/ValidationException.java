package com.studentbuilder.engine;

/**
 * Thrown when preview or generate is called with a spec that fails validation.
 * Handled by {@link com.studentbuilder.api.ApiExceptionHandler} to return HTTP 400.
 */
public class ValidationException extends RuntimeException {

    private final ValidationResult result;

    public ValidationException(ValidationResult result) {
        super("Spec validation failed with " + result.errors().size() + " error(s).");
        this.result = result;
    }

    public ValidationResult getResult() {
        return result;
    }
}
