# RichiSoft — Scrcpy Manager v1.2

# ScrcpyManager
RichiSoft - Gestor interactivo de dispositivos Android mediante ADB y scrcpy.

## Instalación
Clona o descarga el repositorio en una carpeta nueva. Ejecuta Iniciar.bat. ADB y scrcpy se instalan mediante winget si faltan. Si se instala alguno, cierra la terminal y vuelve a abrir el lanzador para actualizar PATH. AutoHotkey v2 es opcional: se reutiliza una instalación detectada o se descarga automáticamente la versión estable 2.0 del repositorio oficial de AutoHotkey, en formato ZIP portable, verificando SHA256 contra el digest de GitHub antes de extraer. Si falta el digest o no coincide, se cancela la descarga y el gestor continúa sin hotkeys personalizados. No se prueban versiones antiguas ni se modifican asociaciones de archivos. El ejecutable portable se guarda en `%LOCALAPPDATA%\RichiSoft\ScrcpyManager\AutoHotkey` y se reutiliza en futuras sesiones sin descargarlo de nuevo.

## Uso
Conecta el teléfono por USB, habilita depuración USB y acepta la autorización. Usa una red privada de confianza. El gestor detecta el modelo, ofrece activar ADB TCP/IP y verifica el serial. Guarda la última IPv4 para reconectar si sigue disponible. Pulsa E para abrir scrcpy o aplicar cambios, C para cerrar, A para argumentos adicionales, G para guardar y Q para salir. Audio habilitado y sin recorte por defecto. Los parámetros de inicio requieren reiniciar la ventana mediante E.

## Atajos
Alt izquierdo + arrastrar con botón izquierdo: mover. Alt izquierdo + arrastrar con botón derecho: redimensionar. Alt+F: pantalla completa; Alt+W: ajustar; Alt+O y Alt+Shift+O: apagar y encender pantalla física. Consulta M para los comandos de tu versión de scrcpy.

## Configuración y privacidad
config.json se genera localmente y se excluye de Git. No publiques seriales ni IP. Los perfiles de v1.1 utilizan otro formato: conserva una copia y comienza con configuración nueva. No expongas el puerto ADB 5555 a Internet. Para desactivar TCP/IP, vuelve a conectar USB y usa adb -s SERIAL usb; desconectar ADB en el PC no desactiva por sí solo el puerto del teléfono.

## Limitaciones
Versión inicial sin pruebas de ejecución en Windows. El redondeado DWM puede no aplicarse a ventanas sin bordes. La reconexión depende de IP, autorización y puerto activo; si cambian, conecta USB. Los argumentos personalizados dependen de la versión instalada. AutoHotkey puede entrar en conflicto con otros scripts. La configuración es un menú de terminal, no una página web.
