# Final report

## Delivered by phase

| Phase | Result |
| --- | --- |
| 0 Analysis | Inspected the engine, UI, templates and verifier; recorded baseline in `ANALYSIS.md`. Fixed an ignore pattern that hid Java target source files from Git. |
| 1 Spec v2 | Added ordered portfolio sections, shared field attributes, theme and identifier validation, Home requirement and contact field rule. |
| 2 Portfolio | Added Aurora, Minimal and Sunset portfolio generation, editable `content.json`, responsive React sections and conditional contact backends with local message storage. |
| 3 CRUD | Added generated dashboard search, pagination, save/delete notifications, improved icons, focus handling and clearer form metadata. |
| 4 Targets | Added C# target, .NET 10 ASP.NET Core backend, EF Core 10.0.16 with SQLite, matching REST routes and target-aware docs. |
| 5 UI | Replaced the CRUD-only wizard with five steps, a three-panel builder, live preview, structure tree, inspector, presets, undo/redo, Learn view and responsive styling. |
| 6 Verification and docs | Expanded the matrix verifier, unit tests, screenshots, repository README, architecture guide and college report notes. Protected portfolio message reads with an owner key. Updated Vite and its React plugin to versions with a clean npm audit. |

The installed SDKs were .NET 9.0.317, 10.0.400 and 10.0.401. Generated C# projects target **.NET 10 LTS**, using the installed .NET 10 SDK. Microsoft lists .NET 10 as an active LTS release through November 2028: https://dotnet.microsoft.com/en-us/platform/support/policy.

## Verification results

The final full matrix passed on 2026-12-25 after the dependency update and contact validation changes. `N/A` means the contact-free portfolio intentionally has no backend. Contact API checks include rejecting missing required fields, rejecting owner reads without `X-Owner-Key`, and retaining messages across backend restarts.

| Spec | Target | ZIP | Frontend | Backend | API |
| --- | --- | --- | --- | --- | --- |
| crud-all-field-types | Java | PASS | PASS | PASS | PASS |
| crud-student | Java | PASS | PASS | PASS | PASS |
| crud-csharp-student | C# | PASS | PASS | PASS | PASS |
| portfolio-java-contact | Java | PASS | PASS | PASS | PASS |
| portfolio-java-no-contact | Java | PASS | PASS | N/A | N/A |
| portfolio-csharp-contact | C# | PASS | PASS | PASS | PASS |
| portfolio-csharp-no-contact | C# | PASS | PASS | N/A | N/A |

Platform unit tests: **19 PASS**. Platform UI production build: **PASS**. Playwright builder flow and three screenshots: **PASS**. Platform UI and all generated frontend installs reported **0 npm vulnerabilities** after the Vite upgrade.

## Exact commands

Start the platform in separate PowerShell terminals:

```powershell
cd platform-backend
.\mvnw.cmd spring-boot:run
```

```powershell
cd platform-ui
npm install
npm run dev
```

Open `http://localhost:5173`. Download a ZIP, extract it, then run its backend if present:

```powershell
cd backend
.\mvnw.cmd spring-boot:run  # Java project
# or: dotnet run             # C# project
```

For a generated portfolio with contact, set `$env:OWNER_KEY = 'your-private-key'` in that backend terminal before starting it. In another terminal, run the generated frontend:

```powershell
cd frontend
npm install
npm run dev
```

Run all checks from the repository root:

```powershell
cd platform-backend
.\mvnw.cmd test
cd ..\platform-ui
npm run build
cd ..
.\verify-all.ps1
cd platform-ui
npm run screenshots
npm audit --audit-level=moderate
```

The first run needs internet to fetch Maven, npm and NuGet dependencies. The generated applications contain no external CDN, font or image references.

## Known gaps and next steps

- Builder drafts live only in memory; add spec import/export for work across sessions.
- Generated portfolio contact reads use a private header key intended for a local owner. A public deployment needs stronger authentication and rate limits.
- Rich media upload, deployment automation and automated accessibility audits are future extensions.
- Dependency versions should be reviewed periodically as advisories and platform support change.
