package com.studentbuilder.model;

import java.util.List;

/**
 * Enriched representation of a single field passed to FreeMarker templates.
 * Combines the raw spec attributes with precomputed names, types, and UI flags
 * so templates stay simple and free of complex logic.
 */
public class FieldModel {

    private final String name;
    private final String label;
    private final String type;
    private final String targetType;
    private final String pascalName;
    private final String getterName;
    private final String setterName;
    private final String columnName;
    private final String htmlInputType;
    private final boolean required;
    private final String placeholder;
    private final String defaultValue;
    private final Double min;
    private final Double max;
    private final boolean unique;
    private final boolean showInList;
    private final List<String> options;

    public FieldModel(
            String name,
            String label,
            String type,
            String targetType,
            boolean required,
            String placeholder,
            String defaultValue,
            Double min,
            Double max,
            boolean unique,
            boolean showInList,
            List<String> options
    ) {
        this.name = name;
        this.label = label;
        this.type = type;
        this.targetType = targetType;
        this.pascalName = NamingUtils.toPascalCase(name);
        this.getterName = "get" + this.pascalName;
        this.setterName = "set" + this.pascalName;
        this.columnName = NamingUtils.toSnakeCase(name);
        this.htmlInputType = resolveHtmlInputType(type);
        this.required = required;
        this.placeholder = placeholder;
        this.defaultValue = defaultValue;
        this.min = min;
        this.max = max;
        this.unique = unique;
        this.showInList = showInList;
        this.options = options;
    }

    private static String resolveHtmlInputType(String specType) {
        return switch (specType) {
            case "email" -> "email";
            case "phone" -> "tel";
            case "number" -> "number";
            case "date" -> "date";
            case "link" -> "url";
            case "boolean" -> "checkbox";
            default -> "text";
        };
    }

    public String getName() { return name; }
    public String getLabel() { return label; }
    public String getType() { return type; }
    public String getTargetType() { return targetType; }
    public String getPascalName() { return pascalName; }
    public String getGetterName() { return getterName; }
    public String getSetterName() { return setterName; }
    public String getColumnName() { return columnName; }
    public String getHtmlInputType() { return htmlInputType; }
    public boolean isRequired() { return required; }
    public String getPlaceholder() { return placeholder; }
    public String getDefaultValue() { return defaultValue; }
    public Double getMin() { return min; }
    public Double getMax() { return max; }
    public boolean isUnique() { return unique; }
    public boolean isShowInList() { return showInList; }
    public List<String> getOptions() { return options; }

    public boolean isHasMin() { return min != null; }
    public boolean isHasMax() { return max != null; }
    public int getMinInt() { return min == null ? 0 : min.intValue(); }
    public int getMaxInt() { return max == null ? 0 : max.intValue(); }

    public boolean isText() { return "text".equals(type); }
    public boolean isLongText() { return "longText".equals(type); }
    public boolean isNumber() { return "number".equals(type); }
    public boolean isEmail() { return "email".equals(type); }
    public boolean isPhone() { return "phone".equals(type); }
    public boolean isDate() { return "date".equals(type); }
    public boolean isBooleanField() { return "boolean".equals(type); }
    public boolean isDropdown() { return "dropdown".equals(type); }
    public boolean isLink() { return "link".equals(type); }
    public boolean isStringType() { return "String".equals(targetType) || "string".equals(targetType); }
}
