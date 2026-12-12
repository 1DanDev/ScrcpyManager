$ErrorActionPreference = 'Stop'
$packages = @(
    @{ Command='adb.exe'; Id='Google.PlatformTools'; Optional=$false },
    @{ Command='scrcpy.exe'; Id='Genymobile.scrcpy'; Optional=$false }
)
$ahk = Join-Path $env:ProgramFiles 'AutoHotkey\v2\AutoHotkey64.exe'
if (!(Test-Path $ahk) -and !(Get-Command AutoHotkey64.exe -ErrorAction SilentlyContinue)) {
    $packages += @{ Command='AutoHotkey64.exe'; Id='AutoHotkey.AutoHotkey'; Optional=$true }
}
$changed = $false
$refreshed = $false
foreach ($p in $packages) {
    if (Get-Command $p.Command -ErrorAction SilentlyContinue) { continue }
    if ((Read-Host "Instalar $($p.Id) con winget? [s/N]") -ne 's') {
        if ($p.Optional) { continue }
        exit 1
    }
    if (!(Get-Command winget -ErrorAction SilentlyContinue)) {
        Write-Warning 'winget no disponible.'
        if ($p.Optional) { continue }
        exit 1
    }
    if (!$refreshed) {
        & winget source update --name winget
        $refreshed = $true
    }
    $installArgs = @('install','--id',$p.Id,'--exact','--source','winget','--accept-source-agreements','--accept-package-agreements')
    & winget @installArgs
    $installed = ($LASTEXITCODE -eq 0)
    if (!$installed -and $p.Optional) {
        Write-Warning 'AutoHotkey no se instalo. No se omitira la verificacion de hash.'
        $versions = @(& winget show --id $p.Id --exact --source winget --versions | ForEach-Object {
            if ($_ -match '^\s*(2\.\d+\.\d+)\s*$') { $Matches[1] }
        } | Sort-Object { [version]$_ } -Descending | Select-Object -Unique)
        # Skip the newest version, already attempted above.
        foreach ($version in @($versions | Select-Object -Skip 1 -First 3)) {
            Write-Host "Intentando AutoHotkey $version automaticamente..."
            & winget @installArgs --version $version
            if ($LASTEXITCODE -eq 0) {
                $installed = $true
                break
            }
        }
    }
    if (!$installed) {
        if ($p.Optional) {
            Write-Host 'Descarga oficial: https://www.autohotkey.com/'
            Write-Host 'El gestor continuara sin hotkeys personalizados.'
            continue
        }
        exit 1
    }
    $changed = $true
}
if ($changed) {
    Write-Host 'Cierra esta ventana y vuelve a abrir Iniciar.bat para actualizar PATH.'
    exit 1
}
exit 0
