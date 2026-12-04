# Arquitectura

SportMap usa MVVM: `views` contiene pantallas, `viewmodels` administra la sesión mediante Provider, `models` define la cancha, `repositories` accede a Firestore, `services` administra SQLite y `routes` centraliza go_router. Firebase Authentication conserva la sesión y el router redirige rutas privadas. Firestore almacena canchas y perfiles; SQLite almacena favoritos por usuario. Cloudinary recibe las fotografías y su URL se guarda en Firestore. flutter_map consulta teselas de OpenStreetMap.

La pantalla de ruta solicita la ubicación actual mediante Geolocator o permite elegir el origen tocando el mapa. `RoutingService` consulta el servidor público de demostración de Valhalla y devuelve geometría GeoJSON, distancia y duración para dibujar la ruta sobre OpenStreetMap. Requiere conexión; para publicar a gran escala se necesitaría un servicio de rutas con capacidad garantizada. No ofrece seguimiento continuo ni navegación giro a giro.

Colección `users/{uid}`: `name`, `email`, `createdAt`. Colección `canchas/{id}`: nombre, deporte principal, lista opcional `sports` para canchas multideportivas, descripción, dirección, tipo, horario, precio, URL de imagen, coordenadas, `ownerId`, `createdAt`. SQLite `favoritos`: clave compuesta `userId,courtId`, datos básicos de cancha para consulta local.
