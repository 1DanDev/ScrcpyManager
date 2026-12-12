$ErrorActionPreference = 'Stop'
$packages = @(
    @{ Command='adb.exe'; Id='Google.PlatformTools' },
    @{ Command='scrcpy.exe'; Id='Genymobile.scrcpy' }
)
$ahk = Join-Path $env:ProgramFiles 'AutoHotkey\v2\AutoHotkey64.exe'
if (!(Test-Path $ahk) -and !(Get-Command AutoHotkey64.exe -ErrorAction SilentlyContinue)) {
    $packages += @{ Command='AutoHotkey64.exe'; Id='AutoHotkey.AutoHotkey' }
}
$changed = $false
foreach ($p in $packages) {
    if (Get-Command $p.Command -ErrorAction SilentlyContinue) { continue }
    if ((Read-Host "Instalar $($p.Id) con winget? [s/N]") -ne 's') {
        if ($p.Id -eq 'AutoHotkey.AutoHotkey') { continue }
        exit 1
    }
    if (!(Get-Command winget -ErrorAction SilentlyContinue)) { Write-Host 'Instala App Installer o las dependencias manualmente.'; exit 1 }
    & winget install --id $p.Id --exact --source winget
    if ($LASTEXITCODE -ne 0) {
        if ($p.Id -eq 'AutoHotkey.AutoHotkey') {
            Write-Warning 'AutoHotkey no se instalo. No se omitira la verificacion de hash.'
            Write-Host 'Descarga oficial: https://www.autohotkey.com/'
            Write-Host 'El gestor continuara sin hotkeys personalizados.'
            continue
        }
        exit 1
    }
    $changed = $true
}
if ($changed) { Write-Host 'Cierra esta ventana y vuelve a abrir Iniciar.bat para actualizar PATH.'; exit 1 }
exit 0
