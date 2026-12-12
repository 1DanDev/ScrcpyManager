# RichiSoft — Scrcpy Manager v2.0-preview

# ScrcpyManager
RichiSoft - Gestor interactivo de dispositivos Android mediante ADB y scrcpy.

## Instalación
Clona o descarga el repositorio en una carpeta nueva. Ejecuta Iniciar.bat. ADB y scrcpy se instalan mediante winget si faltan. Si se instala alguno, cierra la terminal y vuelve a abrir el lanzador para actualizar PATH. AutoHotkey v2 es opcional: se reutiliza una instalación detectada o se descarga automáticamente la versión estable 2.0 del repositorio oficial de AutoHotkey, en formato ZIP portable, verificando SHA256 contra el digest de GitHub antes de extraer. Si falta el digest o no coincide, se cancela la descarga y el gestor continúa sin hotkeys personalizados. No se prueban versiones antiguas ni se modifican asociaciones de archivos. El ejecutable portable se guarda en `%LOCALAPPDATA%\RichiSoft\ScrcpyManager\AutoHotkey` y se reutiliza en futuras sesiones sin descargarlo de nuevo.

## Estado de esta rama
Vista previa experimental para Windows. La rama main conserva v1.2, validada previamente por el usuario. Esta rama requiere pruebas con dos Android fisicos antes de integrarse. No incluye soporte iOS, UxPlay ni Linux.

## Sesiones multiples
- D: seleccionar otro Android o cambiar su transporte sin cerrar otros dispositivos. Enter cancela la seleccion.
- E: abrir o aplicar cambios al dispositivo seleccionado. Si ya tiene una sesion, reinicia solo esa sesion con la conexion seleccionada.
- C: cerrar solo la sesion del dispositivo seleccionado.
- L: listar sesiones activas y su transporte real.
- Q: guardar y cerrar todas las sesiones iniciadas por el gestor.
- Una sesion por serial fisico; USB y Wi-Fi son opciones independientes de conexion, no dos telefonos. Cada telefono conserva un perfil compartido entre sus transportes.
- Las ventanas indican modelo, transporte y serial. Los hotkeys se aplican a todas las ventanas propias del gestor.

## Uso
Conecta el teléfono por USB, habilita depuración USB y acepta la autorización. Usa una red privada de confianza. El gestor detecta el modelo, ofrece activar ADB TCP/IP y verifica el serial. Guarda la última IPv4 para reconectar si sigue disponible. Pulsa E para abrir scrcpy o aplicar cambios, C para cerrar, A para argumentos adicionales, G para guardar y Q para salir. Audio habilitado y sin recorte por defecto. Los parámetros de inicio requieren reiniciar la ventana mediante E.

## Atajos
Alt izquierdo + arrastrar con botón izquierdo: mover. Alt izquierdo + arrastrar con botón derecho: redimensionar. Alt+F: pantalla completa; Alt+W: ajustar; Alt+O y Alt+Shift+O: apagar y encender pantalla física. Consulta M para los comandos de tu versión de scrcpy.

## Configuración y privacidad
config.json se genera localmente y se excluye de Git. No publiques seriales ni IP. Los perfiles de v1.1 utilizan otro formato: conserva una copia y comienza con configuración nueva. No expongas el puerto ADB 5555 a Internet. Para desactivar TCP/IP, vuelve a conectar USB y usa adb -s SERIAL usb; desconectar ADB en el PC no desactiva por sí solo el puerto del teléfono.

## Limitaciones
Vista previa multidevice pendiente de pruebas de ejecución en Windows. El redondeado DWM puede no aplicarse a ventanas sin bordes. La reconexión depende de IP, autorización y puerto activo; si cambian, conecta USB. Los argumentos personalizados dependen de la versión instalada. AutoHotkey puede entrar en conflicto con otros scripts. La configuración es un menú de terminal, no una página web.

## Prueba de aceptacion v2.0-preview
1. Abrir un Android mediante USB; verificar hotkeys y audio.
2. Conectar otro Android, usar D y E; confirmar que ambas ventanas siguen abiertas.
3. Cambiar de dispositivo con D y modificar FPS o audio; E debe reiniciar solo el seleccionado.
4. Seleccionar Wi-Fi del mismo telefono con D; comprobar que L sigue mostrando el transporte anterior hasta pulsar E. Confirmar que la segunda ventana no se cierra.
5. Cancelar D con Enter; confirmar que la seleccion no cambia. Desconectar todos los dispositivos y comprobar que D no cambia la seleccion si no encuentra otros.
6. C debe cerrar solo la sesion seleccionada; Q debe cerrar las restantes y AutoHotkey propio del gestor.
7. Reiniciar el gestor; confirmar perfiles e IP guardadas. Verificar que main conserva su comportamiento.
Resultados: pendientes de ejecucion en Windows con dispositivos reales.
