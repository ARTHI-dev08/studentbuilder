package com.studentbuilder.model;

import java.util.List;
import java.util.Map;

/**
 * Root template model built from a validated {@link com.studentbuilder.spec.ProjectSpec}.
 * Passed to every FreeMarker template so templates never read raw JSON DTOs directly.
 */
public class ProjectModel {

    private final String projectType;
    private final String targetId;
    private final String appName;
    private final String appKebab;
    private final String basePackage;
    private final String basePackagePath;
    private final String theme;
    private final boolean hasBackend;
    private final List<SectionModel> sections;
    private final List<SectionModel> allSections;
    private final Map<String, Object> target;

    public ProjectModel(
            String projectType,
            String targetId,
            String appName,
            String theme,
            boolean hasBackend,
            List<SectionModel> sections,
            List<SectionModel> allSections,
            Map<String, Object> target
    ) {
        this.projectType = projectType;
        this.targetId = targetId;
        this.appName = appName;
        this.appKebab = NamingUtils.toKebabCase(appName).isEmpty() ? "generated-app" : NamingUtils.toKebabCase(appName);
        this.basePackage = "com.generated." + NamingUtils.toPackageSegment(appName);
        this.basePackagePath = this.basePackage.replace('.', '/');
        this.theme = theme;
        this.hasBackend = hasBackend;
        this.sections = sections;
        this.allSections = allSections;
        this.target = target;
    }

    public String getProjectType() { return projectType; }
    public String getTargetId() { return targetId; }
    public String getAppName() { return appName; }
    public String getAppKebab() { return appKebab; }
    public String getBasePackage() { return basePackage; }
    public String getBasePackagePath() { return basePackagePath; }
    public String getTheme() { return theme; }
    public boolean isHasBackend() { return hasBackend; }
    public List<SectionModel> getSections() { return sections; }
    public List<SectionModel> getAllSections() { return allSections; }
    public Map<String, Object> getTarget() { return target; }
    public List<FieldModel> getContactFields() {
        return sections.stream()
                .flatMap(page -> page.getPortfolioSections().stream())
                .filter(PortfolioSectionModel::isContact)
                .flatMap(section -> section.fields().stream())
                .toList();
    }

    public boolean isCrud() { return "crud".equalsIgnoreCase(projectType); }
    public boolean isPortfolio() { return "portfolio".equalsIgnoreCase(projectType); }
}
