package com.studentbuilder.engine;

import java.nio.charset.StandardCharsets;

/**
 * Represents one file to write into the generated ZIP archive.
 * Stores raw bytes so both rendered UTF-8 text files and binary/LF-sensitive
 * wrapper scripts (like backend/mvnw) travel unchanged into the ZIP.
 */
public record GeneratedFile(String path, byte[] content, boolean executable) {

    public static GeneratedFile ofText(String path, String text) {
        return new GeneratedFile(path, text.getBytes(StandardCharsets.UTF_8), false);
    }
}
