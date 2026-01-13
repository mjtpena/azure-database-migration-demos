# =============================================================================
# Script: 03-export-bacpac.ps1
# Purpose: Export BACPAC from local SQL Server (Docker)
# =============================================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 3: Export BACPAC from Local SQL Server" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$serverInstance = "localhost,1433"
$databaseName = "SampleDB"
$username = "sa"
$password = "LocalDev123!"
$outputDir = "$PSScriptRoot\..\output"

# Create output directory
if (-not (Test-Path $outputDir)) {
    New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
}
$outputDir = Resolve-Path $outputDir

$bacpacFile = Join-Path $outputDir "$databaseName.bacpac"

Write-Host "`nConfiguration:" -ForegroundColor Yellow
Write-Host "  Source Server: $serverInstance" -ForegroundColor Gray
Write-Host "  Database: $databaseName" -ForegroundColor Gray
Write-Host "  Output File: $bacpacFile" -ForegroundColor Gray

# Find or install SqlPackage
$sqlPackagePaths = @(
    "$env:USERPROFILE\.dotnet\tools\SqlPackage.exe",
    "C:\Program Files\Microsoft SQL Server\160\DAC\bin\SqlPackage.exe",
    "C:\Program Files\Microsoft SQL Server\150\DAC\bin\SqlPackage.exe",
    "C:\Program Files (x86)\Microsoft SQL Server\160\DAC\bin\SqlPackage.exe",
    "C:\Program Files (x86)\Microsoft SQL Server\150\DAC\bin\SqlPackage.exe"
)

$sqlPackage = $null
foreach ($path in $sqlPackagePaths) {
    if (Test-Path $path) {
        $sqlPackage = $path
        break
    }
}

if (-not $sqlPackage) {
    Write-Host "`nSqlPackage not found. Installing via dotnet..." -ForegroundColor Yellow
    dotnet tool install -g microsoft.sqlpackage
    $sqlPackage = "$env:USERPROFILE\.dotnet\tools\SqlPackage.exe"
    
    if (-not (Test-Path $sqlPackage)) {
        Write-Host "Failed to install SqlPackage." -ForegroundColor Red
        exit 1
    }
}

Write-Host "`nUsing SqlPackage: $sqlPackage" -ForegroundColor Gray

# Export BACPAC
Write-Host "`nExporting BACPAC (this may take a minute)..." -ForegroundColor Yellow
$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()

& $sqlPackage /Action:Export `
    /SourceServerName:$serverInstance `
    /SourceDatabaseName:$databaseName `
    /SourceUser:$username `
    /SourcePassword:$password `
    /SourceTrustServerCertificate:True `
    /TargetFile:$bacpacFile `
    /OverwriteFiles:True

$stopwatch.Stop()

if ($LASTEXITCODE -eq 0) {
    $fileSize = (Get-Item $bacpacFile).Length / 1KB
    
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "BACPAC Export Successful!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  File: $bacpacFile" -ForegroundColor Gray
    Write-Host "  Size: $([math]::Round($fileSize, 2)) KB" -ForegroundColor Gray
    Write-Host "  Duration: $($stopwatch.Elapsed.ToString('mm\:ss'))" -ForegroundColor Gray
    
    # Save path for next script
    $bacpacFile | Out-File -FilePath "$outputDir\bacpac-path.txt" -Encoding UTF8
}
else {
    Write-Host "`nError exporting BACPAC." -ForegroundColor Red
    exit 1
}
