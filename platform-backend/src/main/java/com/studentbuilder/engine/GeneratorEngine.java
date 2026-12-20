package com.studentbuilder.engine;

import com.studentbuilder.model.ProjectModel;
import com.studentbuilder.spec.ProjectSpec;
import com.studentbuilder.target.OutputTarget;
import com.studentbuilder.target.TargetRegistry;
import java.util.List;
import org.springframework.stereotype.Service;

/**
 * Single generator engine shared by every project type.
 *
 * Pipeline:
 * 1. SpecValidator     -> checks identifiers, reserved words, uniqueness, types
 * 2. ModelBuilder      -> enriches spec with naming variants and target types
 * 3. TemplateRenderer  -> renders pack FreeMarker templates + wrapper files
 * 4. ZipWriter         -> packs everything into a downloadable ZIP byte array
 */
@Service
public class GeneratorEngine {

    private final SpecValidator validator;
    private final ModelBuilder modelBuilder;
    private final PackRegistry packRegistry;
    private final TargetRegistry targetRegistry;
    private final TemplateRenderer templateRenderer;
    private final ZipWriter zipWriter;

    public GeneratorEngine(
            SpecValidator validator,
            ModelBuilder modelBuilder,
            PackRegistry packRegistry,
            TargetRegistry targetRegistry,
            TemplateRenderer templateRenderer,
            ZipWriter zipWriter
    ) {
        this.validator = validator;
        this.modelBuilder = modelBuilder;
        this.packRegistry = packRegistry;
        this.targetRegistry = targetRegistry;
        this.templateRenderer = templateRenderer;
        this.zipWriter = zipWriter;
    }

    public ValidationResult validate(ProjectSpec spec) {
        return validator.validate(spec);
    }

    /** Validates and returns the exact list of files that will be generated. */
    public PreviewResult preview(ProjectSpec spec) {
        ValidationResult validation = validator.validate(spec);
        if (!validation.valid()) {
            throw new ValidationException(validation);
        }
        OutputTarget target = targetRegistry.get(spec.getTarget());
        ProjectModel model = modelBuilder.build(spec, target);
        PackManifest manifest = packRegistry.getManifest(spec.getProjectType());
        List<String> files = templateRenderer.planFilePaths(model, manifest, target);
        return new PreviewResult(model.getAppName(), model.getAppKebab(), model.isHasBackend(), files);
    }

    /** Validates, builds the model, renders templates, and returns the ZIP payload. */
    public GeneratedZip generateZip(ProjectSpec spec) {
        ValidationResult validation = validator.validate(spec);
        if (!validation.valid()) {
            throw new ValidationException(validation);
        }
        OutputTarget target = targetRegistry.get(spec.getTarget());
        ProjectModel model = modelBuilder.build(spec, target);
        PackManifest manifest = packRegistry.getManifest(spec.getProjectType());
        List<GeneratedFile> files = templateRenderer.renderAll(model, manifest, target);
        byte[] zipBytes = zipWriter.writeZip(files);
        return new GeneratedZip(model.getAppKebab() + ".zip", zipBytes);
    }

    public record PreviewResult(String appName, String appSlug, boolean hasBackend, List<String> files) {}

    public record GeneratedZip(String filename, byte[] bytes) {}
}
