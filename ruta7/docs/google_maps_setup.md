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

Si la clave no está definida, RUTA 7 MACARÁ muestra claramente que Google Maps está pendiente de configuración y no presenta un mapa falso.
