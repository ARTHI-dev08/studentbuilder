package com.studentbuilder.api;

import com.studentbuilder.engine.GeneratorEngine;
import com.studentbuilder.engine.ValidationResult;
import com.studentbuilder.spec.ProjectSpec;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * REST endpoints wrapping the single {@link GeneratorEngine}.
 * - POST /api/validate -> returns { valid, errors[] }
 * - POST /api/preview  -> returns exact list of files to be generated
 * - POST /api/generate -> returns the downloadable project ZIP
 */
@RestController
@RequestMapping("/api")
public class GenerateController {

    private final GeneratorEngine engine;

    public GenerateController(GeneratorEngine engine) {
        this.engine = engine;
    }

    @PostMapping("/validate")
    public ValidationResult validate(@RequestBody ProjectSpec spec) {
        return engine.validate(spec);
    }

    @PostMapping("/preview")
    public GeneratorEngine.PreviewResult preview(@RequestBody ProjectSpec spec) {
        return engine.preview(spec);
    }

    @PostMapping("/generate")
    public ResponseEntity<byte[]> generate(@RequestBody ProjectSpec spec) {
        GeneratorEngine.GeneratedZip zip = engine.generateZip(spec);
        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType("application/zip"))
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"" + zip.filename() + "\"")
                .body(zip.bytes());
    }
}
