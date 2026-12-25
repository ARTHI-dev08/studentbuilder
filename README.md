# Student App Builder

A student-focused visual builder that turns one JSON spec into a ready-to-run source project. Choose a CRUD dashboard or developer portfolio, choose Java or C#, edit the structure and content, then download a ZIP you can inspect and explain.

The platform itself has no login or database. Generated CRUD apps have their own database; generated portfolios have a message database only when a contact section exists.

## Why it exists

Students often need a working starting point without losing control of the design or understanding of the code. The builder keeps decisions visible in a live preview and Learn panel. Generated projects include run instructions and a file-by-file explanation.

## Features

- Five-step wizard with project type, language, theme, structure, preview and review.
- Three-panel builder with outline, live preview and field inspector; presets, quick-add, drag reorder and undo/redo.
- CRUD pack with four themes, search, pagination, forms, validation, notifications and accessible dialogs.
- Portfolio pack with Aurora, Minimal and Sunset themes, editable `frontend/src/content.json`, responsive sections and optional contact API.
- Java 17 / Spring Boot 4.2.1 / JPA / H2 and .NET 10 / ASP.NET Core / EF Core / SQLite targets.
- Offline application assets: system fonts, CSS and inline SVG, without CDN dependencies.

## Screenshots

![Visual builder](docs/screenshots/builder.png)

![Generated portfolio](docs/screenshots/portfolio-app.png)

![Generated CRUD dashboard](docs/screenshots/crud-app.png)

## Architecture

```mermaid
flowchart LR
    UI[React wizard] -->|JSON spec| API[Spring Boot platform API]
    API --> V[SpecValidator]
    V --> M[ModelBuilder]
    M --> R[TemplateRenderer]
    R -->|manifest entries| P[CRUD or Portfolio pack]
    R --> Z[ZipWriter]
    Z --> O[Runnable source ZIP]
    T[Java or C# target] --> M
    T --> R
```

The manifest for each pack lists only `template`, `output`, `scope` and `condition`. The same generator pipeline handles both packs and both targets. See [ARCHITECTURE.md](ARCHITECTURE.md) for the spec and extension points.

## Run the builder on Windows PowerShell

Prerequisites: Java 17, Node.js 24 and npm. The Maven wrapper is bundled. .NET 10 SDK is needed to build C# output.

In the first terminal:

```powershell
cd platform-backend
.\mvnw.cmd spring-boot:run
```

In a second terminal:

```powershell
cd platform-ui
npm install
npm run dev
```

Open `http://localhost:5173`. The first run needs internet access for Maven and npm packages. Generated ZIPs have their own README with exact PowerShell run steps.

## Test

```powershell
cd platform-backend
.\mvnw.cmd test
cd ..
.\verify-all.ps1
cd platform-ui
npm run build
npm run screenshots
```

`verify-all.ps1` generates every `test-specs/*.json` project, builds its frontend and optional backend, then POSTs and GETs a record or message. If `dotnet` is missing, C# rows are marked SKIP. Screenshots use installed Chrome and are written to `docs/screenshots/` after verification builds the generated apps.

## Notes

The portfolio contact API stores messages in the generated backend. To read them, set `OWNER_KEY` in the backend terminal and send the same value in an `X-Owner-Key` header. Keep this key private. For a public deployment, add rate limits and stronger owner authentication.

Generated dependencies may need periodic updates. Current verification results and limitations are recorded in [FINAL_REPORT.md](FINAL_REPORT.md).
