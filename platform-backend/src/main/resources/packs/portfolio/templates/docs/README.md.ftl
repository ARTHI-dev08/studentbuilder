# ${project.appName}

An editable portfolio built with React and Vite. Use Node.js 24 for the frontend. Edit `frontend/src/content.json` to update the displayed text and links without editing components. Themes: Aurora, Minimal, and Sunset.

## Run on Windows PowerShell

<#if project.hasBackend>
1. In `backend`, set `$env:OWNER_KEY = 'choose-a-private-key'`, then run `<#if project.targetId == "java">.\mvnw.cmd spring-boot:run<#else>dotnet run</#if>`.
2. In another terminal, go to `frontend`, run `npm install`, then `npm run dev`.
3. The site opens at `http://localhost:5173`. Messages use `POST /api/messages`; owner review uses `GET /api/messages` with the `X-Owner-Key` header matching `OWNER_KEY`. Keep this key private. Messages persist in a local database file inside `backend`.
<#else>
1. Go to `frontend`, run `npm install`, then `npm run dev`.
2. The site opens at `http://localhost:5173`. This portfolio has no server because it has no contact section.
</#if>

The first run needs internet access to download npm<#if project.hasBackend><#if project.targetId == "java"> and Maven<#else> and NuGet</#if></#if> packages. After installation, the app uses no CDN, remote fonts, or remote images.
