# Navegación

GoRouter centraliza las rutas en `lib/core/router/app_router.dart`.

- Cliente: splash -> login -> inicio -> selección -> confirmación -> búsqueda -> seguimiento.
- Conductor: splash -> login -> panel -> disponibilidad -> solicitud -> aceptación -> servicio.

Las rutas privadas requieren sesión. El cliente no puede abrir rutas de conductor y viceversa. Las reglas Flutter son complementarias; Supabase debe reforzarlas con RLS.
