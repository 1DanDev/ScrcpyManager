# Historial

## 2.0-ios-preview — rama experimental
- Lanzador Device Manager con modulos Android y AirPlay independientes.
- Deteccion e instalacion opcional de uxplay-windows por winget con comprobacion de integridad; no se instala al iniciar Android.
- Nombre de receptor por equipo si no existe configuracion anterior; se respetan configuraciones existentes.
- Control de AirPlay desde la bandeja; sin control tactil de iOS ni hotkeys iOS todavia.
- Pendiente de pruebas en Windows con iPhone y Android.


## 2.0-preview — multidevice (rama experimental)
- D cambia de dispositivo sin cerrar otras sesiones; L lista sesiones activas.
- Una sesion por serial fisico, con transporte real registrado; E permite cambiar USB/Wi-Fi reiniciando solo esa sesion.
- Seleccion cancelable sin modificar el perfil actual; comprobacion del serial antes de iniciar.
- Titulos por dispositivo y transporte; hotkeys compatibles con titulos anteriores y nuevos.
- C cierra la sesion seleccionada; Q cierra todas las sesiones propias.
- Pruebas de aceptacion documentadas en README; pendientes de ejecucion.


## 1.2 — hotkeys y seleccion de conexion
- Se conserva la eleccion entre USB y Wi-Fi.
- AutoHotkey confirma su arranque al gestor; estado y registro disponibles en H.
- Arrastre y redimensionado por eventos del raton, ambos Alt admitidos.
- Pendiente de validar en Windows y a traves de RustDesk.

## 1.2 — compatibilidad PowerShell y detección de teléfonos
- Verificación SHA256 y extracción ZIP mediante .NET, sin Get-FileHash ni Expand-Archive.
- Agrupación experimental de transportes, posteriormente revertida para conservar la elección del usuario.
- Pendiente de validación en Windows.

## 1.2 — corrección de dependencias
- AutoHotkey portable oficial, verificado con SHA256; sin degradación automática de versiones.
- Detección compartida entre instalador y gestor; no requiere instalar AutoHotkey globalmente.
- Pendiente de pruebas en Windows.

## 1.2 — implementación inicial
- Instalador interactivo y lanzador.
- Perfiles locales y reconexión por IP conocida con comprobación de serial.
- Menú no bloqueante, argumentos adicionales y hotkeys automáticos.
- Redondeado DWM experimental.
- Pendiente de pruebas de integración en Windows.
