# Configuración de SportMap

## Firebase

El proyecto configurado es `sportmap-f08ba` y el paquete Android es `com.sportmap.sportmap`. `android/app/google-services.json` está presente localmente y excluido de Git. El plugin Gradle de Google Services lee ese archivo para inicializar Firebase en Android. Cloud Firestore se creó en modo producción. Hay que verificar que el proveedor Correo/Contraseña de Firebase Authentication esté habilitado.

Las reglas locales están en `firestore.rules`, enlazadas mediante `firebase.json`. El 2 de diciembre de 2026 se publicaron con Firebase CLI; el despliegue informó `Deploy complete!` y el ruleset `98361c36-98de-438b-9351-e19e2e2fc280`. Repetir tras modificar las reglas: `firebase deploy --only firestore:rules --project sportmap-f08ba`. No subir credenciales privadas.

## Cloudinary

El cloud es `dwawndtij` y el preset unsigned es `sportmap_unsigned`, configurado para `sportmap/canchas` y formatos JPG, JPEG, PNG y WebP. Flutter rechaza imágenes de más de 5 MB, pero Cloudinary no admite un límite de tamaño por preset unsigned; esa restricción puede eludirse fuera de la app. Para garantizarla en producción se necesita una subida firmada mediante backend propio que valide el archivo antes de enviarlo. Ejecutar:

```powershell
flutter run -d emulator-5554 --dart-define=CLOUDINARY_CLOUD_NAME=dwawndtij --dart-define=CLOUDINARY_UPLOAD_PRESET=sportmap_unsigned
```

El nombre de cloud y el preset no son API secrets, pero el preset debe quedar restringido. Nunca incluir API secret en la app.

## Android

Conectar un dispositivo o iniciar `flutter emulators --launch Pixel_10_Pro_XL`. Ejecutar `flutter run`, `flutter analyze`, `flutter test` y `flutter build apk`. El APK se genera en `build/app/outputs/flutter-apk/`.

## Teselas OpenStreetMap

La ruta interna usa el servidor público de demostración Valhalla (`valhalla1.openstreetmap.de`) solo al solicitar un recorrido. Se identifica con `X-Client-Id: sportmap-univalle`, necesita conexión y está sujeto a uso razonable. Para una publicación con muchos usuarios, configurar un servicio de rutas propio o contratado.

SportMap usa `https://tile.openstreetmap.org/{z}/{x}/{y}.png`, identifica el paquete Android como `com.sportmap.sportmap` y muestra atribución visible. `flutter_map` 8.4 utiliza caché persistente por defecto. No agregar descarga masiva de teselas ni cabeceras que desactiven la caché. Revisar la [política oficial de teselas](https://operations.osmfoundation.org/policies/tiles/) antes de publicar o aumentar el tráfico.
