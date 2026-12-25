package com.studentbuilder.engine;

import com.studentbuilder.model.ProjectModel;
import com.studentbuilder.model.SectionModel;
import com.studentbuilder.target.OutputTarget;
import freemarker.template.Configuration;
import freemarker.template.Template;
import freemarker.template.TemplateException;
import freemarker.template.TemplateExceptionHandler;
import freemarker.template.TemplateNotFoundException;
import java.io.IOException;
import java.io.InputStream;
import java.io.StringWriter;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.springframework.stereotype.Component;

/**
 * Step 3 of the generator pipeline: turns a {@link ProjectModel} and a pack's
 * {@link PackManifest} into concrete files using Apache FreeMarker.
 *
 * Both preview (file list only) and full generation reuse {@link #planEntries}
 * so the Review screen can never drift from the downloaded ZIP.
 */
@Component
public class TemplateRenderer {

    private final Configuration freemarkerConfig;

    public TemplateRenderer() {
        this.freemarkerConfig = new Configuration(Configuration.VERSION_2_3_34);
        this.freemarkerConfig.setClassLoaderForTemplateLoading(getClass().getClassLoader(), "packs");
        this.freemarkerConfig.setDefaultEncoding(StandardCharsets.UTF_8.name());
        this.freemarkerConfig.setTemplateExceptionHandler(TemplateExceptionHandler.RETHROW_HANDLER);
        this.freemarkerConfig.setNumberFormat("computer");
    }

    /** Returns the exact list of file paths that will be written to the ZIP. */
    public List<String> planFilePaths(ProjectModel model, PackManifest manifest, OutputTarget target) {
        List<String> paths = new ArrayList<>();
        for (PlannedRender planned : planEntries(model, manifest)) {
            paths.add(planned.outputPath());
        }
        if (model.isHasBackend()) {
            for (OutputTarget.StaticFile wrapperFile : target.getBackendWrapperFiles()) {
                paths.add(wrapperFile.outputPath());
            }
        }
        return paths;
    }

    /** Renders every planned template and reads static wrapper bytes into memory. */
    public List<GeneratedFile> renderAll(ProjectModel model, PackManifest manifest, OutputTarget target) {
        List<GeneratedFile> files = new ArrayList<>();

        for (PlannedRender planned : planEntries(model, manifest)) {
            Map<String, Object> data = new HashMap<>();
            data.put("project", model);
            if (planned.section() != null) {
                data.put("section", planned.section());
            }
            String templatePath = model.getProjectType() + "/templates/" + planned.template();
            String content = renderTemplate(
                    model.getProjectType(), planned.template(), planned.manifestOutput(), templatePath, data);
            files.add(GeneratedFile.ofText(planned.outputPath(), content));
        }

        if (model.isHasBackend()) {
            for (OutputTarget.StaticFile wrapperFile : target.getBackendWrapperFiles()) {
                files.add(loadStaticFile(wrapperFile));
            }
        }

        return files;
    }

    private List<PlannedRender> planEntries(ProjectModel model, PackManifest manifest) {
        List<PlannedRender> planned = new ArrayList<>();
        for (PackManifest.Entry entry : manifest.getFiles()) {
            if (!conditionMatches(entry.getCondition(), model)) {
                continue;
            }
            if ("section".equalsIgnoreCase(entry.getScope())) {
                for (SectionModel section : model.getSections()) {
                    String outputPath = resolvePath(entry.getOutput(), model, section);
                    planned.add(new PlannedRender(entry.getTemplate(), entry.getOutput(), outputPath, section));
                }
            } else {
                String outputPath = resolvePath(entry.getOutput(), model, null);
                planned.add(new PlannedRender(entry.getTemplate(), entry.getOutput(), outputPath, null));
            }
        }
        return planned;
    }

    private boolean conditionMatches(String condition, ProjectModel model) {
        if (condition == null || condition.isBlank()) {
            return true;
        }
        if ("hasBackend".equals(condition)) {
            return model.isHasBackend();
        }
        if ("javaBackend".equals(condition)) {
            return model.isHasBackend() && "java".equals(model.getTargetId());
        }
        if ("csharpBackend".equals(condition)) {
            return model.isHasBackend() && "csharp".equals(model.getTargetId());
        }
        throw new IllegalArgumentException("Unknown manifest condition: " + condition);
    }

    private String resolvePath(String pattern, ProjectModel model, SectionModel section) {
        String resolved = pattern.replace("{basePackagePath}", model.getBasePackagePath());
        if (section != null) {
            resolved = resolved
                    .replace("{EntityName}", section.getPascalName())
                    .replace("{entityName}", section.getCamelName())
                    .replace("{entities}", section.getPluralName());
        }
        return resolved;
    }

    private String renderTemplate(
            String pack, String templateName, String manifestOutput, String templatePath, Map<String, Object> data) {
        try {
            Template template = freemarkerConfig.getTemplate(templatePath);
            StringWriter writer = new StringWriter();
            template.process(data, writer);
            return writer.toString();
        } catch (TemplateNotFoundException ex) {
            throw new MissingTemplateException(pack, templateName, manifestOutput, ex);
        } catch (IOException | TemplateException ex) {
            throw new IllegalStateException("Failed to render template: " + templatePath, ex);
        }
    }

    private GeneratedFile loadStaticFile(OutputTarget.StaticFile staticFile) {
        try (InputStream in = getClass().getClassLoader().getResourceAsStream(staticFile.resourcePath())) {
            if (in == null) {
                throw new IllegalStateException("Missing bundled static resource: " + staticFile.resourcePath());
            }
            // Read raw bytes directly so LF line endings in mvnw are never altered.
            return new GeneratedFile(staticFile.outputPath(), in.readAllBytes(), staticFile.executable());
        } catch (IOException ex) {
            throw new IllegalStateException("Failed to read bundled static resource: " + staticFile.resourcePath(), ex);
        }
    }

    private record PlannedRender(String template, String manifestOutput, String outputPath, SectionModel section) {}
}
