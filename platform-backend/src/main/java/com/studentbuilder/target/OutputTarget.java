package com.studentbuilder.target;

import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Extension point for output languages/frameworks.
 * Today only {@link JavaTarget} is registered. Adding C# later means writing a
 * new class implementing this interface and adding templates/csharp/ in each pack,
 * without rewriting the generator engine pipeline.
 */
public interface OutputTarget {

    /** Short target identifier used in the JSON spec (e.g., "java"). */
    String getId();

    /** Subfolder name inside each pack's templates/ directory (e.g., "java"). */
    String getTemplateFolder();

    /** Maps a spec field type (text, number, date, ...) to the target language type. */
    String mapType(String specType);

    /** Reserved language keywords that cannot be used as identifiers. */
    Set<String> getReservedWords();

    /** Target-specific metadata passed into templates (e.g., springBootVersion). */
    Map<String, Object> getTargetMetadata();

    /** Static tool/wrapper files bundled into every generated project that has a backend. */
    List<StaticFile> getBackendWrapperFiles();

    /** Describes one static file copied byte-for-byte from classpath resources into the ZIP. */
    record StaticFile(String resourcePath, String outputPath, boolean executable) {}
}
