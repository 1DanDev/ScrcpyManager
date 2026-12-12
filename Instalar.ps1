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
    if (!(Get-Command winget -ErrorAction SilentlyContinue)) {
        Write-Warning 'winget no disponible.'
        if ($p.Id -eq 'AutoHotkey.AutoHotkey') { continue }
        exit 1
    }
    & winget source update --name winget
    & winget install --id $p.Id --exact --source winget --accept-source-agreements --accept-package-agreements
    if ($LASTEXITCODE -ne 0) {
        if ($p.Id -eq 'AutoHotkey.AutoHotkey') {
            Write-Warning 'AutoHotkey no se instalo. No se omitira la verificacion de hash.'
            & winget show --id AutoHotkey.AutoHotkey --exact --source winget --versions
            $version = Read-Host 'Version 2 alternativa de la lista (Enter para continuar sin AutoHotkey)'
            if ($version -match '^2\.\d+\.\d+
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
) {
                & winget install --id AutoHotkey.AutoHotkey --exact --source winget --version $version --accept-source-agreements --accept-package-agreements
                if ($LASTEXITCODE -eq 0) { $changed = $true; continue }
            }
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
