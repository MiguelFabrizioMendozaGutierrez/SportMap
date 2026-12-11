# SportMap

Encuentra tu próxima cancha.

Aplicación móvil Android, hecha con Flutter, para descubrir, registrar y localizar canchas deportivas en mapas interactivos.

- **Asignatura:** Programación Móvil · Proyecto Flutter (Univalle)
- **Integrante:** Miguel Fabrizio Mendoza Gutierrez (proyecto individual)
- **Tablero Trello:** https://trello.com/b/QVuqZFvg/sportmap-proyecto-flutter
- **Repositorio:** https://github.com/MiguelFabrizioMendozaGutierrez/SportMap
- **Pull request principal:** https://github.com/MiguelFabrizioMendozaGutierrez/SportMap/pull/1

## Funcionalidades

- Registro, inicio y cierre de sesión con Firebase Authentication, y recuperación de contraseña.
- Listado de canchas desde Cloud Firestore, con búsqueda y filtro por deporte (canchas multideportivas incluidas).
- Registro y edición de canchas con fotografía de galería o cámara, subida a Cloudinary.
- Selección de la ubicación tocando el mapa (OpenStreetMap mediante `flutter_map`).
- Mapa con marcadores de todas las canchas y detalle de cada una.
- Ruta a pie o en auto hasta la cancha, dibujada dentro de la app (servicio Valhalla).
- Favoritos guardados en SQLite por usuario, disponibles sin conexión.
- Perfil con los datos de la cuenta y las canchas propias.
- Validaciones de formularios, estados de carga y mensajes de error.

## Arquitectura y tecnologías

| Capa | Carpeta | Contenido |
| --- | --- | --- |
| Vistas | `lib/views`, `lib/widgets` | Pantallas Material 3 e identidad visual |
| ViewModel | `lib/viewmodels` | `AuthViewModel` (sesión) expuesto con Provider |
| Modelos | `lib/models` | `Court` |
| Repositorios | `lib/repositories` | Acceso a Firestore |
| Servicios | `lib/services` | Cloudinary, SQLite (favoritos) y rutas |
| Rutas | `lib/routes` | `go_router` con redirección de rutas privadas |
| Utilidades | `lib/utils` | Filtros y validadores |

Flutter/Dart · MVVM · Provider · go_router · Firebase Authentication · Cloud Firestore · SQLite (sqflite) · OpenStreetMap (flutter_map) · Cloudinary · Geolocator · Valhalla.

Detalles en [docs/ARQUITECTURA.md](docs/ARQUITECTURA.md). Reglas de Firestore en [firestore.rules](firestore.rules).

## Ejecución

```
flutter pub get
flutter run
```

La configuración de Firebase y Cloudinary se describe en [docs/CONFIGURACION.md](docs/CONFIGURACION.md).

## Pruebas

```
flutter analyze
flutter test
```

Último registro (11/12/2026): `flutter analyze` sin incidencias y 12 pruebas aprobadas. Las pruebas manuales en Android están en [docs/PRUEBAS.md](docs/PRUEBAS.md).

## APK

```
flutter build apk --release
```

El archivo queda en `build/app/outputs/flutter-apk/app-release.apk` (no se versiona en Git). Tamaño y SHA256 en [docs/evidencias/16_apk_compilacion.txt](docs/evidencias/16_apk_compilacion.txt).

## Documentación y entrega

- [CHANGELOG.md](CHANGELOG.md): historial de cambios.
- [docs/APORTES_INDIVIDUALES.md](docs/APORTES_INDIVIDUALES.md): aportes con enlaces a commits y PR.
- [docs/GUION_VIDEO.md](docs/GUION_VIDEO.md): guion del video demostrativo (5 a 8 minutos).
- [docs/ENTREGA.md](docs/ENTREGA.md): lista de verificación y texto para el comentario de la tarea.
- `docs/SportMap_Presentacion.pptx`: presentación de 10 diapositivas.
- [docs/MANUAL_USUARIO.md](docs/MANUAL_USUARIO.md), [docs/INFORME_FINAL.md](docs/INFORME_FINAL.md), [docs/EVIDENCIAS.md](docs/EVIDENCIAS.md).

## Cronograma

- 02/12/2026: planificación, estructura inicial e integración de Firebase y Cloudinary.
- 03/12/2026: pruebas en Android, cancha real, rutas internas y validaciones.
- 07/12/2026: nueva identidad visual, Favoritos y Perfil rediseñados.
- 11/12/2026: entrega final (APK, presentación, video y documentación).

## Estado

MVP funcional probado en emulador Android y en un teléfono físico. Pendientes conocidos: pruebas instrumentadas de reglas de Firestore con escrituras ajenas, GPS automático en más dispositivos y navegación paso a paso.
