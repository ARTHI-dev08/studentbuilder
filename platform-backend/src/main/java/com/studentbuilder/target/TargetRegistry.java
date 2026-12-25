package com.studentbuilder.target;

import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import org.springframework.stereotype.Component;

/**
 * Looks up registered {@link OutputTarget} implementations by id (e.g., "java").
 * Spring automatically injects every OutputTarget bean into the constructor.
 */
@Component
public class TargetRegistry {

    private final Map<String, OutputTarget> targets = new HashMap<>();

    public TargetRegistry(List<OutputTarget> availableTargets) {
        for (OutputTarget target : availableTargets) {
            targets.put(target.getId().toLowerCase(Locale.ROOT), target);
        }
    }

    public boolean exists(String targetId) {
        if (targetId == null || targetId.isBlank()) {
            return false;
        }
        return targets.containsKey(targetId.toLowerCase(Locale.ROOT));
    }

    public OutputTarget get(String targetId) {
        OutputTarget target = targets.get(targetId.toLowerCase(Locale.ROOT));
        if (target == null) {
            throw new IllegalArgumentException("Unsupported output target: " + targetId);
        }
        return target;
    }
}
