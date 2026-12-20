package com.studentbuilder.engine;

import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import org.springframework.core.io.Resource;
import org.springframework.core.io.support.PathMatchingResourcePatternResolver;
import org.springframework.stereotype.Component;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

/**
 * Discovers project packs on the classpath by scanning packs/&lt;type&gt;/preset.json.
 * Adding a new project type only requires adding a new folder under resources/packs/.
 */
@Component
public class PackRegistry {

    private final ObjectMapper objectMapper;
    private final Map<String, PackInfo> packs = new HashMap<>();

    public PackRegistry(ObjectMapper objectMapper) {
        this.objectMapper = objectMapper;
        discoverPacks();
    }

    private void discoverPacks() {
        PathMatchingResourcePatternResolver resolver = new PathMatchingResourcePatternResolver();
        try {
            Resource[] presetResources = resolver.getResources("classpath*:packs/*/preset.json");
            for (Resource resource : presetResources) {
                String url = resource.getURL().toString();
                String packId = extractPackId(url);
                if (packId == null) {
                    continue;
                }
                String presetJson = readUtf8(resource);
                JsonNode root = objectMapper.readTree(presetJson);
                String displayName = root.path("displayName").asString(packId);
                String description = root.path("description").asString("");
                packs.put(packId.toLowerCase(Locale.ROOT), new PackInfo(packId, displayName, description, presetJson));
            }
        } catch (IOException ex) {
            throw new IllegalStateException("Failed to scan classpath packs/*/preset.json", ex);
        }
    }

    private static String extractPackId(String resourceUrl) {
        // Matches ".../packs/<packId>/preset.json"
        int marker = resourceUrl.lastIndexOf("/packs/");
        if (marker < 0) {
            return null;
        }
        String rest = resourceUrl.substring(marker + "/packs/".length());
        int slash = rest.indexOf('/');
        return slash > 0 ? rest.substring(0, slash) : null;
    }

    private static String readUtf8(Resource resource) throws IOException {
        try (InputStream in = resource.getInputStream()) {
            return new String(in.readAllBytes(), StandardCharsets.UTF_8);
        }
    }

    public boolean exists(String packId) {
        return packId != null && packs.containsKey(packId.toLowerCase(Locale.ROOT));
    }

    public List<PackSummary> listPacks() {
        List<PackSummary> result = new ArrayList<>();
        for (PackInfo info : packs.values()) {
            result.add(new PackSummary(info.id(), info.displayName(), info.description()));
        }
        result.sort(Comparator.comparing(PackSummary::id));
        return result;
    }

    public String getPresetJson(String packId) {
        PackInfo info = packs.get(packId.toLowerCase(Locale.ROOT));
        if (info == null) {
            throw new IllegalArgumentException("Unknown project pack: " + packId);
        }
        return info.presetJson();
    }

    public PackManifest getManifest(String packId) {
        String key = packId.toLowerCase(Locale.ROOT);
        if (!packs.containsKey(key)) {
            throw new IllegalArgumentException("Unknown project pack: " + packId);
        }
        String path = "packs/" + packs.get(key).id() + "/manifest.json";
        try (InputStream in = getClass().getClassLoader().getResourceAsStream(path)) {
            if (in == null) {
                throw new IllegalStateException("Missing manifest.json for pack '" + packId + "' at " + path);
            }
            return objectMapper.readValue(in, PackManifest.class);
        } catch (IOException ex) {
            throw new IllegalStateException("Failed to read manifest.json for pack '" + packId + "'", ex);
        }
    }

    public record PackSummary(String id, String displayName, String description) {}

    private record PackInfo(String id, String displayName, String description, String presetJson) {}
}
