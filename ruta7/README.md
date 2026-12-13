# RUTA 7 MACARÁ

Aplicación Flutter de transporte local para Macará. El mismo proyecto contempla dos experiencias según el rol de la cuenta:

- **Cliente:** solicita taxi o camioneta y consulta el estado del servicio.
- **Conductor:** activa su disponibilidad y atiende solicitudes.
- **Administrador:** gestionará conductores, vehículos y solicitudes desde un panel web independiente.

La aplicación cuenta con autenticación OTP, solicitudes de transporte y ubicación GPS mediante Supabase cuando se configura el proyecto. En Chrome usa OpenStreetMap sin clave; Android e iOS usan Google Maps y requieren su configuración local. La migración de solicitudes debe aplicarse al proyecto Supabase antes de probar el servicio real.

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

## Flujo de autenticación

1. Login o registro por correo electrónico.
2. Verificación OTP de correo.
3. En registro, verificación SMS del número mediante cambio de teléfono autenticado.
4. Lectura del rol y estado desde `public.profiles`.
5. Redirección a la experiencia correspondiente.

Sin credenciales Supabase, el login y registro permanecen deshabilitados y muestran el requisito de configuración.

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

1. Aplicar `supabase/migrations/0001_ride_flow.sql` según `docs/supabase_setup.md`.
2. Probar OpenStreetMap en Chrome o configurar Google Maps y validar permisos GPS en dispositivo.
3. Probar aceptación concurrente, RLS y tracking con una cuenta cliente y otra de conductor aprobado.
4. Incorporar notificaciones push con FCM y una Edge Function; nunca guardar claves privadas en Flutter.
5. Coordinar la aprobación de conductores y gestión de vehículos con el panel web independiente.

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

- Autenticación OTP de Supabase (correo y cambio/verificación de teléfono) implementada; requiere configurar Supabase.
- Sin mocks de autenticación ni accesos de demostración.
- GPS real implementado; Chrome usa OpenStreetMap y Google Maps en Android/iOS requiere una clave local.
- El flujo de solicitudes, aceptación atómica, estados y ubicación en vivo usa Supabase y requiere aplicar la migración.
- Sin configuración Supabase, el datasource de solicitudes informa claramente que el backend no está disponible; no utiliza mocks.
- Las notificaciones internas usan la tabla Realtime; push queda pendiente.

Consulta la documentación de `docs/` para arquitectura, navegación, diseño, base de datos, Supabase y panel administrativo.

## Variables de Supabase

El archivo local `env.json` debe contener `SUPABASE_URL` y
`SUPABASE_PUBLISHABLE_KEY`. Está excluido de Git por `.gitignore`.
Para ejecutar en Chrome:

```powershell
flutter run -d chrome --dart-define-from-file=env.json
```

La app consulta `public.profiles`, que debe ser creada por el trigger de Auth. No ejecuta INSERT ni actualiza rol, verificación de teléfono o aprobación desde el cliente.
