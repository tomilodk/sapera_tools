$root = Get-Location
Write-Host "`n=== Using folder: $root ===" -ForegroundColor Cyan

if (-not (Test-Path (Join-Path $root "init.cmd"))) {
    Write-Host "ERROR: init.cmd not found in $root. Wrong folder?" -ForegroundColor Red
    pause
    exit 1
}

$clearDbs    = Read-Host "Clear ALL databases (drop_all_dbs.cmd)? (y/n)"
$runInit     = Read-Host "Run init.cmd? (y/n)"
$runBuild    = Read-Host "Build solution? (y/n)"
$runBundles  = Read-Host "Run build_cli_bundles.cmd? (y/n)"
$runServices = Read-Host "Run services? (y/n)"

$frontendApp = "financial app"
if ($runServices -eq "y") {
    # Discover available frontend apps from service Web directories
    $availableApps = @()
    $serviceAppMap = @{}
    $serviceDirs = Get-ChildItem -Path $root -Directory | Where-Object {
        Test-Path (Join-Path $_.FullName "Web")
    }
    foreach ($svcDir in $serviceDirs) {
        $webPath = Join-Path $svcDir.FullName "Web"
        $appDirs = Get-ChildItem -Path $webPath -Directory -Filter "app*" -ErrorAction SilentlyContinue
        foreach ($appDir in $appDirs) {
            $label = "$($svcDir.Name) $($appDir.Name)"
            $availableApps += $label
        }
    }

    if ($availableApps.Count -gt 0) {
        Write-Host "`nAvailable frontend apps:" -ForegroundColor Cyan
        for ($i = 0; $i -lt $availableApps.Count; $i++) {
            Write-Host "  [$($i + 1)] $($availableApps[$i])" -ForegroundColor White
        }
        Write-Host "  [Enter] Default (financial app)" -ForegroundColor DarkGray
        $appChoice = Read-Host "Pick a frontend app to launch"
        if ($appChoice -match '^\d+$') {
            $idx = [int]$appChoice - 1
            if ($idx -ge 0 -and $idx -lt $availableApps.Count) {
                $frontendApp = $availableApps[$idx]
                Write-Host "Selected: $frontendApp" -ForegroundColor Green
            } else {
                Write-Host "Invalid choice, using default: $frontendApp" -ForegroundColor Yellow
            }
        } else {
            Write-Host "Using default: $frontendApp" -ForegroundColor DarkGray
        }
    }
}

$seedDb      = Read-Host "Seed the database? (y/n)"
$seedDmrData = Read-Host "Seed DMR inventory data (Car template + sample)? (y/n)"

function Run-Step {
    param([string]$Label, [string]$Command, [string]$WorkDir = $root)
    Write-Host "`n>>> $Label <<<" -ForegroundColor Green
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Push-Location $WorkDir
    cmd /c "$Command"
    $exitCode = $LASTEXITCODE
    Pop-Location
    $sw.Stop()
    if ($exitCode -ne 0) {
        Write-Host "FAILED: $Label (exit code $exitCode)" -ForegroundColor Red
        pause
        exit $exitCode
    }
    Write-Host "Completed: $Label ($([math]::Round($sw.Elapsed.TotalSeconds, 1))s)" -ForegroundColor DarkGreen
}

function Run-Step-Logged {
    param([string]$Label, [string]$Command, [string]$WorkDir, [int]$TailLines = 10)
    Write-Host "`n>>> $Label <<<" -ForegroundColor Green
    $logFile = [System.IO.Path]::GetTempFileName()
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Push-Location $WorkDir
    cmd /c "$Command" 2>&1 | Tee-Object -FilePath $logFile
    $exitCode = $LASTEXITCODE
    Pop-Location
    $sw.Stop()

    Write-Host "`n--- Last $TailLines lines ---" -ForegroundColor Magenta
    Get-Content $logFile -Tail $TailLines | ForEach-Object { Write-Host $_ }
    Write-Host "---" -ForegroundColor Magenta
    Remove-Item $logFile -ErrorAction SilentlyContinue

    if ($exitCode -ne 0) {
        Write-Host "FAILED: $Label (exit code $exitCode)" -ForegroundColor Red
        pause
        exit $exitCode
    }
    Write-Host "Completed: $Label ($([math]::Round($sw.Elapsed.TotalSeconds, 1))s)" -ForegroundColor DarkGreen
}

function Wait-ForGateway {
    param([string]$Url = "http://localhost:9000/gateway/app/", [int]$TimeoutSeconds = 120, [int]$IntervalSeconds = 3)
    Write-Host "`n>>> Waiting for services to come online ($Url) <<<" -ForegroundColor Green
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    while ($sw.Elapsed.TotalSeconds -lt $TimeoutSeconds) {
        try {
            $response = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 5 -ErrorAction Stop
            if ($response.StatusCode -eq 200) {
                Write-Host "Gateway is online! ($([math]::Round($sw.Elapsed.TotalSeconds, 1))s)" -ForegroundColor DarkGreen
                return
            }
        } catch {}
        $elapsed = [math]::Round($sw.Elapsed.TotalSeconds, 0)
        Write-Host "  Still waiting... ($elapsed/$TimeoutSeconds s)" -ForegroundColor DarkYellow
        Start-Sleep -Seconds $IntervalSeconds
    }
    Write-Host "WARNING: Gateway did not respond within $TimeoutSeconds seconds. Continuing anyway..." -ForegroundColor Red
}

