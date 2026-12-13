# Módulo de ubicación

El módulo `features/location` usa Geolocator bajo Clean Architecture. Para mapas, Chrome usa OpenStreetMap mediante `flutter_map`; Android e iOS usan Google Maps.

- Domain contiene la entidad, repositorio y casos de uso.
- Data contiene permisos y acceso físico al GPS.
- Presentation contiene Riverpod, el widget de Google Maps para móvil y el de OpenStreetMap para web.

La suscripción se inicia solo al solicitar ubicación o cuando un conductor aprobado activa disponibilidad. Se cancela al desactivar disponibilidad o eliminar el notifier.
