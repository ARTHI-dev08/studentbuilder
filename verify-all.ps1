# End-to-end verification script for Student App Builder.
# Generates each spec in test-specs\*.json, builds its frontend and backend,
# and smoke-tests the generated REST API on port 8081.

$ErrorActionPreference = "Stop"

$RootDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$PlatformDir = Join-Path $RootDir "platform-backend"
$SpecsDir = Join-Path $RootDir "test-specs"
$WorkRoot = Join-Path $env:TEMP "student-app-builder-verify"

function Stop-ProcessTree {
    param([System.Diagnostics.Process]$Process)
    if ($null -ne $Process -and -not $Process.HasExited) {
        Write-Host "Stopping process tree (PID $($Process.Id))..." -ForegroundColor DarkGray
        cmd /c "taskkill /PID $($Process.Id) /T /F >nul 2>&1"
    }
}

function Wait-ForUrl {
    param(
        [string]$Url,
        [int]$TimeoutSeconds = 90
    )
    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
        try {
            $resp = Invoke-WebRequest -Uri $Url -Method Get -UseBasicParsing -TimeoutSec 3
            if ($resp.StatusCode -ge 200 -and $resp.StatusCode -lt 300) {
                return $true
            }
        } catch {
            Start-Sleep -Seconds 2
        }
    }
    return $false
}

function Get-EntityApiPath {
    param([string]$EntityName)
    $lower = $EntityName.ToLowerInvariant()
    if ($lower -match "[^aeiou]y$") {
        $plural = $lower.Substring(0, $lower.Length - 1) + "ies"
    } elseif ($lower -match "(s|x|z|ch|sh)$") {
        $plural = $lower + "es"
    } else {
        $plural = $lower + "s"
    }
    return "/api/$plural"
}

function New-SampleRecord {
    param($Entity)
    $record = @{}
    foreach ($field in $Entity.fields) {
        switch ($field.type) {
            "text"     { $record[$field.name] = "Sample $($field.name)" }
            "longText" { $record[$field.name] = "Sample description for $($field.name)" }
            "number"   {
                if ($null -ne $field.min -and $null -ne $field.max) {
                    $record[$field.name] = [math]::Round((([double]$field.min + [double]$field.max) / 2), 2)
                } elseif ($null -ne $field.min) {
                    $record[$field.name] = [double]$field.min
                } else {
                    $record[$field.name] = 1
                }
            }
            "email"    { $record[$field.name] = "student@example.com" }
            "phone"    { $record[$field.name] = "555-0100" }
            "date"     { $record[$field.name] = "2025-01-15" }
            "boolean"  { $record[$field.name] = $true }
            "dropdown" { $record[$field.name] = $field.options[0] }
            "link"     { $record[$field.name] = "https://example.com" }
            default    { $record[$field.name] = "sample" }
        }
    }
    return $record
}

function Get-HttpErrorMessage {
    param([System.Management.Automation.ErrorRecord]$ErrorRecord)
    if ($ErrorRecord.ErrorDetails -and $ErrorRecord.ErrorDetails.Message) {
        return $ErrorRecord.ErrorDetails.Message
    }
    $resp = $ErrorRecord.Exception.Response
    if ($null -ne $resp) {
        try {
            $reader = New-Object System.IO.StreamReader($resp.GetResponseStream())
            $body = $reader.ReadToEnd()
            if (-not [string]::IsNullOrWhiteSpace($body)) {
                return $body
            }
        } catch { }
    }
    return $ErrorRecord.Exception.Message
}

$specFiles = Get-ChildItem -Path $SpecsDir -Filter "*.json" | Sort-Object Name
if ($specFiles.Count -eq 0) {
    Write-Host "No spec files found in $SpecsDir" -ForegroundColor Red
    exit 1
}

if (Test-Path $WorkRoot) {
    Remove-Item -Path $WorkRoot -Recurse -Force
}
New-Item -ItemType Directory -Path $WorkRoot | Out-Null

$results = @()
$platformProc = $null

