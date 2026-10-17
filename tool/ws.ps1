# Talabatk Workspace Tool (طناي) — تشغيل الأوامر عبر كل التطبيقات
# بديل عملي لـ melos: يبقي حل اعتماديات كل تطبيق مستقلاً (لا مصدمة مباشرة)
# الاستخدام:
#   powershell -File tool\ws.ps1 get        # pub get لكل تطبيق
#   powershell -File tool\ws.ps1 analyze [-Only customer|driver|merchant|admin]
#   powershell -File tool\ws.ps1 test -Only customer
#   powershell -File tool\ws.ps1 build      # معارقة web للجميع (admin/customer/driver/merchant)

param(
    [Parameter(Position = 0)][string]$Command = "help",
    [string]$Only = "all"
)

$FLUTTER = "D:\flutter sdk\flutter\bin\flutter.bat"
$Apps = @("talabatak_customer", "talabatak_driver", "talabatak_merchant", "talabatak_admin")
if ($Only -ne "all") { $Apps = @("talabatak_$Only") }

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
    "help"    { Write-Host "ws.ps1 get|analyze|test|format|clean ; -Only customer|driver|merchant|admin" }
    default   { Write-Host "Unknown command: $Command" -ForegroundColor Red; exit 1 }
}
