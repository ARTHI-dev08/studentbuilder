package com.studentbuilder.engine;

import com.studentbuilder.spec.FieldSpec;
import com.studentbuilder.spec.PageOrEntitySpec;
import com.studentbuilder.spec.ProjectSpec;
import com.studentbuilder.spec.PortfolioSectionSpec;
import com.studentbuilder.target.OutputTarget;
import com.studentbuilder.target.TargetRegistry;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.regex.Pattern;
import org.springframework.stereotype.Component;

/**
 * Step 1 of the generator pipeline: validates a {@link ProjectSpec} before
 * building any model or rendering any files.
 *
 * Collects all errors in one pass so the student can fix everything at once.
 */
@Component
public class SpecValidator {

    private static final Pattern IDENTIFIER_PATTERN = Pattern.compile("^[a-zA-Z][a-zA-Z0-9_]*$");

    private static final Set<String> SUPPORTED_TYPES = Set.of(
            "text", "longText", "number", "email", "phone", "date", "boolean", "dropdown", "link"
    );

    private static final Set<String> SUPPORTED_THEMES = Set.of("light", "dark", "ocean", "forest");
    private static final Set<String> PORTFOLIO_THEMES = Set.of("aurora", "minimal", "sunset");
    private static final Set<String> PORTFOLIO_SECTION_TYPES = Set.of(
            "hero", "about", "skills", "projects", "experience", "education", "contact", "links", "customText");

    // Common SQL/JPA reserved words that break H2 tables or columns if unquoted.
    private static final Set<String> SQL_RESERVED_WORDS = Set.of(
            "select", "from", "where", "group", "order", "table", "user", "value",
            "values", "index", "key", "column", "primary", "foreign", "constraint",
            "insert", "update", "delete", "create", "drop", "alter", "join", "union"
    );

    private final PackRegistry packRegistry;
    private final TargetRegistry targetRegistry;

    public SpecValidator(PackRegistry packRegistry, TargetRegistry targetRegistry) {
        this.packRegistry = packRegistry;
        this.targetRegistry = targetRegistry;
    }

    public ValidationResult validate(ProjectSpec spec) {
        List<String> errors = new ArrayList<>();
        if (spec == null) {
            return ValidationResult.fail(List.of("Spec JSON body is required."));
        }

        String projectType = spec.getProjectType();
        if (projectType == null || projectType.isBlank()) {
            errors.add("projectType is required.");
        } else if (!packRegistry.exists(projectType)) {
            errors.add("Unknown projectType '" + projectType + "'.");
        }

        OutputTarget target = null;
        if (!targetRegistry.exists(spec.getTarget())) {
            errors.add("Unsupported target '" + spec.getTarget() + "'.");
        } else {
            target = targetRegistry.get(spec.getTarget());
        }

        if (spec.getApp() == null || spec.getApp().getName() == null || spec.getApp().getName().isBlank()) {
            errors.add("app.name is required.");
        } else {
            String theme = spec.getApp().getTheme().toLowerCase(Locale.ROOT);
            Set<String> themes = "portfolio".equalsIgnoreCase(projectType) ? PORTFOLIO_THEMES : SUPPORTED_THEMES;
            if (!themes.contains(theme)) {
                errors.add("app.theme '" + spec.getApp().getTheme()
                        + "' is invalid for " + projectType + ". Allowed values: " + String.join(", ", themes) + ".");
            }
        }

        List<PageOrEntitySpec> enabledSections = spec.activeSections().stream()
                .filter(PageOrEntitySpec::isEnabled)
                .toList();

        boolean isPortfolio = "portfolio".equalsIgnoreCase(projectType);
        String sectionWord = isPortfolio ? "page" : "entity";

        if (enabledSections.isEmpty()) {
            errors.add("At least one enabled " + sectionWord + " is required.");
            return ValidationResult.fail(errors);
        }

        if (isPortfolio) {
            boolean hasHome = enabledSections.stream()
                    .anyMatch(s -> "home".equalsIgnoreCase(s.getName()));
            if (!hasHome) {
                errors.add("A portfolio must keep the Home page.");
            }
        }

        Set<String> seenSectionNames = new HashSet<>();
        for (PageOrEntitySpec section : enabledSections) {
            validateSection(section, sectionWord, isPortfolio, target, seenSectionNames, errors);
        }

        return errors.isEmpty() ? ValidationResult.ok() : ValidationResult.fail(errors);
    }

