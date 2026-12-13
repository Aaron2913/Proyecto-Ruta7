# Prompt para GitHub Copilot — Mejoras de RUTA 7 MACARÁ

> Cópialo completo en Copilot Chat en modo agente (Agent Mode), dentro del repositorio `ruta7`.
> Trabaja fase por fase y revisa cada cambio antes de continuar.

---

## Rol

Actúa como desarrollador Flutter senior con experiencia en Clean Architecture, Riverpod, GoRouter y Supabase (Auth, Postgres, RLS y Realtime). Vas a implementar mejoras en producción sobre un proyecto existente. No reescribas la app: intégrate al código actual respetando su arquitectura, estilo y convenciones.

## Contexto del proyecto

- App: **RUTA 7 MACARÁ**, transporte local (taxi y camioneta) para Macará, Ecuador.
- Stack: Flutter/Dart, `flutter_riverpod`, `go_router`, `supabase_flutter`, `geolocator`, `google_maps_flutter`.
- Arquitectura: Clean Architecture por features (`domain` / `data` / `presentation`), compartido en `core`, composición en `app`.
- Roles: `customer`, `driver`, `admin`. El admin usará un panel web aparte; en la app móvil solo debe ver la pantalla de cuenta no soportada.
- Idioma de la UI: español. Diseño: Material 3 con los tokens existentes (`AppColors`, `AppSpacing`, `AppRadius`, `AppTextStyles`).

## Estado actual verificado (no lo rompas)

- Autenticación OTP con Supabase implementada en `lib/features/auth/**` y funcionando. No la modifiques salvo lo estrictamente necesario.
- Perfiles en `public.profiles` con `id`, `first_name`, `last_name`, `role`, `phone`, `phone_verified`, `driver_approval_status`.
- GPS real implementado en `lib/features/location/**` con `geolocator`; el mapa usa `GoogleMap` y requiere clave local.
- **El flujo de solicitudes es simulado**: `rideDataSourceProvider` usa `MockRideDataSource` (métodos vacíos), y las pantallas muestran textos "Demo", "Simular conductor asignado" y datos hardcodeados ("Conductor de prueba", "ABC-1234").
- `lib/core/services/*.dart` contiene interfaces placeholder sin uso (`RideService`, `LocationService`, `NotificationService`, `AuthService`). No dejes contratos duplicados.
- No hay tablas de solicitudes, vehículos, ubicación de conductores ni notificaciones. No hay Realtime ni push.
- `env.json` contiene `SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY`; está excluido de Git. **Nunca** uses la `service_role` en Flutter ni la agregues al repo.

## Objetivo

Convertir el flujo de solicitud de transporte en un flujo real de extremo a extremo con Supabase:

1. El cliente crea una solicitud con su ubicación real.
2. Un conductor aprobado y disponible la ve, la acepta sin condiciones de carrera y la atiende.
3. El cliente ve el estado y la ubicación en vivo del conductor asignado.
4. Ambos pueden completar o cancelar el servicio.
5. Las notificaciones internas llegan por Realtime (push queda para fase 2).

## Reglas no negociables

- Mantén la separación de capas: **nada de `supabase_flutter` en `domain` ni en `presentation`**; solo en `data`.
- No cambies la lógica de autenticación ni el esquema de `profiles` sin avisar.
- Toda validación de seguridad debe vivir en Postgres/RLS, no solo en Flutter.
- No inventes columnas fuera de la migración que entregues.
- No dejes mocks activos en producción ni textos de demostración en el flujo real.
- Usa `auth.uid()`/`auth.user.id`; nunca IDs hardcodeados.
- Maneja loading, vacío y error con mensajes claros en español.
- No ejecutes `flutter analyze`/`flutter test` solo al final: hazlo después de cada fase y corrige todo.
- Haz cambios pequeños y coherentes. Si algo es ambiguo o implica borrar trabajo existente, pregunta antes.

---

# FASE 1 (obligatoria) — Flujo real de solicitudes

## 1. Base de datos

Crea `supabase/migrations/0001_ride_flow.sql` (carpeta nueva) con:

