# End-to-end matrix: generate ZIP, build React, build Java/.NET when needed,
# then POST and GET one record or contact message from the generated API.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$backend = Join-Path $root 'platform-backend'
$specs = @(Get-ChildItem (Join-Path $root 'test-specs') -Filter '*.json' | Sort-Object Name)
$tempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
$work = [IO.Path]::GetFullPath((Join-Path $tempRoot 'student-app-builder-verify'))
if (-not $work.StartsWith($tempRoot, [StringComparison]::OrdinalIgnoreCase) -or $work -eq $tempRoot) {
    throw "Unsafe verification work directory: $work"
}
if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
New-Item -ItemType Directory -Path $work | Out-Null

function Stop-Tree([System.Diagnostics.Process]$Process) {
    if ($null -ne $Process) { cmd /c "taskkill /PID $($Process.Id) /T /F >nul 2>&1" | Out-Null }
}
function Wait-ForUrl([string]$Url, [int]$Seconds = 90, [hashtable]$Headers = @{}) {
    $deadline = (Get-Date).AddSeconds($Seconds)
    while ((Get-Date) -lt $deadline) {
        try {
            $response = Invoke-WebRequest -Uri $Url -Headers $Headers -TimeoutSec 3 -UseBasicParsing
            if ($response.StatusCode -ge 200 -and $response.StatusCode -lt 300) { return $true }
        } catch { Start-Sleep -Seconds 2 }
    }
    return $false
}
function Api-Path([string]$Name) {
    $lower = $Name.ToLowerInvariant()
    if ($lower -match '[^aeiou]y$') { return '/api/' + $lower.Substring(0, $lower.Length - 1) + 'ies' }
    if ($lower -match '(s|x|z|ch|sh)$') { return '/api/' + $lower + 'es' }
    return '/api/' + $lower + 's'
}
function Sample-Fields($Fields) {
    $sample = @{}
    foreach ($field in $Fields) {
        switch ($field.type) {
            'email' { $sample[$field.name] = 'student@example.com' }
            'number' {
                if ($null -ne $field.min -and $null -ne $field.max) { $sample[$field.name] = ([double]$field.min + [double]$field.max) / 2 }
                elseif ($null -ne $field.min) { $sample[$field.name] = [double]$field.min }
                else { $sample[$field.name] = 1 }
            }
            'date' { $sample[$field.name] = '2025-01-15' }
            'boolean' { $sample[$field.name] = $true }
            'dropdown' { $sample[$field.name] = $field.options[0] }
            'link' { $sample[$field.name] = 'https://example.com' }
            default { $sample[$field.name] = 'Sample text' }
        }
    }
    return $sample
}
function Run-Checked([string]$Executable, [string[]]$Arguments, [string]$Directory) {
    Push-Location $Directory
    try {
        & $Executable @Arguments
        if ($LASTEXITCODE -ne 0) { throw "$Executable $($Arguments -join ' ') exited with $LASTEXITCODE" }
    } finally { Pop-Location }
}

