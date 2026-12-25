package com.studentbuilder.model;

import java.util.List;

/** Template-ready content section, preserving the order in the JSON spec. */
public record PortfolioSectionModel(String name, String label, String type, List<FieldModel> fields) {
    public boolean isContact() { return "contact".equals(type); }
}
