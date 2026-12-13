# Configuración de Google Maps

No se incluye ninguna clave en el repositorio.

## Android

Agregar en `android/local.properties`:

```text
GOOGLE_MAPS_API_KEY=tu_clave_local
```

La clave se agrega al `AndroidManifest.xml` mediante `manifestPlaceholders`. `local.properties` está excluido por Git.

## Flutter

```powershell
flutter run --dart-define=GOOGLE_MAPS_API_KEY=tu_clave
```

## iOS

Definir `GOOGLE_MAPS_API_KEY` como variable de compilación local en Xcode o en `ios/Flutter/Debug.xcconfig` y `Release.xcconfig`, sin confirmar esos valores al repositorio. Configurar también la restricción de aplicación y APIs de Google Cloud.

## Web (Chrome)

En Flutter Web, RUTA 7 MACARÁ usa OpenStreetMap mediante `flutter_map`. No hace falta crear una cuenta, API key ni editar `web/index.html`: la cuenta de openstreetmap.org sirve para editar datos del mapa, no para autenticar las solicitudes de mosaicos.

La app muestra la atribución `© OpenStreetMap contributors` y solicita mosaicos interactivos al servidor público. Es una opción de prueba, de disponibilidad best-effort; no descargues áreas para uso sin conexión ni la trates como servicio de producción. Consulta la [política de mosaicos de OSM](https://operations.osmfoundation.org/policies/tiles/).

En Android e iOS la app sigue usando Google Maps. Si la clave no está definida, esas plataformas muestran que Google Maps está pendiente de configuración.
