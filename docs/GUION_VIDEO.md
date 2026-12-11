# Guion del video demostrativo (5 a 8 minutos)

Grabar la app real en el teléfono (o emulador) con la grabación de pantalla de Android o `scrcpy --record video.mp4`. Usar solo la cuenta de prueba QA, sin mostrar contraseñas, claves de Cloudinary ni el archivo `google-services.json`. Grabar únicamente pasos que funcionen realmente.

**Antes de grabar:** instalar `entrega/SportMap-1.0.0.apk`, tener Wi-Fi activo, cerrar sesión en la app y preparar una foto de cancha **sin personas** en la galería.

| Tiempo | Requisito que cubre | Qué mostrar | Qué decir |
| --- | --- | --- | --- |
| 0:00–0:30 | Presentación | Icono de SportMap e inicio (splash). | «SportMap es una app Flutter para encontrar, registrar y llegar a canchas deportivas.» |
| 0:30–1:30 | Firebase Authentication + validación | En Registro, enviar el formulario vacío para mostrar los errores. Luego iniciar sesión con la cuenta QA (escribir la contraseña fuera de cámara o con el campo oculto). | «Los formularios se validan antes de enviar; la sesión la gestiona Firebase Authentication.» |
| 1:30–2:15 | Navegación entre pantallas | Recorrer Inicio, Mapa, Favoritos y Perfil con la barra inferior. | «go_router protege las rutas privadas: sin sesión se vuelve al login.» |
| 2:15–3:00 | Base de datos en la nube | En Inicio, buscar por nombre y usar los filtros por deporte; abrir el detalle de la cancha. | «Las canchas se leen de Cloud Firestore.» |
| 3:00–4:30 | Cloudinary + carga | Tocar **+**, llenar el formulario, elegir la foto, tocar el mapa para la ubicación y guardar. Dejar visible el indicador de carga. Ver la nueva cancha en Inicio con su foto. | «La foto se sube a Cloudinary y su URL se guarda en Firestore; mientras tanto la app muestra el estado de carga.» |
| 4:30–5:30 | OpenStreetMap y marcadores | Abrir Mapa: marcadores de las canchas. En el detalle, **Cómo llegar**: ruta a pie y en auto. | «El mapa usa OpenStreetMap; la ruta se calcula con Valhalla y se dibuja dentro de SportMap.» |
| 5:30–6:30 | Base de datos local (SQLite) | Marcar favorito, activar modo avión, cerrar y abrir la app: el favorito sigue visible en Favoritos con su ficha. | «Los favoritos viven en SQLite, por eso se ven sin conexión.» |
| 6:30–7:00 | Manejo de error | Con el modo avión aún activo, intentar registrar una cancha **con foto**: la subida a Cloudinary falla y el formulario muestra el error. Desactivar el modo avión. (Alternativa: en el login, una contraseña incorrecta muestra su mensaje de error.) | «Sin red, la app informa el error en lugar de fallar.» |
| 7:00–7:30 | Cierre de sesión | Perfil → canchas propias → **Cerrar sesión**: vuelve al login. | «Cerrar sesión limpia la sesión de Firebase.» |

**Después:** borrar la cancha de prueba si no debe quedar publicada. Revisar que el video no muestre correos personales, contraseñas ni notificaciones privadas.