    private void validateSection(
            PageOrEntitySpec section,
            String sectionWord,
            boolean isPortfolio,
            OutputTarget target,
            Set<String> seenSectionNames,
            List<String> errors
    ) {
        String sectionName = section.getName();
        String location = sectionWord + " '" + (sectionName == null ? "" : sectionName) + "'";

        if (isBlank(sectionName)) {
            errors.add("Every " + sectionWord + " must have a name.");
            return;
        }
        if (!IDENTIFIER_PATTERN.matcher(sectionName).matches()) {
            errors.add(location + " has an invalid identifier name (use letters, digits, underscores; start with a letter).");
        } else if (isReservedWord(sectionName, target)) {
            errors.add(location + " uses reserved word '" + sectionName + "'.");
        } else if (!seenSectionNames.add(sectionName.toLowerCase(Locale.ROOT))) {
            errors.add("Duplicate " + sectionWord + " name '" + sectionName + "'.");
        }

        if (isPortfolio) {
            Set<String> seenPortfolioSections = new HashSet<>();
            for (PortfolioSectionSpec portfolioSection : section.getSections()) {
                String name = portfolioSection.getName();
                String context = location + ", section '" + name + "'";
                if (isBlank(name) || !IDENTIFIER_PATTERN.matcher(name).matches()) {
                    errors.add(context + " has an invalid identifier name.");
                } else if (isReservedWord(name, target)) {
                    errors.add(context + " uses reserved word '" + name + "'.");
                } else if (!seenPortfolioSections.add(name.toLowerCase(Locale.ROOT))) {
                    errors.add(context + " has a duplicate section name.");
                }
                if (!PORTFOLIO_SECTION_TYPES.contains(portfolioSection.getType())) {
                    errors.add(context + " has unsupported type '" + portfolioSection.getType() + "'.");
                }
                if ("contact".equals(portfolioSection.getType()) && portfolioSection.getFields().isEmpty()) {
                    errors.add(context + " needs at least one field.");
                }
                Set<String> sectionFields = new HashSet<>();
                for (FieldSpec field : portfolioSection.getFields()) {
                    validateField(field, context, target, sectionFields, errors);
                    if (!"contact".equals(portfolioSection.getType()) && isBlank(field.getDefaultValue())) {
                        errors.add(context + ", field '" + field.getName()
                                + "' needs content in defaultValue. Add text in the inspector or remove the empty field.");
                    }
                }
            }
        }

        Set<String> seenFieldNames = new HashSet<>();
        for (FieldSpec field : section.getFields()) {
            validateField(field, location, target, seenFieldNames, errors);
        }
    }

    private void validateField(
            FieldSpec field,
            String sectionLocation,
            OutputTarget target,
            Set<String> seenFieldNames,
            List<String> errors
    ) {
        String fieldName = field.getName();
        String fieldContext = sectionLocation + ", field '" + (fieldName == null ? "" : fieldName) + "'";

        if (isBlank(fieldName)) {
            errors.add(sectionLocation + ": every field must have a name.");
        } else if (!IDENTIFIER_PATTERN.matcher(fieldName).matches()) {
            errors.add(fieldContext + " has an invalid identifier name.");
        } else if (isReservedWord(fieldName, target)) {
            errors.add(fieldContext + " uses reserved word '" + fieldName + "'.");
        } else if (!seenFieldNames.add(fieldName.toLowerCase(Locale.ROOT))) {
            errors.add(sectionLocation + ": duplicate field name '" + fieldName + "'.");
        }

        if (isBlank(field.getLabel())) {
            errors.add(fieldContext + " must have a label.");
        }

        String type = field.getType();
        if (isBlank(type) || !SUPPORTED_TYPES.contains(type)) {
            errors.add(fieldContext + " has unsupported type '" + type + "'.");
        } else if ("dropdown".equals(type)) {
            boolean hasOption = field.getOptions().stream().anyMatch(opt -> !isBlank(opt));
            if (!hasOption) {
                errors.add(fieldContext + " is a dropdown and must have at least one option.");
            }
        }

        if (field.getMin() != null && field.getMax() != null && field.getMin() > field.getMax()) {
            errors.add(fieldContext + ": min (" + field.getMin() + ") cannot be greater than max (" + field.getMax() + ").");
        }
    }

    private boolean isReservedWord(String name, OutputTarget target) {
        String lower = name.toLowerCase(Locale.ROOT);
        if (SQL_RESERVED_WORDS.contains(lower)) {
            return true;
        }
        return target != null && target.getReservedWords().contains(lower);
    }

    private static boolean isBlank(String value) {
        return value == null || value.isBlank();
    }
}
