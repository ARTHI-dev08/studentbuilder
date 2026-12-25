# Architecture

## One input, one engine

The React UI holds a `ProjectSpec` in memory. It sends the entire JSON spec to `/api/validate`, `/api/preview` and `/api/generate`. There is no platform database, login or second source of truth.

`GeneratorEngine` calls `SpecValidator`, `ModelBuilder`, `TemplateRenderer` and `ZipWriter` in that order. Preview uses the same manifest planning path as generation, so its file tree matches the ZIP. `PackRegistry` discovers `packs/*/preset.json`. `TargetRegistry` supplies Java and C# type mappings, reserved words, metadata and wrapper files.

## Spec v2

Top-level `projectType` is `crud` or `portfolio`; `target` is `java` or `csharp`; `app` contains a display name and theme. CRUD uses `entities[]` with `fields[]`. Portfolio uses `pages[]` with ordered `sections[]`; each section has an identifier, label, type and fields. Supported types are hero, about, skills, projects, experience, education, contact, links and customText. A portfolio must keep an enabled Home page. A contact section must have at least one field.

All fields share `name`, `label`, `type`, `required`, `placeholder`, `defaultValue`, `min`, `max`, `unique`, `showInList` and `options`. Names are validated as identifiers and against target and SQL reserved words. The raw spec is converted into naming variants and target types before rendering.

## Packs and targets

Each project type has one folder under `platform-backend/src/main/resources/packs/`. Its `preset.json` supplies starter data, `manifest.json` declares outputs, and `templates/` contains FreeMarker templates. Manifest entries have four keys: `template`, `output`, `scope`, `condition`. Conditions are blank, `hasBackend`, `javaBackend` or `csharpBackend`. A scope of `section` renders once per enabled CRUD entity; project scope renders once.

CRUD creates a React dashboard and a backend. Portfolio creates a React site from `content.json`; a backend is emitted only if an enabled section has type `contact`. Java uses Spring Boot 4.2.1 and H2 (file-backed for portfolio messages). C# uses .NET 10, EF Core 10.0.16 and SQLite. Both expose the same CRUD and message routes and camel-case JSON for the shared frontend.

## Add a pack

1. Create `packs/<id>/preset.json`, `manifest.json` and `templates/`.
2. Add frontend templates and both backend target templates where a backend is needed.
3. Extend the spec and validator only if the new pack needs new structures or rules.
4. Add a test spec and include it in the verifier matrix. `PackRegistry` discovers the folder automatically.

## Add a target

1. Implement `OutputTarget` with an ID, type mapping, reserved words, metadata and static files.
2. Add target templates in each pack and target-specific manifest conditions.
3. Add generation, build and REST smoke tests. Keep the shared frontend API contract intact.

## API and generated files

Platform: `GET /api/packs`, `GET /api/packs/{type}/preset`, `POST /api/validate`, `POST /api/preview`, `POST /api/generate`.

Generated CRUD: `GET/POST /api/{entities}`, `GET/PUT/DELETE /api/{entities}/{id}`. Generated portfolio with contact: `POST /api/messages`, owner-key protected `GET /api/messages`.
