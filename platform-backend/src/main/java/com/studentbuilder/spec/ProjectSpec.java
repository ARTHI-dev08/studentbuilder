package com.studentbuilder.spec;

import java.util.ArrayList;
import java.util.List;

/**
 * Raw top-level JSON specification shared between the builder UI and the engine.
 *
 * Portfolio specs populate {@code pages}.
 * CRUD specs populate {@code entities}.
 * {@code target} is optional and defaults to "java" so C# can be added later.
 */
public class ProjectSpec {

    private String projectType;
    private String target = "java";
    private AppConfig app;
    private List<PageOrEntitySpec> pages = new ArrayList<>();
    private List<PageOrEntitySpec> entities = new ArrayList<>();

    public String getProjectType() {
        return projectType;
    }

    public void setProjectType(String projectType) {
        this.projectType = projectType;
    }

    public String getTarget() {
        return target == null || target.isBlank() ? "java" : target;
    }

    public void setTarget(String target) {
        this.target = target;
    }

    public AppConfig getApp() {
        return app;
    }

    public void setApp(AppConfig app) {
        this.app = app;
    }

    public List<PageOrEntitySpec> getPages() {
        return pages;
    }

    public void setPages(List<PageOrEntitySpec> pages) {
        this.pages = pages == null ? new ArrayList<>() : pages;
    }

    public List<PageOrEntitySpec> getEntities() {
        return entities;
    }

    public void setEntities(List<PageOrEntitySpec> entities) {
        this.entities = entities == null ? new ArrayList<>() : entities;
    }

    /**
     * Convenience helper so the engine can read the active section list
     * regardless of whether the spec uses "pages" or "entities".
     */
    public List<PageOrEntitySpec> activeSections() {
        if ("portfolio".equalsIgnoreCase(projectType)) {
            return pages;
        }
        return entities;
    }
}
