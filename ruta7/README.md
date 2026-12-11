# Macará Movilidad

Aplicación Flutter de transporte local para Macará. El mismo proyecto contempla dos experiencias según el rol de la cuenta:

- **Cliente:** solicita taxi o camioneta y consulta el estado del servicio.
- **Conductor:** activa su disponibilidad y atiende solicitudes.
- **Administrador:** gestionará conductores, vehículos y solicitudes desde un panel web independiente.

Este ZIP contiene la estructura inicial de Flutter, una demostración navegable de las pantallas principales y una base de Clean Architecture. **No es todavía una aplicación conectada a servicios reales:** el mapa es una maqueta visual, los conductores y las solicitudes son datos de demostración y todavía no se envían notificaciones reales.

## Requisitos

- Flutter instalado y agregado al PATH.
- Android Studio con Android SDK, o Visual Studio Code con las extensiones Flutter y Dart.
- Git (opcional, para conectar el proyecto con GitHub).

Verifica la instalación:

```powershell
flutter doctor -v
```

## Preparar Android e iOS

Este paquete incluye el código Dart y la configuración del proyecto. Para generar las carpetas nativas de Android e iOS en tu equipo, abre PowerShell dentro de esta carpeta y ejecuta:

```powershell
flutter create --platforms=android,ios --org com.macaratech --project-name macara_movilidad .
```

Si solo vas a compilar para Android, puedes usar:

```powershell
flutter create --platforms=android --org com.macaratech --project-name macara_movilidad .
```

## Instalar dependencias y ejecutar

```powershell
flutter pub get
flutter analyze
flutter run
```

También puedes abrir la carpeta `macara-movilidad` desde Visual Studio Code y ejecutar `Flutter: Run Flutter App`.

## Flujo de demostración

1. Splash de Macará Movilidad.
2. Login de demostración.
3. Desde login puedes entrar como cliente o como conductor.
4. El cliente ve una maqueta del mapa, escribe un destino opcional y elige taxi o camioneta.
5. La pantalla de búsqueda permite simular que un conductor acepta.
6. La pantalla de seguimiento muestra un conductor y un vehículo de ejemplo.
7. El conductor puede activar su disponibilidad y aceptar una solicitud de demostración.

Los botones de demostración no crean servicios reales ni contactan conductores.

## Estructura

```text
lib/
├── app/
│   └── app.dart
├── core/
│   ├── constants/
│   ├── router/
│   ├── theme/
│   └── widgets/
├── features/
│   ├── auth/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── client_home/
│   ├── driver/
│   ├── ride_request/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── tracking/
│   ├── notifications/
│   └── profile/
└── main.dart
```

### Responsabilidad de las capas

- `presentation`: páginas, widgets y estado de la interfaz.
- `domain`: entidades, contratos de repositorios y casos de uso.
- `data`: modelos, fuentes de datos e implementaciones de repositorios.
- `core`: elementos compartidos por distintas funcionalidades.
- `app`: configuración y composición general de la aplicación.

## Próximos pasos

1. Diseñar y validar las pantallas en Figma.
2. Crear el proyecto Supabase y sus tablas.
3. Implementar registro, inicio de sesión y roles.
4. Incorporar aprobación administrativa de conductores.
5. Integrar Google Maps y permisos de ubicación.
6. Implementar solicitudes y asignación de conductores.
7. Incorporar Supabase Realtime y Firebase Cloud Messaging.
8. Crear el panel administrativo web.

## Seguridad

- No subir contraseñas, archivos de claves ni secretos al repositorio.
- La clave `service_role` de Supabase nunca debe incluirse en Flutter.
- La aplicación móvil utilizará la clave pública de Supabase y políticas RLS correctamente configuradas.
- La ubicación de los conductores solo debe estar disponible para el cliente que tenga una solicitud asignada, según las reglas del backend.

## Pruebas

```powershell
flutter analyze
flutter test
```

## Estado actual

- Demostración navegable con Mock aislado.
- Sin credenciales reales de Supabase, Google Maps, geolocalización real ni FCM.
- Contratos preparados para integrar esos servicios sin mezclar infraestructura en Domain.

Consulta la documentación de `docs/` para arquitectura, navegación, diseño, base de datos, Supabase y panel administrativo.
