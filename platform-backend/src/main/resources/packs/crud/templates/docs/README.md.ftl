<!--
  Generated README for ${project.appName}.
  Lists exact PowerShell commands to run both the Spring Boot backend and React frontend.
-->
# ${project.appName}

Generated CRUD application using **Spring Boot ${project.target.springBootVersion}** (Java ${project.target.javaVersion}, JPA, H2) and **React + Vite**.

- Theme: `${project.theme}`
- Entities: <#list project.sections as s>`${s.pascalName}`<#sep>, </#list>

## Prerequisites

- **Java ${project.target.javaVersion}** (with `JAVA_HOME` configured)
- **Node.js 18+** and `npm`
- **No global Maven install needed** — `backend\mvnw.cmd` is included. **The first run of `.\mvnw.cmd` needs an internet connection** to download Maven and project dependencies.

## 1. Run the Backend (PowerShell)

```powershell
cd backend
.\mvnw.cmd spring-boot:run
```

The API starts at `http://localhost:8080`.
The H2 in-memory database console is available at `http://localhost:8080/h2-console` using JDBC URL `jdbc:h2:mem:appdb` and username `sa` (blank password).

### REST Endpoints

<#list project.sections as s>
- `${s.pascalName}`:
  - `GET ${s.apiPath}`
  - `GET ${s.apiPath}/{id}`
  - `POST ${s.apiPath}`
  - `PUT ${s.apiPath}/{id}`
  - `DELETE ${s.apiPath}/{id}`
</#list>

## 2. Run the Frontend (PowerShell)

Open a **second** PowerShell window:

```powershell
cd frontend
npm install
npm run dev
```

Open `http://localhost:5173` in your browser. Vite proxies `/api` requests to `http://localhost:8080`.

## Build for Production

```powershell
cd backend
.\mvnw.cmd package

cd ..\frontend
npm run build
```

See [EXPLAIN.md](EXPLAIN.md) for how each choice you made in the builder maps to the files in this project.