**Tipos y tablas**

- Enum `ride_status`: `searching`, `accepted`, `on_the_way`, `arrived`, `completed`, `cancelled`.
- Enum `vehicle_type`: `taxi`, `pickup`.
- `driver_profiles`: `user_id uuid PK → profiles(id)`, `phone text`, `is_available boolean default false`, `created_at`.
- `vehicles`: `id uuid PK`, `driver_id → profiles(id)`, `plate text`, `type vehicle_type`, `model text`, `is_active boolean default true`, `created_at`.
- `ride_requests`: `id uuid PK`, `customer_id → profiles(id)`, `driver_id → profiles(id) NULL`, `vehicle_type`, `pickup_lat/lng double precision NOT NULL`, `destination text NULL`, `status ride_status default 'searching'`, `created_at`, `updated_at`, `accepted_at`, `completed_at`, `cancelled_at`.
- `driver_locations`: `driver_id uuid PK → profiles(id)`, `lat`, `lng`, `accuracy`, `heading`, `updated_at`.
- `notifications`: `id uuid PK`, `user_id → profiles(id)`, `title`, `body`, `ride_id → ride_requests(id) NULL`, `read_at NULL`, `created_at`.

**Trigger** `updated_at = now()` en `ride_requests`.

**Vista** `public.ride_details` que una `ride_requests` con el nombre del conductor (`profiles`) y el vehículo activo (`vehicles`) para mostrar placa/tipo sin consultas extra desde Flutter.

**RPC atómica** `public.accept_ride_request(p_ride_id uuid)` con `SECURITY DEFINER` y `search_path = public`:
- Verifica que `auth.uid()` sea `driver` con `driver_approval_status = 'approved'`.
- Hace un único `UPDATE ... WHERE id = p_ride_id AND status = 'searching' AND driver_id IS NULL` (evita doble aceptación).
- Si no actualiza ninguna fila, lanza excepción "La solicitud ya no está disponible".
- Inserta una notificación para el cliente y devuelve la solicitud.

**RPC** `public.cancel_ride_request(p_ride_id uuid)`: solo el cliente dueño y solo si está en `searching` o `accepted`; también notifica al conductor si existe.

**RLS** (habilítalo en todas las tablas nuevas):
- `ride_requests`: el cliente lee/crea solo lo suyo (`customer_id = auth.uid()`); el conductor solo lee solicitudes `searching` o las asignadas a él; el admin lee todo. Las actualizaciones de estado pasan por RPC; no abras UPDATE libre al cliente.
- `driver_locations`: el conductor escribe solo su fila; el cliente solo puede leer la ubicación del conductor de **su** solicitud activa; el admin lee todo.
- `vehicles` y `driver_profiles`: el conductor gestiona/lee lo suyo; el admin todo.
- `notifications`: cada usuario lee y marca como leída solo las suyas.
- No expongas teléfono del cliente a conductores no asignados.

**Realtime**: agrega `ride_requests`, `driver_locations` y `notifications` a la publicación `supabase_realtime` (usa `ALTER PUBLICATION ... ADD TABLE` de forma segura/idempotente si es posible).

> Entrega también en `docs/supabase_setup.md` los pasos para aplicar la migración. No ejecutes nada contra el proyecto remoto: solo genera el archivo y documenta.

## 2. Modelos y contrato de datos

- `RideRequestModel`: agrega `fromJson`, `toJson`, mapeo de `RideStatus`/`VehicleType` hacia y desde los strings de Postgres, y campos de conductor/vehículo cuando vengan de `ride_details` (`driverName`, `driverPhone`, `vehiclePlate`).
- Extiende `RideRemoteDataSource` con:
  ```dart
  Future<RideRequestModel> createRideRequest(RideRequestModel request);
  Future<void> cancelRideRequest(String requestId);
  Future<RideRequestModel> acceptRideRequest(String requestId);
  Future<void> updateRideStatus(String requestId, RideStatus status);
  Future<RideRequestModel?> getRideRequest(String requestId);
  Stream<RideRequestModel> watchRideRequest(String requestId);
  Stream<List<RideRequestModel>> watchSearchingRides(VehicleType type);
  Stream<DriverLocation> watchDriverLocation(String driverId);
  ```
