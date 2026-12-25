package com.studentbuilder.spec;

import java.util.ArrayList;
import java.util.List;

/**
 * Represents either a portfolio page (e.g., Home, Contact) or a CRUD entity
 * (e.g., Student, Book). Keeping one shared class simplifies validation and
 * model building across project types.
 */
public class PageOrEntitySpec {

    private String name;
    private String label;
    private boolean enabled = true;
    private List<FieldSpec> fields = new ArrayList<>();
    private List<PortfolioSectionSpec> sections = new ArrayList<>();

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getLabel() {
        return label;
    }

    public void setLabel(String label) {
        this.label = label;
    }

    public boolean isEnabled() {
        return enabled;
    }

    public void setEnabled(boolean enabled) {
        this.enabled = enabled;
    }

    public List<FieldSpec> getFields() {
        return fields;
    }

    public void setFields(List<FieldSpec> fields) {
        this.fields = fields == null ? new ArrayList<>() : fields;
    }

    public List<PortfolioSectionSpec> getSections() { return sections; }
    public void setSections(List<PortfolioSectionSpec> sections) {
        this.sections = sections == null ? new ArrayList<>() : sections;
    }
}
