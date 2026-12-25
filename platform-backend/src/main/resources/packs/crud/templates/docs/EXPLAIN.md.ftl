# How your choices shaped this project

The JSON spec drives the generator. Each file below has one job, so you can explain the project in an interview.

| Decision | Value | Effect |
| --- | --- | --- |
| Project type | CRUD | A dashboard and REST API are generated |
| App name | ${project.appName} | Display name and generated package names |
| Theme | ${project.theme} | CSS color tokens in `frontend/src/styles.css` |
| Target | ${project.targetId} | Backend framework and language |

## Frontend

- `frontend/src/App.jsx` contains the dashboard shell and entity metadata.
- `frontend/src/EntityPage.jsx` displays records, search, pagination and status.
- `frontend/src/EntityForm.jsx` handles create and edit forms.
- `frontend/src/ConfirmDialog.jsx` asks before delete.
- `frontend/src/api.js` keeps HTTP requests in one place.
- `frontend/src/styles.css` defines layout and theme colors.

## Backend

<#if project.targetId == "java">
- `backend/pom.xml` pins Spring Boot dependencies.
- `backend/src/main/java/**/Application.java` starts the server.
- `backend/src/main/java/**/entity/*.java` defines JPA tables and validation.
- `backend/src/main/java/**/repository/*.java` supplies database operations.
- `backend/src/main/java/**/api/*.java` exposes REST endpoints.
<#else>
- `backend/App.csproj` pins .NET and EF Core dependencies.
- `backend/Program.cs` starts ASP.NET Core, configures SQLite and maps REST endpoints.
- `backend/Models/*.cs` defines entities and DataAnnotations validation.
</#if>

<#list project.sections as s>
## ${s.label}

Endpoint: `${s.apiPath}`. Table: `${s.tableName}`.

| Field | Type | Backend type | Required | Unique | In list |
| --- | --- | --- | --- | --- | --- |
<#list s.fields as f>
| `${f.name}` | `${f.type}` | `${f.targetType}` | ${f.required?string("Yes", "No")} | ${f.unique?string("Yes", "No")} | ${f.showInList?string("Yes", "No")} |
</#list>
</#list>