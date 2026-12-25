# Repository analysis

## What exists

The platform has a Spring Boot API for pack discovery, validation, preview and ZIP generation. One pipeline validates a JSON spec, builds a template model, renders a pack manifest and writes a ZIP. The CRUD pack contains a React frontend, Java Spring Boot backend, H2 storage, two example specs and an end-to-end verifier. Java target classes and Maven wrapper resources are already present.

The UI has a four-step CRUD wizard with starter entities, field editing, quick-add chips and backend validation. It can download a ZIP. Its builder has two panels and no live preview, inspector panel, portfolio flow, language choice, undo/redo or Learn view.

## Findings

- The root `.gitignore` pattern `target/` accidentally ignored the Java target source package, leaving three required source files untracked. A clean local build succeeds only because those source files happen to be present in this workspace. The ignore rule is corrected so they can be committed.
- The validator has placeholders for portfolio and target support, but there is no portfolio pack, C# target or portfolio section DTO yet.
- The CRUD generator works, but its dashboard lacks search, pagination and toast feedback.
- The verifier only handles CRUD Java specs and requires a backend for every row.
- The generated frontend uses local npm packages and system fonts; its first install needs network access.

## Baseline on 2026-12-25

| Gate | Result |
| --- | --- |
| `platform-backend\\mvnw.cmd test` | PASS, 9 tests |
| `platform-backend\\mvnw.cmd clean test` | PASS, 9 tests |
| `.\\verify-all.ps1` | PASS for both CRUD specs: ZIP, frontend build, backend package and API smoke test |
| `dotnet --list-sdks` | 9.0.317, 10.0.400, 10.0.401 installed |

The first sandboxed Maven attempt could not open `.m2` lock files. Re-running with cache access passed. The baseline verifier succeeded for both existing cases.

## Upgrade plan

1. Add ordered portfolio sections to spec v2 and validate them, keeping legacy CRUD specs valid.
2. Add a portfolio pack with editable content and conditional message backend.
3. Polish the CRUD dashboard while retaining its four themes.
4. Add .NET target templates behind the same spec and REST contract.
5. Rebuild the wizard around project type, language, details, builder, and review, with preview and inspection.
6. Expand verification and documentation, then record final evidence.