- Implementa `SupabaseRideRemoteDataSource` usando `SupabaseClient`, RPC para aceptar/cancelar y `.stream(...).eq(...)` para Realtime. Filtra por `vehicle_type` y `status = searching` en el servidor.
- Actualiza `MockRideDataSource` para que compile (solo para tests unitarios). No lo uses como fallback silencioso en producción.
- Ajusta `RideRepositoryImpl` y el contrato de `RideRepository` en `domain` para exponer las entidades, no los modelos.
- Crea los casos de uso que falten en `domain/usecases` (crear, cancelar, aceptar, actualizar estado, observar solicitud, observar solicitudes cercanas) y regístralos en `app_providers.dart`.
- En `app_providers.dart`: usa `SupabaseRideDataSource` cuando `AppConfig.usesSupabase`; si no hay configuración, expón un `UnsupportedRideDataSource` que lance un mensaje claro ("Configura Supabase para solicitar transporte"), **no** un mock silencioso.

## 3. Estado con Riverpod

Crea controladores en `presentation/providers` (un archivo por flujo):

- `ClientRideController`: crea la solicitud, mantiene `rideId` y `RideRequest`, escucha `watchRideRequest`, expone estados `idle/loading/searching/accepted/onTheWay/arrived/completed/cancelled/error`, y cancela suscripciones en `dispose`.
- `DriverRideController`: lee la disponibilidad y el vehículo del conductor, escucha `watchSearchingRides` cuando está disponible, acepta/rechaza y actualiza estados (`on_the_way`, `arrived`, `completed`), y cancela suscripciones en `dispose`.
- `DriverAvailabilityController`: deja de ser un `bool` local. Persiste `driver_profiles.is_available` y, mientras esté disponible o tenga viaje activo, sube la ubicación a `driver_locations` (upsert cada ~10 s o cada 10 m). Al desactivar, deja de subir ubicación.
- Evita condiciones de carrera: si la RPC de aceptar falla porque otro conductor tomó el viaje, muestra un mensaje y refresca la lista sin romper la UI.

## 4. Rutas y pantallas del cliente

- Cambia las rutas a parámetros reales:
  - `/ride/searching/:rideId`
  - `/ride/tracking/:rideId`
  - Mantén compatibilidad o redirecciones para las rutas viejas `/ride/searching` y `/ride/tracking`.
- `client_home_page.dart`: el botón "Solicitar transporte" debe exigir ubicación real disponible. Si no hay permiso/GPS, muestra el estado y un botón para abrir ajustes (reutiliza `locationProvider`). Al confirmar, navega al selector con la recogida actual.
- `vehicle_selection_page.dart`: al confirmar, crea la solicitud real con `pickup_lat/lng` y el tipo elegido, y navega a `/ride/searching/:rideId`. Muestra loading y errores. Elimina el texto "Las solicitudes se habilitarán al integrar el backend".
- `request_search_page.dart`: escucha el estado real de la solicitud. Si el conductor acepta, navega automáticamente a tracking. Si el cliente cancela, llama a la RPC y vuelve al inicio. Quita "Simular conductor asignado".
- `tracking_page.dart`: muestra datos reales del conductor y vehículo (nombre, placa, tipo), un indicador de estado (aceptado → en camino → llegó → completado) y el marcador del conductor actualizado por Realtime en el mapa, además del punto de recogida. Permite cancelar mientras el estado lo permita. Quita "Conductor de prueba", "ABC-1234" y "Finalizar vista".
- Si el cliente cierra y reabre la app con un viaje activo, debe poder recuperarlo (`getRideRequest` del viaje no completado) y volver a su tracking.

## 5. Pantalla del conductor

