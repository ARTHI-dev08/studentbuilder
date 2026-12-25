package com.studentbuilder.target;

import java.util.List;
import java.util.Map;
import java.util.Set;
import org.springframework.stereotype.Component;

/** .NET 10 LTS target with EF Core and SQLite. */
@Component
public class CSharpTarget implements OutputTarget {
    private static final Set<String> RESERVED = Set.of(
            "abstract", "as", "base", "bool", "break", "byte", "case", "catch", "char", "checked",
            "class", "const", "continue", "decimal", "default", "delegate", "do", "double", "else",
            "enum", "event", "explicit", "extern", "false", "finally", "fixed", "float", "for",
            "foreach", "goto", "if", "implicit", "in", "int", "interface", "internal", "is", "lock",
            "long", "namespace", "new", "null", "object", "operator", "out", "override", "params",
            "private", "protected", "public", "readonly", "ref", "return", "sbyte", "sealed", "short",
            "sizeof", "stackalloc", "static", "string", "struct", "switch", "this", "throw", "true",
            "try", "typeof", "uint", "ulong", "unchecked", "unsafe", "ushort", "using", "virtual",
            "void", "volatile", "while", "id");

    @Override public String getId() { return "csharp"; }
    @Override public String getTemplateFolder() { return "csharp"; }
    @Override public String mapType(String type) {
        return switch (type) {
            case "text", "longText", "email", "phone", "dropdown", "link" -> "string";
            case "number" -> "double?";
            case "date" -> "DateOnly?";
            case "boolean" -> "bool?";
            default -> throw new IllegalArgumentException("Unsupported field type: " + type);
        };
    }
    @Override public Set<String> getReservedWords() { return RESERVED; }
    @Override public Map<String, Object> getTargetMetadata() { return Map.of("dotnetVersion", "10.0", "efVersion", "10.0.16"); }
    @Override public List<StaticFile> getBackendWrapperFiles() { return List.of(); }
}
