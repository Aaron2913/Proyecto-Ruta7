# Configuración de Supabase

La autenticación ya usa Supabase Auth OTP y perfiles de `public.profiles`; solicitudes y otras integraciones que aún no estén implementadas no deben tratarse como servicios reales. Para completar la configuración:

1. Crear el proyecto y habilitar Supabase Auth.
2. Configurar URL y clave pública mediante variables de ejecución seguras.
3. Crear las tablas y políticas RLS descritas en `database_design.md`.
4. Implementar Auth, Ride y Location datasources reales.
5. Configurar Storage para documentos del conductor.
6. Configurar Realtime solo para solicitudes asignadas y ubicaciones autorizadas.
7. Configurar FCM y no almacenar claves privadas en Flutter.
