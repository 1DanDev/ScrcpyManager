# Historial

## 1.2 — hotkeys y seleccion de conexion
- Se conserva la eleccion entre USB y Wi-Fi.
- AutoHotkey confirma su arranque al gestor; estado y registro disponibles en H.
- Arrastre y redimensionado por eventos del raton, ambos Alt admitidos.
- Pendiente de validar en Windows y a traves de RustDesk.

## 1.2 — compatibilidad PowerShell y detección de teléfonos
- Verificación SHA256 y extracción ZIP mediante .NET, sin Get-FileHash ni Expand-Archive.
- Agrupación de transportes USB y Wi-Fi por serial verificado, con prioridad Wi-Fi.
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
