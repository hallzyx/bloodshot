# Code signing policy

[ARROZ TEK](https://github.com/Arroztek) desarrolla Bloodshot. El código se mantiene en [hallzyx/bloodshot](https://github.com/hallzyx/bloodshot). La organización indicada en las propiedades del producto y el titular del certificado son datos independientes.

**Estado inicial de la v0.3.1**. La integración está preparada. No hay certificado de producción confirmado para Bloodshot. Las compilaciones locales y las versiones hasta la v0.3.0 carecen de firma. El SHA-256 permite comparar archivos y por sí solo no autentica al editor.

Bloodshot se distribuye bajo la [licencia MIT](../LICENSE). Las licencias de los componentes de terceros se incluyen por separado en los paquetes de Windows.

## Responsabilidad y privacidad

- [hallzyx](https://github.com/hallzyx) mantiene el código y revisa los cambios de colaboradores antes de incorporarlos. El responsable de aprobar las solicitudes de firma es el titular del repositorio.
- Antes de habilitar la firma, todos los miembros con acceso al proceso deben usar autenticación multifactor en GitHub y SignPath. La cuenta de automatización solo debe poder enviar solicitudes. La aprobación corresponde al responsable humano.
- Bloodshot ejecuta los modelos localmente. No envía la imagen ni los trazos a un servidor. Las aplicaciones de videollamada que elijas pueden transmitir la imagen compuesta según sus políticas. La cámara virtual usa memoria compartida local. Consulta [Privacidad](../README.md#probar-en-una-reunión). El instalador ofrece abrir la descarga oficial de Microsoft si faltan bibliotecas, previa confirmación del usuario.

## Activación del servicio

La [solicitud a SignPath Foundation](https://signpath.org/apply) requiere cumplir sus [condiciones](https://signpath.org/terms). Entre ellas están una licencia aprobada por la OSI, una distribución previa en el formato solicitado y una página que explique el producto. La aprobación la decide la fundación.

Si se aprueba la solicitud, incluir el reconocimiento «Free code signing provided by SignPath.io, certificate by SignPath Foundation» en esta política y actualizar el estado. El titular del certificado gratuito es SignPath Foundation. Para mostrar ARROZ TEK como titular verificado se requiere un certificado emitido a esa organización.

1. Vincular el proyecto con GitHub.com en SignPath y limitar el origen a este repositorio, la rama main y el flujo de entrega con ejecutores de GitHub. Configurar aprobación humana y sello de tiempo de confianza.
2. Crear dos configuraciones de tipo ZIP. La primera, `application`, firma únicamente los PE `Bloodshot.exe` y `BloodshotCamera.dll` de la raíz. La segunda, `installer`, firma el único PE `Bloodshot-Setup-<versión>-x64.exe` de la raíz. No firmar las dependencias de terceros con la identidad del proyecto.
3. En GitHub Actions guardar `SIGNPATH_API_TOKEN` como secreto con permiso de envío. Configurar como variables `SIGNPATH_ORGANIZATION_ID`, `SIGNPATH_PROJECT_SLUG`, `SIGNPATH_POLICY_SLUG` y `SIGNPATH_CERT_SHA256`. Esta última debe contener los 64 dígitos hexadecimales del SHA-256 del certificado público DER obtenido del proveedor. Al renovar el certificado, verificar y actualizar la huella antes de la siguiente firma. No compartir claves ni tokens por chat.
4. Ejecutar el flujo de validación primero. Tras la aprobación del servicio y de la política de distribución, ejecutar con la opción de firma y aprobar cada solicitud en SignPath. [Documentación de la integración](https://docs.signpath.io/trusted-build-systems/github).

## Entrega

El flujo comprueba la versión y el commit del borrador. Primero verifica las firmas de la aplicación y la DLL. A continuación genera el instalador, solicita su firma y lo instala en un ejecutor de Windows. Comprueba que los archivos instalados conservan el contenido verificado. Solo tras comprobar las firmas Authenticode, el certificado y los sellos de tiempo adjunta el instalador y su SHA-256 al borrador vacío. Publicar requiere otra acción.

El registro de GitHub Actions es público. El modo de validación no carga binarios. El modo de firma requiere artefactos de Actions que pueden ser descargados por usuarios con acceso de lectura al repositorio público durante su retención de un día. Un borrador privado de Releases no restringe estos artefactos.

Para comprobar una descarga en Windows, abre Propiedades → Firmas digitales → Detalles y comprueba el titular, la validez y el sello de tiempo. Si la firma no es válida o el titular es inesperado, detén la instalación y avisa en [Issues](https://github.com/hallzyx/bloodshot/issues) con la versión y el SHA-256. No adjuntes imágenes de tu cámara ni información personal.
