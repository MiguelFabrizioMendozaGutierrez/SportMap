# Evidencias

Guardar capturas reales en `docs/evidencias/` con nombres numerados. Abrir: 01 arquitectura en VS Code; 02 registro; 03 login; 04 Inicio; 05 formulario; 06 mapa de selección; 07 Cloudinary; 08 Firestore; 09 mapa con marcadores; 10 detalle; 11 favoritos; 12 favoritos tras reinicio; 13 Firebase Authentication; 14 salida de `flutter analyze`; 15 salida de `flutter test`; 16 APK y compilación; 17 historial Git; 18 pull requests; 19 Trello. No generar capturas simuladas.

Capturas reales del emulador Android `Pixel_10_Pro_XL` (3 de diciembre de 2026): `02_android_inicio.png` (splash), `03_android_login.png`, `04_android_registro.png`, `06_android_inicio_autenticado.png` (Firestore inicialmente vacío), `07_android_formulario.png`, `08_android_mapa_seleccion.png`, `10_android_mapa.png` (OpenStreetMap) y `11_android_favoritos_vacios.png`. La numeración conserva huecos para pruebas aún pendientes. Después se registró la cancha real proporcionada por el usuario, documentada en las capturas locales 20–30.

`07_cloudinary_upload.txt`, `14_flutter_analyze.txt` y `15_flutter_test.txt` son registros reales de terminal/API. La foto de prueba de Cloudinary se subió por API para comprobar el preset. La fotografía real del usuario se cargó después y aparece en la cancha registrada.

`16_apk_compilacion.txt` registra la compilación del APK release, su tamaño y SHA256. El archivo APK se entrega desde `build/app/outputs/flutter-apk/app-release.apk` y no se sube a Git.

Capturas locales `20_android_cancha_real_inicio.png`, `21_android_cancha_real_detalle.png`, `22_android_favorito.png`, `23_android_favorito_sin_conexion.png`, `24_android_detalle_sin_conexion.png`, `25_android_mapa_cancha_real.png`, `26_android_filtro_baloncesto.png`, `27_android_filtro_voleibol.png` y `28_android_filtro_tenis.png` muestran la cancha proporcionada por el usuario. No se incluyen en Git porque algunas contienen la fotografía con personas; permanecen disponibles en este equipo para la exposición. La foto original tampoco se copia al repositorio.

`30_android_ruta_interna.png` muestra la ruta peatonal real calculada por Valhalla y dibujada sobre OpenStreetMap en Android. También queda local y fuera de Git.

El 7 de diciembre se capturaron `31_android_nueva_interfaz_inicio.png` y `32_android_nuevo_detalle.png` desde el APK actualizado en el emulador. Muestran la identidad visual nueva, la foto de la cancha y las acciones del detalle. Quedan locales porque incluyen personas. `33_integraciones_2026-12-07.txt` registra las comprobaciones reales de Authentication, Firestore, Cloudinary y el despliegue de reglas sin guardar credenciales.

`34_android_favoritos_nuevo.png` y `35_android_perfil_nuevo.png` muestran el nuevo diseño de Favoritos y Perfil en el emulador. La captura de Favoritos incluye la foto con personas y permanece local, fuera de Git.
