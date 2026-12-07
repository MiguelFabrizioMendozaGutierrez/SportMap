# SportMap

Encuentra tu proxima cancha.

## Descripcion

Aplicacion movil para descubrir, registrar y localizar
canchas deportivas mediante mapas interactivos.

## Integrante

Miguel Fabrizio Mendoza Gutierrez

Modalidad: Individual.

## Roles asignados

- Planificacion y gestion del proyecto.
- Diseno de interfaces.
- Desarrollo Flutter.
- Integracion de bases de datos.
- Pruebas y documentacion.

## MVP

- Registro e inicio de sesion.
- Listado de canchas deportivas.
- Registro de canchas con fotografia.
- Seleccion de ubicacion mediante mapa.
- Visualizacion de detalles.
- Favoritos almacenados localmente.
- Cierre de sesion.

## Tecnologías integradas en código

- Flutter y Dart
- Arquitectura MVVM
- Provider
- GoRouter
- Firebase Authentication
- Cloud Firestore
- SQLite
- OpenStreetMap
- Cloudinary

## Tablero Trello

https://trello.com/b/QVuqZFvg/sportmap-proyecto-flutter

## Repositorio GitHub

https://github.com/MiguelFabrizioMendozaGutierrez/SportMap

## Ejecucion

flutter pub get
flutter run

Firebase y Cloudinary están configurados para el proyecto Android local según [docs/CONFIGURACION.md](docs/CONFIGURACION.md). Las reglas de Firestore están en [firestore.rules](firestore.rules) y fueron publicadas en `sportmap-f08ba`. El APK de entrega se genera en `build/app/outputs/flutter-apk/app-release.apk` (no se versiona). Consulta [docs/PRUEBAS.md](docs/PRUEBAS.md) para las pruebas reales en el emulador y los casos pendientes.

## Documentación

Consulta `docs/ARQUITECTURA.md`, `docs/MANUAL_USUARIO.md`, `docs/PRUEBAS.md`, los informes académicos, guiones y la lista de evidencias en `docs/`.

## Cronograma

- 02/12/2026: Planificacion y estructura inicial.
- 07/12/2026: Avance funcional del MVP.
- 09/12/2026: Entrega final.

## Estado

Implementación inicial del flujo MVP en una rama funcional. El funcionamiento extremo a extremo requiere configurar Firebase y Cloudinary y ejecutar pruebas reales en Android.
