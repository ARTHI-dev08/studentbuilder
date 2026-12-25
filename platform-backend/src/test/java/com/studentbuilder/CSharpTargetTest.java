package com.studentbuilder;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import com.studentbuilder.engine.GeneratorEngine;
import com.studentbuilder.engine.ModelBuilder;
import com.studentbuilder.engine.PackRegistry;
import com.studentbuilder.engine.SpecValidator;
import com.studentbuilder.engine.TemplateRenderer;
import com.studentbuilder.engine.ZipWriter;
import com.studentbuilder.spec.ProjectSpec;
import com.studentbuilder.target.CSharpTarget;
import com.studentbuilder.target.JavaTarget;
import com.studentbuilder.target.TargetRegistry;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.ObjectMapper;

class CSharpTargetTest {
    private final ObjectMapper mapper = new ObjectMapper();
    private final PackRegistry packs = new PackRegistry(mapper);
    private final TargetRegistry targets = new TargetRegistry(List.of(new JavaTarget(), new CSharpTarget()));
    private final GeneratorEngine engine = new GeneratorEngine(new SpecValidator(packs, targets),
            new ModelBuilder(), packs, targets, new TemplateRenderer(), new ZipWriter());

    @Test void mapsTypesAndReservedWords() {
        CSharpTarget target = new CSharpTarget();
        assertEquals("DateOnly?", target.mapType("date"));
        assertEquals("double?", target.mapType("number"));
        assertTrue(target.getReservedWords().contains("namespace"));
    }

    @Test void generatesCrudAndPortfolioForCSharp() throws Exception {
        for (String file : List.of("crud-csharp-student.json", "portfolio-csharp-contact.json")) {
            ProjectSpec spec = read(file);
            var preview = engine.preview(spec);
            assertTrue(preview.files().contains("backend/App.csproj"));
            assertTrue(preview.files().contains("backend/Program.cs"));
            assertFalse(preview.files().stream().anyMatch(path -> path.endsWith(".java")));
            assertTrue(engine.generateZip(spec).bytes().length > 1000);
        }
    }

    @Test void contactFreePortfolioHasNoBackend() throws Exception {
        var preview = engine.preview(read("portfolio-csharp-no-contact.json"));
        assertFalse(preview.hasBackend());
        assertFalse(preview.files().stream().anyMatch(path -> path.startsWith("backend/")));
    }

    private ProjectSpec read(String file) throws Exception {
        return mapper.readValue(Files.readString(Path.of("..", "test-specs", file)), ProjectSpec.class);
    }
}
