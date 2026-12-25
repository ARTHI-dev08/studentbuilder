package com.studentbuilder.engine;

import com.studentbuilder.model.FieldModel;
import com.studentbuilder.model.ProjectModel;
import com.studentbuilder.model.SectionModel;
import com.studentbuilder.model.PortfolioSectionModel;
import com.studentbuilder.spec.FieldSpec;
import com.studentbuilder.spec.PageOrEntitySpec;
import com.studentbuilder.spec.ProjectSpec;
import com.studentbuilder.target.OutputTarget;
import java.util.List;
import org.springframework.stereotype.Component;

/**
 * Step 2 of the generator pipeline: converts a validated {@link ProjectSpec}
 * into an enriched {@link ProjectModel} ready for FreeMarker templates.
 *
 * Uses the active {@link OutputTarget} to map spec field types to language types.
 */
@Component
public class ModelBuilder {

    public ProjectModel build(ProjectSpec spec, OutputTarget target) {
        List<SectionModel> allSections = spec.activeSections().stream()
                .map(section -> buildSection(section, target))
                .toList();

        List<SectionModel> enabledSections = allSections.stream()
                .filter(SectionModel::isEnabled)
                .toList();

        boolean hasBackend = determineHasBackend(spec.getProjectType(), enabledSections);

        return new ProjectModel(
                spec.getProjectType().toLowerCase(),
                target.getId(),
                spec.getApp().getName().trim(),
                spec.getApp().getTheme().toLowerCase(),
                hasBackend,
                enabledSections,
                allSections,
                target.getTargetMetadata()
        );
    }

    private SectionModel buildSection(PageOrEntitySpec section, OutputTarget target) {
        List<FieldModel> fields = section.getFields().stream()
                .map(field -> buildField(field, target))
                .toList();

        String label = section.getLabel() == null || section.getLabel().isBlank()
                ? section.getName()
                : section.getLabel().trim();

        List<PortfolioSectionModel> portfolioSections = section.getSections().stream()
                .map(s -> new PortfolioSectionModel(
                        s.getName().trim(),
                        s.getLabel() == null || s.getLabel().isBlank() ? s.getName().trim() : s.getLabel().trim(),
                        s.getType(),
                        s.getFields().stream().map(f -> buildField(f, target)).toList()))
                .toList();
        return new SectionModel(section.getName().trim(), label, section.isEnabled(), fields, portfolioSections);
    }

    private FieldModel buildField(FieldSpec field, OutputTarget target) {
        String targetType = target.mapType(field.getType());
        List<String> cleanOptions = field.getOptions().stream()
                .filter(opt -> opt != null && !opt.isBlank())
                .map(String::trim)
                .toList();

        return new FieldModel(
                field.getName().trim(),
                field.getLabel().trim(),
                field.getType(),
                targetType,
                field.isRequired(),
                field.getPlaceholder(),
                field.getDefaultValue(),
                field.getMin(),
                field.getMax(),
                field.isUnique(),
                field.isShowInList(),
                cleanOptions
        );
    }

    private boolean determineHasBackend(String projectType, List<SectionModel> enabledSections) {
        if ("crud".equalsIgnoreCase(projectType)) {
            return true;
        }
        // Portfolio only needs a backend if the Contact page is kept.
        return enabledSections.stream().anyMatch(SectionModel::isContactPage);
    }
}
