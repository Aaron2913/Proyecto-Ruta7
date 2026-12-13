# Navegación

GoRouter centraliza las rutas en `lib/core/router/app_router.dart`.

- Cliente: splash -> login -> inicio -> selección -> solicitud -> búsqueda -> seguimiento.
- Búsqueda: `/ride/searching/:rideId`.
- Seguimiento: `/ride/tracking/:rideId`.
- Las rutas antiguas `/ride/searching` y `/ride/tracking` redirigen al inicio; las nuevas requieren el identificador real de la solicitud.
- Conductor: splash -> login -> panel -> disponibilidad -> solicitud -> aceptación -> servicio.

Las rutas privadas requieren sesión. El cliente no puede abrir rutas de conductor y viceversa. Las reglas Flutter son complementarias; Supabase debe reforzarlas con RLS.
