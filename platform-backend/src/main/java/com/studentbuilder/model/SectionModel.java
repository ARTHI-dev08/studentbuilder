package com.studentbuilder.model;

import java.util.List;

/**
 * Enriched representation of a portfolio page or CRUD entity for templates.
 * Precomputes naming variants (Student, student, students, /api/students)
 * and import-helper flags (hasDateField, hasEmailField, etc.).
 */
public class SectionModel {

    private final String name;
    private final String label;
    private final boolean enabled;
    private final String camelName;
    private final String pascalName;
    private final String pluralName;
    private final String pluralPascalName;
    private final String tableName;
    private final String apiPath;
    private final List<FieldModel> fields;
    private final List<FieldModel> listFields;
    private final List<PortfolioSectionModel> portfolioSections;

    public SectionModel(String name, String label, boolean enabled, List<FieldModel> fields) {
        this(name, label, enabled, fields, List.of());
    }

    public SectionModel(String name, String label, boolean enabled, List<FieldModel> fields,
                        List<PortfolioSectionModel> portfolioSections) {
        this.name = name;
        this.label = label;
        this.enabled = enabled;
        this.camelName = NamingUtils.toCamelCase(name);
        this.pascalName = NamingUtils.toPascalCase(name);
        this.pluralName = NamingUtils.pluralize(this.camelName);
        this.pluralPascalName = NamingUtils.toPascalCase(this.pluralName);
        this.tableName = NamingUtils.toSnakeCase(this.pluralName);
        this.apiPath = "/api/" + this.pluralName.toLowerCase();
        this.fields = fields;
        this.listFields = fields.stream().filter(FieldModel::isShowInList).toList();
        this.portfolioSections = portfolioSections;
    }

    public String getName() { return name; }
    public String getLabel() { return label; }
    public boolean isEnabled() { return enabled; }
    public String getCamelName() { return camelName; }
    public String getPascalName() { return pascalName; }
    public String getPluralName() { return pluralName; }
    public String getPluralPascalName() { return pluralPascalName; }
    public String getTableName() { return tableName; }
    public String getApiPath() { return apiPath; }
    public List<FieldModel> getFields() { return fields; }
    public List<FieldModel> getListFields() { return listFields; }
    public List<PortfolioSectionModel> getPortfolioSections() { return portfolioSections; }

    public boolean isHasDateField() {
        return fields.stream().anyMatch(FieldModel::isDate);
    }

    public boolean isHasEmailField() {
        return fields.stream().anyMatch(FieldModel::isEmail);
    }

    public boolean isHasRequiredField() {
        return fields.stream().anyMatch(FieldModel::isRequired);
    }

    public boolean isHasRequiredStringField() {
        return fields.stream().anyMatch(f -> f.isRequired() && f.isStringType());
    }

    public boolean isHasRequiredNonStringField() {
        return fields.stream().anyMatch(f -> f.isRequired() && !f.isStringType());
    }

    public boolean isHasSizeConstraint() {
        return fields.stream().anyMatch(f -> f.isStringType() && !f.isBooleanField() && (f.isHasMin() || f.isHasMax()));
    }

    public boolean isHasMinNumberConstraint() {
        return fields.stream().anyMatch(f -> f.isNumber() && f.isHasMin());
    }

    public boolean isHasMaxNumberConstraint() {
        return fields.stream().anyMatch(f -> f.isNumber() && f.isHasMax());
    }

    public boolean isHasUniqueField() {
        return fields.stream().anyMatch(FieldModel::isUnique);
    }

    public boolean isContactPage() {
        return portfolioSections.stream().anyMatch(PortfolioSectionModel::isContact);
    }
}