$dotnetAvailable = $null -ne (Get-Command dotnet -ErrorAction SilentlyContinue)
if (-not $dotnetAvailable) { Write-Host 'DOTNET IS MISSING: ALL C# ROWS WILL BE SKIPPED.' -ForegroundColor Yellow }
$results = @()
$platform = $null
try {
    Write-Host 'Starting platform backend on port 8080...' -ForegroundColor Cyan
    $platform = Start-Process -FilePath (Join-Path $backend 'mvnw.cmd') -ArgumentList 'spring-boot:run' `
        -WorkingDirectory $backend -RedirectStandardOutput (Join-Path $work 'platform-out.log') `
        -RedirectStandardError (Join-Path $work 'platform-err.log') -PassThru -WindowStyle Hidden
    if (-not (Wait-ForUrl 'http://localhost:8080/api/health' 120)) { throw 'Platform backend failed to start; see platform logs in verification work directory.' }

    foreach ($specFile in $specs) {
        $name = $specFile.BaseName
        $raw = Get-Content -LiteralPath $specFile.FullName -Raw
        $spec = $raw | ConvertFrom-Json
        $target = if ($spec.target) { $spec.target } else { 'java' }
        $kind = $spec.projectType
        $hasContact = $kind -eq 'portfolio' -and @($spec.pages | ForEach-Object { $_.sections } | Where-Object { $_.type -eq 'contact' }).Count -gt 0
        $hasBackend = $kind -eq 'crud' -or $hasContact
        $row = [ordered]@{ Spec = $name; Target = $target; Generate = 'SKIP'; Frontend = 'SKIP'; Backend = 'SKIP'; API = 'SKIP' }
        if ($target -eq 'csharp' -and -not $dotnetAvailable) {
            Write-Host "[$name] SKIPPED: dotnet SDK missing" -ForegroundColor Yellow
            $results += [pscustomobject]$row
            continue
        }
        $dir = Join-Path $work $name
        $app = Join-Path $dir 'app'
        New-Item -ItemType Directory -Path $dir | Out-Null
        Write-Host "`n=== $name ($kind / $target) ===" -ForegroundColor Cyan
        try {
            $zip = Join-Path $dir 'app.zip'
            Invoke-WebRequest -Uri 'http://localhost:8080/api/generate' -Method Post -ContentType 'application/json' -Body $raw -OutFile $zip
            Expand-Archive -LiteralPath $zip -DestinationPath $app -Force
            if (-not $hasBackend -and (Test-Path (Join-Path $app 'backend'))) { throw 'Frontend-only app unexpectedly has a backend' }
            $row.Generate = 'PASS'
            Write-Host "[$name] Generate PASS"
        } catch { Write-Host "[$name] Generate FAIL: $_" -ForegroundColor Red }

        if ($row.Generate -eq 'PASS') {
            try {
                Run-Checked 'npm.cmd' @('install') (Join-Path $app 'frontend')
                Run-Checked 'npm.cmd' @('run', 'build') (Join-Path $app 'frontend')
                $row.Frontend = 'PASS'
                Write-Host "[$name] Frontend PASS"
            } catch { $row.Frontend = 'FAIL'; Write-Host "[$name] Frontend FAIL: $_" -ForegroundColor Red }
        }

        if (-not $hasBackend -and $row.Generate -eq 'PASS') {
            $row.Backend = 'N/A'
            $row.API = 'N/A'
        } elseif ($hasBackend -and $row.Generate -eq 'PASS') {
            try {
                $backendDir = Join-Path $app 'backend'
                if ($target -eq 'java') { Run-Checked (Join-Path $backendDir 'mvnw.cmd') @('package') $backendDir }
                else { Run-Checked 'dotnet' @('build') $backendDir }
                $row.Backend = 'PASS'
                Write-Host "[$name] Backend PASS"
            } catch { $row.Backend = 'FAIL'; Write-Host "[$name] Backend FAIL: $_" -ForegroundColor Red }

            if ($row.Backend -eq 'PASS') {
                $generated = $null
                try {
                    $apiPath = if ($kind -eq 'portfolio') { '/api/messages' } else { Api-Path $spec.entities[0].name }
                    $url = 'http://localhost:8081' + $apiPath
                    $out = Join-Path $dir 'api-out.log'
                    $err = Join-Path $dir 'api-err.log'
                    $headers = if ($kind -eq 'portfolio') { @{ 'X-Owner-Key' = 'verify-owner-key' } } else { @{} }
                    $oldOwnerKey = $env:OWNER_KEY
                    if ($kind -eq 'portfolio') { $env:OWNER_KEY = 'verify-owner-key' }
                    if ($target -eq 'java') {
                        $jar = Get-ChildItem (Join-Path $backendDir 'target/*.jar') | Where-Object { $_.Name -notlike '*.original' } | Select-Object -First 1
                        if (-not $jar) { throw 'Built JAR not found' }
                        $generated = Start-Process -FilePath 'java' -ArgumentList '-jar', ('"' + $jar.FullName + '"'), '--server.port=8081' `
                            -WorkingDirectory $backendDir -RedirectStandardOutput $out -RedirectStandardError $err -PassThru -WindowStyle Hidden
                    } else {
                        $oldUrls = $env:ASPNETCORE_URLS
                        $env:ASPNETCORE_URLS = 'http://localhost:8081'
                        try {
                            $generated = Start-Process -FilePath 'dotnet' -ArgumentList 'bin/Debug/net10.0/App.dll' `
                                -WorkingDirectory $backendDir -RedirectStandardOutput $out -RedirectStandardError $err -PassThru -WindowStyle Hidden
                        } finally { $env:ASPNETCORE_URLS = $oldUrls }
                    }
                    $env:OWNER_KEY = $oldOwnerKey
                    if (-not (Wait-ForUrl $url 90 $headers)) { throw "Backend did not respond at $url" }
                    if ($kind -eq 'portfolio') {
                        $unauthorized = $false
                        try { Invoke-WebRequest -Uri $url -TimeoutSec 3 | Out-Null }
                        catch { $unauthorized = [int]$_.Exception.Response.StatusCode -eq 401 }
                        if (-not $unauthorized) { throw 'Owner GET did not require X-Owner-Key' }
                        $requiredRejected = $false
                        try { Invoke-WebRequest -Uri $url -Method Post -ContentType 'application/json' -Body '{"unrelated":"sample"}' -TimeoutSec 3 | Out-Null }
                        catch { $requiredRejected = [int]$_.Exception.Response.StatusCode -eq 400 }
                        if (-not $requiredRejected) { throw 'Contact API did not enforce required fields' }
                    }
                    $fields = if ($kind -eq 'portfolio') { @($spec.pages | ForEach-Object { $_.sections } | Where-Object { $_.type -eq 'contact' })[0].fields } else { $spec.entities[0].fields }
                    $payload = Sample-Fields $fields | ConvertTo-Json -Depth 10
                    $created = Invoke-RestMethod -Uri $url -Method Post -ContentType 'application/json' -Body $payload
                    $listed = @(Invoke-RestMethod -Uri $url -Method Get -Headers $headers)
                    if (-not ($listed | Where-Object { $_.id -eq $created.id })) { throw 'Created record missing from GET response' }
                    if ($kind -eq 'portfolio') {
                        Stop-Tree $generated
                        $env:OWNER_KEY = 'verify-owner-key'
                        $restartOut = Join-Path $dir 'api-restart-out.log'
                        $restartErr = Join-Path $dir 'api-restart-err.log'
                        if ($target -eq 'java') {
                            $generated = Start-Process -FilePath 'java' -ArgumentList '-jar', ('"' + $jar.FullName + '"'), '--server.port=8081' `
                                -WorkingDirectory $backendDir -RedirectStandardOutput $restartOut -RedirectStandardError $restartErr -PassThru -WindowStyle Hidden
                        } else {
                            $env:ASPNETCORE_URLS = 'http://localhost:8081'
                            try {
                                $generated = Start-Process -FilePath 'dotnet' -ArgumentList 'bin/Debug/net10.0/App.dll' `
                                    -WorkingDirectory $backendDir -RedirectStandardOutput $restartOut -RedirectStandardError $restartErr -PassThru -WindowStyle Hidden
                            } finally { $env:ASPNETCORE_URLS = $oldUrls }
                        }
                        $env:OWNER_KEY = $oldOwnerKey
                        if (-not (Wait-ForUrl $url 90 $headers)) { throw 'Backend did not restart' }
                        $persisted = @(Invoke-RestMethod -Uri $url -Method Get -Headers $headers)
                        if (-not ($persisted | Where-Object { $_.id -eq $created.id })) { throw 'Message was lost after restart' }
                    }
                    $row.API = 'PASS'
                    Write-Host "[$name] API PASS"
                } catch { $row.API = 'FAIL'; Write-Host "[$name] API FAIL: $_" -ForegroundColor Red }
                finally { $env:OWNER_KEY = $oldOwnerKey; Stop-Tree $generated }
            }
        }
        $results += [pscustomobject]$row
    }
} finally { Stop-Tree $platform }

Write-Host "`n=== Verification Summary ===" -ForegroundColor Cyan
$results | Format-Table -AutoSize
$failed = @($results | Where-Object { $_.Generate -eq 'FAIL' -or $_.Frontend -eq 'FAIL' -or $_.Backend -eq 'FAIL' -or $_.API -eq 'FAIL' })
if ($failed.Count -gt 0) { exit 1 }
