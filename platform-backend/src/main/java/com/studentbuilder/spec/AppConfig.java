package com.studentbuilder.spec;

/**
 * App-level metadata configured on Screen 2 of the builder UI.
 * Supported themes: light, dark, ocean, forest.
 */
public class AppConfig {

    private String name;
    private String theme = "light";

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getTheme() {
        return theme == null || theme.isBlank() ? "light" : theme;
    }

    public void setTheme(String theme) {
        this.theme = theme;
    }
}