- `driver_home_page.dart`: usa el estado real.
  - El switch de disponibilidad persiste en Supabase (no solo en memoria).
  - "Solicitudes cercanas" debe listar solicitudes reales filtradas por el tipo de vehículo del conductor, con distancia aproximada y hora. Botones **Aceptar** (RPC) y **Rechazar/Ocultar** (local).
  - Si no tiene vehículo activo, muestra un estado claro indicando que administración debe registrar su vehículo; no inventes un formulario completo de registro.
  - Si tiene un viaje activo, muestra cliente/recogida/destino y un botón de avance de estado (`on_the_way` → `arrived` → `completed`).
  - Elimina `demoRideAcceptedProvider`, los textos "Demo" y "Estado de demostración".
- Exige conductor aprobado; conserva el bloqueo actual para cuentas pendientes.

## 6. Ubicación y mapa

- Al activar disponibilidad, comienza a subir ubicación a `driver_locations`; al desactivar o cerrar sesión, detente y marca `is_available = false`.
- El cliente solo debe suscribirse a la ubicación del conductor asignado, no a todos.
- En el mapa de tracking, dibuja marcador del conductor y de recogida; centra el mapa al recibir la primera ubicación y anima la cámara cuando se mueva.
- Respeta los permisos ya implementados (Android/iOS) y no agregues ubicación en segundo plano sin necesidad.

## 7. Limpieza

- Elimina los placeholders sin uso de `lib/core/services/` que dupliquen los contratos de ride/location/notification, o intégralos de forma coherente. No dejes dos fuentes de verdad.
- Revisa textos "demo", "simular", "prueba" y elimínalos del flujo productivo.
- Actualiza `README.md` (sección "Estado actual" y "Próximos pasos"), `docs/database_design.md` (esquema real) y `docs/navigation_flows.md` (rutas con parámetros).

# FASE 2 (opcional, solo si la fase 1 queda estable)

- Notificaciones push con FCM + Edge Function de Supabase (nunca claves privadas en Flutter). Mientras tanto, usa Realtime sobre `notifications` + SnackBar/banner.
- Historial de viajes y calificación del conductor.
- Pantalla de perfil con vehículo y documentos del conductor.
- Panel admin web (fuera de este repo): aprobación de conductores y gestión de vehículos.

# FASE 3 — Calidad

- Tests unitarios: mapeo de estados/modelos, transiciones válidas, controladores con repositorio fake (incluye stream de Realtime).
- Tests de widget mínimos para estados de búsqueda, error y tracking.
- `flutter analyze` sin issues y `flutter test` en verde.
- Revisa que no queden imports sin usar, `print`, ni `TODO` críticos.

## Criterios de aceptación

1. Con dos cuentas reales (cliente y conductor aprobado) en dos dispositivos/emuladores:
   - El cliente solicita con su ubicación real.
   - El conductor disponible ve la solicitud y la acepta.
   - El cliente pasa automáticamente a tracking y ve nombre, placa y ubicación en vivo.
   - El conductor avanza estados y el cliente los ve.
   - Al completar, ambos vuelven a su estado inicial y la solicitud queda `completed`.
   - Cancelar desde el cliente funciona y notifica al conductor.
2. Dos conductores no pueden aceptar la misma solicitud (RPC atómica).
3. Un conductor no puede leer viajes de otro; un cliente no puede leer la ubicación de un conductor no asignado (verificado con RLS).
4. `flutter analyze` sin issues y `flutter test` en verde.
5. No queda ningún texto ni provider de demostración en el flujo real.

## Protocolo de trabajo para Copilot

1. Antes de tocar código, lista los archivos que vas a crear/modificar y confirma que entiendes el estado actual.
2. Implementa en este orden: migración SQL → modelos/datasource/repositorio → providers → rutas → pantallas cliente → pantalla conductor → mapa → limpieza → tests.
3. Después de cada bloque ejecuta `flutter analyze` y corrige.
4. Si un cambio requiere modificar autenticación, el esquema de `profiles` o borrar archivos con trabajo previo, detente y pregunta.
5. No ejecutes la migración en Supabase; solo entrégala y documenta cómo aplicarla.
6. Al terminar, entrega un resumen: archivos creados/modificados, comandos ejecutados, resultados de analyze/test, y pasos manuales pendientes (aplicar SQL, configurar clave de Maps, probar con dos dispositivos).
