# Configuración de Supabase

La autenticación OTP existente usa `public.profiles`. La app también requiere aplicar `supabase/migrations/0001_ride_flow.sql` para habilitar solicitudes, asignación, ubicaciones y notificaciones internas.

## Requisitos

- Un proyecto Supabase con Auth OTP y el trigger de creación de `public.profiles` ya configurados.
- `profiles` debe exponer los campos existentes `id`, `first_name`, `last_name`, `role`, `phone`, `phone_verified` y `driver_approval_status`.
- No se debe cambiar el esquema ni las políticas de autenticación existentes como parte de esta migración.

## Aplicar la migración

1. Revisa el contenido de `supabase/migrations/0001_ride_flow.sql` y confirma que se aplicará al proyecto correcto.
2. Para desarrollo local, si todavía no existe `supabase/config.toml`, inicializa Supabase CLI en el proyecto con `supabase init`; después inicia el stack local y aplica la migración con `supabase start` y `supabase db reset`.
3. Para un proyecto remoto, aplica el archivo mediante el SQL Editor o el flujo de migraciones aprobado por el equipo. Si se usa Supabase CLI, revisa el proyecto enlazado y las diferencias antes de ejecutar `supabase db push`.
4. Verifica que las cinco tablas nuevas, la vista `public.ride_details`, las RPC, las políticas RLS y la publicación Realtime quedaron creadas.
5. Registra un vehículo activo para un conductor aprobado antes de aceptar solicitudes. Si el proyecto ya tenía la tabla `vehicles` con `approval_status`, la migración conserva ese campo y activa únicamente vehículos cuyo estado sea `approved`; revisa los demás antes de marcarlos activos. `driver_profiles.is_available` se crea/actualiza desde la app.

La migración reconoce el esquema previo de `ride_requests`, `vehicles` y `driver_locations` (por ejemplo, `client_id`, `pickup_latitude`, `plate_number` y `latitude`) y transforma sus nombres/tipos manteniendo las columnas y filas existentes. Si una solicitud antigua tiene estado o tipo de vehículo que no corresponda a los enums `ride_status`/`vehicle_type`, la conversión se detendrá sin descartarla; revisa esos valores antes de reintentar.

La migración no se ejecuta automáticamente desde Flutter ni se aplicó a un proyecto remoto durante el desarrollo.

## Configurar la app

1. Proporciona `SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY` mediante la configuración local excluida de Git (`env.json`).
2. Nunca incluyas `service_role` ni credenciales privadas en la app.
3. Chrome usa OpenStreetMap sin clave. Para Google Maps en Android/iOS, sigue `google_maps_setup.md`.
4. Valida permisos GPS y Realtime en dos dispositivos: cliente y conductor aprobado.

La aceptación, cancelación, cambios de estado y disponibilidad se validan en Postgres. No otorgues permisos de actualización directa sobre `ride_requests`; las operaciones deben pasar por sus RPC.
