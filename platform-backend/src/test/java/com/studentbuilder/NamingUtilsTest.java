package com.studentbuilder;

import static org.junit.jupiter.api.Assertions.assertEquals;

import com.studentbuilder.model.NamingUtils;
import org.junit.jupiter.api.Test;

class NamingUtilsTest {
    @Test void convertsNamesUsedInGeneratedPaths() {
        assertEquals("student-records", NamingUtils.toKebabCase("Student Records"));
        assertEquals("first_name", NamingUtils.toSnakeCase("firstName"));
        assertEquals("StudentRecord", NamingUtils.toPascalCase("student_record"));
        assertEquals("studentRecord", NamingUtils.toCamelCase("StudentRecord"));
        assertEquals("mystudentapp", NamingUtils.toPackageSegment("My Student App"));
        assertEquals("app123", NamingUtils.toPackageSegment("123"));
    }

    @Test void pluralizesApiNames() {
        assertEquals("policies", NamingUtils.pluralize("policy"));
        assertEquals("boxes", NamingUtils.pluralize("box"));
        assertEquals("students", NamingUtils.pluralize("student"));
    }
}
