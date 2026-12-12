$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'AutoHotkeyTools.ps1')
$packages = @(
    @{ Command='adb.exe'; Id='Google.PlatformTools' },
    @{ Command='scrcpy.exe'; Id='Genymobile.scrcpy' }
)
$changed = $false
$refreshed = $false
foreach ($p in $packages) {
    if (Get-Command $p.Command -ErrorAction SilentlyContinue) { continue }
    if ((Read-Host "Instalar $($p.Id) con winget? [s/N]") -ne 's') { exit 1 }
    if (!(Get-Command winget -ErrorAction SilentlyContinue)) {
        Write-Warning 'winget no disponible.'
        exit 1
    }
    if (!$refreshed) {
        & winget source update --name winget
        $refreshed = $true
    }
    & winget install --id $p.Id --exact --source winget --accept-source-agreements --accept-package-agreements
    if ($LASTEXITCODE -ne 0) { exit 1 }
    $changed = $true
}
$ahk = Find-AhkV2
if ($ahk) {
    Write-Host "AutoHotkey v2 detectado: $ahk" -ForegroundColor Green
} elseif ((Read-Host 'Preparar AutoHotkey v2 portable oficial para hotkeys? [S/n]') -ne 'n') {
    try { Install-AhkPortable }
    catch {
        Write-Warning $_.Exception.Message
        Write-Warning 'El gestor continuara sin hotkeys personalizados.'
    }
}
if ($changed) {
    Write-Host 'Cierra esta ventana y vuelve a abrir Iniciar.bat para actualizar PATH.'
    exit 1
}
exit 0
