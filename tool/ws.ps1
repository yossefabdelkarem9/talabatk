# Talabatk Workspace Tool — أوامر تطبيق Talabatak الموحد
# الاستخدام:
#   powershell -File tool\ws.ps1 get
#   powershell -File tool\ws.ps1 analyze
#   powershell -File tool\ws.ps1 test

param(
    [Parameter(Position = 0)][string]$Command = "help",
    [string]$Only = "unified"
)

$FLUTTER = "D:\flutter sdk\flutter\bin\flutter.bat"
$Apps = @("talabatak_customer")
if ($Only -notin @("all", "unified", "customer")) {
    Write-Error "Role-specific app targets are archived; use the unified application."
    exit 2
}

function Invoke-FlutterForEach([string[]]$Cmd, [bool]$stopOnError = $true) {
    $failed = $false
    foreach ($app in $Apps) {
        $path = "apps\$app"
        if (-not (Test-Path "$path\pubspec.yaml")) { Write-Host "// SKIP $app (no pubspec)"; continue }
        Write-Host ""
        Write-Host "──> $path : $($Cmd -join ' ')" -ForegroundColor Cyan
        Push-Location $path
        & $FLUTTER $Cmd 2>&1 | ForEach-Object { Write-Host "  $_" }
        if ($LASTEXITCODE -ne 0) {
            Write-Host "!! FAILED in $path" -ForegroundColor Red
            $failed = $true
            if ($stopOnError) { Pop-Location; break }
        }
        Pop-Location
    }
    return $failed
}

switch ($Command.ToLower()) {
    "get"     { Invoke-FlutterForEach @("pub", "get") | Out-Null }
    "analyze" { $f = Invoke-FlutterForEach @("analyze", "--no-pub", "--fatal-infos") $false; if ($f) { exit 1 } else { exit 0 } }
    "test"    { $f = Invoke-FlutterForEach @("test") $false; if ($f) { exit 1 } else { exit 0 } }
    "format"  { Invoke-FlutterForEach @("dart", "format", "--set-exit-if-changed", "lib", "test") | Out-Null }
    "clean"   { Invoke-FlutterForEach @("clean") | Out-Null }
    "help"    { Write-Host "ws.ps1 get|analyze|test|format|clean" }
    default   { Write-Host "Unknown command: $Command" -ForegroundColor Red; exit 1 }
}
