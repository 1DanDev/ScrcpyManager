# RichiSoft Scrcpy Manager v2.0-preview
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
. (Join-Path $root 'AutoHotkeyTools.ps1')
$config = Join-Path $root 'config.json'
$profiles = @{}
if (Test-Path $config) {
    try {
        $saved = Get-Content $config -Raw | ConvertFrom-Json
        foreach ($p in $saved.PSObject.Properties) { $profiles[$p.Name] = $p.Value }
    } catch { throw 'config.json no es valido. Conserva una copia y corrige el archivo.' }
}
function Devices {
    @(adb devices | ForEach-Object { if ($_ -match '^(\S+)\s+device\s*$') { $Matches[1] } })
}
function Identity($id) {
    try {
        $serial = (adb -s $id shell getprop ro.serialno | Out-String).Trim()
        if ($LASTEXITCODE -eq 0 -and $serial -and $serial -notmatch '[\s:]|^unknown$') { return $serial }
    } catch {}
    return ''
}
function IsNetwork($id) { $id -match ':\d+$|_adb-tls-connect\._tcp' }
function Save {
    $profiles[$key] = @{ model=$model; endpoint=$endpoint; fps=$fps; options=@($active); extra=@($extra) }
    $profiles | ConvertTo-Json -Depth 6 | Set-Content "$config.tmp" -Encoding UTF8
    Move-Item "$config.tmp" $config -Force
}
adb start-server
# Reconnect only known IPv4 endpoints; verify serial before offering them.
foreach ($p in @($profiles.GetEnumerator())) {
    $ep = [string]$p.Value.endpoint
    if ($ep -notmatch '^\d{1,3}(\.\d{1,3}){3}:5555$') { continue }
    if (@(Devices) -notcontains $ep) {
        $tcp = New-Object Net.Sockets.TcpClient
        try {
            $task = $tcp.ConnectAsync($ep.Split(':')[0],5555)
            if ($task.Wait(1200) -and $tcp.Connected) { adb connect $ep | Out-Host }
        } catch {} finally { $tcp.Dispose() }
    }
    if (@(Devices) -contains $ep -and (Identity $ep) -ne $p.Key) {
        adb disconnect $ep | Out-Host
        Write-Warning 'La IP guardada pertenece a otro dispositivo.'
    }
}
$options=[ordered]@{
    '--window-borderless'='Sin bordes'
    '--no-audio'='Sin audio'
    '--turn-screen-off'='Apagar pantalla fisica'
    '--stay-awake'='Mantener activo'
    '--always-on-top'='Siempre encima'
    '--fullscreen'='Pantalla completa'
    '--max-size=1080'='Resolucion maxima 1080'
    '--max-size=720'='Resolucion maxima 720'
    '--video-bit-rate=4M'='Bitrate 4 Mbps'
    '--capture-orientation=90'='Rotar captura'
    '--show-touches'='Mostrar pulsaciones'
    '--no-control'='Solo visualizacion'
}
$sessions=@{}
$session=$null
function SelectDevice {
$ids = @(Devices)
if (!$ids.Count) { Read-Host 'Conecta el telefono USB, autoriza ADB y pulsa Enter'; $ids = @(Devices) }
if (!$ids.Count) { return $false }
for ($i=0; $i -lt $ids.Count; $i++) {
    $id=$ids[$i]
    $name=(adb -s $id shell getprop ro.product.model | Out-String).Trim()
    $transport = if (IsNetwork $id) { 'Wi-Fi' } else { 'USB' }
    Write-Host "$($i+1). $name [$transport | $id]"
}
$choice = '1'
if ($ids.Count -gt 1) { $choice=Read-Host 'Selecciona telefono y tipo de conexion' }
if ($choice -notmatch '^\d{1,5} $script:extra=@(); $script:fps=60
if ($profiles.ContainsKey($key)) {
    $p=$profiles[$key]
    $script:active=@($p.options | Where-Object { $options.Contains($_) })
    $script:extra=@($p.extra | Where-Object { $_ })
    if ([int]$p.fps -gt 0) { $script:fps=[int]$p.fps }
}
$script:session=$sessions[$key]
}
if (!(SelectDevice)) { throw 'No hay dispositivo seleccionado.' }
LoadProfile
Save
$hotkeyProcess=$null
$hotkeyStatus='Pendientes de iniciar'
$hotkeyLog=''
function Start-ManagedHotkeys {
    if ($script:hotkeyProcess -and !$script:hotkeyProcess.HasExited) { return }
    $ahk=Find-AhkV2
    if (!$ahk) {
        $script:hotkeyStatus='AutoHotkey v2 no disponible'
        return
    }
    $path=Join-Path $root 'Hotkeys.ahk'
    $logDir=Join-Path $env:LOCALAPPDATA 'RichiSoft\ScrcpyManager\logs'
    try {
        $null=New-Item -ItemType Directory -Path $logDir -Force
        $token=[guid]::NewGuid().ToString('N')
        $ready=Join-Path $logDir "$token.ready"
        $script:hotkeyLog=Join-Path $logDir "$token.log"
        $line='/ErrorStdOut "'+$path+'" "'+$ready+'"'
        $script:hotkeyProcess=Start-Process -FilePath $ahk -ArgumentList $line -RedirectStandardError $script:hotkeyLog -PassThru
        for ($attempt=0; $attempt -lt 30; $attempt++) {
            if ($script:hotkeyProcess.HasExited -or (Test-Path -LiteralPath $ready)) { break }
            Start-Sleep -Milliseconds 100
        }
        if (!$script:hotkeyProcess.HasExited -and (Test-Path -LiteralPath $ready)) {
            $script:hotkeyStatus='Activos (AutoHotkey confirmo inicio)'
        } else {
            if (!$script:hotkeyProcess.HasExited) { Stop-Process -InputObject $script:hotkeyProcess -ErrorAction SilentlyContinue }
            $script:hotkeyProcess=$null
            $script:hotkeyStatus='Error de inicio de AutoHotkey. Consulta H.'
        }
        Remove-Item -LiteralPath $ready -ErrorAction SilentlyContinue
    } catch {
        $script:hotkeyStatus='Error: '+$_.Exception.Message
    }
}
function StopSession {
    if ($script:session -and !$script:session.HasExited) {
        if ($script:session.CloseMainWindow()) { $null=$script:session.WaitForExit(2000) }
        if (!$script:session.HasExited) { Stop-Process -InputObject $script:session; $script:session.WaitForExit() }
    }
    $script:session=$null
    $sessions.Remove($key)
}
function Arguments {
    @('-s',$device,'--window-title=RichiSoft Scrcpy','--shortcut-mod=lalt',"--max-fps=$fps") + @($active) + @($extra)
}
$keys=@($options.Keys)
try {
    while ($true) {
        Clear-Host
        Write-Host "RICHISOFT - SCRCPY MANAGER v1.2" -ForegroundColor Cyan
        Write-Host "$model | $device | FPS $fps | Sesiones activas: $(@($sessions.Values | Where-Object { ! $_.HasExited }).Count)"
        if ($hotkeyProcess -and $hotkeyProcess.HasExited) { $hotkeyStatus='AutoHotkey se cerro. Pulsa E para reintentar.' }
        Write-Host "Hotkeys: $hotkeyStatus" -ForegroundColor Cyan
        if ($session -and !$session.HasExited) { Write-Host 'Sesion activa' -ForegroundColor Green }
        for ($i=0;$i -lt $keys.Count;$i++) {
            $k=$keys[$i]; $mark=if ($active -contains $k) {'X'} else {' '}
            Write-Host "$($i+1). [$mark] $($options[$k]) ($k)"
        }
        Write-Host 'E Abrir/aplicar | C Cerrar | F FPS | A Argumento | R Limpiar extras'
        Write-Host 'D Cambiar dispositivo | G Guardar | H Hotkeys | M Manual | + / - Volumen | O / P Pantalla | Q Salir'
        Write-Host ('scrcpy '+((Arguments) -join ' '))
        $op=(Read-Host 'Opcion').ToUpper()
        switch ($op) {
            'E' {
                StopSession
                Start-ManagedHotkeys
                $argsLine=((Arguments) | ForEach-Object { '"'+$_+'"' }) -join ' '
                $session=Start-Process (Get-Command scrcpy.exe).Source -ArgumentList $argsLine -PassThru
                $sessions[$key]=$session
                Save
            }
            'D' {
                Save
                $old=@($device,$key,$model,$endpoint)
                if (SelectDevice) { LoadProfile } else { $device=$old[0]; $key=$old[1]; $model=$old[2]; $endpoint=$old[3] }
            }
            'C' { StopSession }
            'F' { $v=Read-Host 'FPS'; if ($v -match '^\d{1,3}$' -and [int]$v -in (1..240)) { $fps=[int]$v } }
            'A' {
                Write-Host 'Ejemplos: --window-width=400, --video-codec=h264, --crop=ANCHO:ALTO:X:Y'
                $v=Read-Host 'Un argumento --opcion=valor (sin comillas)'
                if ($v -match '^--[\w-]+(?:=[^"\r\n]*)?$' -and $v -notmatch '\\$' -and $v -notmatch '^--(serial|tcpip|select-usb|select-tcpip|window-title|shortcut-mod|max-fps)(=|$)') {
                    $name=($v -split '=',2)[0]
                    $extra=@($extra | Where-Object { ($_ -split '=',2)[0] -ne $name }) + $v
                }
            }
            'R' { $extra=@() }
            'G' { Save }
            'H' {
                Write-Host "Hotkeys: $hotkeyStatus"
                Write-Host 'Alt+arrastrar izq: mover | Alt+arrastrar der: tamano | Alt+F: fullscreen | Alt+W: ajustar'
                if ($hotkeyLog -and (Test-Path -LiteralPath $hotkeyLog)) {
                    Write-Host "Registro: $hotkeyLog"
                    Get-Content -LiteralPath $hotkeyLog -Tail 15
                }
                Read-Host 'Enter'
            }
            'M' { scrcpy --help; Read-Host 'Enter' }
            '+' { adb -s $device shell input keyevent 24 }
            '-' { adb -s $device shell input keyevent 25 }
            'O' { adb -s $device shell input keyevent 223 }
            'P' { adb -s $device shell input keyevent 224 }
            'Q' { Save; return }
            default {
                if ($op -match '^\d{1,2}$' -and [int]$op -in (1..$keys.Count)) {
                    $k=$keys[([int]$op)-1]
                    if ($active -contains $k) { $active=@($active | Where-Object { $_ -ne $k }) }
                    else {
                        if ($k -like '--max-size=*') { $active=@($active | Where-Object { $_ -notlike '--max-size=*' }) }
                        $active+= $k
                    }
                }
            }
        }
    }
} finally {
    foreach ($proc in @($sessions.Values)) {
        if ($proc -and !$proc.HasExited) { Stop-Process -InputObject $proc -ErrorAction SilentlyContinue }
    }
    if ($hotkeyProcess -and !$hotkeyProcess.HasExited) { Stop-Process -InputObject $hotkeyProcess -ErrorAction SilentlyContinue }
}
 -or [int]$choice -lt 1 -or [int]$choice -gt $ids.Count) { return $false }
