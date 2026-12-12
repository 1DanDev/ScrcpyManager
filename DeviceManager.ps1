# RichiSoft Device Manager - iOS preview
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'AirPlayTools.ps1')
$android=$null
function Pause-Menu { $null=Read-Host 'Pulsa Enter para volver al menu' }
while ($true) {
    Clear-Host
    Write-Host 'RICHISOFT - DEVICE MANAGER v2.0-ios-preview' -ForegroundColor Cyan
    $androidStatus=if ($android -and !$android.HasExited) { 'ventana abierta' } else { 'cerrado' }
    $airStatus=if (@(Get-AirPlayProcesses).Count -gt 0) { 'aplicacion abierta' } elseif (Find-AirPlay) { 'disponible' } else { 'no instalado' }
    Write-Host "Android: $androidStatus | AirPlay: $airStatus"
    Write-Host '1. Android (USB / Wi-Fi)'
    Write-Host '2. iOS (iniciar receptor AirPlay)'
    Write-Host '3. iOS (como detener el receptor y configurar)'
    Write-Host 'Q. Salir de este menu'
    try {
        switch ((Read-Host 'Opcion').ToUpperInvariant()) {
            '1' {
                if ($android -and !$android.HasExited) {
                    Write-Host 'El gestor Android ya esta abierto en otra ventana.'
                    Pause-Menu
                } else {
                    $android=Start-Process -FilePath (Join-Path $PSScriptRoot 'Android.bat') -WorkingDirectory $PSScriptRoot -PassThru
                }
            }
            '2' { Start-AirPlay; Pause-Menu }
            '3' {
                Write-Host 'En la bandeja de Windows, clic derecho en uxplay-windows para cerrar o reiniciar.'
                Write-Host 'Clic izquierdo para configurar el receptor, nombre y opciones avanzadas.'
                Write-Host 'En iPhone, Duplicar pantalla > Detener duplicacion corta la transmision.'
                Write-Host 'AirPlay no permite enviar pulsaciones ni controlar iOS desde la PC.'
                Pause-Menu
            }
            'Q' {
                Write-Host 'Para terminar Android usa Q en su ventana; para AirPlay usa Cerrar en la bandeja.'
                return
            }
        }
    } catch {
        Write-Warning $_.Exception.Message
        Pause-Menu
    }
}
