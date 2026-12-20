<!--
  Generated explanation guide for ${project.appName}.
  Maps every choice made in the builder to the exact source files produced.
-->
# How Your Choices Shaped This Project

This file connects each decision from the Student App Builder spec to the generated code so you can explain every file in an interview or viva.

## Project-Level Decisions

| Your Decision | Value | Files Generated / Affected |
| :--- | :--- | :--- |
| Project type | `crud` | Admin dashboard UI in `frontend/` + Spring Boot REST API in `backend/` |
| App name | `${project.appName}` | `frontend/index.html`, `frontend/src/App.jsx`, `backend/pom.xml`, base package `${project.basePackage}` |
| Theme | `${project.theme}` | CSS variables in `frontend/src/styles.css` |
| Output target | `java` (Spring Boot ${project.target.springBootVersion}) | `backend/pom.xml`, `backend/mvnw.cmd`, `backend/src/main/java/**` |

## Shared Backend Files

- `backend/src/main/java/${project.basePackagePath}/Application.java` — starts the Spring Boot server.
- `backend/src/main/java/${project.basePackagePath}/config/CorsConfig.java` — lets the React dev server (`localhost:5173`) call `/api/**`.
- `backend/src/main/java/${project.basePackagePath}/api/GlobalExceptionHandler.java` — turns validation errors, duplicate-value conflicts, and missing IDs into clean JSON responses.
- `backend/src/main/resources/application.properties` — configures H2 in-memory storage, Hibernate schema creation, and port `8080` (overridable via `SERVER_PORT`).
- `backend/mvnw`, `backend/mvnw.cmd`, `backend/.mvn/wrapper/maven-wrapper.properties` — Maven wrapper scripts so Maven does not need to be installed globally.

## Shared Frontend Files

- `frontend/src/entitiesConfig.js` — stores every entity's fields, labels, types, options, defaults, and `showInList` flags.
- `frontend/src/api.js` — wraps `fetch` calls for list, create, update, and delete.
- `frontend/src/App.jsx` — admin dashboard shell with the sidebar navigation and CRUD state.
- `frontend/src/components/EntityTable.jsx` — renders table columns for fields where `showInList` is `true`.
- `frontend/src/components/EntityForm.jsx` — renders the right HTML input for each of the 9 field types with `required`, `min`/`max`, `placeholder`, `defaultValue`, and dropdown `options`.
- `frontend/src/components/ConfirmDialog.jsx` — asks for confirmation before deleting a record.

## Entities You Configured

<#list project.sections as s>
### ${s.label} (`${s.pascalName}`)

- **Table:** `${s.tableName}`
- **REST path:** `${s.apiPath}`
- **Generated backend files:**
  - `backend/src/main/java/${project.basePackagePath}/entity/${s.pascalName}.java`
  - `backend/src/main/java/${project.basePackagePath}/repository/${s.pascalName}Repository.java`
  - `backend/src/main/java/${project.basePackagePath}/api/${s.pascalName}Controller.java`

| Field | Label | Spec Type | Java Type | Required | Unique | Shown in List |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
<#list s.fields as f>
| `${f.name}` | ${f.label} | `${f.type}` | `${f.targetType}` | ${f.required?string("Yes", "No")} | ${f.unique?string("Yes", "No")} | ${f.showInList?string("Yes", "No")} |
</#list>

</#list>