try {
    Write-Host "Starting platform backend on port 8080..." -ForegroundColor Cyan
    $platformOut = Join-Path $WorkRoot "platform-stdout.log"
    $platformErr = Join-Path $WorkRoot "platform-stderr.log"
    $platformProc = Start-Process -FilePath (Join-Path $PlatformDir "mvnw.cmd") `
        -ArgumentList "spring-boot:run" `
        -WorkingDirectory $PlatformDir `
        -RedirectStandardOutput $platformOut `
        -RedirectStandardError $platformErr `
        -PassThru -WindowStyle Hidden

    if (-not (Wait-ForUrl -Url "http://localhost:8080/api/health" -TimeoutSeconds 120)) {
        throw "Platform backend failed to respond at /api/health within 120 seconds. See $platformOut and $platformErr."
    }
    Write-Host "Platform backend is UP." -ForegroundColor Green

    foreach ($specFile in $specFiles) {
        $specName = $specFile.BaseName
        Write-Host "`n=== Verifying $specName ($($specFile.Name)) ===" -ForegroundColor Yellow

        $specDir = Join-Path $WorkRoot $specName
        $appDir = Join-Path $specDir "app"
        $zipPath = Join-Path $specDir "$specName.zip"
        New-Item -ItemType Directory -Path $specDir -Force | Out-Null

        $specRaw = Get-Content -Raw -Path $specFile.FullName
        $specObj = $specRaw | ConvertFrom-Json

        $genStatus = "FAIL"
        $feStatus = "SKIP"
        $bePkgStatus = "SKIP"
        $beApiStatus = "SKIP"

        try {
            Write-Host "[$specName] Generating ZIP via /api/generate..."
            Invoke-WebRequest -Method Post -Uri "http://localhost:8080/api/generate" `
                -ContentType "application/json" -Body $specRaw -OutFile $zipPath -UseBasicParsing
            Expand-Archive -Path $zipPath -DestinationPath $appDir -Force
            $genStatus = "PASS"
            Write-Host "[$specName] Generate: PASS" -ForegroundColor Green
        } catch {
            $serverMsg = Get-HttpErrorMessage -ErrorRecord $_
            Write-Host "[$specName] Generate: FAIL - $serverMsg" -ForegroundColor Red
        }

        if ($genStatus -eq "PASS") {
            $feStatus = "FAIL"
            try {
                # 1. Frontend: npm install + npm run build
                Write-Host "[$specName] Running npm install && npm run build..."
                Push-Location (Join-Path $appDir "frontend")
                try {
                    cmd /c "npm install"
                    if ($LASTEXITCODE -ne 0) { throw "npm install failed" }
                    cmd /c "npm run build"
                    if ($LASTEXITCODE -ne 0) { throw "npm run build failed" }
                    $feStatus = "PASS"
                    Write-Host "[$specName] Frontend build: PASS" -ForegroundColor Green
                } finally {
                    Pop-Location
                }
            } catch {
                Write-Host "[$specName] Frontend build: FAIL ($_)" -ForegroundColor Red
            }

            $bePkgStatus = "FAIL"
            try {
                # 2. Backend: mvnw.cmd package
                Write-Host "[$specName] Running mvnw.cmd package..."
                Push-Location (Join-Path $appDir "backend")
                try {
                    cmd /c ".\mvnw.cmd package"
                    if ($LASTEXITCODE -ne 0) { throw "mvnw.cmd package failed" }
                    $bePkgStatus = "PASS"
                    Write-Host "[$specName] Backend package: PASS" -ForegroundColor Green
                } finally {
                    Pop-Location
                }
            } catch {
                Write-Host "[$specName] Backend package: FAIL ($_)" -ForegroundColor Red
            }

            if ($bePkgStatus -eq "PASS") {
                $beApiStatus = "FAIL"
                $genProc = $null
                try {
                    # 3. Smoke-test generated backend on port 8081
                    $jarFile = Get-ChildItem -Path (Join-Path $appDir "backend\target\*.jar") |
                        Where-Object { $_.Name -notlike "*.original" } |
                        Select-Object -First 1
                    if ($null -eq $jarFile) {
                        throw "Built JAR not found in backend\target"
                    }

                    $firstEntity = $specObj.entities[0]
                    $apiPath = Get-EntityApiPath -EntityName $firstEntity.name
                    $genUrl = "http://localhost:8081$apiPath"

                    Write-Host "[$specName] Starting generated backend on port 8081..."
                    $genOut = Join-Path $specDir "generated-stdout.log"
                    $genErr = Join-Path $specDir "generated-stderr.log"
                    $genProc = Start-Process -FilePath "java" `
                        -ArgumentList "-jar", "`"$($jarFile.FullName)`"", "--server.port=8081" `
                        -WorkingDirectory (Join-Path $appDir "backend") `
                        -RedirectStandardOutput $genOut `
                        -RedirectStandardError $genErr `
                        -PassThru -WindowStyle Hidden

                    if (-not (Wait-ForUrl -Url $genUrl -TimeoutSeconds 90)) {
                        throw "Generated backend failed to respond at $genUrl"
                    }

                    $sample = New-SampleRecord -Entity $firstEntity
                    $sampleJson = $sample | ConvertTo-Json -Depth 5
                    Write-Host "[$specName] POSTing sample $($firstEntity.name) to $genUrl..."
                    $created = Invoke-RestMethod -Method Post -Uri $genUrl -ContentType "application/json" -Body $sampleJson

                    Write-Host "[$specName] GETting list from $genUrl..."
                    $list = Invoke-RestMethod -Method Get -Uri $genUrl
                    $found = $list | Where-Object { $_.id -eq $created.id }
                    if ($null -eq $found) {
                        throw "Created record (id=$($created.id)) was not returned by GET $genUrl"
                    }

                    $beApiStatus = "PASS"
                    Write-Host "[$specName] Backend API smoke test: PASS" -ForegroundColor Green
                } catch {
                    Write-Host "[$specName] Backend API smoke test: FAIL ($_)" -ForegroundColor Red
                } finally {
                    Stop-ProcessTree -Process $genProc
                }
            } else {
                Write-Host "[$specName] Skipping backend API smoke test because package failed." -ForegroundColor DarkYellow
            }
        } else {
            Write-Host "[$specName] Skipping frontend/backend steps because generate failed." -ForegroundColor DarkYellow
        }

        $results += [PSCustomObject]@{
            Spec           = $specName
            Generate       = $genStatus
            FrontendBuild  = $feStatus
            BackendPackage = $bePkgStatus
            BackendApi     = $beApiStatus
        }
    }
} finally {
    Stop-ProcessTree -Process $platformProc
}

Write-Host "`n=== Verification Summary ===" -ForegroundColor Cyan
$results | Format-Table -AutoSize

$hasFailure = $results | Where-Object {
    $_.Generate -eq "FAIL" -or $_.FrontendBuild -eq "FAIL" -or $_.BackendPackage -eq "FAIL" -or $_.BackendApi -eq "FAIL"
}
if ($hasFailure) {
    exit 1
}
exit 0
