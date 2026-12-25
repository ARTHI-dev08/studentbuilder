package com.studentbuilder.target;

import java.util.List;
import java.util.Map;
import java.util.Set;
import org.springframework.stereotype.Component;

/**
 * Output target implementation for Java 17 + Spring Boot backends.
 *
 * Pinned version rationale:
 * Generated backends use Spring Boot 4.2.1 (matching the platform backend).
 * It is the latest supported GA release, requires Java 17 as its baseline,
 * and avoids version skew or extra duplicate downloads in a student's local Maven cache.
 */
@Component
public class JavaTarget implements OutputTarget {

    public static final String GENERATED_SPRING_BOOT_VERSION = "4.2.1";
    public static final String GENERATED_JAVA_VERSION = "17";

    private static final Set<String> JAVA_RESERVED_WORDS = Set.of(
            "abstract", "assert", "boolean", "break", "byte", "case", "catch", "char",
            "class", "const", "continue", "default", "do", "double", "else", "enum",
            "extends", "final", "finally", "float", "for", "goto", "if", "implements",
            "import", "instanceof", "int", "interface", "long", "native", "new",
            "package", "private", "protected", "public", "return", "short", "static",
            "strictfp", "super", "switch", "synchronized", "this", "throw", "throws",
            "transient", "try", "void", "volatile", "while",
            "true", "false", "null", "var", "record", "sealed", "permits", "yield", "id"
    );

    @Override
    public String getId() {
        return "java";
    }

    @Override
    public String getTemplateFolder() {
        return "java";
    }

    @Override
    public String mapType(String specType) {
        return switch (specType) {
            case "text", "longText", "email", "phone", "dropdown", "link" -> "String";
            case "number" -> "Double";
            case "date" -> "LocalDate";
            case "boolean" -> "Boolean";
            default -> throw new IllegalArgumentException("Unsupported field type: " + specType);
        };
    }

    @Override
    public Set<String> getReservedWords() {
        return JAVA_RESERVED_WORDS;
    }

    @Override
    public Map<String, Object> getTargetMetadata() {
        return Map.of(
                "springBootVersion", GENERATED_SPRING_BOOT_VERSION,
                "javaVersion", GENERATED_JAVA_VERSION
        );
    }

    @Override
    public List<StaticFile> getBackendWrapperFiles() {
        return List.of(
                new StaticFile("shared/java-wrapper/mvnw", "backend/mvnw", true),
                new StaticFile("shared/java-wrapper/mvnw.cmd", "backend/mvnw.cmd", false),
                new StaticFile(
                        "shared/java-wrapper/.mvn/wrapper/maven-wrapper.properties",
                        "backend/.mvn/wrapper/maven-wrapper.properties",
                        false
                )
        );
    }
}
