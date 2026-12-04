# Pruebas y estado real

El 2 de diciembre de 2026, `flutter analyze` terminó con **No issues found**. `flutter test` aprobó ocho pruebas: identidad de Splash, dos mensajes de error de autenticación, búsqueda, filtro y tres validaciones de imagen Cloudinary (límite de 5 MB y formato). El flujo Firebase, Cloudinary y SQLite en Android requiere la prueba en emulador; no se declara verificado hasta ejecutarlo. Registrar aquí fecha, dispositivo, resultado y evidencia de cada prueba manual.

Las salidas reales de los comandos están en `evidencias/14_flutter_analyze.txt` y `evidencias/15_flutter_test.txt`. Son registros de terminal, no capturas de pantalla.

El despliegue de `firestore.rules` terminó correctamente en `sportmap-f08ba` el 2 de diciembre de 2026 (ruleset `98361c36-98de-438b-9351-e19e2e2fc280`). Esto comprueba publicación y sintaxis, pero no sustituye las pruebas de permisos con usuarios distintos.

Una carga real por la API de Cloudinary con el preset `sportmap_unsigned` devolvió una URL HTTPS, formato JPG, 104043 bytes y carpeta `sportmap/canchas`. La imagen de prueba es una fotografía CC0 de Wikimedia Commons. Registro: `evidencias/07_cloudinary_upload.txt`. Esto comprueba el preset, pero la selección y subida desde Android siguen pendientes.

El 3 de diciembre de 2026 se compiló `app-debug.apk` (170448755 bytes), se instaló en el emulador Android `Pixel_10_Pro_XL` y se verificó el inicio, la navegación a login y registro, el alta de una cuenta temporal de QA por Firebase Authentication, la llegada a Inicio, la lista vacía de Firestore, el formulario de cancha, la selección de coordenadas en el mapa, las teselas de OpenStreetMap, el selector de fotografías, el estado vacío de Favoritos, el cierre de sesión y un nuevo ingreso con la cuenta de QA. Las capturas originales están en `evidencias/02_android_inicio.png` a `evidencias/11_android_favoritos_vacios.png` según el índice de `EVIDENCIAS.md`. No se creó una cancha ficticia en Firestore.

Casos pendientes de prueba real: registro inválido, login incorrecto, rutas protegidas, alta/edición/eliminación de cancha y reglas de propiedad con usuarios distintos, subida de foto desde Android, persistencia de cancha Firestore, búsqueda/filtro con canchas reales y persistencia SQLite de un favorito tras reinicio.

El mismo día, `flutter build apk --release` terminó correctamente. El APK release tiene 56424685 bytes; ruta y SHA256 constan en `evidencias/16_apk_compilacion.txt`. Se instaló con `adb install -r`, abrió y conservó la sesión autenticada; mostró Inicio y la lista vacía sin errores. La prueba interactiva detallada arriba usó el APK debug.
