# Diseño de base de datos

`profiles` es el esquema existente de autenticación y no lo modifica la migración. Debe incluir `id`, `first_name`, `last_name`, `role`, `phone`, `phone_verified` y `driver_approval_status`.

La migración `supabase/migrations/0001_ride_flow.sql` crea:

- `driver_profiles`: disponibilidad y teléfono del conductor, ligada a `profiles.id`.
- `vehicles`: vehículos registrados, con placa, modelo, tipo y estado activo.
- `ride_requests`: cliente, conductor asignado, tipo de vehículo, coordenadas de recogida, destino opcional, estado y marcas de tiempo.
- `driver_locations`: última ubicación GPS de cada conductor.
- `notifications`: avisos internos por usuario y viaje.
- `ride_details`: vista con información del servicio, nombre del cliente y detalles del conductor, visible solo para los participantes autorizados por RLS. El teléfono del cliente no se entrega a conductores.

Estados válidos: `searching`, `accepted`, `on_the_way`, `arrived`, `completed` y `cancelled`. Los tipos de vehículo son `taxi` y `pickup`.

Las operaciones de aceptar, cancelar, avanzar estado y cambiar disponibilidad usan RPC validadas en Postgres. Las políticas RLS restringen lectura/escritura por usuario; el cliente solo lee la ubicación del conductor asignado mientras el servicio está activo. La app móvil no puede actualizar directamente el estado de una solicitud.

La publicación `supabase_realtime` incluye `ride_requests`, `driver_locations` y `notifications`. Push/FCM, historial, mensajes y calificaciones no forman parte de esta migración.
