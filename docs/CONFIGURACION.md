# Configuración de SportMap

## Firebase

El proyecto configurado es `sportmap-f08ba` y el paquete Android es `com.sportmap.sportmap`. `android/app/google-services.json` está presente localmente y excluido de Git. El plugin Gradle de Google Services lee ese archivo para inicializar Firebase en Android. Cloud Firestore se creó en modo producción. Hay que verificar que el proveedor Correo/Contraseña de Firebase Authentication esté habilitado.

Las reglas locales están en `firestore.rules`, enlazadas mediante `firebase.json`. Publicarlas con `firebase deploy --only firestore:rules --project sportmap-f08ba` desde una sesión Firebase CLI autorizada. El despliegue debe verificarse en la consola antes de registrar canchas. No subir credenciales privadas.

## Cloudinary

El cloud es `dwawndtij` y el preset unsigned es `sportmap_unsigned`, configurado para `sportmap/canchas` y formatos JPG, JPEG, PNG y WebP. Confirmar en Cloudinary el límite de 5 MB; la validación en la app no protege el servicio por sí sola. Ejecutar:

```powershell
flutter run -d emulator-5554 --dart-define=CLOUDINARY_CLOUD_NAME=dwawndtij --dart-define=CLOUDINARY_UPLOAD_PRESET=sportmap_unsigned
```

El nombre de cloud y el preset no son API secrets, pero el preset debe quedar restringido. Nunca incluir API secret en la app.

## Android

Conectar un dispositivo o iniciar `flutter emulators --launch Pixel_10_Pro_XL`. Ejecutar `flutter run`, `flutter analyze`, `flutter test` y `flutter build apk`. El APK se genera en `build/app/outputs/flutter-apk/`.

## Teselas OpenStreetMap

SportMap usa `https://tile.openstreetmap.org/{z}/{x}/{y}.png`, identifica el paquete Android como `com.sportmap.sportmap` y muestra atribución visible. `flutter_map` 8.4 utiliza caché persistente por defecto. No agregar descarga masiva de teselas ni cabeceras que desactiven la caché. Revisar la [política oficial de teselas](https://operations.osmfoundation.org/policies/tiles/) antes de publicar o aumentar el tráfico.