$script:device=$ids[([int]$choice)-1]
$script:key=Identity $script:device
if (!$script:key) { return $false }
$script:model=(adb -s $script:device shell getprop ro.product.model | Out-String).Trim()
# Preserve last known Wi-Fi address even when using USB.
$script:endpoint=''
if ($profiles.ContainsKey($script:key)) { $script:endpoint=[string]$profiles[$script:key].endpoint }
if (IsNetwork $script:device) { $script:endpoint=$script:device }
else {
    # If Wi-Fi already exists for this phone, honor the USB selection.
    $wifiIds = @(Devices | Where-Object { (IsNetwork $_) -and (Identity $_) -eq $script:key })
    if ($wifiIds.Count -gt 0) {
        if ($wifiIds -contains $script:endpoint) {
            # Keep the previously known address.
        } else { $script:endpoint=$wifiIds[0] }
        Write-Host 'Conexion USB seleccionada. Se mantendra el cable.'
    } else {
        $net=adb -s $script:device shell ip -4 addr show wlan0 | Out-String
        if ($net -match '\binet\s+(\d+\.\d+\.\d+\.\d+)/') {
            $ep=$Matches[1]+':5555'
            if ((Read-Host "Cambiar de USB a Wi-Fi en red de confianza ($ep)? [s/N]") -eq 's') {
                adb -s $script:device tcpip 5555 | Out-Host
                Start-Sleep -Seconds 2
                adb connect $ep | Out-Host
                if (@(Devices) -contains $ep -and (Identity $ep) -eq $script:key) { $script:device=$ep; $script:endpoint=$ep }
                else {
                    adb disconnect $ep | Out-Host
                    if (@(Devices) -notcontains $script:device) { throw 'Conexion fallida. Reconecta USB.' }
                    Write-Warning 'Wi-Fi no disponible. Se usara USB.'
                }
            }
        }
    }
}

    return $true
}
function LoadProfile {
$script:active=@('--window-borderless'); $extra=@(); $fps=60
if ($profiles.ContainsKey($key)) {
    $p=$profiles[$key]
    $active=@($p.options | Where-Object { $options.Contains($_) })
    $extra=@($p.extra | Where-Object { $_ })
    if ([int]$p.fps -gt 0) { $fps=[int]$p.fps }
}
Save
$session=$null
$hotkeyProcess=$null
$hotkeyStatus='Pendientes de iniciar'
$hotkeyLog=''
function Start-ManagedHotkeys {
    if ($script:hotkeyProcess -and !$script:hotkeyProcess.HasExited) { return }
    $ahk=Find-AhkV2
    if (!$ahk) {
        $script:hotkeyStatus='AutoHotkey v2 no disponible'
        return
    }
    $path=Join-Path $root 'Hotkeys.ahk'
    $logDir=Join-Path $env:LOCALAPPDATA 'RichiSoft\ScrcpyManager\logs'
    try {
        $null=New-Item -ItemType Directory -Path $logDir -Force
        $token=[guid]::NewGuid().ToString('N')
        $ready=Join-Path $logDir "$token.ready"
        $script:hotkeyLog=Join-Path $logDir "$token.log"
        $line='/ErrorStdOut "'+$path+'" "'+$ready+'"'
        $script:hotkeyProcess=Start-Process -FilePath $ahk -ArgumentList $line -RedirectStandardError $script:hotkeyLog -PassThru
        for ($attempt=0; $attempt -lt 30; $attempt++) {
            if ($script:hotkeyProcess.HasExited -or (Test-Path -LiteralPath $ready)) { break }
            Start-Sleep -Milliseconds 100
        }
        if (!$script:hotkeyProcess.HasExited -and (Test-Path -LiteralPath $ready)) {
            $script:hotkeyStatus='Activos (AutoHotkey confirmo inicio)'
        } else {
            if (!$script:hotkeyProcess.HasExited) { Stop-Process -InputObject $script:hotkeyProcess -ErrorAction SilentlyContinue }
            $script:hotkeyProcess=$null
            $script:hotkeyStatus='Error de inicio de AutoHotkey. Consulta H.'
        }
        Remove-Item -LiteralPath $ready -ErrorAction SilentlyContinue
    } catch {
        $script:hotkeyStatus='Error: '+$_.Exception.Message
    }
}
function StopSession {
    if ($script:session -and !$script:session.HasExited) {
        if ($script:session.CloseMainWindow()) { $null=$script:session.WaitForExit(2000) }
        if (!$script:session.HasExited) { Stop-Process -InputObject $script:session; $script:session.WaitForExit() }
    }
    $script:session=$null
}
function Arguments {
    @('-s',$device,'--window-title=RichiSoft Scrcpy','--shortcut-mod=lalt',"--max-fps=$fps") + @($active) + @($extra)
}
$keys=@($options.Keys)
try {
    while ($true) {
        Clear-Host
        Write-Host "RICHISOFT - SCRCPY MANAGER v1.2" -ForegroundColor Cyan
        Write-Host "$model | $device | FPS $fps"
        if ($hotkeyProcess -and $hotkeyProcess.HasExited) { $hotkeyStatus='AutoHotkey se cerro. Pulsa E para reintentar.' }
        Write-Host "Hotkeys: $hotkeyStatus" -ForegroundColor Cyan
        if ($session -and !$session.HasExited) { Write-Host 'Sesion activa' -ForegroundColor Green }
        for ($i=0;$i -lt $keys.Count;$i++) {
            $k=$keys[$i]; $mark=if ($active -contains $k) {'X'} else {' '}
            Write-Host "$($i+1). [$mark] $($options[$k]) ($k)"
        }
        Write-Host 'E Abrir/aplicar | C Cerrar | F FPS | A Argumento | R Limpiar extras'
        Write-Host 'G Guardar | H Hotkeys | M Manual | + / - Volumen | O / P Pantalla | Q Salir'
        Write-Host ('scrcpy '+((Arguments) -join ' '))
        $op=(Read-Host 'Opcion').ToUpper()
        switch ($op) {
            'E' {
                StopSession
                Start-ManagedHotkeys
                $argsLine=((Arguments) | ForEach-Object { '"'+$_+'"' }) -join ' '
                $session=Start-Process (Get-Command scrcpy.exe).Source -ArgumentList $argsLine -PassThru
                Save
            }
            'C' { StopSession }
            'F' { $v=Read-Host 'FPS'; if ($v -match '^\d{1,3}$' -and [int]$v -in (1..240)) { $fps=[int]$v } }
            'A' {
                Write-Host 'Ejemplos: --window-width=400, --video-codec=h264, --crop=ANCHO:ALTO:X:Y'
                $v=Read-Host 'Un argumento --opcion=valor (sin comillas)'
                if ($v -match '^--[\w-]+(?:=[^"\r\n]*)?$' -and $v -notmatch '\\$' -and $v -notmatch '^--(serial|tcpip|select-usb|select-tcpip|window-title|shortcut-mod|max-fps)(=|$)') {
                    $name=($v -split '=',2)[0]
                    $extra=@($extra | Where-Object { ($_ -split '=',2)[0] -ne $name }) + $v
                }
            }
            'R' { $extra=@() }
            'G' { Save }
            'H' {
                Write-Host "Hotkeys: $hotkeyStatus"
                Write-Host 'Alt+arrastrar izq: mover | Alt+arrastrar der: tamano | Alt+F: fullscreen | Alt+W: ajustar'
                if ($hotkeyLog -and (Test-Path -LiteralPath $hotkeyLog)) {
                    Write-Host "Registro: $hotkeyLog"
                    Get-Content -LiteralPath $hotkeyLog -Tail 15
                }
                Read-Host 'Enter'
            }
            'M' { scrcpy --help; Read-Host 'Enter' }
            '+' { adb -s $device shell input keyevent 24 }
            '-' { adb -s $device shell input keyevent 25 }
            'O' { adb -s $device shell input keyevent 223 }
            'P' { adb -s $device shell input keyevent 224 }
            'Q' { Save; return }
            default {
                if ($op -match '^\d{1,2}$' -and [int]$op -in (1..$keys.Count)) {
                    $k=$keys[([int]$op)-1]
                    if ($active -contains $k) { $active=@($active | Where-Object { $_ -ne $k }) }
                    else {
                        if ($k -like '--max-size=*') { $active=@($active | Where-Object { $_ -notlike '--max-size=*' }) }
                        $active+= $k
                    }
                }
            }
        }
    }
} finally {
    StopSession
    if ($hotkeyProcess -and !$hotkeyProcess.HasExited) { Stop-Process -InputObject $hotkeyProcess -ErrorAction SilentlyContinue }
}
