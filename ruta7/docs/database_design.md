# Diseño de base de datos

Tablas sugeridas:

- `profiles`: identidad, nombre, rol y estado de aprobación.
- `driver_profiles`: conductor, teléfono y documentos.
- `vehicles`: vehículo, placa y tipo.
- `ride_requests`: cliente, conductor, tipo, recogida, destino y estado.
- `driver_locations`: ubicación temporal del conductor.
- `ride_messages`: mensajes asociados a una solicitud.
- `notifications`: avisos para usuarios.

La ubicación pública debe estar restringida a conductores disponibles o asignados. El cliente solo debe leer la ubicación de su solicitud asignada.
