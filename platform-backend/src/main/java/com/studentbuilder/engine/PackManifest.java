package com.studentbuilder.engine;

import java.util.ArrayList;
import java.util.List;

/**
 * Simple DTO matching a pack's manifest.json.
 * Each entry has only four keys: template, output, scope, and condition.
 */
public class PackManifest {

    private List<Entry> files = new ArrayList<>();

    public List<Entry> getFiles() {
        return files;
    }

    public void setFiles(List<Entry> files) {
        this.files = files == null ? new ArrayList<>() : files;
    }

    public static class Entry {
        /** Path to the .ftl file relative to packs/{type}/templates/. */
        private String template;
        /** Destination path inside the ZIP (supports placeholders like {EntityName}). */
        private String output;
        /** "project" (rendered once) or "section" (rendered once per page/entity). */
        private String scope = "project";
        /** Optional condition: "hasBackend" or null/blank (always included). */
        private String condition;

        public String getTemplate() { return template; }
        public void setTemplate(String template) { this.template = template; }

        public String getOutput() { return output; }
        public void setOutput(String output) { this.output = output; }

        public String getScope() { return scope == null || scope.isBlank() ? "project" : scope; }
        public void setScope(String scope) { this.scope = scope; }

        public String getCondition() { return condition; }
        public void setCondition(String condition) { this.condition = condition; }
    }
}
