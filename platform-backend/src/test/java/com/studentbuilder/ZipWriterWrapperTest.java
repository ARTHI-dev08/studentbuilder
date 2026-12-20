package com.studentbuilder;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

import com.studentbuilder.engine.GeneratedFile;
import com.studentbuilder.engine.ZipWriter;
import com.studentbuilder.target.JavaTarget;
import com.studentbuilder.target.OutputTarget;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Enumeration;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.apache.commons.compress.archivers.zip.ZipArchiveEntry;
import org.apache.commons.compress.archivers.zip.ZipFile;
import org.apache.commons.compress.utils.SeekableInMemoryByteChannel;
import org.junit.jupiter.api.Test;

/**
 * Unzips a generated project archive and confirms that the bundled Maven wrapper
 * files (mvnw, mvnw.cmd, .mvn/wrapper/maven-wrapper.properties) are present,
 * that mvnw keeps LF line endings (no CR bytes), and that mvnw carries the
 * POSIX executable permission (0755).
 */
class ZipWriterWrapperTest {

    @Test
    void generatedZipIncludesMavenWrapperWithExecutableBitAndLfLineEndings() throws IOException {
        JavaTarget javaTarget = new JavaTarget();
        List<GeneratedFile> files = new ArrayList<>();
        files.add(GeneratedFile.ofText("README.md", "# Sample Generated Project\n"));

        for (OutputTarget.StaticFile staticFile : javaTarget.getBackendWrapperFiles()) {
            try (InputStream in = getClass().getClassLoader().getResourceAsStream(staticFile.resourcePath())) {
                assertNotNull(in, "Missing bundled wrapper resource: " + staticFile.resourcePath());
                files.add(new GeneratedFile(staticFile.outputPath(), in.readAllBytes(), staticFile.executable()));
            }
        }

        byte[] zipBytes = new ZipWriter().writeZip(files);

        Map<String, byte[]> contents = new HashMap<>();
        Map<String, Integer> modes = new HashMap<>();

        // Read via ZipFile (Central Directory), because POSIX Unix mode bits
        // live in the ZIP Central Directory rather than local file headers.
        try (ZipFile zipFile = ZipFile.builder()
                .setSeekableByteChannel(new SeekableInMemoryByteChannel(zipBytes))
                .get()) {
            Enumeration<ZipArchiveEntry> entries = zipFile.getEntries();
            while (entries.hasMoreElements()) {
                ZipArchiveEntry entry = entries.nextElement();
                try (InputStream entryStream = zipFile.getInputStream(entry)) {
                    contents.put(entry.getName(), entryStream.readAllBytes());
                }
                modes.put(entry.getName(), entry.getUnixMode());
            }
        }

        assertTrue(contents.containsKey("backend/mvnw"), "ZIP missing backend/mvnw");
        assertTrue(contents.containsKey("backend/mvnw.cmd"), "ZIP missing backend/mvnw.cmd");
        assertTrue(contents.containsKey("backend/.mvn/wrapper/maven-wrapper.properties"),
                "ZIP missing backend/.mvn/wrapper/maven-wrapper.properties");

        byte[] mvnwBytes = contents.get("backend/mvnw");
        String mvnwText = new String(mvnwBytes, StandardCharsets.UTF_8);
        assertFalse(mvnwText.contains("\r"), "backend/mvnw must use LF line endings without CR (\\r)");

        int unixMode = modes.get("backend/mvnw");
        assertEquals(0100755, unixMode, "backend/mvnw must have executable POSIX mode 0755");
        assertEquals(0100644, modes.get("backend/mvnw.cmd"), "backend/mvnw.cmd should have mode 0644");
    }
}
