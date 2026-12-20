package com.studentbuilder.engine;

import java.util.List;

/**
 * Result of validating a {@link com.studentbuilder.spec.ProjectSpec}.
 * Returned directly as JSON by POST /api/validate.
 */
public record ValidationResult(boolean valid, List<String> errors) {

    public static ValidationResult ok() {
        return new ValidationResult(true, List.of());
    }

    public static ValidationResult fail(List<String> errors) {
        return new ValidationResult(false, List.copyOf(errors));
    }
}