Push-Location $root
try {
    # 0) Clear all databases
    if ($clearDbs -eq "y") {
        Run-Step "drop_all_dbs.cmd" "drop_all_dbs.cmd"
    } else {
        Write-Host "`n>>> Skipping drop_all_dbs.cmd <<<" -ForegroundColor Yellow
    }

    # 1) init.cmd
    if ($runInit -eq "y") {
        Run-Step "init.cmd" "init.cmd"
    } else {
        Write-Host "`n>>> Skipping init.cmd <<<" -ForegroundColor Yellow
    }

    # 2) Build C# solution (Debug, skips WiX, includes codegen prebuild)
    if ($runBuild -eq "y") {
        $buildDir = Join-Path $root "Build"
        Run-Step "dotnet restore" "node -e `"require('./lib_build.js').dotnetRestore('crs_sapera_light.slnf')`"" $buildDir
        Run-Step "build codegen prebuild" "node -e `"require('./lib_build.js').build('crs_codegen_prebuild.slnf','DEBUG')`"" $buildDir
        Run-Step "build C# solution (Debug)" "node -e `"require('./lib_build.js').build('crs_sapera_light.slnf','DEBUG')`"" $buildDir
    } else {
        Write-Host "`n>>> Skipping build solution <<<" -ForegroundColor Yellow
    }

    # 3) Build CLI bundles
    if ($runBundles -eq "y") {
        Run-Step "build_cli_bundles.cmd" "build_cli_bundles.cmd"
    } else {
        Write-Host "`n>>> Skipping build_cli_bundles.cmd <<<" -ForegroundColor Yellow
    }

    # 4) run.cmd POS & reverse_proxies_and_serve
    if ($runServices -eq "y") {
        Write-Host "`n>>> run.cmd POS (launching terminals) <<<" -ForegroundColor Green
        Start-Process cmd -ArgumentList "/c", "run.cmd POS" -WorkingDirectory $root

        Write-Host "`n>>> reverse_proxies_and_serve $frontendApp (launching) <<<" -ForegroundColor Green
        Start-Process cmd -ArgumentList "/c", "reverse_proxies_and_serve.cmd $frontendApp" -WorkingDirectory $root
    } else {
        Write-Host "`n>>> Skipping services <<<" -ForegroundColor Yellow
    }

    Write-Host "`n=== Build & Run complete! ===" -ForegroundColor Cyan

    # 6) DB seeding
    if ($seedDb -eq "y") {
        # 6a) Wait for Gateway to come online before seeding
        Wait-ForGateway

        # 6b) "init and build api tests" (VS Code build task equivalent)
        $buildDir = Join-Path $root "Build"
        Run-Step "Init and build API tests" "node -e `"require('./lib_api_tests.js').initAndBuildApiTests()`"" $buildDir

        # 6c) "Demo Tenant creation" (VS Code debug launch equivalent)
        $apiTestsDir = Join-Path $root "Tests\ApiTests"
        $demoDataDir = Join-Path $apiTestsDir "DemoData"
        $jasmine     = Join-Path $apiTestsDir "node_modules\jasmine\bin\jasmine"

        Run-Step-Logged "Demo Tenant creation" "node --preserve-symlinks `"$jasmine`"" $demoDataDir

        # 6d) "Financial" API tests (VS Code debug launch equivalent)
        $financialDir = Join-Path $apiTestsDir "Financial"
        Run-Step-Logged "Financial API tests" "node --preserve-symlinks `"$jasmine`"" $financialDir
    }

    # 7) DMR inventory seed data
    if ($seedDmrData -eq "y") {
        # 7a) Seed DMR vehicle data — resolve branch-specific DB name (Crs#<branch>#Dmr)
        $dmrSeedSql = Join-Path $root "Tests\ApiTests\DmrSeedData\seed-dmr-vehicles.sql"
        $dbFile = Get-ChildItem -Path $root -Filter ".db.*" -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($dbFile) {
            $branchDbPart = $dbFile.Name.Substring(4)
        } else {
            $branchDbPart = (git -C $root rev-parse --abbrev-ref HEAD) -replace '\W', '_'
        }
        $dmrDbName = "Crs#${branchDbPart}#Dmr"
        Write-Host "  DMR database: $dmrDbName" -ForegroundColor DarkGray
        Run-Step-Logged "DMR vehicle data (SQL into $dmrDbName)" "sqlcmd -S `"(local)`" -E -d `"$dmrDbName`" -i `"$dmrSeedSql`""

        # 7b) Seed Inventory product template + sample via API tests
        if ($seedDb -ne "y") {
            Wait-ForGateway
            $buildDir    = Join-Path $root "Build"
            Run-Step "Init and build API tests" "node -e `"require('./lib_api_tests.js').initAndBuildApiTests()`"" $buildDir
        }

        $apiTestsDir = Join-Path $root "Tests\ApiTests"
        $jasmine     = Join-Path $apiTestsDir "node_modules\jasmine\bin\jasmine"
        $dmrSeedDir  = Join-Path $apiTestsDir "DmrSeedData"
        Run-Step-Logged "DMR seed data (Car template + sample)" "node --preserve-symlinks `"$jasmine`"" $dmrSeedDir
    }
}
finally {
    Pop-Location
}

Write-Host "`n=== All done! ===" -ForegroundColor Cyan
pause
