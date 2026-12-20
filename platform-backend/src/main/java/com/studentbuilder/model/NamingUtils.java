package com.studentbuilder.model;

import java.util.Locale;

/**
 * Small string-formatting helpers for generating clean Java, SQL, URL, and React names
 * from student-provided identifiers.
 */
public final class NamingUtils {

    private NamingUtils() {
        // Utility class: prevent instantiation.
    }

    /** Converts "student_info" or "studentInfo" to "StudentInfo". */
    public static String toPascalCase(String input) {
        String[] parts = splitWords(input);
        StringBuilder sb = new StringBuilder();
        for (String part : parts) {
            if (!part.isEmpty()) {
                sb.append(Character.toUpperCase(part.charAt(0)));
                sb.append(part.substring(1));
            }
        }
        return sb.toString();
    }

    /** Converts "StudentInfo" or "first_name" to "studentInfo" or "firstName". */
    public static String toCamelCase(String input) {
        String pascal = toPascalCase(input);
        if (pascal.isEmpty()) {
            return "";
        }
        return Character.toLowerCase(pascal.charAt(0)) + pascal.substring(1);
    }

    /** Converts "Student Portal App" to "student-portal-app". */
    public static String toKebabCase(String input) {
        String[] parts = splitWords(input);
        return String.join("-", parts);
    }

    /** Converts "firstName" to "first_name" for SQL column/table names. */
    public static String toSnakeCase(String input) {
        String[] parts = splitWords(input);
        return String.join("_", parts);
    }

    /** Simple English pluralization suitable for REST paths and table names. */
    public static String pluralize(String word) {
        if (word == null || word.isBlank()) {
            return "items";
        }
        String lower = word.toLowerCase(Locale.ROOT);
        if (lower.endsWith("y") && lower.length() > 1
                && !"aeiou".contains(String.valueOf(lower.charAt(lower.length() - 2)))) {
            return word.substring(0, word.length() - 1) + "ies";
        }
        if (lower.endsWith("s") || lower.endsWith("x") || lower.endsWith("z")
                || lower.endsWith("ch") || lower.endsWith("sh")) {
            return word + "es";
        }
        return word + "s";
    }

    /** Turns an app name like "My Student App" into a safe package suffix like "mystudentapp". */
    public static String toPackageSegment(String appName) {
        if (appName == null) {
            return "generatedapp";
        }
        String cleaned = appName.toLowerCase(Locale.ROOT).replaceAll("[^a-z0-9]", "");
        if (cleaned.isEmpty() || Character.isDigit(cleaned.charAt(0))) {
            return "app" + cleaned;
        }
        return cleaned;
    }

    private static String[] splitWords(String input) {
        if (input == null || input.isBlank()) {
            return new String[0];
        }
        String normalized = input
                // Insert separator between camelCase boundaries (e.g., "firstName" -> "first Name")
                .replaceAll("([a-z0-9])([A-Z])", "$1 $2")
                // Replace underscores, hyphens, and punctuation with spaces
                .replaceAll("[^a-zA-Z0-9]+", " ")
                .trim()
                .toLowerCase(Locale.ROOT);
        if (normalized.isEmpty()) {
            return new String[0];
        }
        return normalized.split("\\s+");
    }
}
