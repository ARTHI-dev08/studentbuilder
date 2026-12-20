package com.studentbuilder.engine;

/**
 * Thrown when a pack manifest references a template file that does not exist on the classpath.
 */
public class MissingTemplateException extends RuntimeException {

    private final String pack;
    private final String template;
    private final String manifestEntry;

    public MissingTemplateException(String pack, String template, String manifestEntry, Throwable cause) {
        super(
                "Missing template '" + template + "' in pack '" + pack
                        + "' (referenced by manifest entry for '" + manifestEntry + "').",
                cause
        );
        this.pack = pack;
        this.template = template;
        this.manifestEntry = manifestEntry;
    }

    public String getPack() {
        return pack;
    }

    public String getTemplate() {
        return template;
    }

    public String getManifestEntry() {
        return manifestEntry;
    }
}
