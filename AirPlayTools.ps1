# Optional Windows AirPlay receiver, using the leapbtw distribution of UxPlay.
function Find-AirPlay {
    $paths=@()
    foreach ($base in @($env:ProgramFiles,([Environment]::GetEnvironmentVariable('ProgramFiles(x86)')),(Join-Path $env:LOCALAPPDATA 'Programs'))) {
        if ($base) { $paths+=Join-Path $base 'uxplay-windows\uxplay-windows.exe' }
    }
    $cmd=Get-Command uxplay-windows.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cmd) { $paths+=$cmd.Source }
    foreach ($reg in @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*','HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*')) {
        foreach ($app in @(Get-ItemProperty -Path $reg -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -eq 'uxplay-windows' })) {
            if ($app.InstallLocation) { $paths+=Join-Path $app.InstallLocation 'uxplay-windows.exe' }
        }
    }
    foreach ($path in $paths) {
        if (Test-Path -LiteralPath $path -PathType Leaf) { return $path }
    }
    return $null
}
function Get-AirPlayProcesses {
    Get-Process -Name 'uxplay-windows' -ErrorAction SilentlyContinue
}
function Initialize-AirPlay {
    $exe=Find-AirPlay
    if ($exe) { return $exe }
    Write-Host 'UxPlay para Windows (leapbtw): receptor AirPlay de terceros.'
    Write-Host 'El instalador MSI puede solicitar permisos de administrador para mDNS.'
    Write-Host 'El proveedor advierte que sus binarios no estan firmados.'
    Write-Host 'No se desactivaran SmartScreen, antivirus ni verificaciones de winget.'
    if ((Read-Host 'Instalar desde winget? [s/N]') -ne 's') { return $null }
    if (!(Get-Command winget.exe -ErrorAction SilentlyContinue)) { throw 'winget no disponible.' }
    & winget source update --name winget | Out-Host
    & winget install --id leapbtw.uxplay --exact --source winget --installer-type wix --scope machine --accept-source-agreements --accept-package-agreements | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "winget no completo la instalacion (codigo $LASTEXITCODE)." }
    $exe=Find-AirPlay
    if (!$exe) { throw 'No se encontro el ejecutable en las rutas de instalacion. Reabre el gestor o revisa la instalacion.' }
    return $exe
}
function Initialize-AirPlayName {
    # Never override existing user or administrator settings.
    $machine=Join-Path $env:ProgramData 'uxplay-windows\arguments.txt'
    $user=Join-Path $env:APPDATA 'leapbtw\uxplay-windows\arguments.txt'
    if ((Test-Path -LiteralPath $machine) -or (Test-Path -LiteralPath $user)) {
        Write-Host 'Se conserva la configuracion AirPlay existente; consulta su nombre en la bandeja.'
        return
    }
    $null=New-Item -ItemType Directory -Path (Split-Path -Parent $user) -Force
    [IO.File]::WriteAllText($user,'-n RichiSoft-AirPlay-%COMPUTERNAME% -nh',[Text.Encoding]::ASCII)
    Write-Host "Nombre previsto: RichiSoft-AirPlay-$env:COMPUTERNAME"
}
function Start-AirPlay {
    if (@(Get-AirPlayProcesses).Count -gt 0) {
        Write-Host 'UxPlay ya esta abierto. Revisa su icono en la bandeja.'
    } else {
        Write-Host 'Usa solo una red privada de confianza. No abras puertos a Internet.'
        if ((Read-Host 'Iniciar receptor AirPlay en esta red? [s/N]') -ne 's') { return }
        $exe=Initialize-AirPlay
        if (!$exe) { return }
        Initialize-AirPlayName
        if (@(Get-AirPlayProcesses).Count -eq 0) {
            $proc=Start-Process -FilePath $exe -WorkingDirectory (Split-Path -Parent $exe) -PassThru
            Start-Sleep -Milliseconds 800
            if ($proc.HasExited -and @(Get-AirPlayProcesses).Count -eq 0) { throw 'UxPlay se cerro al iniciar.' }
        }
    }
    Write-Host 'En iPhone: Centro de control > Duplicar pantalla > receptor AirPlay.'
    Write-Host 'Si no aparece, revisa la bandeja y la red. Autoriza solo red privada si Windows solicita firewall.'
    Write-Host 'El estado del proceso no confirma que el receptor ya sea visible.'
    Write-Host 'Para detener: clic derecho en el icono de UxPlay > cerrar la aplicacion.'
}
