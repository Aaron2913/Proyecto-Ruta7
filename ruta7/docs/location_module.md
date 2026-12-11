# Módulo de ubicación

El módulo `features/location` usa Geolocator y Google Maps bajo Clean Architecture.

- Domain contiene la entidad, repositorio y casos de uso.
- Data contiene permisos y acceso físico al GPS.
- Presentation contiene Riverpod y el widget real de Google Maps.

La suscripción se inicia solo al solicitar ubicación o cuando un conductor aprobado activa disponibilidad. Se cancela al desactivar disponibilidad o eliminar el notifier.
