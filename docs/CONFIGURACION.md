# Configuración de SportMap

## Firebase

1. Crear un proyecto Firebase y registrar una app Android con ID `com.sportmap.sportmap`.
2. Descargar `google-services.json` en `android/app/`. El archivo está excluido de Git.
3. Habilitar Authentication por correo y contraseña y crear Cloud Firestore.
4. Publicar las reglas de `firestore.rules` en Firestore. Revisarlas antes de producción.
5. Configurar Firebase para Flutter con FlutterFire CLI (`dart pub global activate flutterfire_cli` y `flutterfire configure`) y ajustar `Firebase.initializeApp` para usar las opciones generadas si se requiere. No subir archivos con credenciales privadas.

## Cloudinary

Crear un unsigned upload preset limitado a imágenes JPG, PNG y WebP de hasta 5 MB. Configurar restricciones equivalentes en Cloudinary; la validación en la app no protege el servicio por sí sola. Ejecutar:

```powershell
flutter run --dart-define=CLOUDINARY_CLOUD_NAME=TU_CLOUD --dart-define=CLOUDINARY_UPLOAD_PRESET=TU_PRESET
```

El nombre de cloud y el preset no son API secrets, pero el preset debe quedar restringido. Nunca incluir API secret en la app.

## Android

Conectar un dispositivo o iniciar `flutter emulators --launch Pixel_10_Pro_XL`. Ejecutar `flutter run`, `flutter analyze`, `flutter test` y `flutter build apk`. El APK se genera en `build/app/outputs/flutter-apk/`.
