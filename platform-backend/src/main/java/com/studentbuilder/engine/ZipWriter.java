package com.studentbuilder.engine;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.util.List;
import org.apache.commons.compress.archivers.zip.ZipArchiveEntry;
import org.apache.commons.compress.archivers.zip.ZipArchiveOutputStream;
import org.springframework.stereotype.Component;

/**
 * Step 4 of the generator pipeline: writes all {@link GeneratedFile} entries into
 * an in-memory ZIP byte array.
 *
 * Uses Apache Commons Compress instead of java.util.zip so we can preserve POSIX
 * file permissions (0755 on backend/mvnw for Linux/macOS users).
 */
@Component
public class ZipWriter {

    private static final int MODE_EXECUTABLE = 0100755;
    private static final int MODE_REGULAR = 0100644;

    public byte[] writeZip(List<GeneratedFile> files) {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        try (ZipArchiveOutputStream zip = new ZipArchiveOutputStream(out)) {
            for (GeneratedFile file : files) {
                ZipArchiveEntry entry = new ZipArchiveEntry(file.path());
                entry.setUnixMode(file.executable() ? MODE_EXECUTABLE : MODE_REGULAR);
                zip.putArchiveEntry(entry);
                zip.write(file.content());
                zip.closeArchiveEntry();
            }
            zip.finish();
        } catch (IOException ex) {
            throw new IllegalStateException("Failed to create generated project ZIP", ex);
        }
        return out.toByteArray();
    }
}
