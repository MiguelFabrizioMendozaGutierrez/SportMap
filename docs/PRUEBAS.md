# Pruebas y estado real

El 2 de diciembre de 2026, `flutter analyze` terminó con **No issues found**. `flutter test` aprobó ocho pruebas: identidad de Splash, dos mensajes de error de autenticación, búsqueda, filtro y tres validaciones de imagen Cloudinary (límite de 5 MB y formato). El flujo Firebase, Cloudinary y SQLite en Android requiere la prueba en emulador; no se declara verificado hasta ejecutarlo. Registrar aquí fecha, dispositivo, resultado y evidencia de cada prueba manual.

Las salidas reales de los comandos están en `evidencias/14_flutter_analyze.txt` y `evidencias/15_flutter_test.txt`. Son registros de terminal, no capturas de pantalla.

El despliegue de `firestore.rules` terminó correctamente en `sportmap-f08ba` el 2 de diciembre de 2026 (ruleset `98361c36-98de-438b-9351-e19e2e2fc280`). Esto comprueba publicación y sintaxis, pero no sustituye las pruebas de permisos con usuarios distintos.

Una carga real por la API de Cloudinary con el preset `sportmap_unsigned` devolvió una URL HTTPS, formato JPG, 104043 bytes y carpeta `sportmap/canchas`. La imagen de prueba es una fotografía CC0 de Wikimedia Commons. Registro: `evidencias/07_cloudinary_upload.txt`. Esto comprueba el preset, pero la selección y subida desde Android siguen pendientes.

Casos pendientes de prueba real: registro válido/inválido, login correcto/incorrecto, rutas protegidas, alta/edición/eliminación de cancha y reglas de propiedad, foto Cloudinary, persistencia Firestore, mapa y selección de ubicación, búsqueda/filtro, favoritos SQLite y cierre de sesión.
