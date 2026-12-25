package com.studentbuilder;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import com.studentbuilder.engine.GeneratorEngine;
import com.studentbuilder.engine.ModelBuilder;
import com.studentbuilder.engine.PackRegistry;
import com.studentbuilder.engine.SpecValidator;
import com.studentbuilder.engine.TemplateRenderer;
import com.studentbuilder.engine.ZipWriter;
import com.studentbuilder.spec.ProjectSpec;
import com.studentbuilder.target.JavaTarget;
import com.studentbuilder.target.TargetRegistry;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.ObjectMapper;

class PortfolioGenerationTest {
    private final ObjectMapper mapper = new ObjectMapper();
    private final PackRegistry packs = new PackRegistry(mapper);
    private final TargetRegistry targets = new TargetRegistry(List.of(new JavaTarget()));
    private final GeneratorEngine engine = new GeneratorEngine(
            new SpecValidator(packs, targets), new ModelBuilder(), packs, targets,
            new TemplateRenderer(), new ZipWriter());

    @Test
    void contactAddsBackendAndContentFile() throws Exception {
        ProjectSpec spec = read("portfolio-java-contact.json");
        var preview = engine.preview(spec);
        assertTrue(preview.hasBackend());
        assertTrue(preview.files().contains("frontend/src/content.json"));
        assertTrue(preview.files().stream().anyMatch(path -> path.endsWith("MessageController.java")));
        assertTrue(engine.generateZip(spec).bytes().length > 1000);
    }

    @Test
    void noContactHasFrontendOnly() throws Exception {
        ProjectSpec spec = read("portfolio-java-no-contact.json");
        var preview = engine.preview(spec);
        assertFalse(preview.hasBackend());
        assertFalse(preview.files().stream().anyMatch(path -> path.startsWith("backend/")));
        assertTrue(engine.generateZip(spec).bytes().length > 1000);
    }

    private ProjectSpec read(String name) throws Exception {
        return mapper.readValue(Files.readString(Path.of("..", "test-specs", name)), ProjectSpec.class);
    }
}
