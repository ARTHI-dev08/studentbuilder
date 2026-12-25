package com.studentbuilder;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

import com.studentbuilder.engine.PackManifest;
import com.studentbuilder.engine.PackRegistry;
import java.net.URL;
import java.util.List;
import java.util.Set;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.ObjectMapper;

class ManifestTemplatesExistTest {

    @Test
    void everyManifestTemplateExistsOnClasspath() {
        PackRegistry packRegistry = new PackRegistry(new ObjectMapper());
        List<PackRegistry.PackSummary> packs = packRegistry.listPacks();
        assertFalse(packs.isEmpty(), "Expected at least one pack on classpath");

        ClassLoader classLoader = getClass().getClassLoader();
        for (PackRegistry.PackSummary pack : packs) {
            PackManifest manifest = packRegistry.getManifest(pack.id());
            assertFalse(manifest.getFiles().isEmpty(), "Pack '" + pack.id() + "' manifest has no files");

            for (PackManifest.Entry entry : manifest.getFiles()) {
                assertTrue(Set.of("project", "section").contains(entry.getScope()), "Invalid manifest scope in " + pack.id());
                assertTrue(entry.getCondition() == null || Set.of("hasBackend", "javaBackend", "csharpBackend").contains(entry.getCondition()),
                        "Invalid manifest condition in " + pack.id());
                assertFalse(entry.getOutput().startsWith("/") || entry.getOutput().contains(".."), "Unsafe output path in " + pack.id());
                String resourcePath = "packs/" + pack.id() + "/templates/" + entry.getTemplate();
                URL resource = classLoader.getResource(resourcePath);
                assertNotNull(
                        resource,
                        "Pack '" + pack.id() + "' manifest references missing template '"
                                + entry.getTemplate() + "' (output '" + entry.getOutput()
                                + "') at classpath:" + resourcePath
                );
            }
        }
    }
}
