package com.studentbuilder.spec;

import java.util.ArrayList;
import java.util.List;

/** An ordered content section on a portfolio page. */
public class PortfolioSectionSpec {
    private String name;
    private String label;
    private String type;
    private List<FieldSpec> fields = new ArrayList<>();

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getLabel() { return label; }
    public void setLabel(String label) { this.label = label; }
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
    public List<FieldSpec> getFields() { return fields; }
    public void setFields(List<FieldSpec> fields) { this.fields = fields == null ? new ArrayList<>() : fields; }
}
