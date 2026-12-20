package com.studentbuilder.api;

import com.studentbuilder.engine.PackRegistry;
import java.util.List;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * Exposes available project packs and their preset JSON configurations
 * for the builder UI.
 */
@RestController
@RequestMapping("/api/packs")
public class PackController {

    private final PackRegistry packRegistry;

    public PackController(PackRegistry packRegistry) {
        this.packRegistry = packRegistry;
    }

    @GetMapping
    public List<PackRegistry.PackSummary> listPacks() {
        return packRegistry.listPacks();
    }

    @GetMapping(value = "/{type}/preset", produces = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<String> getPreset(@PathVariable String type) {
        return ResponseEntity.ok(packRegistry.getPresetJson(type));
    }
}
