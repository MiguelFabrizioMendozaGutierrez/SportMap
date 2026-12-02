# Pruebas y estado real

El 2 de diciembre de 2026, `flutter analyze` terminó con **No issues found**. `flutter test` aprobó cinco pruebas: identidad de Splash, dos mensajes de error de autenticación, búsqueda por nombre y filtro por deporte. El flujo Firebase, Cloudinary y SQLite en Android requiere configuración externa y un dispositivo o emulador; no se declara verificado hasta ejecutarlo. Registrar aquí fecha, dispositivo, resultado y evidencia de cada prueba manual.

Las salidas reales de los comandos están en `evidencias/14_flutter_analyze.txt` y `evidencias/15_flutter_test.txt`. Son registros de terminal, no capturas de pantalla.

Casos pendientes de prueba real: registro válido/inválido, login correcto/incorrecto, rutas protegidas, alta/edición/eliminación de cancha y reglas de propiedad, foto Cloudinary, persistencia Firestore, mapa y selección de ubicación, búsqueda/filtro, favoritos SQLite y cierre de sesión.
