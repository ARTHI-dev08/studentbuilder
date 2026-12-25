# ${project.appName}

Generated CRUD dashboard with React and Vite, backed by <#if project.targetId == "java">Spring Boot ${project.target.springBootVersion}, JPA and H2<#else>ASP.NET Core .NET 10, EF Core and SQLite</#if>. Use Node.js 24 for the frontend.

Theme: `${project.theme}`. Entities: <#list project.sections as s>`${s.pascalName}`<#sep>, </#list>.

## Run on Windows PowerShell

In the first terminal:

```powershell
cd backend
<#if project.targetId == "java">.\mvnw.cmd spring-boot:run<#else>dotnet run</#if>
```

In a second terminal:

```powershell
cd frontend
npm install
npm run dev
```

Open `http://localhost:5173`. The frontend proxies `/api` to `http://localhost:8080`. First run needs internet access to download npm and <#if project.targetId == "java">Maven<#else>NuGet</#if> dependencies. After installation the app uses no CDN, remote fonts or remote images.

## REST API

<#list project.sections as s>
- `${s.pascalName}`: `GET ${s.apiPath}`, `GET ${s.apiPath}/{id}`, `POST ${s.apiPath}`, `PUT ${s.apiPath}/{id}`, `DELETE ${s.apiPath}/{id}`
</#list>

See [EXPLAIN.md](EXPLAIN.md) to understand how spec choices map to source files.
