# SportMap — Informe final de Programación Móvil

**Universidad:** Univalle. **Integrante:** Miguel Fabrizio Mendoza Gutierrez. **Modalidad:** individual.

## Objetivo

Desarrollar una aplicación Android para descubrir, registrar y localizar canchas deportivas, consultar sus características y guardar espacios favoritos para consulta local.

## Funcionalidades y estado

La aplicación contiene pantallas de acceso, registro, recuperación de contraseña, exploración, mapa, formulario de cancha, detalle, favoritos y perfil. El código conecta Firebase Authentication, Cloud Firestore, Cloudinary, OpenStreetMap y SQLite. El flujo completo aún requiere las credenciales y reglas del proyecto externo, y su comprobación en el emulador. No se presentan estas integraciones como validadas hasta ejecutar el recorrido real.

La interfaz usa Material 3, fondo oscuro y acento verde. La navegación inferior da acceso a Inicio, Mapa, Favoritos y Perfil. `go_router` protege las rutas privadas según el usuario actual. Las reglas de Firestore permiten modificar o eliminar una cancha solo al creador.

## Esquema de datos

| Base | Entidad | Datos principales |
| --- | --- | --- |
| Firestore | `users/{uid}` | Nombre, correo, fecha de creación. |
| Firestore | `canchas/{id}` | Nombre, deporte, descripción, dirección, tipo, horario, precio, fotografía, coordenadas, dueño y fecha. |
| SQLite | `favoritos` | Usuario y cancha como clave compuesta; nombre, deporte, descripción, URL, dirección y coordenadas. |

## Aportes individuales

| Integrante | Aportes |
| --- | --- |
| Miguel Fabrizio Mendoza Gutierrez | Planificación, interfaz, arquitectura MVVM, integraciones, pruebas, documentación y gestión de GitHub/Trello. |

## Pruebas ejecutadas

El 2 de diciembre de 2026, `flutter analyze` informó **No issues found**. `flutter test` aprobó **8/8** casos: identidad de Splash, dos mensajes de autenticación, búsqueda, filtro y tres validaciones de imagen. También se publicó un ruleset Firestore y se verificó una carga real por API en Cloudinary. Las salidas reales están en `docs/evidencias/`. El recorrido completo en Android sigue pendiente.

## Enlaces y pendientes

[Repositorio GitHub](https://github.com/MiguelFabrizioMendozaGutierrez/SportMap) y [tablero Trello](https://trello.com/b/QVuqZFvg/sportmap-proyecto-flutter). Antes de la entrega final: configurar Firebase y Cloudinary, publicar reglas, ejecutar los 20 casos del recorrido, adjuntar capturas reales, grabar el video y verificar el APK. Consultar `CONFIGURACION.md`, `PRUEBAS.md` y `EVIDENCIAS.md`.
