# College report notes

## Problem statement

Students need a way to build a presentable full-stack project while retaining control over its structure and being able to explain its source code. Generic generators often hide the choices and architecture behind a finished template.

## Objectives

- Let a student select a project type, language, theme and structure visually.
- Preview the result while editing and show the underlying JSON and generated file tree.
- Generate original, understandable source for both Java and C# backends with one React frontend.
- Verify every supported combination through builds and REST smoke tests.

## Architecture and modules

The UI is a Vite/React five-step wizard. The Spring Boot platform API receives a JSON spec. `SpecValidator` checks it; `ModelBuilder` computes names and types; `TemplateRenderer` uses the selected pack manifest; `ZipWriter` returns a source archive. Pack folders hold CRUD and portfolio templates. Target classes map to Java and C# backends. The platform itself has no persistence or authentication.

Generated CRUD modules: entity models, persistence, REST API, dashboard, list and form. Generated portfolio modules: editable content JSON, themed sections, optional message persistence and API.

## Test evidence

Baseline: 9 unit tests passed and both original CRUD specs passed generation, frontend build, backend build and API checks. The expanded suite has 19 tests, including validator, naming, targets, manifest and portfolio generation. `verify-all.ps1` covers Java and C# CRUD and portfolio with and without contact. Record the latest matrix output from [FINAL_REPORT.md](../FINAL_REPORT.md). Playwright checks the builder flow and captures screenshots in `docs/screenshots/`.

## Limitations

- The builder keeps drafts only in memory; refreshing discards changes.
- CRUD and portfolio templates are starter applications, with no production deployment pipeline.
- Generated portfolio message reads use a private header key; a deployed service would need stronger authentication and rate limiting.
- The portfolio content model uses field default values as text content; rich media upload is not included.
- Package updates are a recurring maintenance task.

## Future scope

Add import/export of specs, more project packs, deployment guides, a structured portfolio content editor and automated accessibility audits.
