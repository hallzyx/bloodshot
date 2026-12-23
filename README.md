# Bloodshot

Dibuja sobre tu propia cámara con una mano. Bloodshot combina vídeo y trazos localmente y entrega la imagen a clientes de videollamada mediante un filtro de captura DirectShow. No requiere OBS, extensiones ni compartir pantalla.

**Prototipo experimental para Windows 10 x64.** Se ha compilado para Windows y probado con Wine 10 en Linux. Quedan pendientes la captura con una webcam física en Windows 10 y la verificación en cada cliente de videollamadas. La salida inicial es RGB32 de 640 × 480 a 30 Hz nominales. La captura se recorta al centro con relación 4:3. Esta versión sigue una mano a la vez.

![Interfaz de escritorio de Bloodshot](docs/studio.png)

## Instalación y primera prueba

Necesitas Windows 10 x64 versión 2004 o posterior, Media Foundation, una CPU x86-64-v3 (AVX2) y las bibliotecas de [Microsoft Visual C++ x64](https://aka.ms/vs/17/release/vc_redist.x64.exe). Los ejecutables experimentales están sin firmar. El instalador ofrece abrir la descarga oficial de Microsoft si faltan las bibliotecas.

1. Ejecuta `Bloodshot-Setup-<versión>-x64.exe` y sigue el asistente. Instala la aplicación para tu usuario, en `%LOCALAPPDATA%\Programs\Bloodshot`. Si usabas una copia portátil, pulsa primero **Quitar cámara virtual** en esa copia si está registrada y ciérrala.
2. Abre **Bloodshot** desde Inicio. La webcam empieza apagada. Haz clic en **Probar con ratón**, arrastra para dibujar y selecciona **Salir de prueba** para volver. Si has compilado la versión portátil, extrae el ZIP en una carpeta permanente y ejecuta **Bloodshot.exe**.
3. Para usar tu mano, pulsa **Encender cámara** y permite el acceso a la webcam en Windows. Prueba con el dorso o la palma hacia la cámara, a buena distancia y con toda la mano en el encuadre.
4. Mantén una **V** con índice y medio durante aproximadamente un segundo. Con el dibujo activo, extiende el índice y el pulgar formando una **L**, con los demás dedos recogidos. Dibuja el círculo, recoge el pulgar, mueve la mano y vuelve a formar la L para dibujar una flecha. Repite la V para pausar. La palma abierta durante 1,5 segundos borra el dibujo mientras esté activo.

## Figuras automáticas (Smart Shapes)

En **Reunión** y **Pitch** el ajuste empieza activado. Dibuja de una pasada y recoge el pulgar manteniendo el índice extendido, o suelta el botón del ratón en la pizarra. Verás la tinta libre durante el movimiento. Si Bloodshot reconoce la figura al terminar, la ajusta y muestra su nombre en el panel local. La cámara virtual recibe el dibujo sin los controles.

| Figura | Movimiento |
| --- | --- |
| Círculo | Traza unas tres cuartas partes de una vuelta en cualquier sentido. Deja espacio para que el círculo completo quepa en pantalla. |
| Flecha | Haz una línea y vuelve un poco en diagonal desde la punta, sin levantar el lápiz. Bloodshot completa el otro lado. |
| Línea | Une dos puntos con un trazo aproximadamente recto. |
| Rectángulo | Dibuja cuatro lados y termina cerca del inicio. Puede estar inclinado. |
| Triángulo | Marca tres esquinas y vuelve cerca del punto inicial. |
| Check | Baja hacia la derecha y sube con una diagonal más larga. |

**S** alterna entre dibujo libre y figuras automáticas. **U** recupera el trazo original de la última figura antes de empezar otra. **Z** elimina el trazo entero. El láser sigue sin dejar tinta. En Pitch, una figura ajustada dura 3,5 segundos desde que se reconoce.

El ajuste usa geometría local y puede confundir una letra con una figura. Para escribir, desactiva el ajuste con **S**. Los trazos que no superan los umbrales de reconocimiento mantienen su forma. Perder la mano por sí solo no activa la corrección.

## Si desaparece el punto al bajar la mano

El punto sigue la punta del **índice**. Extiende el pulgar en L para trazar y recógelo para detenerte. El suavizado se adapta al movimiento. Si aparece una segunda mano, Bloodshot usa la posición de la palma y la estimación de mano izquierda o derecha para priorizar la que ya seguía. Para cambiar de mano, retira la primera y espera un momento.

El centro oscuro del punto y el mensaje **Recuperando índice** indican que la tinta está en espera.

- Si el modelo pierde la palma pero puede seguir la punta mediante la imagen, el punto se mueve hasta 600 ms. Solo se recupera el recorrido si la L vuelve cerca del punto dentro de ese plazo. Si el pulgar reaparece recogido, se descarta el recorrido pendiente.
- Sin una referencia visual fiable, el punto espera quieto hasta 120 ms. Una lectura breve de palma abierta o V durante el trazo admite hasta 180 ms para recuperar la L. La reconexión exige una distancia máxima de 70 píxeles en la imagen de salida.
- Si el pulgar queda fuera de la imagen, la aplicación no puede saber si lo recogiste y volviste a extender durante la interrupción. Para separar trazos con seguridad, recoge el pulgar mientras aún sea visible.

Cuando la palma sale de la imagen puede perderse el seguimiento aunque el índice siga visible. Para llegar a la parte inferior con menos recorrido, prueba lo siguiente.

1. Con la cámara encendida, pulsa **Calibrar alcance** o **K**. Puedes hacerlo con el dibujo en pausa.
2. Extiende el índice y recorre un círculo cómodo en el aire, manteniendo la palma visible. El recuadro muestra el área medida. Si sigue rojo, amplía un poco el movimiento en ambos ejes. Durante este paso no se añade tinta y la guía solo aparece en tu ventana.
3. Al completar la vuelta, con el recuadro verde, pulsa **Usar área** o **K**. Activa el dibujo con una V si estaba en pausa. Ahora el punto se separa del dedo para ampliar el recorrido hasta 2,5 veces con la misma escala horizontal y vertical.
4. **Esc** cancela la medición. Una vez aplicada, **Alcance natural** o **K** vuelve a situar el punto en el dedo. El ajuste se reinicia al cambiar de fuente, apagar la cámara, invertir el espejo o salir.

## Probar en una reunión

1. Cierra el navegador y los clientes de llamadas. En Bloodshot pulsa **Registrar cámara virtual** y confirma la operación. No se requieren permisos de administrador. Registra la DLL de 64 bits en las clases COM y la categoría de captura de vídeo de tu usuario. Si mueves la carpeta, repite el registro.
2. Selecciona **Probar con ratón**. Abre Google Meet y busca **Bloodshot Camera** en los ajustes de vídeo. Dibuja con el ratón y verifica la orientación con un segundo dispositivo sin audio. Pulsa **Usar cámara** en Bloodshot para sustituir la pizarra por la cámara física. Desactiva fondos y efectos del cliente si interfieren con los trazos.
3. Si el cliente no muestra la fuente, reinícialo por completo y comprueba que usa DirectShow de 64 bits. Hay clientes que solo leen cámaras de Media Foundation o limitan las cámaras virtuales. La lista de clientes compatibles aún está por medir. El botón **Quitar cámara virtual** indica que el registro del usuario coincide con esta carpeta. La compatibilidad final depende del cliente.
4. Usa **Apagar cámara** para detener la captura. En la edición portátil, cierra los clientes y pulsa **Quitar cámara virtual** antes de borrar la carpeta.

**Privacidad.** El vídeo se procesa localmente. Mientras el estudio está abierto, publica los fotogramas en memoria compartida de la sesión de Windows. Otros procesos con acceso a esa memoria pueden leerlos. Tanto la pizarra de prueba como el vídeo con trazos son visibles al elegir la cámara virtual. Pausar el lápiz conserva la imagen y la tinta. Silenciar el vídeo en Meet no detiene la captura de Bloodshot. El filtro devuelve negro al perder la señal durante medio segundo.

## Actualizaciones y desinstalación

Cierra Bloodshot y las aplicaciones que usan la cámara antes de actualizar o desinstalar. La versión aparece en el título de la ventana y en **Aplicaciones y características** de Windows. Para actualizar, abre manualmente el instalador de la nueva versión. Conserva la ubicación y el registro de la cámara. El instalador bloquea el cambio a versiones anteriores.

Para desinstalar, entra en **Configuración → Aplicaciones → Aplicaciones y características**, selecciona Bloodshot y pulsa **Desinstalar**. Se elimina el registro de la cámara si apunta a la DLL de esta instalación.

## Controles

La ventana permite elegir modo, color y grosor. El botón **Guía de gestos** está disponible al inicio. Puedes minimizar Bloodshot sin detener la captura. Haz clic en el icono del área de notificaciones para restaurar la ventana o clic derecho para activar o pausar el dibujo y salir. Al cerrar la ventana, se detiene la aplicación.

| Entrada | Acción |
| --- | --- |
| H / R | Mostrar la guía de gestos / gestionar la cámara virtual |
| K | Calibrar alcance, aplicar el área o volver al alcance natural |
| C / N | Encender o apagar la webcam / pasar a la siguiente disponible |
| S / U | Alternar figuras automáticas / recuperar el último trazo original |
| P | Entrar o salir de la pizarra de prueba con ratón |
| V sostenida / D | Activar o pausar los gestos |
| Índice solo / índice y pulgar en L | Apuntar / trazar |
| Palma sostenida / X | Borrar todo |
| Z / T / + y − | Deshacer / rotar entre cuatro colores / ajustar grosor |
| 1 · Reunión | Tinta persistente |
| 2 · Pitch | Cada segmento desaparece a los 3,5 segundos |
| 3 · Láser | Puntero sin tinta |
| M | Invertir la imagen que se envía, incluido el vídeo de la cámara |
| Esc | Salir |

Los atajos funcionan con la ventana enfocada. Cambiar de fuente, perfil o espejo limpia los trazos. El modo espejo empieza activo. Las vistas previas de algunos clientes también se reflejan. Ajusta el modo con ayuda de quien recibe la imagen. El historial conserva hasta 12 000 segmentos.

## Desarrollo

La aplicación, la lógica de los gestos, el dibujo y el filtro COM están escritos en [Blood 0.0.19](https://github.com/anomalyco/blood/releases/tag/v0.0.19). La inferencia usa la biblioteca nativa de [ONNX Runtime 1.22](https://github.com/microsoft/onnxruntime/releases/tag/v1.22.0) y los modelos [BlazePalm](https://github.com/opencv/opencv_zoo/tree/main/models/palm_detection_mediapipe) y [HandPose](https://github.com/opencv/opencv_zoo/tree/main/models/handpose_estimation_mediapipe) de OpenCV Zoo. La captura utiliza Media Foundation y la vista previa usa GDI. El registro de la cámara y la bandeja de Windows están escritos en Blood. El proceso de compilación usa Bash. Los avisos de terceros se incluyen en el instalador y en el ZIP.

Para compilar desde Linux x86-64 se usaron Debian 13, Blood 0.0.19 con su almacén estándar, Clang y LLD 19, las bibliotecas de MinGW-w64 x64 y libgcc posix. Se requieren curl, zip, unzip y x86_64-w64-mingw32-windres del paquete binutils-mingw-w64-x86-64. Pon blood, clang y ld.lld en PATH. BLOOD_ROOT apunta al directorio del archivo oficial extraído con sus licencias. Si las rutas de Debian difieren, define MINGW_LIB y GCC_LIB como en tools/link.sh.

```bash
export BLOOD_ROOT=/ruta/al/blood-extraido
export PATH="$BLOOD_ROOT:/usr/lib/llvm-19/bin:$PATH"
export BLOOD_STD_STORE="$BLOOD_ROOT/std-store"
bash tools/build.sh
bash tools/benchmark.sh
```

El primer script descarga y comprueba los modelos y ONNX Runtime mediante SHA-256, sincroniza las declaraciones compartidas de memoria, ejecuta las pruebas y genera **build/Bloodshot-win64.zip**. El segundo requiere FFmpeg y mide únicamente la detección local con una imagen fija de MediaPipe, cinco iteraciones de calentamiento y cien mediciones. Comprueba también una imagen negra y compara la búsqueda global de palma con el seguimiento en tres recorridos circulares. Para ello desplaza una foto de un índice extendido de MediaPipe y cuenta las localizaciones a menos de 20 píxeles de la referencia. Se informa por separado de las detecciones del modelo con confianza mínima de 0,76, las coincidencias visuales de la punta y la posición final del cursor. Se comprueba que el índice sin L no dibuje. Una segunda pizarra simula mantener la L para verificar la continuidad del trazo con esas coordenadas. Esta prueba no reproduce todos los cambios de orientación, iluminación o gesto de una persona en directo.

Para modificar la interacción, empieza por `src/ink.blood`. El reconocimiento geométrico está en `src/shapes.blood` y sus pruebas en `src/shapes_test.blood`. Los umbrales de dedos se expresan en función del tamaño de la palma. `src/vision.blood` transforma las coordenadas y ejecuta los modelos. `src/tip.blood` busca la punta en la imagen cuando se pierde la palma. `src/studio.blood` controla la captura y la salida. `camera/src` implementa DirectShow y `tools/smoke` actúa como cliente de prueba.

## Preparar otra versión

1. Cambia `version` en `package.blood` siguiendo el formato numérico `mayor.menor.parche`. Añade las notas en `docs/releases/<versión>.md`. La aplicación y la DLL incorporan esa versión al compilar.
2. Ejecuta `bash tools/build.sh`. Para generar el instalador desde Linux, instala [Inno Setup 7.1.1 x64](https://github.com/jrsoftware/issrc/releases/tag/is-7_1_1) en Wine con la unidad Z predeterminada. Define `ISCC` si la ruta en Windows difiere de `C:\Inno\ISCC.exe`. Ejecuta `bash tools/installer.sh`. Comprueba el EXE y su archivo SHA-256 en `build/`.
3. Prueba una instalación nueva, abre la aplicación, registra la cámara y reinstala sobre la misma carpeta. Verifica que solo aparezca una entrada en Aplicaciones, que se conserve la cámara y que el desinstalador quite los accesos y el registro. Verifica también la captura con una webcam y un cliente real antes de publicar.
4. Tras subir los cambios a main, ejecuta `bash tools/draft.sh` con GitHub CLI autenticada. El script adjunta ambos archivos a un borrador de GitHub Releases. Solo las personas con acceso de escritura al repositorio pueden verlo. Publicar la versión es un paso manual independiente.

### Compilar en GitHub Actions

Si el borrador ya existe y está vacío, abre **Actions → Build assets for an existing draft → Run workflow** en main e indica la versión numérica sin la v inicial. El destino del borrador debe ser el SHA completo de un commit de main. El flujo comprueba ese destino, compila desde el commit indicado, ejecuta las pruebas y adjunta al borrador el instalador y su SHA-256. No publica la versión ni reemplaza adjuntos existentes. El registro del trabajo es público en un repositorio público.

Cada compilación puede tener un hash diferente. Comprueba siempre la descarga con el archivo SHA-256 de la misma compilación.

## Evidencia y límites

En Linux x86-64 con dos CPU virtuales, una ejecución de 100 detecciones dio una mediana de 8,9 ms y un percentil 95 de 45,0 ms. Esta medición excluye la captura, el dibujo, la entrega y la videollamada. No demuestra una ventaja sobre otros lenguajes. Para una comparación justa hay que repetir el mismo vídeo, modelos, número de hilos y resolución en el mismo equipo y registrar CPU, memoria, latencia y fotogramas perdidos.

En Wine se probó la aplicación de Windows con el ratón y un grafo DirectShow con Sample Grabber y Null Renderer. La prueba comprueba el orden vertical de los píxeles y la salida en negro cuando caduca el último fotograma. El panel de Bloodshot escribió, comprobó y retiró las claves por usuario en Wine. También se probó el menú de la bandeja. Durante la prueba, Wine no reflejó las claves del usuario en HKEY_CLASSES_ROOT. La prueba de desarrollo dist/Smoke.exe carga la DLL directamente desde dist y se ejecuta con el estudio cerrado. Se excluye del ZIP para usuarios. El descubrimiento del dispositivo en Google Meet y otros clientes de Windows sigue pendiente.
