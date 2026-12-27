package com.studentbuilder;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import com.studentbuilder.engine.PackRegistry;
import com.studentbuilder.engine.SpecValidator;
import com.studentbuilder.engine.ValidationResult;
import com.studentbuilder.spec.AppConfig;
import com.studentbuilder.spec.FieldSpec;
import com.studentbuilder.spec.PageOrEntitySpec;
import com.studentbuilder.spec.ProjectSpec;
import com.studentbuilder.spec.PortfolioSectionSpec;
import com.studentbuilder.target.JavaTarget;
import com.studentbuilder.target.TargetRegistry;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.ObjectMapper;

/**
 * Unit tests for {@link SpecValidator} covering every core validation rule
 * for CRUD specs (valid spec, reserved words, duplicate names, invalid identifiers,
 * dropdown without options, min > max, and zero entities).
 */
class SpecValidatorTest {

    private SpecValidator validator;

    @BeforeEach
    void setUp() {
        PackRegistry packRegistry = new PackRegistry(new ObjectMapper());
        TargetRegistry targetRegistry = new TargetRegistry(List.of(new JavaTarget()));
        validator = new SpecValidator(packRegistry, targetRegistry);
    }

    @Test
    void validCrudSpecPasses() {
        ProjectSpec spec = validStudentSpec();
        ValidationResult result = validator.validate(spec);
        assertTrue(result.valid(), "Expected valid spec, got errors: " + result.errors());
    }

    @Test
    void reservedWordAsFieldNameFails() {
        ProjectSpec spec = validStudentSpec();
        spec.getEntities().get(0).getFields().add(field("class", "Class", "text"));

        ValidationResult result = validator.validate(spec);

        assertFalse(result.valid());
        assertTrue(result.errors().stream().anyMatch(e -> e.toLowerCase().contains("reserved word")),
                "Expected reserved word error, got: " + result.errors());
    }

    @Test
    void duplicateFieldNamesFailCaseInsensitively() {
        ProjectSpec spec = validStudentSpec();
        spec.getEntities().get(0).getFields().add(field("Email", "Second Email", "email"));

        ValidationResult result = validator.validate(spec);

        assertFalse(result.valid());
        assertTrue(result.errors().stream().anyMatch(e -> e.toLowerCase().contains("duplicate field")),
                "Expected duplicate field error, got: " + result.errors());
    }

    @Test
    void invalidIdentifierFails() {
        ProjectSpec spec = validStudentSpec();
        spec.getEntities().get(0).getFields().add(field("2nd phone", "Second Phone", "phone"));

        ValidationResult result = validator.validate(spec);

        assertFalse(result.valid());
        assertTrue(result.errors().stream().anyMatch(e -> e.toLowerCase().contains("invalid identifier")),
                "Expected invalid identifier error, got: " + result.errors());
    }

    @Test
    void dropdownWithoutOptionsFails() {
        ProjectSpec spec = validStudentSpec();
        FieldSpec dropdown = field("branch", "Branch", "dropdown");
        dropdown.setOptions(List.of());
        spec.getEntities().get(0).getFields().add(dropdown);

        ValidationResult result = validator.validate(spec);

        assertFalse(result.valid());
        assertTrue(result.errors().stream().anyMatch(e -> e.toLowerCase().contains("option")),
                "Expected dropdown options error, got: " + result.errors());
    }

    @Test
    void minGreaterThanMaxFails() {
        ProjectSpec spec = validStudentSpec();
        FieldSpec age = field("age", "Age", "number");
        age.setMin(60.0);
        age.setMax(18.0);
        spec.getEntities().get(0).getFields().add(age);

        ValidationResult result = validator.validate(spec);

        assertFalse(result.valid());
        assertTrue(result.errors().stream().anyMatch(e -> e.contains("cannot be greater than max")),
                "Expected min > max error, got: " + result.errors());
    }

    @Test
    void zeroEntitiesFails() {
        ProjectSpec spec = validStudentSpec();
        spec.setEntities(List.of());

        ValidationResult result = validator.validate(spec);

        assertFalse(result.valid());
        assertTrue(result.errors().stream().anyMatch(e -> e.toLowerCase().contains("at least one")),
                "Expected zero entities error, got: " + result.errors());
    }

    @Test
    void portfolioRequiresHomePage() {
        ProjectSpec spec = portfolioSpec();
        spec.getPages().get(0).setName("Work");
        assertTrue(validator.validate(spec).errors().stream().anyMatch(e -> e.contains("Home page")));
    }

    @Test
    void contactSectionRequiresField() {
        ProjectSpec spec = portfolioSpec();
        PortfolioSectionSpec contact = new PortfolioSectionSpec();
        contact.setName("contactMe");
        contact.setType("contact");
        spec.getPages().get(0).getSections().add(contact);
        assertTrue(validator.validate(spec).errors().stream().anyMatch(e -> e.contains("at least one field")));
        contact.setFields(List.of(field("email", "Email", "email")));
        assertTrue(validator.validate(spec).valid());
    }

    @Test
    void portfolioSectionNamesMustBeIdentifiersAndUnique() {
        ProjectSpec spec = portfolioSpec();
        PortfolioSectionSpec duplicate = new PortfolioSectionSpec();
        duplicate.setName("intro");
        duplicate.setType("about");
        spec.getPages().get(0).getSections().add(duplicate);
        assertTrue(validator.validate(spec).errors().stream().anyMatch(e -> e.contains("duplicate section")));
        duplicate.setName("2 wrong");
        assertTrue(validator.validate(spec).errors().stream().anyMatch(e -> e.contains("invalid identifier")));
    }

    @Test
    void portfolioContentFieldRequiresText() {
        ProjectSpec spec = portfolioSpec();
        spec.getPages().get(0).getSections().get(0).getFields().get(0).setDefaultValue("");
        assertTrue(validator.validate(spec).errors().stream()
                .anyMatch(error -> error.contains("needs content in defaultValue")));
    }

    private ProjectSpec portfolioSpec() {
        ProjectSpec spec = new ProjectSpec();
        spec.setProjectType("portfolio");
        AppConfig app = new AppConfig();
        app.setName("My Portfolio");
        app.setTheme("aurora");
        spec.setApp(app);
        PageOrEntitySpec home = new PageOrEntitySpec();
        home.setName("Home");
        home.setLabel("Home");
        PortfolioSectionSpec hero = new PortfolioSectionSpec();
        hero.setName("intro");
        hero.setType("hero");
        hero.setFields(List.of(field("headline", "Headline", "text")));
        hero.getFields().get(0).setDefaultValue("Hello, I build for the web.");
        home.setSections(new java.util.ArrayList<>(List.of(hero)));
        spec.setPages(List.of(home));
        return spec;
    }

    private ProjectSpec validStudentSpec() {
        ProjectSpec spec = new ProjectSpec();
        spec.setProjectType("crud");

        AppConfig app = new AppConfig();
        app.setName("Student Tracker");
        app.setTheme("light");
        spec.setApp(app);

        PageOrEntitySpec student = new PageOrEntitySpec();
        student.setName("Student");
        student.setLabel("Student");
        student.setEnabled(true);
        student.setFields(new java.util.ArrayList<>(List.of(
                field("fullName", "Full Name", "text"),
                field("email", "Email", "email")
        )));

        spec.setEntities(List.of(student));
        return spec;
    }

    private FieldSpec field(String name, String label, String type) {
        FieldSpec field = new FieldSpec();
        field.setName(name);
        field.setLabel(label);
        field.setType(type);
        field.setRequired(true);
        field.setShowInList(true);
        return field;
    }
}
